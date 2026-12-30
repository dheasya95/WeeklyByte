import '../entities/market_entity.dart';

abstract interface class MarketsRepository {
  Future<List<MarketEntity>> getMarkets();
}
