import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../markets/presentation/providers/markets_provider.dart';
import '../providers/maps_provider.dart';

class MapsScreen extends ConsumerWidget {
  const MapsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final markets = ref.watch(marketsListProvider).asData?.value ?? const [];
    final selectedId = ref.watch(selectedMapMarketProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Maps')),
      body: Column(
        children: [
          Container(
            height: 220,
            margin: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.map_outlined, size: 48, color: colors.primary),
                const SizedBox(height: 8),
                Text(
                  selectedId == null
                      ? 'Select a market below to highlight on map'
                      : 'Focused market ID: $selectedId',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: markets.length,
              itemBuilder: (context, index) {
                final market = markets[index];
                final isSelected = market.id == selectedId;
                return Card(
                  child: ListTile(
                    leading: Icon(
                      isSelected ? Icons.location_on : Icons.location_on_outlined,
                      color: isSelected ? colors.primary : null,
                    ),
                    title: Text(market.name),
                    subtitle: Text(market.location),
                    selected: isSelected,
                    onTap: () => ref
                        .read(selectedMapMarketProvider.notifier)
                        .select(market.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
