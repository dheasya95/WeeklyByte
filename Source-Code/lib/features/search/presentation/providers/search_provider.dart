import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../markets/domain/entities/market_entity.dart';
import '../../../markets/presentation/providers/markets_provider.dart';

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(
  SearchQueryNotifier.new,
);

final searchResultsProvider = Provider<List<MarketEntity>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final markets = ref.watch(marketsListProvider).asData?.value ?? const [];
  if (query.isEmpty) return markets;
  return markets
      .where(
        (m) =>
            m.name.toLowerCase().contains(query) ||
            m.location.toLowerCase().contains(query) ||
            m.dayOfWeek.toLowerCase().contains(query),
      )
      .toList();
});
