import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_board/features/notices/data/datasources/read_state_local_data_source.dart';
import 'package:notice_board/features/notices/data/mock/mock_notice_api_adapter.dart';
import 'package:notice_board/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_board/features/notices/domain/entities/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Builds the real repository on top of the real mock adapter, with no
/// delay, as if the app had just started.
class _Harness {
  _Harness(SharedPreferences prefs) {
    adapter = MockNoticeApiAdapter(
      loadSeed: () => File('assets/mock/notices.json').readAsString(),
      isOnline: () async => online,
      takeLoadFailure: () => _take(() => failNextLoad, (v) => failNextLoad = v),
      takeSaveFailure: () => _take(() => failNextSave, (v) => failNextSave = v),
      serveEmpty: () => empty,
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://mock.test'))
      ..httpClientAdapter = adapter;
    repository = NoticeRepositoryImpl(
      remote: NoticeRemoteDataSource(dio),
      local: ReadStateLocalDataSource(prefs),
    );
  }

  late final MockNoticeApiAdapter adapter;
  late final NoticeRepositoryImpl repository;
  bool online = true;
  bool failNextLoad = false;
  bool failNextSave = false;
  bool empty = false;

  bool _take(bool Function() read, void Function(bool) write) {
    final armed = read();
    write(false);
    return armed;
  }
}

void main() {
  late SharedPreferences prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  test('loads 12 bilingual notices, newest first, with server time', () async {
    final feed = await _Harness(prefs).repository.fetchNotices();

    expect(feed.notices, hasLength(12));
    expect(feed.unreadCount, 7);
    expect(feed.serverTime, DateTime.parse('2026-12-09T12:00:00+06:00'));
    expect(feed.notices.first.id, 'n_001');
    expect(feed.notices.first.title.resolve('bn'), 'ক্লাসের সময় পরিবর্তন');
    final dates = feed.notices.map((n) => n.publishedAt).toList();
    expect(dates, [...dates]..sort((a, b) => b.compareTo(a)));
  });

  test('unread filter returns only unread notices', () async {
    final feed = await _Harness(
      prefs,
    ).repository.fetchNotices(unreadOnly: true);
    expect(feed.notices, hasLength(7));
    expect(feed.notices.every((n) => !n.isRead), isTrue);
  });

  test('a saved read is returned by the next GET', () async {
    final h = _Harness(prefs);
    await h.repository.markAsRead('n_001');

    final feed = await h.repository.fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    expect(feed.unreadCount, 6);
  });

  test('read state survives an app restart via local storage', () async {
    final first = _Harness(prefs);
    await first.repository.fetchNotices();
    await first.repository.markAsRead('n_003');

    // A new harness is a fresh mock server, as after a restart.
    final feed = await _Harness(prefs).repository.fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_003').isRead, isTrue);
  });

  test('mark all read updates the server and local storage', () async {
    final h = _Harness(prefs);
    await h.repository.fetchNotices();

    expect(await h.repository.markAllAsRead(), 7);
    expect((await h.repository.fetchNotices()).unreadCount, 0);
    expect((await _Harness(prefs).repository.fetchNotices()).unreadCount, 0);
  });

  test('debug switch fails the next load once, as a server failure', () async {
    final h = _Harness(prefs)..failNextLoad = true;

    await expectLater(
      h.repository.fetchNotices(),
      throwsA(
        isA<NoticeFailure>().having(
          (f) => f.kind,
          'kind',
          NoticeFailureKind.server,
        ),
      ),
    );
    expect(await h.repository.fetchNotices(), isNotNull);
  });

  test('a failed save is not persisted', () async {
    final h = _Harness(prefs)..failNextSave = true;

    await expectLater(
      h.repository.markAsRead('n_001'),
      throwsA(isA<NoticeFailure>()),
    );
    final feed = await h.repository.fetchNotices();
    expect(feed.notices.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
  });

  test('no network maps to an offline failure', () async {
    final h = _Harness(prefs)..online = false;

    await expectLater(
      h.repository.fetchNotices(),
      throwsA(
        isA<NoticeFailure>().having(
          (f) => f.kind,
          'kind',
          NoticeFailureKind.offline,
        ),
      ),
    );
  });

  test('empty switch answers with no notices', () async {
    final h = _Harness(prefs)..empty = true;
    expect((await h.repository.fetchNotices()).notices, isEmpty);
  });
}
