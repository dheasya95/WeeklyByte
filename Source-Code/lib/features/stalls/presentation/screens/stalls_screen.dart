import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/demo_data_banner.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../providers/stalls_provider.dart';

class StallsScreen extends ConsumerWidget {
  const StallsScreen({
    super.key,
    this.marketId,
    this.marketName = 'All stalls (Demo)',
  });

  final String? marketId;
  final String marketName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stallsAsync = ref.watch(stallsListProvider(marketId));
    final favoriteIds = ref.watch(favoriteStallsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(marketName)),
      body: stallsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (stalls) {
          if (stalls.isEmpty) {
            return const Center(child: Text('No stalls found.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: stalls.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return const DemoDataBanner(
                  message:
                      'Demonstration shops, stall numbers (DEMO-*), and categories only — not verified real businesses.',
                );
              }
              final stall = stalls[index - 1];
              final isFav = favoriteIds.contains(stall.id);
              return Card(
                child: ListTile(
                  leading: Chip(label: Text(stall.number)),
                  title: Text(
                    stall.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(stall.category),
                  trailing: IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      color: isFav ? Colors.redAccent : null,
                    ),
                    tooltip: isFav ? 'Remove favorite' : 'Add to favorites',
                    onPressed: () => ref
                        .read(favoriteStallsProvider.notifier)
                        .toggle(stall.id),
                  ),
                  onTap: () {
                    ref.read(recentlyViewedProvider.notifier).record(
                          id: stall.id,
                          type: ViewedItemType.stall,
                          title: stall.name,
                          subtitle: '${stall.number} • ${stall.category}',
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Added "${stall.name}" to recently viewed'),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
