import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/history_provider.dart';

class ActivityHistoryScreen extends ConsumerWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(recentlyViewedProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recently viewed'),
        actions: [
          if (entries.isNotEmpty)
            TextButton.icon(
              onPressed: () =>
                  ref.read(recentlyViewedProvider.notifier).clear(),
              icon: const Icon(Icons.delete_sweep_outlined),
              label: const Text('Clear all'),
            ),
        ],
      ),
      body: entries.isEmpty
          ? const Center(child: Text('No recently viewed records yet.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      entry.type == ViewedItemType.stall
                          ? Icons.store_outlined
                          : Icons.storefront_outlined,
                    ),
                    title: Text(entry.title),
                    subtitle: Text(
                      '${entry.subtitle} • viewed ${entry.viewCount}x',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Remove record',
                      onPressed: () => ref
                          .read(recentlyViewedProvider.notifier)
                          .remove(entry.id, entry.type),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
