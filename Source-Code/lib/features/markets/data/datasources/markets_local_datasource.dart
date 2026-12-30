import '../models/market_model.dart';

/// Clearly labelled fictional demonstration markets for local UI preview only.
/// Do NOT treat these entries as verified real-world market information.
class MarketsLocalDataSource {
  const MarketsLocalDataSource();

  Future<List<MarketModel>> fetchMarkets() async {
    return const [
      MarketModel(
        id: 'demo-m1',
        name: '[DEMO] Central Sunday Market',
        location: 'Sample Downtown Square (Demo Location)',
        dayOfWeek: 'Sunday',
        stallCount: 3,
      ),
      MarketModel(
        id: 'demo-m2',
        name: '[DEMO] Greenfield Farmers Market',
        location: 'Sample East Park Avenue (Demo Location)',
        dayOfWeek: 'Wednesday',
        stallCount: 2,
      ),
      MarketModel(
        id: 'demo-m3',
        name: '[DEMO] Harbor Night Market',
        location: 'Sample Pier 4 Promenade (Demo Location)',
        dayOfWeek: 'Friday',
        stallCount: 1,
        isOpen: false,
      ),
    ];
  }
}
