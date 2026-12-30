import 'package:material_ui/material_ui.dart';

class MarketCategory {
  const MarketCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.searchKeyword,
    required this.icon,
    required this.startColor,
    required this.endColor,
  });

  final String id;
  final String name;
  final String subtitle;
  final String searchKeyword;
  final IconData icon;
  final Color startColor;
  final Color endColor;
}

const List<MarketCategory> kMarketCategories = [
  MarketCategory(
    id: 'vegetables',
    name: 'Vegetables',
    subtitle: 'Leafy greens & farm picks',
    searchKeyword: 'Vegetables',
    icon: Icons.eco_rounded,
    startColor: Color(0xFF2D6A4F),
    endColor: Color(0xFF52B788),
  ),
  MarketCategory(
    id: 'fruits',
    name: 'Fruits',
    subtitle: 'Seasonal & orchard fresh',
    searchKeyword: 'Fruits',
    icon: Icons.apple_rounded,
    startColor: Color(0xFFC84B31),
    endColor: Color(0xFFEC994B),
  ),
  MarketCategory(
    id: 'groceries',
    name: 'Groceries',
    subtitle: 'Grains, spices & pantry',
    searchKeyword: 'Groceries',
    icon: Icons.local_grocery_store_rounded,
    startColor: Color(0xFF177B86),
    endColor: Color(0xFF4FB0C6),
  ),
  MarketCategory(
    id: 'clothing',
    name: 'Clothing',
    subtitle: 'Everyday wear & fabrics',
    searchKeyword: 'Clothing',
    icon: Icons.checkroom_rounded,
    startColor: Color(0xFF6A4C93),
    endColor: Color(0xFF9F86C0),
  ),
  MarketCategory(
    id: 'electronics',
    name: 'Electronics',
    subtitle: 'Accessories & gadgets',
    searchKeyword: 'Electronics',
    icon: Icons.devices_other_rounded,
    startColor: Color(0xFF1D4E89),
    endColor: Color(0xFF3A86FF),
  ),
  MarketCategory(
    id: 'other',
    name: 'Other Products',
    subtitle: 'Crafts, home & essentials',
    searchKeyword: 'Other',
    icon: Icons.grid_view_rounded,
    startColor: Color(0xFF5F6F52),
    endColor: Color(0xFFA9B388),
  ),
];
