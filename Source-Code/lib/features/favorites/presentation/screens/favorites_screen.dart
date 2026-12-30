import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/demo_data_banner.dart';
import '../../../stalls/presentation/providers/stalls_provider.dart';
import '../../../stalls/presentation/screens/stall_detail_screen.dart';
import '../providers/favorites_provider.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoriteStallsProvider);
    final stallsAsync = ref.watch(stallsListProvider(null));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite stalls'),
        actions: [
          if (favoriteIds.isNotEmpty)
            TextButton.icon(
              onPressed: () =>
                  ref.read(favoriteStallsProvider.notifier).clear(),
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Clear'),
            ),
        ],
      ),
      body: stallsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (stalls) {
          final favorites =
              stalls.where((s) => favoriteIds.contains(s.id)).toList();
          if (favorites.isEmpty) {
            return const Center(
              child: Text('No favorite stalls saved yet.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              if (index == 0) {
                return const DemoDataBanner(
                  message:
                      'Saved demonstration stalls only — syncs with /api/v1/favorites/stalls when connected to the backend.',
                );
              }
              final stall = favorites[index - 1];
              return Card(
                child: ListTile(
                  leading: Chip(label: Text(stall.number)),
                  title: Text(stall.name),
                  subtitle: Text(stall.category),
                  trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.redAccent),
                    tooltip: 'Remove from favorites',
                    onPressed: () => ref
                        .read(favoriteStallsProvider.notifier)
                        .remove(stall.id),
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StallDetailScreen(stall: stall),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
