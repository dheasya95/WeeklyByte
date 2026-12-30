class MarketEntity {
  const MarketEntity({
    required this.id,
    required this.name,
    required this.location,
    required this.dayOfWeek,
    required this.stallCount,
    this.address = '',
    this.city = '',
    this.operatingDays = '',
    this.openingTime = '',
    this.closingTime = '',
    this.isOpen = true,
  });

  final String id;
  final String name;
  final String location;
  final String address;
  final String city;
  final String dayOfWeek;
  final String operatingDays;
  final String openingTime;
  final String closingTime;
  final int stallCount;
  final bool isOpen;

  String get formattedHours {
    if (openingTime.isEmpty || closingTime.isEmpty) return 'Hours TBD';
    return '$openingTime – $closingTime';
  }

  String get displayAddress {
    final parts = [
      if (address.isNotEmpty) address else location,
      if (city.isNotEmpty) city,
    ];
    return parts.join(', ');
  }
}
