// Tờ xuất tiếng Anh (giờ 12 giờ, 7 cột) không được gãy chữ giữa từ, và ô màu
// phải phủ kín chiều cao hàng.
//
// Lỗi gốc: cột đầu ghi "10:45 AM – 11:30 AM" trên một dòng nên các cột ngày
// còn quá hẹp, tên giáo viên thành "N.Dun / g", nhãn "Cancelled" thành
// "Cancel / led".
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/logic/export_table.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/widgets/export_sheet.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> _loadNunito() async {
  final loader = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _pumpSheet(
  WidgetTester tester, {
  required String lang,
  double textScale = 1,
  int dayCount = 7,
}) async {
  tester.view.physicalSize = const Size(900, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final c = await makeController(today: const DateKey(2026, 11, 23));
  await c.setLanguage(lang);
  final l10n = lookupAppLocalizations(Locale(lang));
  final fmt = Fmt(lang);
  const monday = DateKey(2026, 11, 23);
  final days = [for (var i = 0; i < dayCount; i++) monday.addDays(i)];
  final rows = buildExportRows(l10n, fmt, c.activeProfile!, c.engine!, days);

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
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: ExportSheet(
            width: 640,
            title: l10n.tabTimetable,
            subtitle: '10I',
            days: days,
            rows: rows,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Mọi từ trong mọi đoạn chữ của tờ phải nằm vừa trong bề ngang của đoạn đó.
/// Từ rộng hơn đoạn nghĩa là bị bẻ giữa từ.
List<String> _brokenWords(WidgetTester tester) {
  final broken = <String>[];
  final paragraphs = find.descendant(
    of: find.byType(ExportSheet),
    matching: find.byType(RichText),
  );
  for (final e in paragraphs.evaluate()) {
    final p = e.renderObject! as RenderParagraph;
    final span = p.text;
    for (final word in span.toPlainText().split(RegExp(r'[ \n\t]'))) {
      if (word.isEmpty) continue;
      final tp = TextPainter(
        text: TextSpan(text: word, style: span.style),
        textDirection: TextDirection.ltr,
        textScaler: p.textScaler,
      )..layout();
      // Sai số 0,25 px (làm tròn khi vẽ). Trước đây là 0,5 px, đúng bằng mức lấn
      // của từ "Cancelled" ở chữ x1,3 (0,496 px): máy Windows qua sát nút, còn
      // máy Mac của Codemagic trượt (55,9 > 55,4) và làm hỏng bước Check and test.
      // Lỗi gốc đã sửa ở `_fit` (thu nhỏ cả khoảng cách chữ), nên mức lấn thật
      // bây giờ là 0; 0,25 vẫn đủ chặt để test báo đỏ nếu bản sửa bị bỏ đi.
      if (tp.width > p.size.width + 0.25) {
        broken.add(
          '$word (${tp.width.toStringAsFixed(1)} > '
          '${p.size.width.toStringAsFixed(1)})',
        );
      }
    }
  }
  return broken;
}

void main() {
  setUpAll(() async {
    await _loadNunito();
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  for (final lang in const ['en', 'vi']) {
    for (final scale in const [1.0, 1.3]) {
      testWidgets('không gãy chữ giữa từ ($lang, chữ x$scale)', (tester) async {
        await _pumpSheet(tester, lang: lang, textScale: scale);
        expect(_brokenWords(tester), isEmpty);
      });
    }
  }

  testWidgets('bản tiếng Anh: cột đầu ghi giờ bắt đầu và kết thúc 2 dòng', (
    tester,
  ) async {
    await _pumpSheet(tester, lang: 'en');
    expect(find.textContaining('AM – '), findsNothing);
    expect(find.textContaining('PM – '), findsNothing);
  });

  testWidgets('các ô trong cùng một hàng cao bằng nhau', (tester) async {
    await _pumpSheet(tester, lang: 'en');
    final cells = find.byKey(const ValueKey('export-cell'));
    expect(cells, findsWidgets);
    // Gom ô theo vị trí dọc: cùng hàng thì cùng đỉnh, và phải cùng chiều cao.
    final heightsByTop = <int, Set<int>>{};
    for (final e in cells.evaluate()) {
      final box = e.renderObject! as RenderBox;
      final top = box.localToGlobal(Offset.zero).dy.round();
      heightsByTop.putIfAbsent(top, () => {}).add(box.size.height.round());
    }
    for (final entry in heightsByTop.entries) {
      expect(
        entry.value.length,
        1,
        reason: 'hàng ở y=${entry.key} có ô cao khác nhau: ${entry.value}',
      );
    }
  });
}
