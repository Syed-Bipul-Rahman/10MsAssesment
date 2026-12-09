import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../domain/entities/notice_failure.dart';
import '../../domain/entities/notice_feed.dart';
import '../../domain/repositories/notice_repository.dart';
import '../datasources/notice_remote_data_source.dart';
import '../datasources/read_state_local_data_source.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({
    required NoticeRemoteDataSource remote,
    required ReadStateLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final NoticeRemoteDataSource _remote;
  final ReadStateLocalDataSource _local;

  /// Ids from the last full fetch, so "mark all read" can persist them.
  Set<String> _knownIds = {};

  @override
  Future<NoticeFeed> fetchNotices({bool unreadOnly = false}) => _guard(
    () async {
      final response = await _remote.fetchNotices(unreadOnly: unreadOnly);
      final readHere = _local.readIds();

      // A notice is read if the server says so OR this device saved it as read.
      var feed = response.toEntity().withReadState(readHere, isRead: true);
      if (unreadOnly) {
        feed = feed.copyWith(
          notices: feed.notices.where((n) => !n.isRead).toList(),
        );
      } else {
        _knownIds = {for (final n in feed.notices) n.id};
      }
      return feed;
    },
  );

  @override
  Future<void> markAsRead(String id) => _guard(() async {
    await _remote.markAsRead(id);
    await _local.addReadIds([id]);
  });

  @override
  Future<int> markAllAsRead() => _guard(() async {
    final updated = await _remote.markAllAsRead();
    await _local.addReadIds(_knownIds);
    return updated;
  });

  /// Turns every transport or parsing error into a [NoticeFailure].
  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on DioException catch (e) {
      debugPrint('Notice request failed: ${e.type} ${e.message}');
      throw NoticeFailure(switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout => NoticeFailureKind.offline,
        DioExceptionType.badResponse => NoticeFailureKind.server,
        _ => NoticeFailureKind.unknown,
      }, e);
    } on NoticeFailure {
      rethrow;
    } catch (e) {
      debugPrint('Notice data error: $e');
      throw NoticeFailure(NoticeFailureKind.unknown, e);
    }
  }
}
