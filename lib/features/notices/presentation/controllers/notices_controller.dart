import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice_feed.dart';
import '../../domain/repositories/notice_repository.dart';

part 'notices_controller.g.dart';

/// Owns the notice feed and every change to read state.
///
/// Read changes are optimistic: the UI updates first, the save runs after,
/// and only the notices this call changed are rolled back if it fails.
/// Methods return `false` on failure so the screen can offer Retry. They
/// never throw, so no raw error reaches the UI.
@riverpod
class NoticesController extends _$NoticesController {
  /// Notices with a mark-as-read save in flight. Guards against double taps
  /// and keeps them read if a refresh lands before the save finishes.
  final Set<String> _savingIds = {};
  bool _markAllInFlight = false;

  NoticeRepository get _repository => ref.read(noticeRepositoryProvider);

  @override
  Future<NoticeFeed> build() =>
      ref.watch(noticeRepositoryProvider).fetchNotices();

  /// Pull to refresh. Keeps the current list on screen if it fails.
  Future<bool> refresh() async {
    final result = await AsyncValue.guard(_repository.fetchNotices);
    if (!ref.mounted) return false;

    final feed = result.value;
    if (feed == null) {
      // Keep showing what we have. Only an empty screen shows the error.
      if (!state.hasValue) state = result;
      return false;
    }
    state = AsyncData(feed.withReadState(_savingIds, isRead: true));
    return true;
  }

  /// A full reload, used by Retry on the error screen: back to skeletons,
  /// then load again.
  ///
  /// Riverpod 3 keeps the previous data inside the loading/error states of
  /// a reload. The screen reads `unwrapPrevious()`, so a reload shows
  /// skeletons and then either the new list or the error view, never a
  /// stale list.
  Future<void> retry() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(_repository.fetchNotices);
    if (ref.mounted) state = result;
  }

  /// Marks [id] read at once, then saves. Returns false if the save failed
  /// and the notice was rolled back to unread.
  Future<bool> markAsRead(String id) async {
    final feed = state.value;
    if (feed == null || _savingIds.contains(id)) return true;
    final isUnread = feed.notices.any((n) => n.id == id && !n.isRead);
    if (!isUnread) return true;

    _savingIds.add(id);
    _apply({id}, isRead: true);
    try {
      await _repository.markAsRead(id);
      return true;
    } catch (e) {
      debugPrint('markAsRead($id) failed, rolling back: $e');
      _apply({id}, isRead: false);
      return false;
    } finally {
      _savingIds.remove(id);
    }
  }

  /// Marks every unread notice read at once, then saves. On failure only
  /// the notices this call changed go back to unread.
  Future<bool> markAllAsRead() async {
    final feed = state.value;
    if (feed == null || _markAllInFlight) return true;
    final changed = {
      for (final n in feed.notices)
        if (!n.isRead) n.id,
    };
    if (changed.isEmpty) return true;

    _markAllInFlight = true;
    _apply(changed, isRead: true);
    try {
      await _repository.markAllAsRead();
      return true;
    } catch (e) {
      debugPrint('markAllAsRead failed, rolling back: $e');
      _apply(changed, isRead: false);
      return false;
    } finally {
      _markAllInFlight = false;
    }
  }

  void _apply(Set<String> ids, {required bool isRead}) {
    if (!ref.mounted) return;
    final feed = state.value;
    if (feed == null) return;
    state = AsyncData(feed.withReadState(ids, isRead: isRead));
  }
}
