import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/demo_data_banner.dart';
import '../../../../shared/providers/app_providers.dart';
import '../../../favorites/presentation/providers/favorites_provider.dart';
import '../../../favorites/presentation/screens/favorites_screen.dart';
import '../../../history/presentation/providers/history_provider.dart';
import '../../../search/presentation/providers/search_provider.dart';
import '../../../stalls/presentation/providers/stalls_provider.dart';
import '../../../stalls/presentation/screens/stalls_screen.dart';
import '../../../tools/presentation/screens/calculator_screen.dart';
import '../../../tools/presentation/screens/guide_screen.dart';
import '../../../tools/presentation/screens/history_screen.dart';
import '../providers/home_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static IconData _categoryIcon(String category) {
    if (category.contains('Produce')) return Icons.eco_outlined;
    if (category.contains('Bakery')) return Icons.bakery_dining_outlined;
    if (category.contains('Pantry')) return Icons.local_grocery_store_outlined;
    if (category.contains('Street Food')) return Icons.fastfood_outlined;
    return Icons.palette_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final markets = ref.watch(homeMarketsProvider);
    final selectedMarketId = ref.watch(dashboardSelectedMarketProvider);
    final selectedCategory = ref.watch(dashboardSelectedCategoryProvider);
    final featuredStalls = ref.watch(homeFeaturedStallsProvider);
    final favoriteIds = ref.watch(favoriteStallsProvider);
    final allStalls =
        ref.watch(stallsListProvider(null)).asData?.value ?? const [];
    final favoriteStalls =
        allStalls.where((s) => favoriteIds.contains(s.id)).toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WeeklyByte',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      'Discover local markets, stalls & deals',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: colors.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FavoritesScreen(),
                  ),
                ),
                tooltip: 'Favorites',
                icon: Badge.count(
                  count: favoriteIds.length,
                  isLabelVisible: favoriteIds.isNotEmpty,
                  child: const Icon(Icons.favorite_outline),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Search bar
          SearchBar(
            hintText: 'Search markets, stalls, products...',
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            backgroundColor:
                WidgetStatePropertyAll(colors.surfaceContainerHigh),
            onSubmitted: (value) {
              ref.read(searchQueryProvider.notifier).update(value);
              ref.read(selectedTabProvider.notifier).select(2);
            },
            onTap: () => ref.read(selectedTabProvider.notifier).select(2),
          ),
          const SizedBox(height: 14),

          // Demo data notice banner
          const DemoDataBanner(),
          const SizedBox(height: 16),

          // Announcement card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [colors.primary, colors.tertiary],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.campaign_rounded,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 20,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'ANNOUNCEMENT (DEMO)',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${markets.length} sample weekly markets active for preview',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Placeholder schedule and stall listings for testing only.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () =>
                      ref.read(selectedTabProvider.notifier).select(1),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.primary,
                  ),
                  icon: const Icon(Icons.storefront_outlined),
                  label: const Text('Explore markets'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Market selection
          Text(
            'Select Market',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: const Text('All markets'),
                    selected: selectedMarketId == null,
                    onSelected: (_) => ref
                        .read(dashboardSelectedMarketProvider.notifier)
                        .select(null),
                  ),
                ),
                ...markets.map(
                  (market) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(market.name),
                      selected: selectedMarketId == market.id,
                      onSelected: (_) => ref
                          .read(dashboardSelectedMarketProvider.notifier)
                          .select(market.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Categories
          Text(
            'Categories',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: demoDashboardCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final category = demoDashboardCategories[index];
                final isSelected = selectedCategory == category;
                final shortLabel = category.replaceFirst('[DEMO] ', '');
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => ref
                      .read(dashboardSelectedCategoryProvider.notifier)
                      .select(isSelected ? null : category),
                  child: Container(
                    width: 112,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(18),
                      border: isSelected
                          ? Border.all(color: colors.primary, width: 1.5)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _categoryIcon(category),
                          color: isSelected
                              ? colors.onPrimaryContainer
                              : colors.primary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          shortLabel,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: isSelected
                                        ? colors.onPrimaryContainer
                                        : colors.onSurface,
                                  ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          // Featured Stalls
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Featured Stalls (Demo)',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const StallsScreen(),
                  ),
                ),
                child: const Text('See all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (featuredStalls.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Text('No stalls match the selected market/category.'),
              ),
            )
          else
            SizedBox(
              height: 152,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: featuredStalls.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final stall = featuredStalls[index];
                  final isFav = favoriteIds.contains(stall.id);
                  return SizedBox(
                    width: 228,
                    child: Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () {
                          ref.read(recentlyViewedProvider.notifier).record(
                                id: stall.id,
                                type: ViewedItemType.stall,
                                title: stall.name,
                                subtitle: '${stall.number} • ${stall.category}',
                              );
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Chip(
                                    visualDensity: VisualDensity.compact,
                                    label: Text(stall.number),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: Icon(
                                      isFav
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isFav ? Colors.redAccent : null,
                                    ),
                                    onPressed: () => ref
                                        .read(favoriteStallsProvider.notifier)
                                        .toggle(stall.id),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Text(
                                stall.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                stall.category,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: colors.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          const SizedBox(height: 20),

          // Favorites section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Favorites',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const FavoritesScreen(),
                  ),
                ),
                child: const Text('Manage'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (favoriteStalls.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.favorite_outline),
                title: const Text('No favorite stalls yet'),
                subtitle: const Text(
                  'Tap the heart icon on any stall to bookmark it here.',
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: favoriteStalls
                    .take(3)
                    .map(
                      (stall) => ListTile(
                        leading: Chip(label: Text(stall.number)),
                        title: Text(stall.name),
                        subtitle: Text(stall.category),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.redAccent,
                          ),
                          onPressed: () => ref
                              .read(favoriteStallsProvider.notifier)
                              .remove(stall.id),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          const SizedBox(height: 20),

          // Preserved Tools section
          Text(
            'Tools',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.calculate_outlined),
                  title: const Text('Rainwater calculator'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CalculatorScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.history_outlined),
                  title: const Text('History'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const HistoryScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: const Text('Water guide'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const GuideScreen(),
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
