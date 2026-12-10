// Đợt 2, mục 2.2b: hộp xác nhận kiểu iOS có nền BÁN TRONG SUỐT do Flutter tự vẽ
// (80% xám nhạt phủ lên nội dung phía sau). Màu nền thật của hộp vì vậy phụ
// thuộc những gì nằm sau nó, nên màu chữ nút "Hủy" (t.accent) và "Xóa"
// (t.danger) phải đo trên pixel thật của hộp, ở cả 6 bảng màu, với ba kiểu
// nội dung phía sau:
//  - trang trống (nền của theme);
//  - 25% bề mặt là mảng tối (màn có nhiều chữ đậm và nút màu): mức thực tế xấu;
//  - 100% mảng tối: cực đoan, chỉ in số để biết, không kiểm.
// Chữ cần >= 4,5:1.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

Future<Color> _sample(WidgetTester tester, GlobalKey key, Offset at) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  final data = (await tester.runAsync(() => image.toByteData()))!;
  final ratio = image.width / boundary.size.width;
  final x = (at.dx * ratio).round();
  final y = (at.dy * ratio).round();
  final i = (y * image.width + x) * 4;
  final c = Color.fromARGB(
    255,
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
  image.dispose();
  return c;
}

/// Trang nền gồm 20 dải ngang; cứ [every] dải thì một dải là mảng tối.
Widget _page(GlassTokens t, int every) => Scaffold(
  backgroundColor: t.background,
  body: Column(
    children: [
      for (var i = 0; i < 20; i++)
        Expanded(
          child: ColoredBox(
            color: i % every == 0 ? t.label : t.background,
            child: const SizedBox.expand(),
          ),
        ),
    ],
  ),
);

void main() {
  // (tên, cứ mấy dải thì một dải tối, có kiểm không)
  const scenes = [
    ('trang trống', 1000, true),
    ('25% mảng tối', 4, true),
    ('100% mảng tối (cực đoan)', 1, false),
  ];
  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      for (final (scene, every, checked) in scenes) {
        final name = '${spec.id}/${dark ? 'tối' : 'sáng'}, $scene';
        testWidgets('$name: chữ nút trên nền hộp iOS', (tester) async {
          final key = GlobalKey();
          final t = spec.tokens(dark: dark);
          late BuildContext ctx;
          await tester.pumpWidget(
            RepaintBoundary(
              key: key,
              child: MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: buildAppTheme(spec, dark: dark),
                home: Builder(
                  builder: (context) {
                    ctx = context;
                    return _page(t, every);
                  },
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          confirmAction(
            ctx,
            title: 'Xóa đợt?',
            message: 'Đợt này sẽ bị xóa.',
            confirmLabel: 'Xóa',
            cancelLabel: 'Hủy',
          );
          await tester.pumpAndSettle();

          // Nền hộp: điểm nằm trong lề trái của hộp, cạnh tiêu đề.
          final title = tester.getRect(find.text('Xóa đợt?'));
          final surface = await _sample(
            tester,
            key,
            Offset(title.left - 6, title.center.dy),
          );
          final accent = contrastRatio(t.accent, surface);
          final danger = contrastRatio(t.danger, surface);
          // Màu thật đang vẽ ở hai nút (đã qua chỉnh nếu có).
          Color? buttonColor(String label) =>
              DefaultTextStyle.of(tester.element(find.text(label))).style.color;
          final cancel = contrastRatio(buttonColor('Hủy') ?? t.accent, surface);
          final confirm = contrastRatio(
            buttonColor('Xóa') ?? t.danger,
            surface,
          );
          // ignore: avoid_print
          print(
            'DO $name: nền ${surface.toARGB32().toRadixString(16)} | '
            'Hủy ${cancel.toStringAsFixed(2)}:1 (gốc ${accent.toStringAsFixed(2)}) '
            '| Xóa ${confirm.toStringAsFixed(2)}:1 (gốc ${danger.toStringAsFixed(2)})',
          );
          if (!checked) return;
          expect(cancel, greaterThanOrEqualTo(4.5), reason: '$name: nút Hủy');
          expect(confirm, greaterThanOrEqualTo(4.5), reason: '$name: nút Xóa');
        }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
      }
    }
  }
}
