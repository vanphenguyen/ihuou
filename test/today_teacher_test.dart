// BR-23: tên giáo viên của tiết phải hiện ở Trang chủ > "Lịch hôm nay", cạnh giờ
// và phòng, giống thẻ ở Lịch học > Ngày. Trước đây dòng này chỉ có giờ và phòng.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/today_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgetsOnSchoolDay(
    'Trang chủ: mỗi tiết có giáo viên thì hiện tên giáo viên',
    (tester) async {
      final c = await pumpScreen(
        tester,
        // Scaffold bao ngoài: TodayScreen nằm trong HomeShell khi chạy thật,
        // các ô bấm của nó cần một Material phía trên.
        (c) => Scaffold(body: TodayScreen(controller: c)),
        size: const Size(375, 2400),
      );
      final lessons = c.engine!.resolve(DateKey.today()).teachingLessons;
      final withTeacher = lessons
          .where((l) => (l.teacher ?? '').trim().isNotEmpty)
          .toList();
      expect(
        withTeacher,
        isNotEmpty,
        reason: 'dữ liệu mẫu phải có tiết ghi giáo viên',
      );
      for (final l in withTeacher) {
        expect(
          find.textContaining(l.teacher!.trim()),
          findsWidgets,
          reason: 'tiết ${l.periodIndex} thiếu tên giáo viên ở Trang chủ',
        );
      }
    },
  );

  testWidgetsOnSchoolDay(
    'Trang chủ: tên giáo viên nằm cùng dòng với giờ học của tiết đó',
    (tester) async {
      final c = await pumpScreen(
        tester,
        (c) => Scaffold(body: TodayScreen(controller: c)),
        size: const Size(375, 2400),
      );
      final first = c.engine!
          .resolve(DateKey.today())
          .teachingLessons
          .firstWhere((l) => (l.teacher ?? '').trim().isNotEmpty);
      // Một dòng duy nhất chứa cả giờ bắt đầu lẫn tên giáo viên.
      final start = first.slot!.start;
      final startText = '${start.hour}:${start.minute.toString().padLeft(2, '0')}';
      final line = find.byWidgetPredicate(
        (w) =>
            w is Text &&
            (w.data ?? '').contains(startText) &&
            (w.data ?? '').contains(first.teacher!.trim()),
      );
      expect(line, findsWidgets);
    },
  );
}
