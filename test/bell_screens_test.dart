// BR-25: giao diện khung giờ theo trường. Chọn mẫu, xem trước toàn bộ ngày học,
// quản lý khung giờ, sửa, và chữ to không làm tràn.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/bell_templates.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/logic/bell_calc.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/screens/bell_edit_screen.dart';
import 'package:ihuou/screens/bell_screen.dart';
import 'package:ihuou/screens/bell_template_screen.dart';
import 'package:ihuou/screens/periods_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> _legacy(WidgetTester tester, dynamic c) =>
    useLegacyPeriodsIn(tester, c);

void main() {
  group('màn chọn mẫu', () {
    testWidgetsOnSchoolDay('mặc định theo cấp của hồ sơ, hiện đủ 4 mẫu THPT', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        (c) => BellTemplateScreen(controller: c),
        size: const Size(375, 3200),
      );
      final l = l10nOf(tester);
      // 4 dòng chọn mẫu cho THPT: Bắc hè, Bắc đông, Trung, Nam.
      expect(
        find.textContaining(l.level(EducationLevel.highSchool)),
        findsWidgets,
      );
      expect(find.textContaining(l.bellRegionNorth), findsWidgets);
      expect(find.textContaining(l.bellRegionCentral), findsWidgets);
      expect(find.textContaining(l.bellRegionSouth), findsWidgets);
    });

    testWidgetsOnSchoolDay(
      'có xem trước đủ ngày học: ra chơi, nghỉ trưa, tan học',
      (tester) async {
        await pumpScreen(
          tester,
          (c) => BellTemplateScreen(controller: c),
          size: const Size(375, 3200),
        );
        final l = l10nOf(tester);
        expect(find.text(l.bellPreview), findsWidgets);
        expect(find.textContaining(l.bellRecessMinutes(20)), findsWidgets);
        expect(find.textContaining('Tan học'), findsOneWidget);
        expect(find.byIcon(Icons.restaurant_outlined), findsOneWidget);
      },
    );

    testWidgetsOnSchoolDay(
      'lọc miền Trung: chỉ còn mẫu miền Trung, không còn ô chọn mùa',
      (tester) async {
        await pumpScreen(
          tester,
          (c) => BellTemplateScreen(controller: c),
          size: const Size(375, 3200),
        );
        final l = l10nOf(tester);
        await tester.tap(find.text(l.bellRegionCentral).first);
        await tester.pumpAndSettle();
        expect(find.text(l.bellSeason), findsNothing);
        expect(find.textContaining(l.bellSeasonWinter), findsNothing);
      },
    );

    testWidgetsOnSchoolDay(
      'dùng mẫu: tạo bản sao trong hồ sơ, mẫu gốc không đổi',
      (tester) async {
        final c = await pumpScreen(
          tester,
          (c) => Scaffold(body: BellTemplateScreen(controller: c)),
          size: const Size(375, 3200),
        );
        await _legacy(tester, c);
        final l = l10nOf(tester);
        await tester.tap(find.text(l.bellRegionCentral).first);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.bellUseTemplate));
        await tester.pumpAndSettle();
        // Hồ sơ mẫu có tiết 5 buổi sáng, mẫu miền Trung chỉ có 4 tiết sáng: màn
        // phải báo trước số tiết học mất giờ rồi mới áp (BR-25, mục 25.4).
        // Từ Đợt 2 (mục 2.2b), hộp xác nhận là `AlertDialog.adaptive`, một lớp
        // con của AlertDialog; `byType` chỉ khớp đúng kiểu nên dùng `bySubtype`.
        expect(find.bySubtype<AlertDialog>(), findsOneWidget);
        expect(find.textContaining('tiết học đã xếp'), findsOneWidget);
        await tester.tap(find.text(l.actionConfirm));
        await tester.pumpAndSettle();
        final bell = c.activeProfile!.bell;
        expect(bell.schedules, hasLength(1));
        expect(bell.active!.templateId, 'central-high');
        expect(
          BellTemplates.byId('central-high')!.morningStart.minutes,
          7 * 60,
        );
      },
    );

    testWidgetsOnSchoolDay('chữ cỡ 2,0 ở iPhone SE: không tràn', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(
        tester,
        (c) => BellTemplateScreen(controller: c),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('màn quản lý khung giờ', () {
    testWidgetsOnSchoolDay('hồ sơ chưa có khung giờ: báo đang dùng giờ cũ', (
      tester,
    ) async {
      final c = await pumpScreen(
        tester,
        (c) => BellScreen(controller: c),
        size: const Size(375, 1800),
      );
      await _legacy(tester, c);
      expect(find.text(l10nOf(tester).bellNone), findsOneWidget);
    });

    testWidgetsOnSchoolDay(
      'hồ sơ mẫu: hiện khung giờ đang dùng và phần đổi mùa, theo thứ',
      (tester) async {
        await pumpScreen(
          tester,
          (c) => BellScreen(controller: c),
          size: const Size(375, 2600),
        );
        final l = l10nOf(tester);
        expect(find.text(l.bellActive), findsOneWidget);
        expect(find.text(l.bellSeasonSection), findsOneWidget);
        expect(find.text(l.bellWeekdaySection), findsOneWidget);
        expect(find.text(l.bellWeekdayFollow), findsNWidgets(7));
      },
    );

    testWidgetsOnSchoolDay('công tắc tự đổi mùa mặc định tắt, bật được', (
      tester,
    ) async {
      final c = await pumpScreen(
        tester,
        (c) => BellScreen(controller: c),
        size: const Size(375, 2600),
      );
      expect(c.activeProfile!.bell.seasonAuto, isFalse);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(c.activeProfile!.bell.seasonAuto, isTrue);
    });

    testWidgetsOnSchoolDay('chữ cỡ 2,0: không tràn', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(
        tester,
        (c) => BellScreen(controller: c),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('màn sửa khung giờ', () {
    testWidgetsOnSchoolDay('hiện từng tiết, giờ vào học và bản xem trước', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        (c) => BellEditScreen(
          controller: c,
          scheduleId: c.activeProfile!.bell.active!.id,
        ),
        size: const Size(375, 4000),
      );
      final l = l10nOf(tester);
      expect(find.text(l.bellStart), findsNWidgets(2));
      expect(find.text(l.bellPreview), findsOneWidget);
      // Hồ sơ mẫu có 5 tiết sáng và 3 tiết chiều.
      expect(find.text(l.bellAddPeriod), findsNWidgets(2));
    });

    testWidgetsOnSchoolDay(
      'thêm một tiết rồi lưu: khung giờ trong hồ sơ có thêm tiết',
      (tester) async {
        final c = await pumpScreen(
          tester,
          (c) => Scaffold(
            body: BellEditScreen(
              controller: c,
              scheduleId: c.activeProfile!.bell.active!.id,
            ),
          ),
          size: const Size(375, 4000),
        );
        final l = l10nOf(tester);
        final before = c.activeProfile!.bell.active!.session(
          DayPart.afternoon,
        )!;
        await tester.tap(find.text(l.bellAddPeriod).last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(l.actionSave));
        await tester.pumpAndSettle();
        final after = c.activeProfile!.bell.active!.session(DayPart.afternoon)!;
        expect(after.periods.length, before.periods.length + 1);
        // Tiết thêm vẫn hợp lệ và tiết cuối cũ có chuyển tiết 5 phút.
        expect(
          BellCalc.timeline(c.activeProfile!.bell.active!).isValid,
          isTrue,
        );
        expect(after.periods[before.periods.length - 1].gapAfter, 5);
      },
    );

    testWidgetsOnSchoolDay(
      'màn Khung giờ các tiết có lối vào và chỉ xem khi đã dùng khung giờ theo trường',
      (tester) async {
        await pumpScreen(
          tester,
          (c) => PeriodsScreen(controller: c),
          size: const Size(375, 3200),
        );
        final l = l10nOf(tester);
        expect(find.text(l.bellTitle), findsOneWidget);
        expect(find.text(l.bellOldPeriodsNote), findsOneWidget);
        // Chế độ chỉ xem: không còn nút thêm tiết hay xóa tiết.
        expect(find.text(l.periodsAdd), findsNothing);
        expect(find.byTooltip(l.actionDelete), findsNothing);
      },
    );
  });
}
