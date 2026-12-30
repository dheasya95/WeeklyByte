import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../markets/domain/entities/market_entity.dart';
import '../../../markets/presentation/providers/markets_provider.dart';
import '../../../stalls/domain/entities/stall_entity.dart';
import '../../../stalls/presentation/providers/stalls_provider.dart';

/// Tracks the currently selected market ID on the Home dashboard.
class DashboardMarketNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? marketId) => state = marketId;
}

final dashboardSelectedMarketProvider =
    NotifierProvider<DashboardMarketNotifier, String?>(
  DashboardMarketNotifier.new,
);

/// Tracks the selected category filter chip on the Home dashboard.
class DashboardCategoryNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? category) => state = category;
}

final dashboardSelectedCategoryProvider =
    NotifierProvider<DashboardCategoryNotifier, String?>(
  DashboardCategoryNotifier.new,
);

/// Exposes quick summary metrics for the home dashboard.
final homeMarketCountProvider = Provider<int>((ref) {
  return ref.watch(marketsListProvider).asData?.value.length ?? 0;
});

final homeMarketsProvider = Provider<List<MarketEntity>>((ref) {
  return ref.watch(marketsListProvider).asData?.value ?? const [];
});

final homeFeaturedStallsProvider = Provider<List<StallEntity>>((ref) {
  final marketId = ref.watch(dashboardSelectedMarketProvider);
  final category = ref.watch(dashboardSelectedCategoryProvider);
  final stalls =
      ref.watch(stallsListProvider(marketId)).asData?.value ?? const [];
  if (category == null) return stalls;
  return stalls.where((s) => s.category == category).toList();
});

const List<String> demoDashboardCategories = [
  '[DEMO] Fresh Produce',
  '[DEMO] Bakery & Grains',
  '[DEMO] Pantry & Spices',
  '[DEMO] Street Food',
  '[DEMO] Handicrafts',
];
