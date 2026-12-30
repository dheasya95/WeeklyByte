import '../entities/stall_entity.dart';

abstract interface class StallsRepository {
  Future<List<StallEntity>> getStalls({String? marketId});
}
