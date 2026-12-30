import '../../domain/entities/market_entity.dart';

class MarketModel extends MarketEntity {
  const MarketModel({
    required super.id,
    required super.name,
    required super.location,
    required super.dayOfWeek,
    required super.stallCount,
    super.isOpen = true,
  });

  factory MarketModel.fromJson(Map<String, dynamic> json) {
    return MarketModel(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      dayOfWeek: json['day_of_week'] as String,
      stallCount: json['stall_count'] as int,
      isOpen: (json['is_open'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'location': location,
        'day_of_week': dayOfWeek,
        'stall_count': stallCount,
        'is_open': isOpen,
      };
}
