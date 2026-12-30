import 'package:dio/dio.dart';

import '../../../../core/errors/failure.dart';

enum SearchScope {
  shops('Shops'),
  products('Products'),
  categories('Categories'),
  stallNumber('Stall #');

  const SearchScope(this.label);
  final String label;
}

class SearchResultItem {
  const SearchResultItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.scope,
    this.badge,
  });

  final String id;
  final String title;
  final String subtitle;
  final SearchScope scope;
  final String? badge;
}

/// Searches shops, products, categories, and stall numbers via FastAPI using Dio.
class SearchRemoteDataSource {
  SearchRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<SearchResultItem>> search({
    required String query,
    required SearchScope scope,
  }) async {
    final trimmed = query.trim();
    try {
      return await switch (scope) {
        SearchScope.shops => _searchStalls(
            queryParameters: {if (trimmed.isNotEmpty) 'q': trimmed},
            scope: scope,
          ),
        SearchScope.stallNumber => _searchStalls(
            queryParameters: {if (trimmed.isNotEmpty) 'number': trimmed},
            scope: scope,
          ),
        SearchScope.products => _searchProducts(trimmed),
        SearchScope.categories => _searchCategories(trimmed),
      };
    } on DioException catch (err) {
      if (err.type == DioExceptionType.connectionTimeout ||
          err.type == DioExceptionType.receiveTimeout) {
        throw const NetworkFailure('Search request timed out.');
      }
      final detail = err.response?.data is Map<String, dynamic>
          ? (err.response!.data as Map<String, dynamic>)['detail']?.toString()
          : null;
      throw NetworkFailure(
        detail ?? 'Unable to reach WeeklyByte API. Ensure FastAPI is running.',
      );
    }
  }

  Future<List<SearchResultItem>> _searchStalls({
    required Map<String, dynamic> queryParameters,
    required SearchScope scope,
  }) async {
    final response = await _dio.get<List<dynamic>>(
      '/stalls',
      queryParameters: queryParameters,
    );
    final items = response.data ?? const [];
    return items.map((raw) {
      final map = raw as Map<String, dynamic>;
      return SearchResultItem(
        id: map['id'].toString(),
        title: (map['name'] as String?) ?? 'Unnamed stall',
        subtitle: (map['category'] as String?) ?? 'Uncategorized',
        badge: map['number'] as String?,
        scope: scope,
      );
    }).toList();
  }

  Future<List<SearchResultItem>> _searchProducts(String query) async {
    final response = await _dio.get<List<dynamic>>(
      '/products',
      queryParameters: {if (query.isNotEmpty) 'q': query},
    );
    final items = response.data ?? const [];
    return items.map((raw) {
      final map = raw as Map<String, dynamic>;
      final price = map['price']?.toString() ?? '0.00';
      final unit = (map['unit'] as String?) ?? 'item';
      final available = (map['is_available'] as bool?) ?? true;
      return SearchResultItem(
        id: map['id'].toString(),
        title: (map['name'] as String?) ?? 'Unnamed product',
        subtitle: available
            ? 'Price: $price / $unit'
            : 'Out of stock • $price / $unit',
        badge: available ? 'In stock' : 'Unavailable',
        scope: SearchScope.products,
      );
    }).toList();
  }

  Future<List<SearchResultItem>> _searchCategories(String query) async {
    if (query.isEmpty) {
      final response = await _dio.get<List<dynamic>>('/stalls/categories');
      final items = response.data ?? const [];
      return items.map((raw) {
        final map = raw as Map<String, dynamic>;
        return SearchResultItem(
          id: map['id'].toString(),
          title: (map['name'] as String?) ?? 'Category',
          subtitle: (map['description'] as String?) ?? 'Market category',
          badge: map['slug'] as String?,
          scope: SearchScope.categories,
        );
      }).toList();
    }
    return _searchStalls(
      queryParameters: {'category': query},
      scope: SearchScope.categories,
    );
  }
}
