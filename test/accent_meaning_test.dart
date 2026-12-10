// Đợt 2, mục 2.1: màu nhấn (t.accent) chỉ dành cho thứ bấm được.
// Dòng trạng thái "Đang học: ..." ở thẻ Trang chủ không bấm được, nên dùng
// màu chữ chính, và phải đọc được (>= 4,5:1) trên nền thẻ ở cả 6 bảng màu.
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/today_screen.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgets(
    'dòng "Đang học" ở thẻ Trang chủ dùng màu chữ, không dùng màu nhấn',
    (tester) async {
      await withClock(Clock.fixed(DateTime(2026, 11, 23, 10, 0)), () async {
        await pumpScreen(
          tester,
          (c) => Scaffold(body: TodayScreen(controller: c)),
          size: const Size(375, 2400),
        );
        final l = l10nOf(tester);
        final line = find.text(l.homeNowUntil('Toán', '10:40'));
        expect(line, findsOneWidget);
        final t = tester.element(line).glass;
        final color = tester.widget<Text>(line).style!.color;
        expect(color, t.label, reason: 'dòng trạng thái không bấm được');
        expect(color, isNot(t.accent));
      });
    },
  );

  test('chữ trạng thái (t.label) đạt 4,5:1 trên nền thẻ, 6 bảng màu', () {
    for (final spec in ThemeCatalog.all) {
      for (final dark in [false, true]) {
        final t = spec.tokens(dark: dark);
        final r = contrastRatio(t.label, t.card);
        expect(
          r,
          greaterThanOrEqualTo(4.5),
          reason:
              '${spec.id}/${dark ? 'tối' : 'sáng'}: ${r.toStringAsFixed(2)}',
        );
      }
    }
  });
}
