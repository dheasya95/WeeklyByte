import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../markets/presentation/providers/markets_provider.dart';

/// Exposes quick summary metrics for the home dashboard.
final homeMarketCountProvider = Provider<int>((ref) {
  return ref.watch(marketsListProvider).asData?.value.length ?? 0;
});
