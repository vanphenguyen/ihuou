// B1: thẻ "hôm nay" ở Trang chủ không được ghi "Tiếp theo: Toán lúc 9:45" khi
// tiết Toán đang diễn ra (cùng lúc đó danh sách bên dưới đã ghi "Đang học").
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Thứ Hai 23/11/2026, khung giờ mặc định (BR-25, mục 25.11): truy bài 7:00 -
/// 7:15, tiết 1 (Chào cờ) 7:15 - 8:00, tiết 2 (Lý) 8:05 - 8:50, ra chơi giữa
/// buổi 15 phút, tiết 3 (Hóa) 9:05 - 9:50, ra chơi 5 phút, tiết 4 (Toán)
/// 9:55 - 10:40, ra chơi 5 phút, tiết 5 (Toán) 10:45 - 11:30.
Future<void> _at(
  WidgetTester tester,
  DateTime now,
  Future<void> Function() body,
) => withClock(Clock.fixed(now), () async {
  await pumpScreen(
    tester,
    (c) => Scaffold(body: TodayScreen(controller: c)),
    size: const Size(375, 2400),
  );
  await body();
});

void main() {
  testWidgets('10:00, đang học Toán: thẻ ghi "Đang học", không ghi "Tiếp theo"', (
    tester,
  ) async {
    await _at(tester, DateTime(2026, 11, 23, 10, 0), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNowUntil('Toán', '10:40')), findsOneWidget);
      expect(find.text(l.homeNextAt('Toán', '9:55')), findsNothing);
    });
  });

  testWidgets('9:52, đang ra chơi 5 phút: thẻ ghi "Tiếp theo: Toán lúc 9:55"', (
    tester,
  ) async {
    await _at(tester, DateTime(2026, 11, 23, 9, 52), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNextAt('Toán', '9:55')), findsOneWidget);
      expect(find.text(l.homeNowUntil('Toán', '10:40')), findsNothing);
    });
  });

  testWidgets('8:55, ra chơi giữa buổi 15 phút: "Tiếp theo" là tiết 3 lúc 9:05', (
    tester,
  ) async {
    await _at(tester, DateTime(2026, 11, 23, 8, 55), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNextAt('Hóa học', '9:05')), findsOneWidget);
    });
  });

  testWidgets('6:30, trước giờ học: thẻ ghi tiết đầu tiên là "Tiếp theo"', (
    tester,
  ) async {
    await _at(tester, DateTime(2026, 11, 23, 6, 30), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNextAt('Chào cờ', '7:15')), findsOneWidget);
      expect(find.textContaining(l.lessonNow), findsNothing);
    });
  });

  testWidgets('7:05, đang truy bài: chưa phải tiết học, "Tiếp theo" là tiết 1', (
    tester,
  ) async {
    await _at(tester, DateTime(2026, 11, 23, 7, 5), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNextAt('Chào cờ', '7:15')), findsOneWidget);
      expect(find.textContaining(l.lessonNow), findsNothing);
    });
  });

  testWidgets('đúng 9:55, tiết Toán vừa bắt đầu: là "Đang học"', (tester) async {
    await _at(tester, DateTime(2026, 11, 23, 9, 55), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNowUntil('Toán', '10:40')), findsOneWidget);
    });
  });

  testWidgets('đúng 10:40, tiết 4 vừa hết: "Tiếp theo" là tiết 5 lúc 10:45', (
    tester,
  ) async {
    await _at(tester, DateTime(2026, 11, 23, 10, 40), () async {
      final l = l10nOf(tester);
      expect(find.text(l.homeNowUntil('Toán', '10:40')), findsNothing);
      expect(find.text(l.homeNextAt('Toán', '10:45')), findsOneWidget);
    });
  });
}
