import 'dart:async';

import 'package:notice_board/features/notices/domain/entities/localized_text.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/domain/entities/notice_category.dart';
import 'package:notice_board/features/notices/domain/entities/notice_failure.dart';
import 'package:notice_board/features/notices/domain/entities/notice_feed.dart';
import 'package:notice_board/features/notices/domain/repositories/notice_repository.dart';

final serverTime = DateTime.utc(2026, 12, 9, 6);

Notice buildNotice(String id, {bool isRead = false}) => Notice(
  id: id,
  category: NoticeCategory.general,
  title: LocalizedText(en: 'Title $id', bn: 'শিরোনাম $id'),
  body: LocalizedText(en: 'Body $id', bn: 'বিবরণ $id'),
  publishedAt: serverTime.subtract(const Duration(hours: 2)),
  isRead: isRead,
);

/// A repository whose answers the test controls one call at a time.
class FakeNoticeRepository implements NoticeRepository {
  FakeNoticeRepository(this.notices);

  List<Notice> notices;
  bool failFetch = false;
  bool failSave = false;

  /// When set, saves wait for this before answering.
  Completer<void>? saveGate;

  int fetchCalls = 0;
  final List<String> markAsReadCalls = [];
  int markAllCalls = 0;

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) async {
    fetchCalls++;
    if (failFetch) throw const NoticeFailure(NoticeFailureKind.offline);
    return NoticeFeed(serverTime: serverTime, notices: List.of(notices));
  }

  @override
  Future<void> markAsRead(String id) async {
    markAsReadCalls.add(id);
    await saveGate?.future;
    if (failSave) throw const NoticeFailure(NoticeFailureKind.server);
  }

  @override
  Future<int> markAllAsRead() async {
    markAllCalls++;
    await saveGate?.future;
    if (failSave) throw const NoticeFailure(NoticeFailureKind.server);
    return notices.where((n) => !n.isRead).length;
  }
}
