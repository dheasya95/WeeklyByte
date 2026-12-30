import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Tracks the user's favorited stall IDs.
/// Designed to sync with `GET/POST/DELETE /api/v1/favorites/stalls`.
class FavoriteStallsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => <String>{};

  bool isFavorite(String stallId) => state.contains(stallId);

  void toggle(String stallId) {
    final next = Set<String>.from(state);
    if (!next.remove(stallId)) {
      next.add(stallId);
    }
    state = next;
  }

  void remove(String stallId) {
    if (!state.contains(stallId)) return;
    final next = Set<String>.from(state)..remove(stallId);
    state = next;
  }

  void clear() {
    state = <String>{};
  }
}

final favoriteStallsProvider =
    NotifierProvider<FavoriteStallsNotifier, Set<String>>(
  FavoriteStallsNotifier.new,
);
