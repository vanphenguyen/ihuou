// B9: bảng tuần. Ô không có tiết để trống (chỉ viền nhạt), bỏ chữ "Tiết trống"
// lặp ở mọi ô. VoiceOver vẫn đọc được ô trống, ô vẫn bấm được để thêm tiết.
// Ô rộng (iPad) dùng chữ to hơn; iPhone SE với chữ cỡ 2,0 không được tràn.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/timetable_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgetsOnSchoolDay('lưới tuần không còn chữ "Tiết trống" trong ô', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => TimetableScreen(controller: c),
      size: const Size(375, 1200),
    );
    final l = l10nOf(tester);
    expect(find.text(l.timetableFreePeriod), findsNothing);
  });

  testWidgetsOnSchoolDay('ô trống vẫn có nhãn VoiceOver "Tiết trống"', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      (c) => TimetableScreen(controller: c),
      size: const Size(375, 1200),
    );
    final l = l10nOf(tester);
    expect(find.bySemanticsLabel(l.timetableFreePeriod), findsWidgets);
    handle.dispose();
  });

  testWidgetsOnSchoolDay('bấm vào ô trống vẫn mở form thêm tiết', (tester) async {
    await pumpScreen(
      tester,
      (c) => TimetableScreen(controller: c),
      size: const Size(375, 1200),
    );
    final l = l10nOf(tester);
    // Ô trống đầu tiên: dùng nhãn VoiceOver làm điểm bấm.
    final empty = find.bySemanticsLabel(l.timetableFreePeriod).first;
    await tester.ensureVisible(empty);
    await tester.pumpAndSettle();
    await tester.tap(empty, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(sheetOpen(), isTrue);
  });

  testWidgetsOnSchoolDay('iPad: chữ trong ô lớn hơn iPhone', (tester) async {
    await pumpScreen(
      tester,
      (c) => TimetableScreen(controller: c),
      size: const Size(375, 1200),
    );
    final phoneSize = tester
        .widget<Text>(find.text('Toán').first)
        .style
        ?.fontSize;

    await pumpScreen(
      tester,
      (c) => TimetableScreen(controller: c),
      size: const Size(1100, 800),
    );
    final padSize = tester.widget<Text>(find.text('Toán').first).style?.fontSize;

    expect(phoneSize, isNotNull);
    expect(padSize, isNotNull);
    expect(padSize!, greaterThan(phoneSize!));
  });

  testWidgetsOnSchoolDay('chữ cỡ 2,0 ở iPhone SE: bảng tuần không tràn', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(
      tester,
      (c) => TimetableScreen(controller: c),
      size: const Size(320, 568),
    );
    expect(tester.takeException(), isNull);
  });
}
