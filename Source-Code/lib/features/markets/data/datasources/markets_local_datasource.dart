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
        address: '100 Demo Plaza, Sector A (Sample)',
        city: 'DemoCity',
        dayOfWeek: 'Sunday',
        operatingDays: 'Saturday, Sunday',
        openingTime: '07:00',
        closingTime: '14:00',
        stallCount: 3,
      ),
      MarketModel(
        id: 'demo-m2',
        name: '[DEMO] Greenfield Farmers Market',
        location: 'Sample East Park Avenue (Demo Location)',
        address: '45 Demo Park Rd (Sample)',
        city: 'DemoCity',
        dayOfWeek: 'Wednesday',
        operatingDays: 'Wednesday, Saturday',
        openingTime: '08:00',
        closingTime: '16:00',
        stallCount: 2,
      ),
      MarketModel(
        id: 'demo-m3',
        name: '[DEMO] Harbor Night Market',
        location: 'Sample Pier 4 Promenade (Demo Location)',
        address: '12 Demo Pier Way (Sample)',
        city: 'PortDemo',
        dayOfWeek: 'Friday',
        operatingDays: 'Friday',
        openingTime: '17:00',
        closingTime: '22:00',
        stallCount: 1,
        isOpen: false,
      ),
    ];
  }
}
