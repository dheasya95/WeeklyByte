import '../models/market_model.dart';

class MarketsLocalDataSource {
  const MarketsLocalDataSource();

  Future<List<MarketModel>> fetchMarkets() async {
    return const [
      MarketModel(
        id: 'm1',
        name: 'Central Sunday Market',
        location: 'Downtown Square',
        dayOfWeek: 'Sunday',
        stallCount: 48,
      ),
      MarketModel(
        id: 'm2',
        name: 'Greenfield Farmers Market',
        location: 'East Park Avenue',
        dayOfWeek: 'Wednesday',
        stallCount: 32,
      ),
      MarketModel(
        id: 'm3',
        name: 'Harbor Night Market',
        location: 'Pier 4 Promenade',
        dayOfWeek: 'Friday',
        stallCount: 64,
        isOpen: false,
      ),
    ];
  }
}
