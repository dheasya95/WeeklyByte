import '../../domain/entities/stall_entity.dart';

class StallModel extends StallEntity {
  const StallModel({
    required super.id,
    required super.marketId,
    required super.name,
    required super.category,
    required super.number,
    super.description = '',
    super.verificationStatus = 'pending',
    super.locationDetails = '',
    super.section,
    super.latitude,
    super.longitude,
    super.isActive = true,
    super.products = const [],
  });

  factory StallModel.fromJson(Map<String, dynamic> json) {
    return StallModel(
      id: json['id'].toString(),
      marketId: json['market_id'].toString(),
      name: (json['name'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
      number: (json['number'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      verificationStatus: (json['verification_status'] as String?) ?? 'pending',
      locationDetails: (json['location_details'] as String?) ?? '',
      section: json['section'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      isActive: (json['is_active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'market_id': marketId,
        'name': name,
        'category': category,
        'number': number,
        'description': description,
        'verification_status': verificationStatus,
        'location_details': locationDetails,
        'section': section,
        'latitude': latitude,
        'longitude': longitude,
        'is_active': isActive,
      };
}
