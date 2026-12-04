// Sửa theo bản kiểm tra BR-25 ngày 04/12/2026 (F25-01 ... F25-15).
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/bell_defaults.dart';
import 'package:ihuou/l10n/app_localizations_en.dart';
import 'package:ihuou/l10n/app_localizations_vi.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/bell_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/screens/bell_edit_screen.dart';
import 'package:ihuou/screens/bell_template_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

const _mon = DateKey(2026, 11, 23);

/// Khung giờ sáng 6 tiết, để gán riêng cho một thứ.
const _six = BellSchedule(
  id: 'six',
  name: 'Sáu tiết',
  sessions: [
    BellSession(
      part: DayPart.morning,
      start: MinuteOfDay(7 * 60),
      periods: [
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45),
      ],
    ),
  ],
);

/// Khung giờ sáng chỉ 4 tiết: hồ sơ mẫu có tiết 5 sáng thứ Hai và thứ Sáu.
const _four = BellSchedule(
  id: 'four',
  name: 'Bốn tiết',
  sessions: [
    BellSession(
      part: DayPart.morning,
      start: MinuteOfDay(7 * 60),
      periods: [
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45),
      ],
    ),
    BellSession(
      part: DayPart.afternoon,
      start: MinuteOfDay(14 * 60),
      periods: [
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45, gapAfter: 5),
        BellPeriod(minutes: 45),
      ],
    ),
  ],
);

void main() {
  group('F25-01, F25-03, F25-04: thứ có khung giờ riêng nhiều tiết hơn', () {
    test('số tiết lấy từ mọi khung giờ, không chỉ khung đang dùng', () async {
      final c = await makeController(today: _mon);
      await c.saveBellSchedule(_six);
      await c.setBellForWeekday(3, 'six');
      final p = c.activeProfile!;
      // Khung đang dùng (mặc định) có 5 tiết sáng; thứ Tư có 6.
      expect(p.bell.active!.id, BellDefaults.scheduleId);
      expect(p.periodIndicesAnyDay(DayPart.morning), [1, 2, 3, 4, 5, 6]);
      expect(p.periodIndicesAnyDay(DayPart.afternoon), [1, 2, 3]);
    });

    test('giờ của tiết lấy theo khung giờ của đúng ngày đó', () async {
      final c = await makeController(today: _mon);
      await c.saveBellSchedule(_six);
      await c.setBellForWeekday(3, 'six');
      final engine = ScheduleEngine(c.activeProfile!);
      const wed = DateKey(2026, 11, 25);
      // Thứ Hai theo khung mặc định: tiết 1 lúc 7:15. Thứ Tư: 7:00.
      expect(engine.slotFor(_mon, DayPart.morning, 1)!.start.minutes, 7 * 60 + 15);
      expect(engine.slotFor(wed, DayPart.morning, 1)!.start.minutes, 7 * 60);
      // Tiết 6 chỉ có giờ vào thứ Tư.
      expect(engine.slotFor(wed, DayPart.morning, 6), isNotNull);
      expect(engine.slotFor(_mon, DayPart.morning, 6), isNull);
    });
  });

  group('F25-05: báo trước tiết sẽ mất giờ', () {
    test('đổi sang khung giờ ít tiết hơn: đếm đúng số tiết mất giờ', () async {
      final c = await makeController(today: _mon);
      await c.saveBellSchedule(_four);
      final lost = withClock(
        Clock.fixed(DateTime(2026, 11, 23, 6)),
        () => c.lessonsLosingTime(c.activeProfile!.bell.copyWith(activeId: 'four')),
      );
      // Tuần 23/11 - 29/11: tiết 5 sáng thứ Hai (Toán) và thứ Sáu (SHL).
      expect(lost, 2);
    });

    test('khung giờ đủ tiết: không báo gì', () async {
      final c = await makeController(today: _mon);
      final lost = withClock(
        Clock.fixed(DateTime(2026, 11, 23, 6)),
        () => c.lessonsLosingTime(c.activeProfile!.bell),
      );
      expect(lost, 0);
    });
  });

  group('chữ trên giao diện', () {
    test('F25-08: câu xác nhận khôi phục nói rõ sẽ xóa khung giờ đã tạo', () {
      expect(AppLocalizationsVi().settingsResetBody, contains('Khung giờ theo trường'));
      expect(AppLocalizationsEn().settingsResetBody, contains('School bell schedule'));
    });

    test('F25-10: tiếng Anh không gọi truy bài là "Homeroom"', () {
      final en = AppLocalizationsEn();
      expect(en.subjectHomeroom, 'Homeroom');
      for (final s in [en.bellPrepTitle, en.bellPrepNone, en.bellPrepField]) {
        expect(s.contains('Homeroom'), isFalse, reason: s);
      }
    });
  });

  group('màn sửa khung giờ', () {
    Future<void> openPeriod(WidgetTester tester) async {
      await pumpScreen(
        tester,
        (c) => BellEditScreen(controller: c, scheduleId: BellDefaults.scheduleId),
        size: const Size(375, 3000),
      );
      final l = l10nOf(tester);
      await tester.tap(find.text(l.periodLabel(2)).first);
      await tester.pumpAndSettle();
    }

    testWidgetsOnSchoolDay('F25-02: hộp sửa tiết có giờ bắt đầu, sửa tay được', (
      tester,
    ) async {
      await openPeriod(tester);
      final l = l10nOf(tester);
      expect(find.text(l.bellPeriodStart), findsOneWidget);
      expect(find.text(l.bellPeriodStartAuto('8:05')), findsOneWidget);
    });

    testWidgetsOnSchoolDay('F25-11: gõ chữ vào thời lượng thì báo lỗi, hộp không đóng', (
      tester,
    ) async {
      await openPeriod(tester);
      final l = l10nOf(tester);
      final dialog = find.byType(AlertDialog);
      await tester.enterText(
        find.descendant(of: dialog, matching: find.byType(TextField)).first,
        'abc',
      );
      await tester.tap(
        find.descendant(of: dialog, matching: find.text(l.actionConfirm)),
      );
      await tester.pumpAndSettle();
      expect(dialog, findsOneWidget, reason: 'hộp phải còn mở để sửa');
      expect(find.text(l.bellNumberRange(1, 600)), findsOneWidget);
    });

    testWidgetsOnSchoolDay('F25-11: truy bài 150 phút thì báo lỗi, hộp không đóng', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        (c) => BellEditScreen(controller: c, scheduleId: BellDefaults.scheduleId),
        size: const Size(375, 3000),
      );
      final l = l10nOf(tester);
      await tester.tap(find.text(l.bellPrepTitle).first);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      await tester.enterText(
        find.descendant(of: dialog, matching: find.byType(TextField)),
        '150',
      );
      await tester.tap(
        find.descendant(of: dialog, matching: find.text(l.actionConfirm)),
      );
      await tester.pumpAndSettle();
      expect(dialog, findsOneWidget);
      expect(find.text(l.bellNumberRange(0, 120)), findsOneWidget);
    });
  });

  testWidgetsOnSchoolDay('F25-09: màn chọn mẫu có nút "Tùy chỉnh"', (tester) async {
    await pumpScreen(
      tester,
      (c) => BellTemplateScreen(controller: c),
      size: const Size(375, 3200),
    );
    final l = l10nOf(tester);
    expect(find.widgetWithText(OutlinedButton, l.bellCustomize), findsOneWidget);
  });
}
