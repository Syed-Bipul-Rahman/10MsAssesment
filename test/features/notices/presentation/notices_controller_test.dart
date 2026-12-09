import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_board/features/notices/presentation/controllers/notice_view_state.dart';
import 'package:notice_board/features/notices/presentation/controllers/notices_controller.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeNoticeRepository([
      buildNotice('a'),
      buildNotice('b'),
      buildNotice('c', isRead: true),
    ]);
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
    // Keep the auto-dispose providers alive for the whole test.
    container.listen(noticesControllerProvider, (_, _) {});
    container.listen(unreadCountProvider, (_, _) {});
  });

  tearDown(() => container.dispose());

  NoticesController controller() =>
      container.read(noticesControllerProvider.notifier);
  bool isRead(String id) => container
      .read(noticesControllerProvider)
      .requireValue
      .notices
      .firstWhere((n) => n.id == id)
      .isRead;

  test('marks read optimistically before the save finishes', () async {
    await container.read(noticesControllerProvider.future);
    repo.saveGate = Completer<void>();

    final pending = controller().markAsRead('a');
    expect(isRead('a'), isTrue);
    expect(container.read(unreadCountProvider), 1);

    repo.saveGate!.complete();
    expect(await pending, isTrue);
    expect(isRead('a'), isTrue);
  });

  test('rolls back to unread when the save fails', () async {
    await container.read(noticesControllerProvider.future);
    repo.failSave = true;

    expect(await controller().markAsRead('a'), isFalse);
    expect(isRead('a'), isFalse);
    expect(container.read(unreadCountProvider), 2);
  });

  test('ignores double taps while a save is in flight', () async {
    await container.read(noticesControllerProvider.future);
    repo.saveGate = Completer<void>();

    final first = controller().markAsRead('a');
    final second = controller().markAsRead('a');
    repo.saveGate!.complete();
    await Future.wait([first, second]);

    expect(repo.markAsReadCalls, ['a']);
  });

  test('mark all read rolls back only the notices it changed', () async {
    await container.read(noticesControllerProvider.future);
    repo.failSave = true;

    expect(await controller().markAllAsRead(), isFalse);
    expect(isRead('a'), isFalse);
    expect(isRead('b'), isFalse);
    expect(isRead('c'), isTrue, reason: 'was read before, must stay read');
  });

  test('mark all read is guarded against double taps', () async {
    await container.read(noticesControllerProvider.future);
    repo.saveGate = Completer<void>();

    final first = controller().markAllAsRead();
    final second = controller().markAllAsRead();
    expect(container.read(unreadCountProvider), 0);
    repo.saveGate!.complete();
    await Future.wait([first, second]);

    expect(repo.markAllCalls, 1);
  });

  test('a failed refresh keeps the notices on screen', () async {
    await container.read(noticesControllerProvider.future);
    repo.failFetch = true;

    expect(await controller().refresh(), isFalse);
    expect(
      container.read(noticesControllerProvider).value?.notices,
      hasLength(3),
    );
  });

  test(
    'a first load failure surfaces as an error, then retry recovers',
    () async {
      repo.failFetch = true;
      container.invalidate(noticesControllerProvider);
      await expectLater(
        container.read(noticesControllerProvider.future),
        throwsA(anything),
      );
      expect(container.read(noticesControllerProvider).hasError, isTrue);

      repo.failFetch = false;
      controller().retry();
      final feed = await container.read(noticesControllerProvider.future);
      expect(feed.notices, hasLength(3));
    },
  );

  test('the opened notice stays visible under the Unread filter', () async {
    await container.read(noticesControllerProvider.future);
    container.listen(visibleNoticesProvider, (_, _) {});
    container
        .read(selectedNoticeFilterProvider.notifier)
        .select(NoticeFilter.unread);
    container.read(expandedNoticeIdProvider.notifier).toggle('a');

    await controller().markAsRead('a');
    final ids = container.read(visibleNoticesProvider).map((n) => n.id);
    expect(ids, containsAll(['a', 'b']));
    expect(ids, isNot(contains('c')));
  });

  test('changing the filter closes the opened notice', () async {
    container.listen(expandedNoticeIdProvider, (_, _) {});
    container.read(expandedNoticeIdProvider.notifier).toggle('a');
    expect(container.read(expandedNoticeIdProvider), 'a');

    container
        .read(selectedNoticeFilterProvider.notifier)
        .select(NoticeFilter.unread);
    expect(container.read(expandedNoticeIdProvider), isNull);
  });

  test('retry from a loaded list shows skeletons, then the error', () async {
    await container.read(noticesControllerProvider.future);
    repo.failFetch = true;

    final pending = controller().retry();
    // The screen reads unwrapPrevious(), so this is what it renders.
    final loading = container.read(noticesControllerProvider).unwrapPrevious();
    expect(loading.isLoading, isTrue);
    expect(loading.value, isNull, reason: 'no stale list during a reload');

    await pending;
    final failed = container.read(noticesControllerProvider).unwrapPrevious();
    expect(failed.hasError, isTrue);
    expect(failed.value, isNull);
  });
}
