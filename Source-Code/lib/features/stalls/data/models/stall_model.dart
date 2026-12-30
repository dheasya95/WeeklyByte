import '../../domain/entities/stall_entity.dart';

class StallModel extends StallEntity {
  const StallModel({
    required super.id,
    required super.marketId,
    required super.name,
    required super.category,
    required super.number,
  });

  factory StallModel.fromJson(Map<String, dynamic> json) {
    return StallModel(
      id: json['id'] as String,
      marketId: json['market_id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      number: json['number'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'market_id': marketId,
        'name': name,
        'category': category,
        'number': number,
      };
}
