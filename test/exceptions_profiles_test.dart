// A-09, A-18, A-19: sửa thay đổi lịch. A-10, A-11: sửa hồ sơ.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/screens/exceptions_screen.dart';
import 'package:ihuou/screens/profiles_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> tapSave(WidgetTester tester) async {
  final save = find.descendant(
    of: find.byType(BottomSheet),
    matching: find.text(l10nOf(tester).actionSave),
  );
  await tester.ensureVisible(save.last);
  await tester.pumpAndSettle();
  await tester.tap(save.last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('A-09: bấm vào thay đổi lịch là mở bảng sửa và lưu được', (
    tester,
  ) async {
    final c = await pumpScreen(tester, (c) => ExceptionsScreen(controller: c));
    final e = c.activeProfile!.exceptions.first;
    final count = c.activeProfile!.exceptions.length;
    final f = find.text(e.note!);
    await tester.ensureVisible(f.first);
    await tester.tap(f.first);
    await tester.pumpAndSettle();
    expect(sheetOpen(), isTrue);
    expect(find.text(l10nOf(tester).exceptionsEdit), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, e.note!), 'Nghỉ lễ');
    await tapSave(tester);
    expect(sheetOpen(), isFalse);
    final after = c.activeProfile!.exceptions;
    expect(after.length, count, reason: 'sửa không được tạo thêm mục mới');
    expect(after.firstWhere((x) => x.id == e.id).note, 'Nghỉ lễ');
  });

  testWidgets('A-19: ô "Đến ngày" trống ghi "Chưa chọn", câu gợi ý chỉ 1 lần', (
    tester,
  ) async {
    await pumpScreen(tester, (c) => ExceptionsScreen(controller: c));
    final l = l10nOf(tester);
    await tester.tap(find.byTooltip(l.exceptionsAdd));
    await tester.pumpAndSettle();
    expect(find.text(l.exceptionsToHelp), findsOneWidget);
    expect(find.text(l.valueNotSet), findsOneWidget);
  });

  testWidgets('A-05/A-09: thiếu môn thì báo lỗi ngay trong bảng, không SnackBar',
      (tester) async {
    await pumpScreen(tester, (c) => ExceptionsScreen(controller: c),
        size: const Size(375, 1400));
    final l = l10nOf(tester);
    await tester.tap(find.byTooltip(l.exceptionsAdd));
    await tester.pumpAndSettle();
    await tester.tap(
      find.text(l.exceptionKind(ScheduleExceptionKind.lessonChanged)),
    );
    await tester.pumpAndSettle();
    await tapSave(tester);
    expect(sheetOpen(), isTrue);
    expect(find.byType(SnackBar), findsNothing);
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text(l.validationPickSubject),
      ),
      findsOneWidget,
    );
  });

  testWidgets('A-10: sửa hồ sơ khác không đổi hồ sơ đang mở', (tester) async {
    final c = await pumpScreen(tester, (c) => ProfilesScreen(controller: c));
    final firstId = c.activeProfile!.id;
    await tester.runAsync(
      () => c.addProfile(
        StudentProfile.create(
          displayName: 'Bé Hai',
          level: EducationLevel.secondary,
          grade: 7,
        ),
        makeActive: false,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined).last);
    await tester.pumpAndSettle();
    expect(c.activeProfile!.id, firstId, reason: 'mở bảng sửa không được đổi');

    await tester.enterText(find.widgetWithText(TextField, 'Bé Hai'), 'Bé Ba');
    await tapSave(tester);
    expect(c.activeProfile!.id, firstId);
    expect(c.profiles.last.displayName, 'Bé Ba');
  });

  testWidgets('A-11: xóa chữ ô Trường, ô Lớp rồi Lưu thì mất giá trị cũ', (
    tester,
  ) async {
    final c = await pumpScreen(tester, (c) => ProfilesScreen(controller: c));
    final p = c.activeProfile!;
    expect(p.schoolName, isNotNull);
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, p.schoolName!), '');
    if (p.className != null) {
      await tester.enterText(find.widgetWithText(TextField, p.className!), '');
    }
    await tapSave(tester);
    expect(c.activeProfile!.schoolName, isNull);
    expect(c.activeProfile!.className, isNull);
  });
}
