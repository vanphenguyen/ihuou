// Mục 1.5: app đáp ứng hai cài đặt Trợ năng của iOS.
// - "Tăng độ tương phản": viền và đường kẻ đậm lên (>= 3:1 so với nền thẻ),
//   chữ phụ dùng màu chữ chính.
// - "Giảm chuyển động": tắt chuyển theme mượt. (Hiệu ứng chạm gợn sóng InkSparkle
//   đã bỏ hẳn ở Đợt 2, mục 2.2c, nên không còn phụ thuộc cài đặt này.)
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Iterable<(String, ThemeSpec, bool)> _all() sync* {
  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      yield ('${spec.id}/${dark ? 'tối' : 'sáng'}', spec, dark);
    }
  }
}

void main() {
  group('Tăng độ tương phản: đo bằng contrastRatio', () {
    test('thường: viền thẻ yếu (ghi lại số đo để so sánh)', () {
      for (final (name, spec, dark) in _all()) {
        final t = spec.tokens(dark: dark);
        final r = contrastRatio(t.separator, t.card);
        // ignore: avoid_print
        print('DO thường $name: viền/thẻ ${r.toStringAsFixed(2)}:1');
        // Pixel Pop cố ý có viền đậm màu chữ chính ngay ở chế độ thường.
        if (spec.shape.isBlock) {
          expect(r, greaterThanOrEqualTo(3), reason: '$name viền đậm sẵn');
          continue;
        }
        expect(r, lessThan(3), reason: '$name vốn dưới 3:1 (đúng như review)');
      }
    });

    test(
      'bật: separator và glassBorder >= 3:1 so với thẻ VÀ nền, cả 6 bảng màu',
      () {
        for (final (name, spec, dark) in _all()) {
          final t = spec.tokens(dark: dark, highContrast: true);
          final onCard = contrastRatio(t.separator, t.card);
          final onBg = contrastRatio(t.separator, t.background);
          // ignore: avoid_print
          print(
            'DO cao $name: viền/thẻ ${onCard.toStringAsFixed(2)}:1, '
            'viền/nền ${onBg.toStringAsFixed(2)}:1',
          );
          expect(
            onCard,
            greaterThanOrEqualTo(3),
            reason: '$name: separator/thẻ',
          );
          expect(onBg, greaterThanOrEqualTo(3), reason: '$name: separator/nền');
          expect(t.glassBorder, t.separator, reason: '$name: glassBorder');
          expect(
            contrastRatio(t.glassBorder, t.card),
            greaterThanOrEqualTo(3),
            reason: '$name: glassBorder/thẻ',
          );
          // Chữ phụ đổi sang chữ chính, nên đạt ít nhất 4,5:1 như chữ chính.
          expect(t.secondaryLabel, t.label);
          expect(t.tertiaryLabel, t.label);
          expect(
            contrastRatio(t.secondaryLabel, t.card),
            greaterThanOrEqualTo(4.5),
          );
        }
      },
    );

    test('bật: chỉ đổi viền và chữ phụ, các màu khác của theme giữ nguyên', () {
      for (final (name, spec, dark) in _all()) {
        final a = spec.tokens(dark: dark);
        final b = spec.tokens(dark: dark, highContrast: true);
        expect(b.accent, a.accent, reason: name);
        expect(b.card, a.card, reason: name);
        expect(b.background, a.background, reason: name);
        expect(b.label, a.label, reason: name);
        expect(b.danger, a.danger, reason: name);
        expect(b.warning, a.warning, reason: name);
        expect(b.highlight, a.highlight, reason: name);
      }
    });
  });

  group('trong app thật', () {
    Future<BuildContext> pumpApp(
      WidgetTester tester, {
      bool highContrast = false,
      bool disableAnimations = false,
      bool reduceMotion = false,
    }) async {
      tester.view.physicalSize = const Size(375, 667) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(
            highContrast: highContrast,
            disableAnimations: disableAnimations,
            reduceMotion: reduceMotion,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final c = await makeController();
      await tester.pumpWidget(IHuouApp(controller: c));
      await tester.pumpAndSettle();
      return tester.element(find.byType(Scaffold).first);
    }

    testWidgets(
      'mặc định: viền như cũ, có chuyển theme mượt, chạm không gợn sóng',
      (tester) async {
        final ctx = await pumpApp(tester);
        final spec = ThemeCatalog.byId(null);
        expect(ctx.glass.separator, spec.tokens(dark: false).separator);
        expect(
          tester
              .widget<MaterialApp>(find.byType(MaterialApp))
              .themeAnimationDuration,
          kThemeAnimationDuration,
        );
        // Đợt 2 (mục 2.2c): không còn gợn sóng kiểu Android ở bất kỳ chế độ nào.
        // Phản hồi khi chạm là lớp màu nhẹ (highlightColor), không phải gợn sóng.
        expect(Theme.of(ctx).splashFactory, NoSplash.splashFactory);
        expect(Theme.of(ctx).highlightColor.a, greaterThan(0));
      },
    );

    testWidgets('bật Tăng độ tương phản: viền đậm >= 3:1 so với thẻ', (
      tester,
    ) async {
      final ctx = await pumpApp(tester, highContrast: true);
      final t = ctx.glass;
      expect(contrastRatio(t.separator, t.card), greaterThanOrEqualTo(3));
      expect(t.secondaryLabel, t.label);
    });

    // iOS "Giảm chuyển động" bật cờ reduceMotion, KHÔNG bật disableAnimations
    // (cờ đó là "Remove animations" của Android). Phải đáp ứng cả hai.
    testWidgets('iOS Giảm chuyển động (cờ reduceMotion): cũng tắt hiệu ứng', (
      tester,
    ) async {
      final ctx = await pumpApp(tester, reduceMotion: true);
      expect(
        tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .themeAnimationDuration,
        Duration.zero,
      );
      expect(Theme.of(ctx).splashFactory, NoSplash.splashFactory);
    });

    testWidgets('bật Giảm chuyển động: tắt chuyển theme và InkSparkle', (
      tester,
    ) async {
      final ctx = await pumpApp(tester, disableAnimations: true);
      expect(
        tester
            .widget<MaterialApp>(find.byType(MaterialApp))
            .themeAnimationDuration,
        Duration.zero,
      );
      expect(Theme.of(ctx).splashFactory, NoSplash.splashFactory);
    });
  });
}
