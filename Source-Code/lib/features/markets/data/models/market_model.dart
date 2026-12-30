import '../../domain/entities/market_entity.dart';

class MarketModel extends MarketEntity {
  const MarketModel({
    required super.id,
    required super.name,
    required super.location,
    required super.dayOfWeek,
    required super.stallCount,
    super.address = '',
    super.city = '',
    super.operatingDays = '',
    super.openingTime = '',
    super.closingTime = '',
    super.isOpen = true,
  });

  factory MarketModel.fromJson(Map<String, dynamic> json) {
    return MarketModel(
      id: json['id'].toString(),
      name: (json['name'] as String?) ?? '',
      location: (json['location'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      dayOfWeek: (json['day_of_week'] as String?) ?? '',
      operatingDays: (json['operating_days'] as String?) ?? '',
      openingTime: (json['opening_time'] as String?) ?? '',
      closingTime: (json['closing_time'] as String?) ?? '',
      stallCount: (json['stall_count'] as int?) ?? 0,
      isOpen: (json['is_open'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'address': address,
        'city': city,
        'day_of_week': dayOfWeek,
        'operating_days': operatingDays,
        'opening_time': openingTime,
        'closing_time': closingTime,
        'stall_count': stallCount,
        'is_open': isOpen,
      };
}
