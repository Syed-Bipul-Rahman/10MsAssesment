import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/core/storage/shared_preferences_provider.dart';
import 'package:notice_board/core/theme/app_theme.dart';
import 'package:notice_board/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_board/features/notices/presentation/screens/notices_screen.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fake_notice_repository.dart';

const _sizes = {
  'small phone': Size(320, 568),
  'phone landscape': Size(800, 360),
  'tablet': Size(1024, 1366),
  'desktop': Size(1600, 1000),
};

void main() {
  late SharedPreferences prefs;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    prefs = await SharedPreferences.getInstance();
  });

  Future<FakeNoticeRepository> pumpScreen(
    WidgetTester tester, {
    required Size size,
    double textScale = 1,
    Locale locale = const Locale('en'),
    int noticeCount = 8,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final repo = FakeNoticeRepository([
      for (var i = 0; i < noticeCount; i++) buildNotice('n$i', isRead: i.isOdd),
    ]);

    await tester.runAsync(
      () => tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('en'), Locale('bn')],
          path: 'assets/translations',
          fallbackLocale: const Locale('en'),
          startLocale: locale,
          saveLocale: false,
          child: ProviderScope(
            retry: (_, _) => null,
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              noticeRepositoryProvider.overrideWithValue(repo),
            ],
            child: Builder(
              builder: (context) => MaterialApp(
                theme: AppTheme.light,
                localizationsDelegates: context.localizationDelegates,
                supportedLocales: context.supportedLocales,
                locale: context.locale,
                home: const NoticesScreen(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    return repo;
  }

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final textScale in [1.0, 2.0]) {
      testWidgets('lays out without overflow on $name at ${textScale}x text', (
        tester,
      ) async {
        await pumpScreen(tester, size: size, textScale: textScale);

        expect(find.byType(NoticeCard), findsWidgets);
        await tester.tap(find.byType(NoticeCard).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Bangla at 2x text on a small phone has no overflow', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      size: const Size(320, 568),
      textScale: 2,
      locale: const Locale('bn'),
    );
    expect(find.byType(NoticeCard), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps the list to a readable width on wide screens', (
    tester,
  ) async {
    await pumpScreen(tester, size: const Size(1600, 1000));

    final firstCard = find.byType(NoticeCard).first;
    expect(tester.getSize(firstCard).width, lessThanOrEqualTo(720));
    expect(
      tester.getTopLeft(find.byType(ChoiceChip).first).dx,
      tester.getTopLeft(firstCard).dx,
    );
  });

  testWidgets('filter chips stay on one row with large text', (tester) async {
    await pumpScreen(tester, size: const Size(320, 568), textScale: 2);

    final chipTops = tester
        .widgetList<ChoiceChip>(find.byType(ChoiceChip))
        .map((chip) => tester.getTopLeft(find.byWidget(chip)).dy)
        .toSet();
    expect(chipTops, hasLength(1));
  });

  testWidgets('a failed refresh of an empty list says so, with Retry inline', (
    tester,
  ) async {
    final repo = await pumpScreen(
      tester,
      size: const Size(402, 874),
      locale: const Locale('bn'),
      noticeCount: 0,
    );
    repo.failFetch = true;

    await tester.fling(
      find.byType(Scrollable).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();

    final message = find.text('নোটিশ রিফ্রেশ করা যায়নি');
    final retry = find.text('আবার চেষ্টা');
    expect(message, findsOneWidget);
    expect(
      tester.getCenter(retry).dy,
      moreOrLessEquals(tester.getCenter(message).dy, epsilon: 4),
    );
    await tester.pump(const Duration(seconds: 9));
    await tester.pumpAndSettle();
  });
}
