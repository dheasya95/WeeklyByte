import '../../domain/entities/stall_entity.dart';
import '../models/stall_model.dart';

/// Clearly labelled fictional demonstration shops, stall numbers, categories,
/// products, prices, and unverified sample location details.
/// Do NOT treat these entries as verified real-world business information.
class StallsLocalDataSource {
  const StallsLocalDataSource();

  static const List<StallModel> _seed = [
    StallModel(
      id: 'demo-s1',
      marketId: 'demo-m1',
      name: '[DEMO] Harvest Greens Shop',
      category: '[DEMO] Fresh Produce',
      number: 'DEMO-A01',
      description: 'Sample produce shop (demonstration record only).',
      verificationStatus: 'pending',
      locationDetails: 'Row A, near North Gate (Demo Location — Unverified)',
      products: [
        StallProductItem(
          id: 'demo-p1',
          name: '[DEMO] Seasonal Greens Basket',
          price: '4.50',
          unit: 'basket',
        ),
        StallProductItem(
          id: 'demo-p2',
          name: '[DEMO] Heirloom Tomato Pack',
          price: '3.25',
          unit: '500g',
        ),
      ],
    ),
    StallModel(
      id: 'demo-s2',
      marketId: 'demo-m1',
      name: '[DEMO] Hearth & Grain Bakery',
      category: '[DEMO] Bakery & Grains',
      number: 'DEMO-A02',
      description: 'Sample bakery stall (demonstration record only).',
      verificationStatus: 'pending',
      locationDetails: 'Row A, second corner stall (Demo Location — Unverified)',
      products: [
        StallProductItem(
          id: 'demo-p3',
          name: '[DEMO] Country Sourdough Loaf',
          price: '5.00',
          unit: 'loaf',
        ),
        StallProductItem(
          id: 'demo-p4',
          name: '[DEMO] Multigrain Buns',
          price: '3.75',
          unit: 'pack of 4',
          isAvailable: false,
        ),
      ],
    ),
    StallModel(
      id: 'demo-s3',
      marketId: 'demo-m1',
      name: '[DEMO] Loom & Craft Studio',
      category: '[DEMO] Handicrafts',
      number: 'DEMO-B01',
      description: 'Sample handicrafts shop (demonstration record only).',
      verificationStatus: 'pending',
      locationDetails: 'Row B, Craft Lane (Demo Location — Unverified)',
      products: [
        StallProductItem(
          id: 'demo-p5',
          name: '[DEMO] Woven Canvas Tote',
          price: '12.00',
          unit: 'piece',
        ),
      ],
    ),
    StallModel(
      id: 'demo-s4',
      marketId: 'demo-m2',
      name: '[DEMO] Valley Pantry Co.',
      category: '[DEMO] Pantry & Spices',
      number: 'DEMO-C01',
      description: 'Sample pantry shop (demonstration record only).',
      verificationStatus: 'pending',
      locationDetails: 'Row C, East Pavilion (Demo Location — Unverified)',
      products: [
        StallProductItem(
          id: 'demo-p6',
          name: '[DEMO] Sample Honey Jar',
          price: '6.75',
          unit: '250g jar',
        ),
      ],
    ),
    StallModel(
      id: 'demo-s5',
      marketId: 'demo-m2',
      name: '[DEMO] Orchard Basket Stall',
      category: '[DEMO] Fresh Produce',
      number: 'DEMO-C02',
      description: 'Sample fruit stall (demonstration record only).',
      verificationStatus: 'pending',
      locationDetails: 'Row C, next to Fountain (Demo Location — Unverified)',
      products: [
        StallProductItem(
          id: 'demo-p7',
          name: '[DEMO] Mixed Orchard Box',
          price: '8.00',
          unit: 'box',
        ),
      ],
    ),
    StallModel(
      id: 'demo-s6',
      marketId: 'demo-m3',
      name: '[DEMO] Spice Route Kitchen',
      category: '[DEMO] Street Food',
      number: 'DEMO-D01',
      description: 'Sample food stall (demonstration record only).',
      verificationStatus: 'pending',
      locationDetails: 'Row D, Pier Food Court (Demo Location — Unverified)',
      products: [
        StallProductItem(
          id: 'demo-p8',
          name: '[DEMO] Street Spice Wrap',
          price: '7.50',
          unit: 'serving',
        ),
      ],
    ),
  ];

  Future<List<StallModel>> fetchStalls({String? marketId}) async {
    if (marketId == null) return _seed;
    return _seed.where((stall) => stall.marketId == marketId).toList();
  }
}
