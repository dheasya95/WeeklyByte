import 'package:flutter_riverpod/flutter_riverpod.dart';

class SelectedMapMarketNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? marketId) => state = marketId;
}

final selectedMapMarketProvider =
    NotifierProvider<SelectedMapMarketNotifier, String?>(
  SelectedMapMarketNotifier.new,
);
