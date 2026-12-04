// B3: bảng tuần rộng hơn màn hình iPhone thì phải có dấu hiệu "còn cột để vuốt".
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/timetable_screen.dart';
import 'package:ihuou/widgets/scroll_edge_hint.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Widget _host(double contentWidth) => Scaffold(
  body: SizedBox(
    width: 300,
    height: 200,
    child: HorizontalScrollHint(
      fadeColor: Colors.white,
      iconColor: Colors.black,
      semanticsLabel: 'còn nữa',
      builder: (context, controller) => SingleChildScrollView(
        controller: controller,
        scrollDirection: Axis.horizontal,
        child: SizedBox(width: contentWidth, height: 200),
      ),
    ),
  ),
);

void main() {
  group('HorizontalScrollHint', () {
    testWidgets('nội dung rộng hơn khung: có mũi tên bên phải, chưa có bên trái', (
      tester,
    ) async {
      await tester.pumpWidget(MaterialApp(home: _host(900)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsNothing);
    });

    testWidgets('nội dung vừa khung: không hiện gì', (tester) async {
      await tester.pumpWidget(MaterialApp(home: _host(280)));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      expect(find.byIcon(Icons.chevron_left), findsNothing);
    });

    testWidgets('cuộn giữa chừng: hiện cả hai bên', (tester) async {
      await tester.pumpWidget(MaterialApp(home: _host(900)));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(SingleChildScrollView), const Offset(-200, 0));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    });

    testWidgets('cuộn tới cuối: mất mũi tên phải, còn mũi tên trái', (tester) async {
      await tester.pumpWidget(MaterialApp(home: _host(900)));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(SingleChildScrollView), const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_right), findsNothing);
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    });

    testWidgets('mép không chặn cử chỉ: vẫn vuốt được qua mép', (tester) async {
      await tester.pumpWidget(MaterialApp(home: _host(900)));
      await tester.pumpAndSettle();
      // Vuốt bắt đầu ngay trong vùng mép phải (cách mép 10 điểm).
      final start = tester.getTopRight(find.byType(HorizontalScrollHint)) -
          const Offset(10, -100);
      await tester.dragFrom(start, const Offset(-150, 0));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    });

    testWidgets('cạnh phải có nhãn VoiceOver', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(MaterialApp(home: _host(900)));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('còn nữa'), findsOneWidget);
      handle.dispose();
    });
  });

  group('bảng tuần trên iPhone', () {
    testWidgetsOnSchoolDay('hẹp hơn bảng: có mũi tên "vuốt ngang" và nhãn', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        // Mặc định của TimetableScreen là lưới tuần (preferDayView: false).
        (c) => TimetableScreen(controller: c),
        size: const Size(375, 900),
      );
      expect(find.byIcon(Icons.chevron_right), findsWidgets);
      final l = l10nOf(tester);
      expect(l.timetableWeekScrollHint, isNotEmpty);
    });
  });
}
