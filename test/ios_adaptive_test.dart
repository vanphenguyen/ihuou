// Đợt 2, mục 2.2: công tắc và hộp xác nhận vẽ theo kiểu iOS trên iPhone/iPad,
// và công tắc bật vẫn mang màu chủ đạo của theme (không phải xanh lá hệ thống).
//
// Lưu ý: `Switch.adaptive` của material_ui 1.11.1 KHÔNG tạo ra `CupertinoSwitch`.
// Nó là một `Switch` tự vẽ kiểu iOS, nên test đo pixel thật thay vì tìm widget.
// ignore_for_file: depend_on_referenced_packages
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoAlertDialog, CupertinoDialogAction;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/reminders_screen.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Lấy màu một điểm (toạ độ cục bộ) trong khung [key] đang vẽ.
Future<Color> _pixel(WidgetTester tester, GlobalKey key, Offset at) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(() => boundary.toImage()))!;
  final data = (await tester.runAsync(() => image.toByteData()))!;
  final i = ((at.dy.round() * image.width) + at.dx.round()) * 4;
  final c = Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
  image.dispose();
  return c;
}

/// Hai màu cùng một màu, sai số mỗi kênh không quá [tol] (làm tròn khi vẽ).
bool _same(Color a, Color b, {int tol = 3}) =>
    ((a.r - b.r) * 255).abs() <= tol &&
    ((a.g - b.g) * 255).abs() <= tol &&
    ((a.b - b.b) * 255).abs() <= tol;

Widget _switchOn(ThemeSpec spec, bool dark, GlobalKey key, GlobalKey box) {
  final theme = buildAppTheme(spec, dark: dark);
  final t = spec.tokens(dark: dark);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Scaffold(
      backgroundColor: t.background,
      body: Center(
        child: RepaintBoundary(
          key: key,
          child: Container(
            key: box,
            color: t.card,
            padding: const EdgeInsets.all(24),
            child: Switch.adaptive(value: true, onChanged: (_) {}),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('công tắc trên iOS', () {
    for (final spec in ThemeCatalog.all) {
      for (final dark in [false, true]) {
        final name = '${spec.id}/${dark ? 'tối' : 'sáng'}';
        testWidgets('$name: track bật là màu chủ đạo, đạt 3:1 trên nền thẻ', (
          tester,
        ) async {
          final key = GlobalKey();
          final box = GlobalKey();
          await tester.pumpWidget(_switchOn(spec, dark, key, box));
          await tester.pumpAndSettle();
          final t = spec.tokens(dark: dark);

          // Điểm nằm ở nửa trái của track, nơi nút tròn không che khi đang bật.
          final origin = tester.getTopLeft(find.byKey(key));
          final sw = tester.getRect(find.byType(Switch));
          final at = sw.center - origin - const Offset(14, 0);
          final track = await _pixel(tester, key, at);

          expect(
            _same(track, t.accent),
            isTrue,
            reason: '$name: track bật $track, mong đợi ${t.accent}',
          );
          expect(
            contrastRatio(track, t.card),
            greaterThanOrEqualTo(3),
            reason: '$name: track bật so với nền thẻ',
          );
        }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
      }
    }

    // Kích thước vùng chạm của hai kiểu giống nhau (cùng 60x48), nên không so
    // kích thước mà so ảnh vẽ ra: nếu `.adaptive` không có tác dụng thì hai
    // ảnh trùng từng byte.
    testWidgets('iOS và Android vẽ công tắc khác nhau (đang vẽ kiểu iOS)', (
      tester,
    ) async {
      final spec = ThemeCatalog.byId(null);
      Future<List<int>> paintedOn(TargetPlatform p) async {
        debugDefaultTargetPlatformOverride = p;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final key = GlobalKey();
        await tester.pumpWidget(_switchOn(spec, false, key, GlobalKey()));
        await tester.pumpAndSettle();
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(key),
        );
        final image = (await tester.runAsync(() => boundary.toImage()))!;
        final data = (await tester.runAsync(() => image.toByteData()))!;
        final bytes = data.buffer.asUint8List().toList();
        image.dispose();
        return bytes;
      }

      final ios = await paintedOn(TargetPlatform.iOS);
      final android = await paintedOn(TargetPlatform.android);
      expect(ios.length, android.length);
      expect(ios, isNot(android), reason: 'hai nền tảng vẽ giống hệt nhau');
    });

    testWidgets('chạm công tắc ở màn Nhắc nhở thì đổi trạng thái', (
      tester,
    ) async {
      await pumpScreen(tester, (c) => RemindersScreen(controller: c));
      final first = find.byType(Switch).first;
      final before = tester.widget<Switch>(first).value;
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, !before);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  });

  group('hộp xác nhận (confirmAction)', () {
    /// Mở hộp xác nhận thật của app và lưu câu trả lời vào [result].
    Future<void> open(
      WidgetTester tester,
      List<bool> result, {
      bool destructive = true,
    }) async {
      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async => result.add(
                    await confirmAction(
                      context,
                      title: 'Xóa đợt?',
                      message: 'Đợt này sẽ bị xóa.',
                      confirmLabel: 'Xóa',
                      cancelLabel: 'Hủy',
                      destructive: destructive,
                    ),
                  ),
                  child: const Text('Mở'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở'));
      await tester.pumpAndSettle();
    }

    testWidgets('iOS: hộp kiểu iOS, có nút Hủy bên trái, Hủy trả false', (
      tester,
    ) async {
      final result = <bool>[];
      await open(tester, result);
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      expect(find.byType(CupertinoDialogAction), findsNWidgets(2));
      // Hai nút xếp ngang, Hủy ở bên trái (BRD 7.11: luôn có nút Hủy).
      final cancel = tester.getCenter(find.text('Hủy'));
      final confirm = tester.getCenter(find.text('Xóa'));
      expect(cancel.dx, lessThan(confirm.dx));

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(result, [false]);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('iOS: chọn Xóa trả true', (tester) async {
      final result = <bool>[];
      await open(tester, result);
      await tester.tap(find.text('Xóa'));
      await tester.pumpAndSettle();
      expect(result, [true]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('iOS: chạm ra ngoài hộp = Hủy (trả false, không kẹt)', (
      tester,
    ) async {
      final result = <bool>[];
      await open(tester, result);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(result, [false]);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('iOS: nút xóa dùng t.danger, nút Hủy dùng màu chủ đạo', (
      tester,
    ) async {
      final result = <bool>[];
      await open(tester, result);
      final t = tester.element(find.byType(CupertinoAlertDialog)).glass;
      Color? colorOf(String label) {
        final text = tester.widget<Text>(find.text(label));
        final style = DefaultTextStyle.of(tester.element(find.text(label)))
            .style
            .merge(text.style);
        return style.color;
      }

      // Màu nút được chỉnh đậm thêm cho đạt 4,5:1 trên nền XẤU NHẤT của hộp iOS
      // (nền bán trong suốt), nên không còn đúng bằng t.danger / t.accent. Cần
      // bảo đảm hai điều: vẫn là sắc của theme (không phải đỏ hệ thống của iOS),
      // và đạt 4,5:1 trên nền xấu nhất (xem test/ios_dialog_contrast_test.dart
      // cho phép đo trên pixel thật).
      final floor = t.isDark
          ? const Color(0xFF404040)
          : const Color(0xFFC2C2C2);
      final del = colorOf('Xóa')!;
      final cancel = colorOf('Hủy')!;
      expect(contrastRatio(del, floor), greaterThanOrEqualTo(4.5));
      expect(contrastRatio(cancel, floor), greaterThanOrEqualTo(4.5));
      // Không đậm quá tay: chỉ chỉnh khi cần, nên không tối hơn màu gốc quá
      // một nửa độ sáng, và nút xóa vẫn là sắc đỏ (kênh đỏ trội nhất).
      expect(del.r, greaterThan(del.g));
      expect(del.r, greaterThan(del.b));
      expect(
        contrastRatio(del, t.danger),
        lessThan(2),
        reason: 'nút xóa lệch quá xa màu t.danger của theme',
      );
      expect(
        contrastRatio(cancel, t.accent),
        lessThan(2),
        reason: 'nút Hủy lệch quá xa màu chủ đạo của theme',
      );
      // Nút xóa không phải nút mặc định (chữ đậm) khi đang xóa (HIG, Alerts).
      final actions = tester.widgetList<CupertinoDialogAction>(
        find.byType(CupertinoDialogAction),
      );
      expect(actions.first.isDefaultAction, isTrue, reason: 'Hủy là mặc định');
      expect(actions.last.isDefaultAction, isFalse);
      expect(actions.last.isDestructiveAction, isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('Android: vẫn là hộp Material như cũ, Hủy trả false', (
      tester,
    ) async {
      final result = <bool>[];
      await open(tester, result);
      expect(find.byType(CupertinoAlertDialog), findsNothing);
      expect(find.bySubtype<AlertDialog>(), findsOneWidget);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(result, [false]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });
}
