import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_board/main.dart' as app;
import 'package:shared_preferences/shared_preferences.dart';

/// Records frame build and raster times while scrolling, opening notices
/// and switching filters. Run in profile mode on a real device:
///
///   flutter drive --profile --driver=test_driver/perf_driver.dart \
///     --target=integration_test/perf_test.dart -d DEVICE_ID
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('notice list interactions stay within frame budget', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await app.main();

    final cards = find.byType(NoticeCard);
    for (var i = 0; i < 100 && cards.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
    final list = find.byType(Scrollable).last;

    await binding.watchPerformance(() async {
      for (var i = 0; i < 3; i++) {
        await tester.fling(list, const Offset(0, -600), 2000);
        await tester.pumpAndSettle();
        await tester.fling(list, const Offset(0, 600), 2000);
        await tester.pumpAndSettle();
      }
      for (var i = 0; i < 4; i++) {
        await tester.tap(cards.at(i));
        await tester.pumpAndSettle();
      }
      final chips = find.byType(ChoiceChip);
      for (var i = chips.evaluate().length - 1; i >= 0; i--) {
        await tester.ensureVisible(chips.at(i));
        await tester.tap(chips.at(i));
        await tester.pumpAndSettle();
      }
    }, reportKey: 'notice_list');
  });
}
