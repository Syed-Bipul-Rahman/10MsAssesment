import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice.dart';

part 'notice_feed.freezed.dart';

/// One response of the notice list, newest first.
///
/// [serverTime] is kept so relative labels ("2 h ago") are measured against
/// the server clock instead of a possibly wrong device clock.
@freezed
abstract class NoticeFeed with _$NoticeFeed {
  const NoticeFeed._();

  const factory NoticeFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticeFeed;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  /// Returns a copy where every notice in [ids] has `isRead == isRead`.
  NoticeFeed withReadState(Set<String> ids, {required bool isRead}) => copyWith(
    notices: [
      for (final n in notices)
        ids.contains(n.id) ? n.copyWith(isRead: isRead) : n,
    ],
  );
}
