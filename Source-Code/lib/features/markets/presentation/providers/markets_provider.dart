import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/markets_local_datasource.dart';
import '../../data/repositories/markets_repository_impl.dart';
import '../../domain/entities/market_entity.dart';
import '../../domain/repositories/markets_repository.dart';

final marketsLocalDataSourceProvider = Provider<MarketsLocalDataSource>(
  (ref) => const MarketsLocalDataSource(),
);

final marketsRepositoryProvider = Provider<MarketsRepository>(
  (ref) => MarketsRepositoryImpl(ref.watch(marketsLocalDataSourceProvider)),
);

final marketsListProvider = FutureProvider<List<MarketEntity>>(
  (ref) => ref.watch(marketsRepositoryProvider).getMarkets(),
);

class MarketSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String value) => state = value;

  void clear() => state = '';
}

final marketSearchQueryProvider =
    NotifierProvider<MarketSearchQueryNotifier, String>(
  MarketSearchQueryNotifier.new,
);

class MarketDayFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? day) => state = day;
}

final marketDayFilterProvider =
    NotifierProvider<MarketDayFilterNotifier, String?>(
  MarketDayFilterNotifier.new,
);

class MarketOpenOnlyNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final marketOpenOnlyProvider = NotifierProvider<MarketOpenOnlyNotifier, bool>(
  MarketOpenOnlyNotifier.new,
);

final filteredMarketsProvider = Provider<List<MarketEntity>>((ref) {
  final markets = ref.watch(marketsListProvider).asData?.value ?? const [];
  final query = ref.watch(marketSearchQueryProvider).trim().toLowerCase();
  final day = ref.watch(marketDayFilterProvider)?.toLowerCase();
  final openOnly = ref.watch(marketOpenOnlyProvider);

  return markets.where((market) {
    if (openOnly && !market.isOpen) return false;
    if (day != null &&
        !market.dayOfWeek.toLowerCase().contains(day) &&
        !market.operatingDays.toLowerCase().contains(day)) {
      return false;
    }
    if (query.isNotEmpty) {
      final haystack = [
        market.name,
        market.location,
        market.address,
        market.city,
        market.dayOfWeek,
        market.operatingDays,
      ].join(' ').toLowerCase();
      if (!haystack.contains(query)) return false;
    }
    return true;
  }).toList();
});
