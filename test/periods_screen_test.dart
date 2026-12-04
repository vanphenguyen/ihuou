// A-15: xóa tiết nói rõ số tiết học bị ảnh hưởng; thêm tiết lấp chỗ trống.
// A-17: chọn giờ sai thì báo ngay trong hộp, giữ giờ đã chọn.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/screens/periods_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Hồ sơ mẫu dùng khung giờ theo trường (BR-25), nên màn "Khung giờ các tiết"
/// chỉ để xem. Các test dưới đây kiểm đường SỬA TỪNG TIẾT của hồ sơ chưa dùng
/// khung giờ theo trường (BR-13), nên đưa hồ sơ về khung giờ mặc định trước.
Future<void> _toLegacyPeriods(WidgetTester tester, dynamic c) =>
    useLegacyPeriodsIn(tester, c);

void main() {
  testWidgets('A-15: câu xác nhận xóa tiết nói số tiết học bị ảnh hưởng', (
    tester,
  ) async {
    final c = await pumpScreen(tester, (c) => PeriodsScreen(controller: c),
        size: const Size(375, 2400));
    await _toLegacyPeriods(tester, c);
    final l = l10nOf(tester);
    final p = c.activeProfile!;
    final slot = p.periodsOf(DayPart.morning)[1];
    final using = lessonsInSlot(p.lessons, slot);
    expect(using, greaterThan(0), reason: 'hồ sơ mẫu có tiết ở Tiết 2');

    await tester.tap(find.byTooltip(l.actionDelete).at(1));
    await tester.pumpAndSettle();
    expect(find.text(l.periodsDeleteAffected(using)), findsOneWidget);
  });

  testWidgets('A-15: xóa Tiết 2 rồi thêm thì được lại Tiết 2', (tester) async {
    final c = await pumpScreen(tester, (c) => PeriodsScreen(controller: c),
        size: const Size(375, 2400));
    await _toLegacyPeriods(tester, c);
    final l = l10nOf(tester);
    final p = c.activeProfile!;
    final slot = p.periodsOf(DayPart.morning)[1];
    await tester.runAsync(
      () => c.setPeriods(
        p.periods
            .where((s) => !(s.dayPart == slot.dayPart && s.index == slot.index))
            .toList(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.periodsAdd).first);
    await tester.pumpAndSettle();
    // Giờ gợi ý đã hợp lệ: bấm Lưu luôn.
    await tester.tap(find.text(l.actionSave));
    await tester.pumpAndSettle();
    final morning = c.activeProfile!.periodsOf(DayPart.morning);
    expect(morning.map((s) => s.index), contains(slot.index));
  });

  testWidgets('A-17: giờ kết thúc trước giờ bắt đầu thì báo lỗi, không đóng',
      (tester) async {
    final c = await pumpScreen(tester, (c) => PeriodsScreen(controller: c),
        size: const Size(375, 2400));
    await _toLegacyPeriods(tester, c);
    final l = l10nOf(tester);
    final first = c.activeProfile!.periodsOf(DayPart.morning).first;
    await tester.tap(find.text(l.periodLabel(first.index)).first);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    // Chọn giờ kết thúc 0:00 (trước giờ bắt đầu) bằng bàn phím của đồng hồ.
    await tester.tap(find.text(l.eventsEnd));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '00');
    await tester.enterText(fields.at(1), '00');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l.actionSave));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget, reason: 'không được đóng');
    expect(find.text(l.eventsEndBeforeStart), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    final after = c.activeProfile!.periodsOf(DayPart.morning).first;
    expect(after.end, first.end, reason: 'chưa lưu giờ sai');
  });
}
