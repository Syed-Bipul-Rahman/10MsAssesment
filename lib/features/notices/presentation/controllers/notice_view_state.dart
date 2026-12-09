import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import 'notices_controller.dart';

part 'notice_view_state.g.dart';

/// The filter chips above the list. One is selected at a time.
enum NoticeFilter {
  all,
  unread,
  exams,
  classes,
  general;

  NoticeCategory? get category => switch (this) {
    exams => NoticeCategory.exams,
    classes => NoticeCategory.classes,
    general => NoticeCategory.general,
    all || unread => null,
  };
}

@riverpod
class SelectedNoticeFilter extends _$SelectedNoticeFilter {
  @override
  NoticeFilter build() => NoticeFilter.all;

  void select(NoticeFilter filter) => state = filter;
}

/// The one notice currently opened in place, or null.
///
/// Changing the filter closes it, so a notice kept visible under "Unread"
/// (see [visibleNotices]) does not linger after the student moves on.
@riverpod
class ExpandedNoticeId extends _$ExpandedNoticeId {
  @override
  String? build() {
    ref.watch(selectedNoticeFilterProvider);
    return null;
  }

  void toggle(String id) => state = state == id ? null : id;
}

/// Notices shown for the selected filter.
///
/// The opened notice stays visible under "Unread" even though opening it
/// marked it read. Otherwise it would vanish while the student reads it.
@riverpod
List<Notice> visibleNotices(Ref ref) {
  final notices = ref.watch(noticesControllerProvider).value?.notices;
  if (notices == null) return const [];
  final filter = ref.watch(selectedNoticeFilterProvider);
  final expandedId = ref.watch(expandedNoticeIdProvider);

  return [
    for (final n in notices)
      if (switch (filter) {
        NoticeFilter.all => true,
        NoticeFilter.unread => !n.isRead || n.id == expandedId,
        _ => n.category == filter.category,
      })
        n,
  ];
}

/// Only rebuilds listeners when the number itself changes.
@riverpod
int unreadCount(Ref ref) =>
    ref.watch(noticesControllerProvider).value?.unreadCount ?? 0;
