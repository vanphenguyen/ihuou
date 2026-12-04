// F-38: nhãn VoiceOver của nút tích phải nói TÊN mục, ô ngày có nhãn ngày đầy đủ.
// F-36: thanh thẻ dưới không dùng chiều cao cố định.
// F-35: icon "đã soạn" dùng màu theme, đủ tương phản trên nền thẻ.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/screens/homework_screen.dart';
import 'package:ihuou/screens/supplies_screen.dart';
import 'package:ihuou/screens/today_screen.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Tìm nút theo nhãn VoiceOver có chứa [text] (nhãn có thể bị gộp với nút cha).
Finder _labelHas(String text) =>
    find.bySemanticsLabel(RegExp(RegExp.escape(text)));

void main() {
  group('F-38: nhãn VoiceOver nói tên mục', () {
    testWidgetsOnSchoolDay('nút tích bài tập có tên bài tập', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await pumpScreen(
        tester,
        (c) => HomeworkScreen(controller: c),
        size: const Size(375, 1800),
      );
      final l = l10nOf(tester);
      final hw = c.activeProfile!.homework.firstWhere((h) => !h.isDone);
      expect(
        _labelHas(l.a11yItemState(hw.title, l.homeworkTodo)),
        findsWidgets,
        reason: 'thiếu nhãn "${hw.title}, ${l.homeworkTodo}"',
      );
      handle.dispose();
    });

    testWidgetsOnSchoolDay('hai bài tập khác nhau có hai nhãn khác nhau', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final c = await pumpScreen(
        tester,
        (c) => HomeworkScreen(controller: c),
        size: const Size(375, 1800),
      );
      final l = l10nOf(tester);
      final todo = c.activeProfile!.homework.where((h) => !h.isDone).toList();
      expect(todo.length, greaterThan(1));
      final labels = {
        for (final h in todo) l.a11yItemState(h.title, l.homeworkTodo),
      };
      expect(labels.length, todo.length);
      for (final label in labels) {
        expect(_labelHas(label), findsWidgets, reason: label);
      }
      handle.dispose();
    });

    testWidgetsOnSchoolDay('nút tích đồ dùng có tên đồ dùng', (tester) async {
      final handle = tester.ensureSemantics();
      final c = await pumpScreen(
        tester,
        (c) => SuppliesScreen(controller: c),
        size: const Size(375, 1800),
      );
      final l = l10nOf(tester);
      final item = c.activeProfile!.supplies.first;
      expect(
        _labelHas(l.a11yItemState(item.name, l.suppliesPacked)),
        findsWidgets,
        reason: 'thiếu nhãn có tên "${item.name}"',
      );
      handle.dispose();
    });

    testWidgetsOnSchoolDay('ô ngày ở Hôm nay đọc đủ "Thứ Hai, 23/11"', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(
        tester,
        (c) => Scaffold(body: TodayScreen(controller: c)),
        size: const Size(375, 2400),
      );
      final full = Fmt('vi').weekdayAndDate(const DateKey(2026, 11, 23));
      expect(_labelHas(full), findsWidgets, reason: full);
      handle.dispose();
    });

    testWidgetsOnSchoolDay('bấm ô ngày (qua VoiceOver) vẫn chọn được ngày', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(
        tester,
        (c) => Scaffold(body: TodayScreen(controller: c)),
        size: const Size(375, 2400),
      );
      final l = l10nOf(tester);
      final tue = Fmt('vi').weekdayAndDate(const DateKey(2026, 11, 24));
      await tester.tap(_labelHas(tue).first);
      await tester.pumpAndSettle();
      // Ngày khác hôm nay: thẻ đầu trang hiện nút "Hôm nay" để quay lại.
      expect(find.text(l.actionToday), findsWidgets);
      handle.dispose();
    });
  });

  group('F-36: thanh thẻ dưới', () {
    double barHeight(WidgetTester tester) =>
        tester.widget<NavigationBar>(find.byType(NavigationBar)).height!;

    testWidgetsOnSchoolDay('cỡ chữ thường: cao 72', (tester) async {
      await pumpScreen(tester, (c) => HomeShell(controller: c));
      expect(barHeight(tester), 72);
    });

    testWidgetsOnSchoolDay('chữ to thì thanh cao hơn, không còn số cố định', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(tester, (c) => HomeShell(controller: c));
      expect(barHeight(tester), greaterThan(72));
    });

    testWidgetsOnSchoolDay('iPhone SE, chữ 2,0: không tràn, đủ 4 nhãn', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(
        tester,
        (c) => HomeShell(controller: c),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
      final l = l10nOf(tester);
      for (final label in [l.navHome, l.navSchedule, l.navTasks, l.navMore]) {
        expect(find.text(label), findsWidgets, reason: label);
      }
    });
  });

  group('F-35: icon "đã soạn"', () {
    test('màu chính của mọi theme đủ 3:1 trên nền thẻ, sáng và tối', () {
      for (final spec in ThemeCatalog.all) {
        for (final dark in [false, true]) {
          final t = spec.tokens(dark: dark);
          expect(
            contrastRatio(t.accent, t.card),
            greaterThanOrEqualTo(3.0),
            reason: '${spec.id} dark=$dark',
          );
        }
      }
    });

    testWidgetsOnSchoolDay('đã soạn thì icon mang màu chính của theme', (
      tester,
    ) async {
      final c = await pumpScreen(
        tester,
        (c) => SuppliesScreen(controller: c),
        size: const Size(375, 1800),
      );
      final id = c.activeProfile!.supplies.first.id;
      final done = c.toggleSupplyPacked(id, DateKey.today());
      await tester.pumpAndSettle();
      await done;

      final t = tester.element(find.byType(Scaffold).first).glass;
      final icon = tester.widget<Icon>(find.byIcon(Icons.check_circle).first);
      expect(icon.color, t.accent);
    });
  });
}
