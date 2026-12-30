import '../models/stall_model.dart';

class StallsLocalDataSource {
  const StallsLocalDataSource();

  static const List<StallModel> _seed = [
    StallModel(
      id: 's1',
      marketId: 'm1',
      name: 'Fresh Harvest Greens',
      category: 'Produce',
      number: 'A-12',
    ),
    StallModel(
      id: 's2',
      marketId: 'm1',
      name: 'Hearth & Grain Bakery',
      category: 'Bakery',
      number: 'B-04',
    ),
    StallModel(
      id: 's3',
      marketId: 'm2',
      name: 'Valley Honey Co.',
      category: 'Pantry',
      number: 'C-07',
    ),
    StallModel(
      id: 's4',
      marketId: 'm3',
      name: 'Spice Route Kitchen',
      category: 'Street Food',
      number: 'D-19',
    ),
  ];

  Future<List<StallModel>> fetchStalls({String? marketId}) async {
    if (marketId == null) return _seed;
    return _seed.where((stall) => stall.marketId == marketId).toList();
  }
}
