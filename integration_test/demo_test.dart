import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notice_board/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

/// Walks through every screen of the brief on a real device, taking a
/// screenshot of each. Used to produce docs/screenshots and the demo video:
///
///   flutter drive --driver=test_driver/integration_test.dart \
///     --target=integration_test/demo_test.dart -d DEVICE_ID
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> pause([int ms = 1200]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    for (var i = 0; i < 100 && finder.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(finder, findsWidgets);
  }

  var surfaceConverted = false;
  Future<void> shot(String name) async {
    // Android needs the Flutter surface turned into an image once before
    // screenshots can be taken.
    if (Platform.isAndroid && !surfaceConverted) {
      await binding.convertFlutterSurfaceToImage();
      surfaceConverted = true;
    }
    await pause(400);
    await binding.takeScreenshot(name);
  }

  Future<void> openDebugSheet(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.more_vert));
    await pause(700);
    await tester.tap(find.text('Mock API switches'));
    await pause(900);
  }

  Future<void> closeSheet(WidgetTester tester) async {
    await tester.tapAt(const Offset(200, 120));
    await pause(700);
  }

  testWidgets('Notice 101 demo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    debugPrint('DEMO_MARK start ${DateTime.now().toIso8601String()}');
    await app.main();

    // 1. Loading: skeletons for the 5 second mock delay.
    await pause(1800);
    await shot('01_loading');
    await waitFor(tester, find.text('Exam routine published'));
    await pause();
    await shot('02_notices');

    // 2. Open in place: marks read at once, the unread badge counts down.
    await tester.tap(find.text('Exam routine published'));
    await pause(900);
    await shot('03_notice_opened');
    await pause();

    // 3. Save fails: the notice rolls back to unread with a Retry snackbar.
    await openDebugSheet(tester);
    await tester.tap(find.text('Fail the next save'));
    await pause(700);
    await closeSheet(tester);
    await tester.tap(find.text('New live class added'));
    await waitFor(tester, find.text("Couldn't mark as read"));
    await shot('04_save_failed_rollback');
    await pause(900);
    await tester.tap(find.text('RETRY'));
    await pause(1500);

    // 4. Unread filter, then Mark all read gives "You're all caught up".
    await tester.tap(find.text('Unread'));
    await pause();
    final markAllText = find.text('Mark all read');
    await tester.tap(
      markAllText.evaluate().isNotEmpty
          ? markAllText
          : find.byTooltip('Mark all read'),
    );
    await waitFor(tester, find.text("You're all caught up"));
    await pause(900);
    await shot('05_all_caught_up');

    // 5. Bangla and dark mode.
    await tester.tap(find.text('All'));
    await pause(700);
    await tester.tap(find.byIcon(Icons.more_vert));
    await pause(600);
    await tester.tap(find.text('বাংলা'));
    await pause(1200);
    await tester.tap(find.byIcon(Icons.more_vert));
    await pause(600);
    await tester.tap(find.text('ডার্ক'));
    await pause(900);
    await tester.tap(find.text('পরীক্ষার রুটিন প্রকাশিত'));
    await pause(900);
    await shot('06_bangla_dark');
    debugPrint('DEMO_MARK core_done ${DateTime.now().toIso8601String()}');

    // Back to English, light, for the remaining state screenshots.
    await tester.tap(find.byIcon(Icons.more_vert));
    await pause(600);
    await tester.tap(find.text('English'));
    await pause(900);
    await tester.tap(find.byIcon(Icons.more_vert));
    await pause(600);
    await tester.tap(find.text('Light'));
    await pause(900);

    // 6. Empty state: the API answers with no notices.
    await openDebugSheet(tester);
    await tester.tap(find.text('Serve an empty list'));
    await pause(500);
    await tester.tap(find.text('Reload notices'));
    await waitFor(tester, find.text('No notices yet'));
    await shot('07_empty');

    // 7. Error state, then Retry recovers.
    await openDebugSheet(tester);
    await tester.tap(find.text('Serve an empty list'));
    await pause(500);
    await tester.tap(find.text('Fail the next load'));
    await pause(500);
    await tester.tap(find.text('Reload notices'));
    await waitFor(tester, find.text("Couldn't load notices"));
    await shot('08_error');
    await tester.tap(find.text('Retry'));
    await waitFor(tester, find.text('Exam routine published'));
    await shot('09_recovered');
  });
}
