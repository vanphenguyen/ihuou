// Test chống lỗi bố cục/tương phản quay lại (báo cáo QA L-01..L-16).
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/screens/settings_screen.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

const _subjectColors = [
  AppleColors.blueLight,
  AppleColors.indigoLight,
  AppleColors.tealLight,
  AppleColors.mintLight,
  AppleColors.greenLight,
  AppleColors.yellowLight,
  AppleColors.orangeLight,
  AppleColors.redLight,
  AppleColors.pinkLight,
  AppleColors.purpleLight,
  AppleColors.brownLight,
];

Iterable<(String, GlassTokens)> _allTokens() sync* {
  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      yield ('${spec.id}/${dark ? 'dark' : 'light'}', spec.tokens(dark: dark));
    }
  }
}

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    nunito.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await nunito.load();
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await loader.load();
  }
}

/// Dựng [home] với cỡ màn hình, cỡ chữ và ngôn ngữ cho trước.
Future<AppController> _pump(
  WidgetTester tester,
  Widget Function(AppController) home, {
  Size size = const Size(375, 667),
  double scale = 1,
  String lang = 'vi',
}) async {
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final c = (await tester.runAsync(() async {
    final c = await makeController();
    await c.setLanguage(lang);
    return c;
  }))!;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(ThemeCatalog.byId(null), dark: false),
      locale: Locale(lang),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home(c),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

/// Số dòng một đoạn chữ đang chiếm.
int _lines(WidgetTester tester, Finder f) {
  final p = tester.renderObject<RenderParagraph>(f);
  return p.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: p.text.toPlainText().length),
  ).map((b) => b.top.round()).toSet().length;
}

void main() {
  setUpAll(_loadFonts);

  test('L-01 icon môn trên ô nền pha màu đủ 3:1, mọi theme sáng/tối', () {
    for (final (name, t) in _allTokens()) {
      for (final c in _subjectColors) {
        final v = c.toARGB32();
        final ink = t.subjectTileInk(v);
        final fill = t.subjectFill(v);
        expect(contrastRatio(ink, fill), greaterThanOrEqualTo(3.0),
            reason: '$name: ${_hex(ink)} trên ${_hex(fill)}');
      }
    }
  });

  test('L-02 màu cảnh báo (icon khóa Sao lưu) đủ 3:1 trên thẻ và nền', () {
    for (final (name, t) in _allTokens()) {
      expect(contrastRatio(t.warning, t.card), greaterThanOrEqualTo(3.0),
          reason: name);
      expect(contrastRatio(t.warning, t.background), greaterThanOrEqualTo(3.0),
          reason: name);
    }
  });

  test('L-03 chữ lỗi (danger, errorText ô nhập) đủ 4,5:1', () {
    for (final spec in ThemeCatalog.all) {
      for (final dark in [false, true]) {
        final t = spec.tokens(dark: dark);
        final theme = buildAppTheme(spec, dark: dark);
        final err = theme.inputDecorationTheme.errorStyle!.color!;
        for (final bg in [t.card, t.background]) {
          expect(contrastRatio(t.danger, bg), greaterThanOrEqualTo(4.5),
              reason: '${spec.id} dark=$dark ${_hex(t.danger)}');
          expect(contrastRatio(err, bg), greaterThanOrEqualTo(4.5));
        }
        expect(theme.colorScheme.error, t.danger);
      }
    }
  });

  testWidgets('L-04 lưới tuần iPad ngang vừa hết, không cuộn ngang', (
    tester,
  ) async {
    await _pump(
      tester,
      (c) => HomeShell(controller: c, initialTab: 1),
      size: const Size(1366, 1024),
      lang: 'en',
    );
    if (find.text('Week').evaluate().isNotEmpty) {
      await tester.tap(find.text('Week'));
      await tester.pumpAndSettle();
    }
    final extra = tester
        .stateList<ScrollableState>(find.byType(Scrollable))
        .where((s) => s.position.axis == Axis.horizontal)
        .map((s) => s.position.maxScrollExtent)
        .fold<double>(0, (a, b) => a > b ? a : b);
    expect(extra, lessThan(1), reason: 'thừa ${extra.toStringAsFixed(0)}pt');
  });

  testWidgets('L-07 tiêu đề "Schedule" một dòng ở 375pt, chữ 2,0', (
    tester,
  ) async {
    await _pump(
      tester,
      (c) => HomeShell(controller: c, initialTab: 1),
      scale: 2,
      lang: 'en',
    );
    expect(_lines(tester, find.text('Schedule').first), 1);
  });

  testWidgets('L-16 nút "Homework" không bị tách đôi ở chữ 2,0', (
    tester,
  ) async {
    await _pump(
      tester,
      (c) => HomeShell(controller: c, initialTab: 2),
      scale: 2,
      lang: 'en',
    );
    for (final w in ['Homework', 'Schedule', 'Exams']) {
      final f = find.text(w);
      if (f.evaluate().isEmpty) continue;
      expect(_lines(tester, f.first), 1, reason: w);
    }
  });

  testWidgets('L-08 nút chuyển Ngày/Tuần cao đủ 44pt', (tester) async {
    await _pump(tester, (c) => HomeShell(controller: c, initialTab: 1));
    final ink = tester.getSize(
      find.ancestor(of: find.text('Ngày'), matching: find.byType(InkWell)),
    );
    expect(ink.height, greaterThanOrEqualTo(44));
  });

  testWidgets('L-09 ô ngày trong dải 7 ngày rộng đủ 44pt ở 375pt', (
    tester,
  ) async {
    await _pump(tester, (c) => HomeShell(controller: c));
    final ink = tester.getSize(
      find.ancestor(of: find.text('T3'), matching: find.byType(InkWell)).first,
    );
    expect(ink.width, greaterThanOrEqualTo(44));
  });

  test('L-10 Little Forest đổi linh vật chỉ bằng một cờ', () {
    expect(MascotArt.setFor('default'),
        MascotArt.forestArtReady ? MascotArt.forestSet : 'explorer');
    expect(MascotArt.setFor('bloom'), 'bloom');
    expect(MascotArt.setFor('không-có'), MascotArt.fallbackSet);
  });

  testWidgets('L-11 màn con iPad: tiêu đề thẳng lề nội dung (có nút Quay lại)',
      (tester) async {
    await _pump(
      tester,
      (c) => Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(controller: c),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
      size: const Size(1366, 1024),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final l10n = l10nOf(tester);
    final title = tester.getRect(find.text(l10n.settingsTitle)).left;
    final content = tester.getRect(find.byType(ListView).first).left + 16;
    expect((title - content).abs(), lessThan(24),
        reason: 'tiêu đề x=$title, nội dung x=$content');
    // Nút Quay lại vẫn bấm được và nằm sát trái tiêu đề.
    final back = tester.getRect(find.byType(BackButton));
    expect(back.right, lessThanOrEqualTo(title + 1));
    expect(back.width, greaterThanOrEqualTo(44));
  });

  testWidgets('L-14 trang chủ iPad ngang chia 2 cột', (tester) async {
    await _pump(
      tester,
      (c) => HomeShell(controller: c),
      size: const Size(1366, 1024),
    );
    final lists = find.byType(ListView).evaluate().length;
    expect(lists, greaterThanOrEqualTo(2));
  });
}
