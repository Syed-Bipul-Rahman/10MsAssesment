import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../entities/notice_feed.dart';

part 'notice_repository.g.dart';

/// Contract for reading notices and saving read state.
///
/// Every method throws only `NoticeFailure`.
abstract interface class NoticeRepository {
  /// Fetches the feed, newest first. Read flags saved on this device are
  /// already applied.
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false});

  /// Marks one notice as read on the server and on this device.
  Future<void> markAsRead(String id);

  /// Marks every notice as read. Returns how many changed on the server.
  Future<int> markAllAsRead();
}

/// The presentation layer depends on this provider only.
///
/// The concrete implementation lives in the data layer and is plugged in at
/// the composition root (`main.dart`) with an override, so screens never
/// import anything from `data/`.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => throw UnimplementedError(
  'noticeRepositoryProvider must be overridden in ProviderScope',
);
