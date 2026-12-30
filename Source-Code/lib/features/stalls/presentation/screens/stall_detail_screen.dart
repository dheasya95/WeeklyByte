import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/demo_data_banner.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../../domain/entities/stall_entity.dart';

class StallDetailScreen extends ConsumerStatefulWidget {
  const StallDetailScreen({super.key, required this.stall});

  final StallEntity stall;

  @override
  ConsumerState<StallDetailScreen> createState() => _StallDetailScreenState();
}

class _StallDetailScreenState extends ConsumerState<StallDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final stall = widget.stall;
      ref.read(recentlyViewedProvider.notifier).record(
            id: stall.id,
            type: ViewedItemType.stall,
            title: stall.name,
            subtitle: '${stall.number} • ${stall.category}',
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final stall = widget.stall;
    final colors = Theme.of(context).colorScheme;
    final isFav = ref.watch(favoriteStallsProvider).contains(stall.id);

    final (statusLabel, statusIcon, statusColor) = switch (stall.verificationStatus) {
      'verified' => ('Verified location', Icons.verified_rounded, Colors.green),
      'rejected' => ('Not verified', Icons.cancel_outlined, colors.error),
      _ => (
          'Verification pending (Demo)',
          Icons.pending_outlined,
          colors.tertiary,
        ),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(stall.number),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : null,
            ),
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () =>
                ref.read(favoriteStallsProvider.notifier).toggle(stall.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoDataBanner(
            message:
                'Demonstration stall, sample prices, and unverified location details — not verified real-world data.',
          ),
          const SizedBox(height: 14),

          // Stall header card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(label: Text(stall.number)),
                      const SizedBox(width: 8),
                      Chip(
                        avatar: Icon(statusIcon, size: 16, color: statusColor),
                        label: Text(statusLabel),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    stall.name,
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    stall.category,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(color: colors.primary),
                  ),
                  if (stall.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(
                      stall.description,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Location & verification card
          Card(
            child: ListTile(
              leading: Icon(Icons.location_on_outlined, color: colors.primary),
              title: const Text('Location details'),
              subtitle: Text(
                stall.locationDetails.isNotEmpty
                    ? stall.locationDetails
                    : 'Location details not yet provided.',
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Products section
          Text(
            'Products & Sample Prices',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (stall.products.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('No products listed for this stall yet.'),
              ),
            )
          else
            ...stall.products.map(
              (product) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: product.isAvailable
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        color: product.isAvailable
                            ? colors.onPrimaryContainer
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('\$${product.price} / ${product.unit}'),
                    trailing: Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        product.isAvailable ? 'Available' : 'Out of stock',
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
