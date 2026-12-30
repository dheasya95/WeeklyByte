class MarketEntity {
  const MarketEntity({
    required this.id,
    required this.name,
    required this.location,
    required this.dayOfWeek,
    required this.stallCount,
    this.isOpen = true,
  });

  final String id;
  final String name;
  final String location;
  final String dayOfWeek;
  final int stallCount;
  final bool isOpen;
}
