import '../../domain/entities/market_entity.dart';
import '../../domain/repositories/markets_repository.dart';
import '../datasources/markets_local_datasource.dart';

class MarketsRepositoryImpl implements MarketsRepository {
  const MarketsRepositoryImpl(this._localDataSource);

  final MarketsLocalDataSource _localDataSource;

  @override
  Future<List<MarketEntity>> getMarkets() => _localDataSource.fetchMarkets();
}
