import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/markets_local_datasource.dart';
import '../../data/repositories/markets_repository_impl.dart';
import '../../domain/entities/market_entity.dart';
import '../../domain/repositories/markets_repository.dart';

final marketsLocalDataSourceProvider = Provider<MarketsLocalDataSource>(
  (ref) => const MarketsLocalDataSource(),
);

final marketsRepositoryProvider = Provider<MarketsRepository>(
  (ref) => MarketsRepositoryImpl(ref.watch(marketsLocalDataSourceProvider)),
);

final marketsListProvider = FutureProvider<List<MarketEntity>>(
  (ref) => ref.watch(marketsRepositoryProvider).getMarkets(),
);
