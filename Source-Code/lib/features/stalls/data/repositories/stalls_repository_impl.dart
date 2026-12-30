import '../../domain/entities/stall_entity.dart';
import '../../domain/repositories/stalls_repository.dart';
import '../datasources/stalls_local_datasource.dart';

class StallsRepositoryImpl implements StallsRepository {
  const StallsRepositoryImpl(this._localDataSource);

  final StallsLocalDataSource _localDataSource;

  @override
  Future<List<StallEntity>> getStalls({String? marketId}) {
    return _localDataSource.fetchStalls(marketId: marketId);
  }
}
