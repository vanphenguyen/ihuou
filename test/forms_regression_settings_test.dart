// Chống lỗi quay lại cho các lỗi biểu mẫu trong báo cáo QA.
// Phần này: môn học, thay đổi lịch, năm học/học kỳ, hồ sơ, chào mừng.
// Lấy từ test QA, đảo điều kiện kiểm: test đạt khi lỗi ĐÃ SỬA.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/screens/exceptions_screen.dart';
import 'package:ihuou/screens/profiles_screen.dart';
import 'package:ihuou/screens/school_year_screen.dart';
import 'package:ihuou/screens/subjects_screen.dart';
import 'package:ihuou/screens/welcome_screen.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/form_helpers.dart';
import 'support/harness.dart';

Finder fields() => find.descendant(
  of: find.byType(BottomSheet),
  matching: find.byType(TextField),
);

void main() {
  group('Môn học', () {
    testWidgets('F-11: thêm môn trùng tên (khác hoa thường, dấu) báo lỗi '
        'dưới ô tên, không lưu', (tester) async {
      final c = await pumpScreen(tester, (c) => SubjectsScreen(controller: c));
      final l = l10nOf(tester);
      final before = c.activeProfile!.subjects.length;
      await tester.tap(find.byTooltip(l.subjectsAdd).first);
      await tester.pumpAndSettle();
      await tester.enterText(fields().first, ' toan ');
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expect(
        tester.widget<TextField>(fields().first).decoration!.errorText,
        l.subjectsDuplicateName('Toán'),
      );
      expect(c.activeProfile!.subjects.length, before);
      // Gõ lại thì lỗi mất.
      await tester.enterText(fields().first, 'Toán nâng cao');
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(fields().first).decoration!.errorText,
        isNull,
      );
    });
  });

  group('Thay đổi lịch', () {
    testWidgets('F-06: đổi "Từ ngày" qua sau "Đến ngày" thì giữ ngày và báo '
        'lỗi, không lưu', (tester) async {
      final c = await pumpScreen(tester, (c) => ExceptionsScreen(controller: c));
      final l = l10nOf(tester);
      final before = c.activeProfile!.exceptions.length;
      await tester.tap(find.byTooltip(l.exceptionsAdd));
      await tester.pumpAndSettle();
      final buttons = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(OutlinedButton),
      );
      await tester.tap(buttons.at(1)); // Đến ngày
      await tester.pumpAndSettle();
      await pickDateInDialog(tester, months: 1, day: 15);
      await tester.tap(buttons.at(0)); // Từ ngày
      await tester.pumpAndSettle();
      await pickDateInDialog(tester, months: 2, day: 20);
      expect(inSheet(l.valueNotSet), findsNothing,
          reason: 'Đến ngày không bị xóa im lặng');
      expectSheetError(l.yearEndBeforeStart);
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expect(c.activeProfile!.exceptions.length, before);
    });

    // Cố định "hôm nay" là thứ Hai 23/11/2026 (ngày có tiết) bằng withClock,
    // nên test chạy được mọi ngày, kể cả cuối tuần.
    testWidgetsOnSchoolDay('F-07: học bù vào tiết đã có môn báo lỗi dưới hàng '
        'tiết, không lưu', (tester) async {
      final c = await pumpScreen(tester, (c) => ExceptionsScreen(controller: c),
          size: const Size(375, 1400));
      final l = l10nOf(tester);
      final before = c.activeProfile!.exceptions.length;
      final lessonsBefore = c.activeProfile!.lessons.length;
      final day = ScheduleEngine(c.activeProfile!).resolve(DateKey.today());
      final taken = day.lessons.firstWhere(
        (x) => x.dayPart == DayPart.morning && x.periodIndex == 1,
      );
      await tester.tap(find.byTooltip(l.exceptionsAdd));
      await tester.pumpAndSettle();
      await tapInSheet(
          tester, l.exceptionKind(ScheduleExceptionKind.makeupLesson));
      await tapInSheet(tester, 'Hóa học');
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expectSheetError(l.exceptionsMakeupSlotTaken(taken.subject!.name));
      expect(c.activeProfile!.exceptions.length, before);
      expect(c.activeProfile!.lessons.length, lessonsBefore,
          reason: 'không được sửa lịch gốc');
    });

    testWidgets('F-12: nghỉ một tiết vốn trống báo lỗi, không lưu', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => ExceptionsScreen(controller: c),
          size: const Size(375, 1400));
      // Hồ sơ mẫu dùng khung giờ theo trường (BR-25) với buổi chiều 3 tiết, nên
      // không có "Tiết 4 buổi chiều". Test này cần một ô vốn trống ở tiết 4, nên
      // đưa hồ sơ về khung giờ mặc định (buổi chiều 4 tiết) trước.
      await useLegacyPeriodsIn(tester, c);
      final l = l10nOf(tester);
      final before = c.activeProfile!.exceptions.length;
      final today = DateKey.today();
      final hasLesson = c.activeProfile!.lessons.any((x) =>
          x.weekday == today.weekday &&
          x.dayPart == DayPart.afternoon &&
          x.periodIndex == 4);
      expect(hasLesson, isFalse, reason: 'tiết này vốn trống');
      await tester.tap(find.byTooltip(l.exceptionsAdd));
      await tester.pumpAndSettle();
      await tapInSheet(tester, l.exceptionKind(ScheduleExceptionKind.lessonOff));
      await tapInSheet(tester, l.dayPart(DayPart.afternoon));
      await tapInSheet(tester, l.periodLabel(4));
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expectSheetError(l.exceptionsLessonOffEmpty);
      expect(c.activeProfile!.exceptions.length, before);
    });

    testWidgetsOnSchoolDay('F-12: nghỉ một tiết có môn vẫn lưu bình thường', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => ExceptionsScreen(controller: c),
          size: const Size(375, 1400));
      final l = l10nOf(tester);
      final before = c.activeProfile!.exceptions.length;
      await tester.tap(find.byTooltip(l.exceptionsAdd));
      await tester.pumpAndSettle();
      await tapInSheet(tester, l.exceptionKind(ScheduleExceptionKind.lessonOff));
      await tapSheetSave(tester);
      expect(sheetOpen(), isFalse);
      expect(c.activeProfile!.exceptions.length, before + 1);
    });
  });

  group('Năm học / học kỳ', () {
    testWidgets('F-02: lỗi thiếu tên mất ngay khi gõ tên', (tester) async {
      final c = await pumpScreen(tester, (c) => SchoolYearScreen(controller: c));
      final l = l10nOf(tester);
      await tester.tap(find.byTooltip(l.yearAdd));
      await tester.pumpAndSettle();
      await tapSheetSave(tester);
      expectSheetError(l.errorRequiredField);
      await tester.enterText(fields().first, '2027-2028');
      await tester.pumpAndSettle();
      expect(inSheet(l.errorRequiredField), findsNothing);
      await tapSheetSave(tester);
      expect(sheetOpen(), isFalse);
      expect(c.activeProfile!.years.any((y) => y.name == '2027-2028'), isTrue);
    });

    testWidgets('F-08: học kỳ kết thúc sau năm học báo lỗi, không lưu', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => SchoolYearScreen(controller: c));
      final l = l10nOf(tester);
      final terms = c.activeProfile!.years.first.terms.length;
      await scrollTap(tester, l.yearTermAdd);
      await tester.enterText(fields().first, 'Hè');
      await tapInSheet(tester, l.yearEnd);
      await pickDateInDialog(tester, months: 1, day: 15);
      await tapSheetSave(tester);
      expect(sheetOpen(), isTrue);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(FieldError),
        ),
        findsOneWidget,
      );
      expect(c.activeProfile!.years.first.terms.length, terms);
    });
  });

  group('Hồ sơ', () {
    testWidgets('F-01: hồ sơ mới, lỗi thiếu tên mất ngay khi gõ', (
      tester,
    ) async {
      final c = await pumpScreen(tester, (c) => ProfilesScreen(controller: c));
      final l = l10nOf(tester);
      await tester.tap(find.byTooltip(l.profileNew));
      await tester.pumpAndSettle();
      await tester.enterText(fields().at(1), '7A');
      await tapSheetSave(tester);
      expectSheetError(l.profileEmptyName);
      expect(find.text('7A'), findsOneWidget);
      await tester.enterText(fields().first, 'Bé Hai');
      await tester.pumpAndSettle();
      expect(inSheet(l.profileEmptyName), findsNothing);
      await tapSheetSave(tester);
      expect(sheetOpen(), isFalse);
      expect(c.profiles.last.displayName, 'Bé Hai');
      expect(c.profiles.last.className, '7A');
    });

    testWidgets('F-01 (chào mừng): lỗi tên mất ngay khi gõ', (tester) async {
      final c = await pumpScreen(tester, (c) => WelcomeScreen(controller: c));
      final l = l10nOf(tester);
      await tester.tap(find.text(l.welcomeCreateProfile));
      await tester.pumpAndSettle();
      await tapSheetSave(tester);
      expectSheetError(l.profileEmptyName);
      await tester.enterText(fields().first, 'Minh');
      await tester.pumpAndSettle();
      expect(inSheet(l.profileEmptyName), findsNothing);
      await tapSheetSave(tester);
      expect(sheetOpen(), isFalse);
      expect(c.profiles.last.displayName, 'Minh');
    });
  });
}
