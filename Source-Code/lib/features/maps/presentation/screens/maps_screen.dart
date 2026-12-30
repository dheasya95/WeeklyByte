import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/demo_data_banner.dart';
import '../../../markets/presentation/providers/markets_provider.dart';
import '../../../stalls/domain/entities/stall_entity.dart';
import '../../../stalls/presentation/screens/stall_detail_screen.dart';
import '../providers/maps_provider.dart';

class MapsScreen extends ConsumerStatefulWidget {
  const MapsScreen({super.key});

  @override
  ConsumerState<MapsScreen> createState() => _MapsScreenState();
}

class _MapsScreenState extends ConsumerState<MapsScreen> {
  final MapController _mapController = MapController();

  // World view center (0, 0) used solely as a neutral viewport when no verified
  // coordinates exist yet. Never invent market or stall coordinates.
  static const LatLng _neutralCenter = LatLng(0, 0);
  static const double _neutralZoom = 2;
  static const double _focusedZoom = 17;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomBy(double delta) {
    final camera = _mapController.camera;
    final nextZoom = (camera.zoom + delta).clamp(1.0, 20.0);
    _mapController.move(camera.center, nextZoom);
  }

  void _focusStall(StallEntity stall) {
    ref.read(selectedMapStallProvider.notifier).select(stall.id);
    if (stall.hasVerifiedCoordinates) {
      _mapController.move(
        LatLng(stall.latitude!, stall.longitude!),
        _focusedZoom,
      );
    }
  }

  void _fitVerifiedPoints(
    List<StallEntity> stalls,
    List<MarketSectionPolygon> sections,
  ) {
    final points = <LatLng>[
      ...stalls.map((s) => LatLng(s.latitude!, s.longitude!)),
      for (final section in sections) ...section.boundary,
    ];
    if (points.isEmpty) {
      _mapController.move(_neutralCenter, _neutralZoom);
      return;
    }
    if (points.length == 1) {
      _mapController.move(points.first, _focusedZoom);
      return;
    }
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds.fromPoints(points),
        padding: const EdgeInsets.all(48),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final markets = ref.watch(marketsListProvider).asData?.value ?? const [];
    final selectedMarketId = ref.watch(selectedMapMarketProvider);
    final selectedStallId = ref.watch(selectedMapStallProvider);
    final selectedSectionId = ref.watch(selectedMapSectionProvider);
    final verifiedStalls = ref.watch(verifiedMappedStallsProvider);
    final sections = ref
        .watch(verifiedMarketSectionsProvider)
        .where((s) => selectedMarketId == null || s.marketId == selectedMarketId)
        .toList();

    StallEntity? selectedStall;
    for (final stall in verifiedStalls) {
      if (stall.id == selectedStallId) {
        selectedStall = stall;
        break;
      }
    }

    final initialCenter = verifiedStalls.isNotEmpty
        ? LatLng(
            verifiedStalls.first.latitude!,
            verifiedStalls.first.longitude!,
          )
        : _neutralCenter;
    final initialZoom = verifiedStalls.isNotEmpty ? _focusedZoom : _neutralZoom;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Market Map'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_outlined),
            tooltip: 'Fit verified markers',
            onPressed: () => _fitVerifiedPoints(verifiedStalls, sections),
          ),
        ],
      ),
      body: Column(
        children: [
          // Market filter chips
          if (markets.isNotEmpty)
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All markets'),
                      selected: selectedMarketId == null,
                      onSelected: (_) {
                        ref
                            .read(selectedMapMarketProvider.notifier)
                            .select(null);
                        ref
                            .read(selectedMapStallProvider.notifier)
                            .select(null);
                      },
                    ),
                  ),
                  ...markets.map(
                    (market) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(market.name),
                        selected: selectedMarketId == market.id,
                        onSelected: (_) {
                          ref
                              .read(selectedMapMarketProvider.notifier)
                              .select(market.id);
                          ref
                              .read(selectedMapStallProvider.notifier)
                              .select(null);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Section legend chips (when verified boundaries exist)
          if (sections.isNotEmpty)
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: sections.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final section = sections[index];
                  final isSelected = selectedSectionId == section.id;
                  return FilterChip(
                    label: Text(section.name),
                    selected: isSelected,
                    avatar: CircleAvatar(
                      backgroundColor: section.color,
                      radius: 6,
                    ),
                    onSelected: (_) {
                      ref
                          .read(selectedMapSectionProvider.notifier)
                          .select(isSelected ? null : section.id);
                      if (!isSelected && section.boundary.isNotEmpty) {
                        _mapController.fitCamera(
                          CameraFit.bounds(
                            bounds: LatLngBounds.fromPoints(section.boundary),
                            padding: const EdgeInsets.all(36),
                          ),
                        );
                      }
                    },
                  );
                },
              ),
            ),

          // OpenStreetMap viewport
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: initialCenter,
                    initialZoom: initialZoom,
                    minZoom: 1,
                    maxZoom: 20,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                    onTap: (_, _) => ref
                        .read(selectedMapStallProvider.notifier)
                        .select(null),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.weeklybyte.app',
                    ),
                    if (sections.isNotEmpty)
                      PolygonLayer(
                        polygons: sections.map((section) {
                          final isSelected = selectedSectionId == section.id;
                          return Polygon(
                            points: section.boundary,
                            color: section.color.withValues(
                              alpha: isSelected ? 0.35 : 0.18,
                            ),
                            borderColor: section.color,
                            borderStrokeWidth: isSelected ? 3 : 1.5,
                            label: section.name,
                          );
                        }).toList(),
                      ),
                    if (verifiedStalls.isNotEmpty)
                      MarkerLayer(
                        markers: verifiedStalls.map((stall) {
                          final isSelected = stall.id == selectedStallId;
                          return Marker(
                            point: LatLng(stall.latitude!, stall.longitude!),
                            width: isSelected ? 52 : 42,
                            height: isSelected ? 52 : 42,
                            child: GestureDetector(
                              onTap: () => _focusStall(stall),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? colors.primary
                                      : colors.secondary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: isSelected ? 3 : 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.25),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),

                // Honest notice when no verified coordinates exist
                if (verifiedStalls.isEmpty)
                  const Positioned(
                    top: 12,
                    left: 12,
                    right: 12,
                    child: DemoDataBanner(
                      message:
                          'No verified stall or section coordinates available yet. Markers appear automatically once real GPS coordinates are verified — coordinates are never invented.',
                    ),
                  ),

                // Zoom controls
                Positioned(
                  right: 12,
                  bottom: selectedStall != null ? 148 : 20,
                  child: Column(
                    children: [
                      FloatingActionButton.small(
                        heroTag: 'map_zoom_in',
                        onPressed: () => _zoomBy(1),
                        tooltip: 'Zoom in',
                        child: const Icon(Icons.add),
                      ),
                      const SizedBox(height: 8),
                      FloatingActionButton.small(
                        heroTag: 'map_zoom_out',
                        onPressed: () => _zoomBy(-1),
                        tooltip: 'Zoom out',
                        child: const Icon(Icons.remove),
                      ),
                    ],
                  ),
                ),

                // OpenStreetMap attribution
                Positioned(
                  left: 10,
                  bottom: selectedStall != null ? 136 : 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '© OpenStreetMap contributors',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ),

                // Selected stall bottom preview card
                if (selectedStall != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 12,
                    child: Card(
                      elevation: 4,
                      child: ListTile(
                        leading: Chip(label: Text(selectedStall.number)),
                        title: Text(
                          selectedStall.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '${selectedStall.category}'
                          '${selectedStall.section != null ? ' • ${selectedStall.section}' : ''}',
                        ),
                        trailing: FilledButton(
                          onPressed: () {
                            final stall = selectedStall!;
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => StallDetailScreen(stall: stall),
                              ),
                            );
                          },
                          child: const Text('Details'),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
