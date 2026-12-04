// B5: nút "Chép ngày" (Lịch học) và nút lịch kiểm tra (Việc cần làm) từng chỉ có
// hình, người dùng phải đoán. Nay có chữ ngắn cạnh icon; chữ to thì quay về nút
// tròn để thanh tiêu đề không tràn.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/homework_screen.dart';
import 'package:ihuou/screens/timetable_screen.dart';
import 'package:ihuou/widgets/ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Widget _scaled(double scale, Widget child) => MediaQuery(
  data: const MediaQueryData(size: Size(375, 800)).copyWith(
    textScaler: TextScaler.linear(scale),
  ),
  child: child,
);

void main() {
  group('RoundButton có chữ ngắn', () {
    testWidgets('cỡ chữ thường: hiện chữ cạnh icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _scaled(
              1,
              RoundButton(
                icon: Icons.copy_all_outlined,
                tooltip: 'Chép lịch sang ngày khác',
                label: 'Chép ngày',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('Chép ngày'), findsOneWidget);
      expect(find.byIcon(Icons.copy_all_outlined), findsOneWidget);
    });

    testWidgets('cỡ chữ 2,0: bỏ chữ, chỉ còn icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _scaled(
              2,
              RoundButton(
                icon: Icons.copy_all_outlined,
                tooltip: 'Chép lịch sang ngày khác',
                label: 'Chép ngày',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.text('Chép ngày'), findsNothing);
      expect(find.byIcon(Icons.copy_all_outlined), findsOneWidget);
    });

    testWidgets('không truyền chữ: giữ nút tròn như cũ', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RoundButton(icon: Icons.add, tooltip: 'Thêm', onPressed: () {}),
          ),
        ),
      );
      final size = tester.getSize(find.byType(RoundButton));
      expect(size.width, 44);
      expect(size.height, 44);
    });

    testWidgets('vùng bấm có chữ cao ít nhất 44pt', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoundButton(
                icon: Icons.event_outlined,
                tooltip: 'Thêm lịch kiểm tra',
                label: 'Kiểm tra',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(RoundButton)).height, greaterThanOrEqualTo(44));
    });

    testWidgets('bấm vào nút có chữ vẫn chạy', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoundButton(
                icon: Icons.event_outlined,
                tooltip: 'Thêm lịch kiểm tra',
                label: 'Kiểm tra',
                onPressed: () => taps++,
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Kiểm tra'));
      expect(taps, 1);
    });

    testWidgets('VoiceOver đọc nhãn đầy đủ, không đọc chữ ngắn', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: RoundButton(
                icon: Icons.copy_all_outlined,
                tooltip: 'Chép lịch sang ngày khác',
                label: 'Chép ngày',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Chép lịch sang ngày khác'), findsOneWidget);
      expect(find.bySemanticsLabel('Chép ngày'), findsNothing);
      handle.dispose();
    });
  });

  group('trên màn hình thật', () {
    testWidgetsOnSchoolDay('Lịch học: nút "Chép ngày" có chữ', (tester) async {
      await pumpScreen(tester, (c) => TimetableScreen(controller: c));
      final l = l10nOf(tester);
      expect(find.text(l.timetableCopyDayShort), findsOneWidget);
      expect(find.byTooltip(l.timetableCopyDay), findsOneWidget);
    });

    testWidgetsOnSchoolDay('Việc cần làm: nút lịch kiểm tra có chữ', (
      tester,
    ) async {
      await pumpScreen(tester, (c) => HomeworkScreen(controller: c));
      final l = l10nOf(tester);
      expect(find.text(l.examsAddShort), findsOneWidget);
    });

    testWidgetsOnSchoolDay('chữ cỡ 2,0 ở iPhone SE: thanh tiêu đề không tràn', (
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
      await pumpScreen(
        tester,
        (c) => HomeworkScreen(controller: c),
        size: const Size(320, 568),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
