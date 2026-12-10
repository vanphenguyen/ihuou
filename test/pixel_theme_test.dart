// Theme Pixel Pop (BR-20, BR-12, bản 1.15).
//
// Khóa các điểm: theme có trong danh sách và chọn được; mã lạ về mặc định;
// ba theme cũ giữ đúng token hình dạng cũ; độ tương phản Sáng và Tối; màu chữ
// trên ô màu môn; bản xuất PNG và PDF dựng được, không có ảnh đại diện, luôn
// dùng bảng màu Sáng; chữ cỡ 2,0 không tràn.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/logic/export_table.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/export_screen.dart';
import 'package:ihuou/screens/theme_picker_screen.dart';
import 'package:ihuou/services/export_pdf.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:ihuou/widgets/export_sheet.dart';
import 'package:ihuou/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

import 'avatar_test.dart' show fakePng;
import 'support/harness.dart';

const _old = ['default', 'bloom', 'explorer'];

pw.Font _font(String file) => pw.Font.ttf(
  ByteData.view(File('assets/fonts/$file').readAsBytesSync().buffer),
);

/// Chờ một việc ghi dữ liệu chạy trong vùng thời gian giả của testWidgets.
Future<T> _settle<T>(WidgetTester tester, Future<T> work) async {
  var finished = false;
  final done = work.whenComplete(() => finished = true);
  for (var i = 0; i < 200 && !finished; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  return done;
}

/// Dựng [home] với theme pixel, máy ở chế độ [dark], chữ cỡ [scale].
Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  bool dark = false,
  double scale = 1,
  Size size = const Size(375, 667),
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final spec = ThemeCatalog.byId(ThemeCatalog.pixelId);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(spec, dark: false),
      darkTheme: buildAppTheme(spec, dark: true),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('vi'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

Future<AppController> _pixelController(WidgetTester tester) async {
  final c = await makeController(today: DateKey.today());
  await _settle(tester, c.setTheme(ThemeCatalog.pixelId));
  return c;
}

void main() {
  group('danh sách theme', () {
    test('pixel ở CUỐI danh sách, chọn được, nhóm playful', () {
      expect(ThemeCatalog.all.last.id, 'pixel');
      expect(ThemeCatalog.all.map((t) => t.id).take(3), _old);
      final spec = ThemeCatalog.byId('pixel');
      expect(spec.id, 'pixel');
      expect(spec.group, ThemeGroup.playful);
      expect(ThemeCatalog.resolveId('pixel'), 'pixel');
      // Theme mặc định của app không đổi.
      expect(ThemeCatalog.defaultId, 'default');
      expect(ThemeCatalog.byId(null).id, 'default');
    });

    test('mã theme lạ (kể cả na ná pixel) về theme mặc định', () {
      for (final id in ['pixel2', 'Pixel', 'pixel-pop', 'neo', '???', '']) {
        expect(ThemeCatalog.byId(id).id, 'default', reason: id);
      }
      // legacyIds không bị sửa: không mã cũ nào trỏ sang pixel.
      expect(ThemeCatalog.legacyIds.values, isNot(contains('pixel')));
    });

    test('linh vật của pixel là bộ ảnh có thật, đủ 7 tư thế', () {
      final set = MascotArt.setFor('pixel');
      for (final pose in MascotPose.values) {
        expect(File(MascotArt.path(set, pose)).existsSync(), isTrue);
      }
    });
  });

  group('ba theme cũ giữ đúng token hình dạng cũ', () {
    for (final id in _old) {
      for (final dark in [false, true]) {
        test('$id ${dark ? 'tối' : 'sáng'}', () {
          final spec = ThemeCatalog.byId(id);
          expect(spec.shape, same(ThemeShape.rounded));
          final t = spec.tokens(dark: dark);
          final s = t.shape;
          expect(s.radiusScale, 1);
          expect(s.borderWidth, 1);
          expect(s.strongBorderWidth, isNull);
          expect(s.shadowOffset, 0);
          expect(s.labelFont, isNull);
          expect(s.dotGrid, isFalse);
          expect(s.solidSubjects, isFalse);
          expect(t.grid, isNull);
          expect(t.square, isFalse);
          expect(t.blockShadow, isNull);
          expect(t.clip, Clip.antiAlias);
          expect(t.r(Radii.card), Radii.card);
          expect(t.blockFill, t.accent);
          expect(t.onBlockFill, t.onAccent);
          expect(t.selectFill, t.accent);
          final side = BorderSide(color: t.separator);
          expect(t.thin(), side);
          expect(
            t.box(Radii.card, side: side, raised: true),
            RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(Radii.card),
              side: side,
            ),
          );
          expect(t.pill(side: side, raised: true), StadiumBorder(side: side));
          expect(t.circle(side: side), CircleBorder(side: side));
          expect(t.caps('Buổi sáng'), 'Buổi sáng');
          expect(t.capsSemantics('Buổi sáng'), isNull);
          const style = TextStyle(fontSize: 15);
          expect(t.pixelLabel(style), same(style));
          // Bản in của theme cũ: không bật kiểu khối.
          final ink = exportInkFor(id);
          expect(ink.block, isFalse);
          expect(ink.paper, isNull);
        });
      }
    }
  });

  group('độ tương phản của pixel', () {
    for (final dark in [false, true]) {
      final mode = dark ? 'tối' : 'sáng';
      test('$mode: chữ >= 4,5:1, viền và icon >= 3:1', () {
        final spec = ThemeCatalog.byId('pixel');
        final p = dark ? spec.dark : spec.light;
        final t = spec.tokens(dark: dark);
        void need(Color a, Color b, double min, String what) => expect(
          contrastRatio(a, b),
          greaterThanOrEqualTo(min),
          reason: '$mode $what',
        );
        for (final bg in [p.bg, p.surface]) {
          need(p.text, bg, 4.5, 'chữ chính');
          need(p.text2, bg, 4.5, 'chữ phụ');
          // primary hay dùng làm MÀU CHỮ (link "Xem tuần", tab đang chọn).
          need(p.primary, bg, 4.5, 'primary làm chữ');
          need(p.line, bg, 3, 'viền và bóng');
        }
        need(p.onPrimary, p.primary, 4.5, 'chữ trên nút primary');
        need(p.onAccent, p.accent, 4.5, 'chữ trên khối nhấn');
        need(t.onBlockFill, t.blockFill, 4.5, 'chữ trên khối vàng');
        need(t.onSelectFill, t.selectFill, 4.5, 'chữ trên khối hồng');
        need(t.onBlockFill, t.shape.fillNow!, 4.5, 'chữ trên khối xanh lá');
        // Chấm lưới chỉ trang trí: phải rất nhạt so với nền.
        expect(contrastRatio(t.grid!, t.background), lessThan(1.3));
        // Vàng KHÔNG được dùng làm chữ trên nền kem: chứng minh lý do chọn mực.
        if (!dark) expect(contrastRatio(p.accent, p.bg), lessThan(3));
      });

      test('$mode: Tăng độ tương phản vẫn chạy', () {
        final t = ThemeCatalog.byId('pixel')
            .tokens(dark: dark, highContrast: true);
        expect(contrastRatio(t.separator, t.card), greaterThanOrEqualTo(3));
        expect(
          contrastRatio(t.separator, t.background),
          greaterThanOrEqualTo(3),
        );
        expect(t.secondaryLabel, t.label);
        expect(t.shape, same(ThemeShape.pixel));
      });
    }
  });

  group('màu chữ trên ô màu môn (inkOnColor)', () {
    test('mọi màu nền đều cho chữ >= 4,5:1', () {
      for (var r = 0; r <= 255; r += 51) {
        for (var g = 0; g <= 255; g += 51) {
          for (var b = 0; b <= 255; b += 51) {
            final bg = Color.fromARGB(255, r, g, b);
            expect(
              contrastRatio(inkOnColor(bg), bg),
              greaterThanOrEqualTo(4.5),
              reason: bg.toString(),
            );
          }
        }
      }
    });

    test('nền sáng chọn mực đen, nền tối chọn trắng', () {
      expect(inkOnColor(const Color(0xFFFFD23F)), const Color(0xFF111111));
      expect(inkOnColor(const Color(0xFF1D4ED8)), const Color(0xFFFFFFFF));
      // Màu có kênh trong suốt vẫn đo như màu đặc (màu môn đã lưu là ARGB).
      expect(inkOnColor(const Color(0x40FFD23F)), const Color(0xFF111111));
    });
  });

  group('bản xuất của pixel', () {
    test('màu bản in lấy bảng Sáng, bật kiểu khối', () {
      final spec = ThemeCatalog.byId('pixel');
      final ink = exportInkFor('pixel');
      expect(ink.block, isTrue);
      expect(ink.paper, spec.light.bg);
      expect(ink.paper, isNot(spec.dark.bg));
      expect(contrastRatio(ink.accent, ink.paper!), greaterThanOrEqualTo(4.5));
      expect(
        contrastRatio(ink.onPartFill!, ink.partFill!),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('PDF kiểu khối dựng được, có phông pixel đủ dấu', () async {
      final ink = exportInkFor('pixel');
      final bytes = await buildTimetablePdf(
        base: _font('Nunito-400.ttf'),
        bold: _font('Nunito-700.ttf'),
        title: 'Thời khóa biểu',
        subtitle: '10I · Tuần 23/11 – 29/11',
        periodHeader: 'Tiết',
        dayHeads: const ['T2', 'T3'],
        rows: const [
          ExportRow(label: 'Buổi sáng', cells: [], isPartHeader: true),
          ExportRow(
            label: 'Tiết 1\n7:15\n8:00',
            cells: [
              ExportCell(subject: 'Toán', colorValue: 0xFF0088FF),
              ExportCell(subject: 'Lý', marker: 'Nghỉ', cancelled: true),
            ],
          ),
        ],
        accentArgb: ink.accent.toARGB32(),
        onAccentArgb: ink.onAccent.toARGB32(),
        landscape: false,
        block: true,
        partFillArgb: ink.partFill!.toARGB32(),
        onPartFillArgb: ink.onPartFill!.toARGB32(),
        paperArgb: ink.paper!.toARGB32(),
        labelFont: _font('Tiny5-Regular.ttf'),
        cornerImage: File(
          MascotArt.path(MascotArt.setFor('pixel'), MascotPose.backpack),
        ).readAsBytesSync(),
      );
      expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    });

    for (final dark in [false, true]) {
      testWidgets('tờ ảnh: máy ${dark ? 'Tối' : 'Sáng'} vẫn dùng bảng Sáng, '
          'không có ảnh đại diện', (tester) async {
        final c = await _pixelController(tester);
        expect(
          await _settle(
            tester,
            c.setAvatar(c.activeProfile!.id, fakePng(), AvatarShape.square),
          ),
          isTrue,
        );
        await _pump(
          tester,
          ExportScreen(controller: c),
          dark: dark,
          size: const Size(430, 2400),
        );
        final sheet = find.byType(ExportSheet);
        expect(sheet, findsOneWidget);
        final t = Theme.of(tester.element(sheet)).extension<GlassTokens>()!;
        expect(t.themeId, 'pixel');
        expect(t.isDark, isFalse);
        expect(t.background, ThemeCatalog.byId('pixel').light.bg);
        for (final type in [AvatarView, ProfileAvatar]) {
          expect(
            find.descendant(of: sheet, matching: find.byType(type)),
            findsNothing,
          );
        }
      });
    }
  });

  group('chữ cỡ 2,0 không tràn (pixel)', () {
    for (final dark in [false, true]) {
      testWidgets('Xuất và in, ${dark ? 'tối' : 'sáng'}', (tester) async {
        final c = await _pixelController(tester);
        await _pump(tester, ExportScreen(controller: c), dark: dark, scale: 2);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Chọn theme, ${dark ? 'tối' : 'sáng'}', (tester) async {
        final c = await _pixelController(tester);
        await _pump(
          tester,
          ThemePickerScreen(controller: c),
          dark: dark,
          scale: 2,
        );
        expect(tester.takeException(), isNull);
        // Thẻ Pixel Pop là thẻ thứ 4: chữ to thì nằm dưới màn hình, ListView
        // chưa dựng. Cuộn tới rồi mới kiểm.
        await tester.scrollUntilVisible(
          find.text('Pixel Pop'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        expect(find.text('Pixel Pop'), findsWidgets);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
