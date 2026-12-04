// Chống lỗi quay lại cho các lỗi biểu mẫu trong báo cáo QA (F-03 ... F-12).
// Lấy từ test QA, đảo điều kiện kiểm: test đạt khi lỗi ĐÃ SỬA.
// Phần này: tiết học, chép lịch, tuần A/B, khung giờ, bài tập.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/screens/homework_screen.dart';
import 'package:ihuou/screens/periods_screen.dart';
import 'package:ihuou/screens/subjects_screen.dart';
import 'package:ihuou/screens/timetable_screen.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/form_helpers.dart';
import 'support/harness.dart';

Future<void> openAdd(WidgetTester tester) async {
  await tester.tap(find.byTooltip(l10nOf(tester).timetableAddLesson).first);
  await tester.pumpAndSettle();
  expect(sheetOpen(), isTrue);
}

Finder sheetFields() => find.descendant(
  of: find.byType(BottomSheet),
  matching: find.byType(TextField),
);

void main() {
  group('Tiết học', () {
    testWidgets('F-09: thiếu môn và trùng tiết báo cùng một lượt', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => TimetableScreen(controller: c));
      final l = l10nOf(tester);
      final clash = c.lessonAt(
        weekday: DateTime.monday,
        part: DayPart.morning,
        period: 1,
      );
      expect(clash, isNotNull, reason: 'mẫu: thứ Hai sáng tiết 1 có môn');
      final name = c.activeProfile!.subjectById(clash!.subjectId)!.name;
      await openAdd(tester);
      await tapInSheet(tester, l.weekdayShort(DateTime.monday));
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expectSheetError(l.validationPickSubject);
      expectSheetError(l.timetableSlotTakenBy(name));
    });

    testWidgets('F-05: tắt chu kỳ tuần thì tiết tuần A vẫn hiện, lỗi trùng '
        'tiết nói tên môn', (tester) async {
      final c = await pumpScreen(tester, (c) => TimetableScreen(controller: c));
      final l = l10nOf(tester);
      await run(tester, () async {
        await c.setWeekCycle(
          WeekCycle(mode: WeekCycleMode.abWeeks, cycleAnchor: DateKey.today()),
        );
        await c.addLesson(Lesson.create(
          subjectId: 'sub-math',
          weekday: DateTime.saturday,
          dayPart: DayPart.morning,
          periodIndex: 1,
          weekPattern: WeekPattern.weekA,
        ));
        await c.setWeekCycle(const WeekCycle());
      });
      // Tiết cũ hiện ở mọi tuần, người dùng thấy để sửa hoặc xóa.
      final engine = ScheduleEngine(c.activeProfile!);
      final sat = DateKey.today().startOfWeek().addDays(5);
      expect(engine.resolve(sat).lessons, hasLength(1));
      expect(engine.resolve(sat.addDays(7)).lessons, hasLength(1));

      await openAdd(tester);
      await tapInSheet(tester, l.weekdayShort(DateTime.saturday));
      await tapInSheet(tester, 'Hóa học');
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expectSheetError(l.timetableSlotTakenBy('Toán'));
    });

    test('F-05: chu kỳ tắt thì tiết tuần A/B chiếm chỗ như mọi tuần', () async {
      final c = await makeController();
      await c.setWeekCycle(
        WeekCycle(mode: WeekCycleMode.abWeeks, cycleAnchor: DateKey.today()),
      );
      await c.addLesson(Lesson.create(
        subjectId: 'sub-math',
        weekday: DateTime.saturday,
        dayPart: DayPart.morning,
        periodIndex: 1,
        weekPattern: WeekPattern.weekA,
      ));
      // Chu kỳ bật: tuần B còn trống.
      expect(
        c.lessonAt(
          weekday: DateTime.saturday,
          part: DayPart.morning,
          period: 1,
          pattern: WeekPattern.weekB,
        ),
        isNull,
      );
      await c.setWeekCycle(const WeekCycle());
      expect(
        c.lessonAt(
          weekday: DateTime.saturday,
          part: DayPart.morning,
          period: 1,
          pattern: WeekPattern.weekB,
        ),
        isNotNull,
      );
      // Dữ liệu tiết không bị đổi: bật lại chu kỳ thì vẫn là tuần A.
      final sat = c.activeProfile!.lessons.where((x) => x.weekday == 6);
      expect(sat.single.weekPattern, WeekPattern.weekA);
    });

    testWidgets('F-10: chép từ ngày trống báo lỗi, ngày đích giữ nguyên', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => TimetableScreen(controller: c));
      final l = l10nOf(tester);
      final before = c.activeProfile!.lessons.where((x) => x.weekday == 2);
      expect(before, isNotEmpty);
      final count = before.length;
      await tester.tap(find.byTooltip(l.timetableCopyDay).first);
      await tester.pumpAndSettle();
      await tester.tap(inSheet(l.weekdayShort(DateTime.sunday)).first);
      await tester.pumpAndSettle();
      await tapInSheet(tester, l.actionCopy);
      if (find.text(l.actionConfirm).evaluate().isNotEmpty) {
        await tester.tap(find.text(l.actionConfirm));
        await tester.pumpAndSettle();
      }
      expect(find.text(l.timetableCopyEmptySource), findsOneWidget);
      expect(
        c.activeProfile!.lessons.where((x) => x.weekday == 2),
        hasLength(count),
      );
    });
  });

  group('Khung giờ tiết', () {
    testWidgets('F-04: tiết 1 kéo dài đè lên tiết 2 thì báo lỗi, không lưu', (
      tester,
    ) async {
      // Màn cao: khối "Mẫu giờ học" ở đầu trang đẩy các dòng tiết xuống dưới,
      // danh sách cuộn chưa dựng dòng nằm ngoài màn hình.
      final c = await pumpScreen(
        tester,
        (c) => PeriodsScreen(controller: c),
        size: const Size(375, 2400),
      );
      // Hồ sơ mẫu dùng khung giờ theo trường (BR-25), màn này chỉ để xem. Kiểm
      // đường sửa từng tiết (BR-13) nên đưa hồ sơ về khung giờ mặc định.
      await useLegacyPeriodsIn(tester, c);
      final l = l10nOf(tester);
      final before = c.activeProfile!.periods
          .firstWhere((p) => p.dayPart == DayPart.morning && p.index == 1);
      await tester.tap(find.text(l.periodLabel(1)).first);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      await tester.tap(
        find.descendant(of: dialog, matching: find.text(l.eventsEnd)),
      );
      await tester.pumpAndSettle();
      await enterTime(tester, 9, 0); // tiết 2 bắt đầu 07:50
      await tester.tap(
        find.descendant(of: dialog, matching: find.text(l.actionSave)),
      );
      await tester.pumpAndSettle();
      expect(dialog, findsOneWidget, reason: 'phải giữ hộp để sửa');
      expect(
        find.descendant(of: dialog, matching: find.byType(FieldError)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: dialog,
          matching: find.textContaining(l.periodLabel(2)),
        ),
        findsWidgets,
      );
      final after = c.activeProfile!.periods
          .firstWhere((p) => p.dayPart == DayPart.morning && p.index == 1);
      expect(after.end.minutes, before.end.minutes);
    });
  });

  group('Bài tập', () {
    testWidgets('F-03: ngày giao sau hạn nộp báo lỗi ngay dưới ô, không lưu', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => HomeworkScreen(controller: c));
      final l = l10nOf(tester);
      final before = c.activeProfile!.homework.length;
      await tester.tap(find.byTooltip(l.homeworkAdd).first);
      await tester.pumpAndSettle();
      await tester.enterText(sheetFields().first, 'Bài ngược ngày');
      await tapNth(tester, l.valueNotSet, 0); // Hạn nộp = hôm nay
      await pickDateInDialog(tester);
      await tapInSheet(tester, l.valueNotSet); // Ngày giao = tháng sau
      await pickDateInDialog(tester, months: 1, day: 15);
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expectSheetError(l.homeworkAssignedAfterDue);
      expect(c.activeProfile!.homework.length, before);
      expect(find.text('Bài ngược ngày'), findsOneWidget);
    });
  });

  group('So tên môn', () {
    test('F-11: bỏ khoảng trắng, hoa thường và dấu', () {
      expect(subjectNameKey('  Toán '), subjectNameKey('toan'));
      expect(subjectNameKey('TIẾNG  Việt'), subjectNameKey('tieng viet'));
      expect(subjectNameKey('Đạo đức'), 'dao duc');
      expect(subjectNameKey('Toán'), isNot(subjectNameKey('Tin')));
    });
  });
}
