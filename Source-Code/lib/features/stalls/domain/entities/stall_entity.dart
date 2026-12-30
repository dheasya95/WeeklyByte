class StallProductItem {
  const StallProductItem({
    required this.id,
    required this.name,
    required this.price,
    required this.unit,
    this.isAvailable = true,
  });

  final String id;
  final String name;
  final String price;
  final String unit;
  final bool isAvailable;
}

class StallEntity {
  const StallEntity({
    required this.id,
    required this.marketId,
    required this.name,
    required this.category,
    required this.number,
    this.description = '',
    this.verificationStatus = 'pending',
    this.locationDetails = '',
    this.section,
    this.latitude,
    this.longitude,
    this.isActive = true,
    this.products = const [],
  });

  final String id;
  final String marketId;
  final String name;
  final String category;
  final String number;
  final String description;
  final String verificationStatus;
  final String locationDetails;
  final String? section;
  final double? latitude;
  final double? longitude;
  final bool isActive;
  final List<StallProductItem> products;

  bool get isVerified => verificationStatus.toLowerCase() == 'verified';

  bool get hasCoordinates => latitude != null && longitude != null;

  bool get hasVerifiedCoordinates => isVerified && hasCoordinates;
}
