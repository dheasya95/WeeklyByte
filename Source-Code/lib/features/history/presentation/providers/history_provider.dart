import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ViewedItemType { stall, market }

class RecentlyViewedEntry {
  const RecentlyViewedEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.viewedAt,
    this.viewCount = 1,
  });

  final String id;
  final ViewedItemType type;
  final String title;
  final String subtitle;
  final DateTime viewedAt;
  final int viewCount;

  RecentlyViewedEntry bump() => RecentlyViewedEntry(
        id: id,
        type: type,
        title: title,
        subtitle: subtitle,
        viewedAt: DateTime.now(),
        viewCount: viewCount + 1,
      );
}

/// Manages recently viewed stall/market records.
/// Mirrors the PostgreSQL-backed `/api/v1/history` backend contract.
class RecentlyViewedNotifier extends Notifier<List<RecentlyViewedEntry>> {
  @override
  List<RecentlyViewedEntry> build() => const [];

  void record({
    required String id,
    required ViewedItemType type,
    required String title,
    required String subtitle,
  }) {
    final existingIndex =
        state.indexWhere((e) => e.id == id && e.type == type);
    final updated = existingIndex >= 0
        ? state[existingIndex].bump()
        : RecentlyViewedEntry(
            id: id,
            type: type,
            title: title,
            subtitle: subtitle,
            viewedAt: DateTime.now(),
          );
    final remaining = state
        .where((e) => !(e.id == id && e.type == type))
        .toList(growable: false);
    state = [updated, ...remaining];
  }

  void remove(String id, ViewedItemType type) {
    state = state
        .where((e) => !(e.id == id && e.type == type))
        .toList(growable: false);
  }

  void clear() {
    state = const [];
  }
}

final recentlyViewedProvider =
    NotifierProvider<RecentlyViewedNotifier, List<RecentlyViewedEntry>>(
  RecentlyViewedNotifier.new,
);
