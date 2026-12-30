import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shared/providers/app_providers.dart';
import '../../../search/presentation/providers/search_provider.dart';
import '../../domain/market_category.dart';
import '../widgets/category_card.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Market Categories')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: 1.15,
        ),
        itemCount: kMarketCategories.length,
        itemBuilder: (context, index) {
          final category = kMarketCategories[index];
          return CategoryCard(
            category: category,
            onTap: () {
              ref.read(searchScopeProvider.notifier).select(SearchScope.categories);
              ref.read(searchQueryProvider.notifier).update(category.searchKeyword);
              ref.read(selectedTabProvider.notifier).select(2);
              Navigator.of(context).pop();
            },
          );
        },
      ),
    );
  }
}
