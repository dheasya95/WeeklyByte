import '../models/stall_model.dart';

/// Clearly labelled fictional demonstration shops, stall numbers, and categories.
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
    ),
    StallModel(
      id: 'demo-s2',
      marketId: 'demo-m1',
      name: '[DEMO] Hearth & Grain Bakery',
      category: '[DEMO] Bakery & Grains',
      number: 'DEMO-A02',
    ),
    StallModel(
      id: 'demo-s3',
      marketId: 'demo-m1',
      name: '[DEMO] Loom & Craft Studio',
      category: '[DEMO] Handicrafts',
      number: 'DEMO-B01',
    ),
    StallModel(
      id: 'demo-s4',
      marketId: 'demo-m2',
      name: '[DEMO] Valley Pantry Co.',
      category: '[DEMO] Pantry & Spices',
      number: 'DEMO-C01',
    ),
    StallModel(
      id: 'demo-s5',
      marketId: 'demo-m2',
      name: '[DEMO] Orchard Basket Stall',
      category: '[DEMO] Fresh Produce',
      number: 'DEMO-C02',
    ),
    StallModel(
      id: 'demo-s6',
      marketId: 'demo-m3',
      name: '[DEMO] Spice Route Kitchen',
      category: '[DEMO] Street Food',
      number: 'DEMO-D01',
    ),
  ];

  Future<List<StallModel>> fetchStalls({String? marketId}) async {
    if (marketId == null) return _seed;
    return _seed.where((stall) => stall.marketId == marketId).toList();
  }
}
