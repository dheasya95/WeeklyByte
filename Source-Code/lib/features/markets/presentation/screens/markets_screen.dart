import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/demo_data_banner.dart';
import '../../../home/presentation/providers/home_provider.dart';
import '../../../stalls/presentation/screens/stalls_screen.dart';
import '../providers/markets_provider.dart';

class MarketsScreen extends ConsumerWidget {
  const MarketsScreen({super.key});

  static const List<String> _days = ['Sunday', 'Wednesday', 'Friday', 'Saturday'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final marketsAsync = ref.watch(marketsListProvider);
    final filteredMarkets = ref.watch(filteredMarketsProvider);
    final selectedDay = ref.watch(marketDayFilterProvider);
    final openOnly = ref.watch(marketOpenOnlyProvider);
    final selectedMarketId = ref.watch(dashboardSelectedMarketProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Markets (Demo)')),
      body: marketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
        data: (_) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const DemoDataBanner(),
            const SizedBox(height: 12),
            SearchBar(
              hintText: 'Search by name, address, city, or day...',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor:
                  WidgetStatePropertyAll(colors.surfaceContainerHigh),
              onChanged: (value) =>
                  ref.read(marketSearchQueryProvider.notifier).update(value),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('Open now'),
                      selected: openOnly,
                      onSelected: (value) =>
                          ref.read(marketOpenOnlyProvider.notifier).set(value),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: const Text('All days'),
                      selected: selectedDay == null,
                      onSelected: (_) => ref
                          .read(marketDayFilterProvider.notifier)
                          .select(null),
                    ),
                  ),
                  ..._days.map(
                    (day) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(day),
                        selected: selectedDay == day,
                        onSelected: (selected) => ref
                            .read(marketDayFilterProvider.notifier)
                            .select(selected ? day : null),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (filteredMarkets.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('No markets match your current filters.'),
                  ),
                ),
              )
            else
              ...filteredMarkets.map((market) {
                final isSelected = selectedMarketId == market.id;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: isSelected
                          ? BorderSide(color: colors.primary, width: 1.5)
                          : BorderSide.none,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        ref
                            .read(dashboardSelectedMarketProvider.notifier)
                            .select(market.id);
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StallsScreen(
                              marketId: market.id,
                              marketName: market.name,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: colors.primaryContainer,
                                  foregroundColor: colors.onPrimaryContainer,
                                  child: const Icon(Icons.storefront_outlined),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    market.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Chip(
                                  visualDensity: VisualDensity.compact,
                                  label:
                                      Text(market.isOpen ? 'Open' : 'Closed'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 16,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    market.displayAddress,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: colors.onSurfaceVariant,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    market.operatingDays.isNotEmpty
                                        ? market.operatingDays
                                        : market.dayOfWeek,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_outlined,
                                  size: 16,
                                  color: colors.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  market.formattedHours,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  '${market.stallCount} stalls',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
