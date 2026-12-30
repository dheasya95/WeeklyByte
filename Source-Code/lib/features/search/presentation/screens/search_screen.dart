import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/search_provider.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _hintForScope(SearchScope scope) => switch (scope) {
        SearchScope.shops => 'Search shops by name or description...',
        SearchScope.products => 'Search products by name or unit...',
        SearchScope.categories => 'Search stalls by category...',
        SearchScope.stallNumber => 'Search by stall number (e.g. DEMO-A01)...',
      };

  IconData _iconForScope(SearchScope scope) => switch (scope) {
        SearchScope.shops => Icons.storefront_outlined,
        SearchScope.products => Icons.shopping_bag_outlined,
        SearchScope.categories => Icons.category_outlined,
        SearchScope.stallNumber => Icons.tag_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final scope = ref.watch(searchScopeProvider);
    final resultsAsync = ref.watch(searchResultsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchBar(
              controller: _controller,
              hintText: _hintForScope(scope),
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor:
                  WidgetStatePropertyAll(colors.surfaceContainerHigh),
              trailing: [
                if (_controller.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Clear search',
                    onPressed: () {
                      _controller.clear();
                      ref.read(searchQueryProvider.notifier).clear();
                      setState(() {});
                    },
                  ),
              ],
              onChanged: (value) {
                ref.read(searchQueryProvider.notifier).update(value);
                setState(() {});
              },
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: SearchScope.values.map((itemScope) {
                final isSelected = itemScope == scope;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(itemScope.label),
                    avatar: Icon(_iconForScope(itemScope), size: 16),
                    selected: isSelected,
                    onSelected: (_) =>
                        ref.read(searchScopeProvider.notifier).select(itemScope),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: resultsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 44,
                        color: colors.error,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        error.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => ref.invalidate(searchResultsProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (results) {
                if (results.isEmpty) {
                  return Center(
                    child: Text(
                      'No matching ${scope.label.toLowerCase()} found.',
                    ),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = results[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colors.primaryContainer,
                          foregroundColor: colors.onPrimaryContainer,
                          child: Icon(_iconForScope(item.scope)),
                        ),
                        title: Text(
                          item.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(item.subtitle),
                        trailing: item.badge != null
                            ? Chip(
                                visualDensity: VisualDensity.compact,
                                label: Text(item.badge!),
                              )
                            : null,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
