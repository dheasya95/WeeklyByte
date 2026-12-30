import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../stalls/domain/entities/stall_entity.dart';
import '../../../stalls/presentation/providers/stalls_provider.dart';

/// Represents a verified market section boundary on OpenStreetMap.
/// Only populate [boundary] from verified real-world survey/backend data.
/// Never invent coordinates.
class MarketSectionPolygon {
  const MarketSectionPolygon({
    required this.id,
    required this.marketId,
    required this.name,
    required this.boundary,
    required this.color,
  });

  final String id;
  final String marketId;
  final String name;
  final List<LatLng> boundary;
  final Color color;
}

class SelectedMapMarketNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? marketId) => state = marketId;
}

final selectedMapMarketProvider =
    NotifierProvider<SelectedMapMarketNotifier, String?>(
  SelectedMapMarketNotifier.new,
);

class SelectedMapStallNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? stallId) => state = stallId;
}

final selectedMapStallProvider =
    NotifierProvider<SelectedMapStallNotifier, String?>(
  SelectedMapStallNotifier.new,
);

class SelectedMapSectionNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? sectionId) => state = sectionId;
}

final selectedMapSectionProvider =
    NotifierProvider<SelectedMapSectionNotifier, String?>(
  SelectedMapSectionNotifier.new,
);

/// Intentionally empty until verified polygon boundaries are loaded from the
/// backend. Coordinates are never fabricated.
final verifiedMarketSectionsProvider =
    Provider<List<MarketSectionPolygon>>((ref) {
  return const [];
});

/// Returns only stalls that are both verified AND have non-null coordinates.
final verifiedMappedStallsProvider = Provider<List<StallEntity>>((ref) {
  final marketId = ref.watch(selectedMapMarketProvider);
  final stalls =
      ref.watch(stallsListProvider(marketId)).asData?.value ?? const [];
  return stalls.where((stall) => stall.hasVerifiedCoordinates).toList();
});
