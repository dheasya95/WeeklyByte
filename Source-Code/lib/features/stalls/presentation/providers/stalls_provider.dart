import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/stalls_local_datasource.dart';
import '../../data/repositories/stalls_repository_impl.dart';
import '../../domain/entities/stall_entity.dart';
import '../../domain/repositories/stalls_repository.dart';

final stallsLocalDataSourceProvider = Provider<StallsLocalDataSource>(
  (ref) => const StallsLocalDataSource(),
);

final stallsRepositoryProvider = Provider<StallsRepository>(
  (ref) => StallsRepositoryImpl(ref.watch(stallsLocalDataSourceProvider)),
);

final stallsListProvider =
    FutureProvider.family<List<StallEntity>, String?>(
  (ref, marketId) => ref.watch(stallsRepositoryProvider).getStalls(
        marketId: marketId,
      ),
);
