// Khóa cơ chế cố định ngày của harness (mục 10): test dùng
// `testWidgetsOnSchoolDay` phải luôn thấy "hôm nay" là thứ Hai 23/11/2026,
// dù máy chạy test vào thứ mấy. Nếu cơ chế này hỏng, F-07 và F-12 sẽ lại phụ
// thuộc ngày chạy mà không ai biết.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/exceptions_screen.dart';

import 'support/harness.dart';

void main() {
  test('schoolDayNow là thứ Hai', () {
    expect(schoolDayNow.weekday, DateTime.monday);
    expect(DateKey.fromDateTime(schoolDayNow), const DateKey(2026, 11, 23));
  });

  testWidgetsOnSchoolDay('hôm nay bị cố định vào thứ Hai 23/11/2026', (
    tester,
  ) async {
    expect(DateKey.today(), const DateKey(2026, 11, 23));
    expect(DateKey.today().weekday, DateTime.monday);
  });

  testWidgetsOnSchoolDay('dữ liệu mẫu của pumpScreen dựng theo ngày cố định', (
    tester,
  ) async {
    final c = await pumpScreen(tester, (c) => ExceptionsScreen(controller: c));
    // Bài tập mẫu hw-1 hạn là "ngày mai" so với ngày dựng dữ liệu.
    final hw = c.activeProfile!.homework.firstWhere((h) => h.id == 'hw-1');
    expect(hw.due, const DateKey(2026, 11, 24));
    // Thứ Hai có tiết sáng tiết 1 trong dữ liệu mẫu.
    expect(
      c.activeProfile!.lessons.any(
        (l) => l.weekday == DateTime.monday && l.periodIndex == 1,
      ),
      isTrue,
    );
  });
}
