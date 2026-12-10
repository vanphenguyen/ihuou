// Đợt 2, mục 2.2c: bỏ gợn sóng InkSparkle thì chạm vẫn phải có phản hồi nhìn thấy.
// Phản hồi là lớp màu nhẹ (highlightColor) phủ lên dòng đang nhấn giữ. Test đo
// pixel thật của dòng trước và trong lúc nhấn giữ, ở cả 6 bảng màu, và đo luôn
// chữ trên lớp phủ đó còn đọc được (>= 4,5:1).
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(ThemeSpec spec, bool dark, GlobalKey key) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: buildAppTheme(spec, dark: dark),
  home: Scaffold(
    backgroundColor: spec.tokens(dark: dark).background,
    body: Center(
      child: RepaintBoundary(
        key: key,
        child: SizedBox(
          width: 320,
          child: RowGroup(
            children: [AppRow(title: 'Dòng thử', onTap: () {})],
          ),
        ),
      ),
    ),
  ),
);

/// Màu một điểm (toạ độ cục bộ của khung [key]), ảnh vẽ ở tỉ lệ 1:1.
Future<Color> _pixel(WidgetTester tester, GlobalKey key, Offset at) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  final data = (await tester.runAsync(() => image.toByteData()))!;
  final i = (at.dy.round() * image.width + at.dx.round()) * 4;
  final c = Color.fromARGB(
    255,
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
  image.dispose();
  return c;
}

void main() {
  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      final name = '${spec.id}/${dark ? 'tối' : 'sáng'}';
      testWidgets('$name: nhấn giữ một dòng thì nền đổi, chữ vẫn đọc được', (
        tester,
      ) async {
        final key = GlobalKey();
        final t = spec.tokens(dark: dark);
        await tester.pumpWidget(_app(spec, dark, key));
        await tester.pumpAndSettle();

        final origin = tester.getTopLeft(find.byKey(key));
        final row = tester.getRect(find.byType(AppRow));
        // Điểm sát mép trái dòng, ở giữa chiều cao: nền dòng, không dính chữ.
        final at = Offset(row.left - origin.dx + 6, row.center.dy - origin.dy);
        final resting = await _pixel(tester, key, at);

        final gesture = await tester.startGesture(row.center);
        // Lớp phủ nhấn giữ hiện dần bằng animation. Khung hình đầu tiên chỉ
        // khởi động animation (độ đậm 0), nên phải bơm thêm một khung nữa.
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pump(const Duration(milliseconds: 300));
        final pressed = await _pixel(tester, key, at);
        await gesture.up();
        await tester.pumpAndSettle();
        final released = await _pixel(tester, key, at);

        int diff(Color a, Color b) => [
          ((a.r - b.r) * 255).abs(),
          ((a.g - b.g) * 255).abs(),
          ((a.b - b.b) * 255).abs(),
        ].reduce((x, y) => x > y ? x : y).round();

        // ignore: avoid_print
        print(
          'DO $name: nghỉ $resting, nhấn $pressed '
          '(lệch ${diff(resting, pressed)}/255), '
          'chữ ${contrastRatio(t.label, pressed).toStringAsFixed(2)}:1',
        );
        expect(
          diff(resting, pressed),
          greaterThanOrEqualTo(4),
          reason:
              '$name: nhấn giữ không đổi màu, người dùng không thấy phản hồi',
        );
        expect(diff(resting, released), lessThanOrEqualTo(1), reason: 'thả ra');
        expect(
          contrastRatio(t.label, pressed),
          greaterThanOrEqualTo(4.5),
          reason: '$name: chữ chính trên nền đang nhấn',
        );
        expect(
          contrastRatio(t.secondaryLabel, pressed),
          greaterThanOrEqualTo(4.5),
          reason: '$name: chữ phụ trên nền đang nhấn',
        );
      });
    }
  }
}
