import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../data/datasources/search_remote_datasource.dart';

export '../../data/datasources/search_remote_datasource.dart'
    show SearchResultItem, SearchScope;

final searchRemoteDataSourceProvider = Provider<SearchRemoteDataSource>(
  (ref) => SearchRemoteDataSource(ref.watch(dioProvider)),
);

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

class SearchScopeNotifier extends Notifier<SearchScope> {
  @override
  SearchScope build() => SearchScope.shops;

  void select(SearchScope scope) => state = scope;
}

final searchScopeProvider = NotifierProvider<SearchScopeNotifier, SearchScope>(
  SearchScopeNotifier.new,
);

/// Executes backend search via Dio whenever the query or scope changes.
final searchResultsProvider =
    FutureProvider.autoDispose<List<SearchResultItem>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final scope = ref.watch(searchScopeProvider);
  final dataSource = ref.watch(searchRemoteDataSourceProvider);
  return dataSource.search(query: query, scope: scope);
});
