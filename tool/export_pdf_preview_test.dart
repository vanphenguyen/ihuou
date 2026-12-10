// Dựng PDF thời khóa biểu thật (tuần và ngày) ra D:\WORK\AI\tools\tmp\export-preview\ để xem.
//   flutter test tool/export_pdf_preview_test.dart
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/logic/export_table.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/services/export_pdf.dart';
import 'package:ihuou/style/mascot.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pdf/widgets.dart' as pw;

const _out = 'D:/WORK/AI/tools/tmp/export-preview';

pw.Font _font(String f) => pw.Font.ttf(
  ByteData.view(File('assets/fonts/$f').readAsBytesSync().buffer),
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('vi');
    await initializeDateFormatting('en');
  });

  for (final theme in const ['bloom', 'pixel']) {
    for (final lang in const ['vi', 'en']) {
      for (final week in const [true, false]) {
        test('pdf $theme $lang ${week ? 'tuan' : 'ngay'}', () async {
          const monday = DateKey(2026, 11, 23);
          final profile = SampleData.profile(today: monday);
          final engine = ScheduleEngine(profile);
          final l10n = lookupAppLocalizations(Locale(lang));
          final fmt = Fmt(lang);
          final days = week
              ? [for (var i = 0; i < 7; i++) monday.addDays(i)]
              : [monday];
          final rows = buildExportRows(l10n, fmt, profile, engine, days);
          final ink = exportInkFor(theme);
          // Kiểu khối: phông pixel và linh vật góc tờ, như màn Xuất và in.
          final corner = File(
            MascotArt.path(MascotArt.setFor(theme), MascotPose.backpack),
          );
          final bytes = await buildTimetablePdf(
            base: _font('Nunito-400.ttf'),
            bold: _font('Nunito-700.ttf'),
            title: l10n.tabTimetable,
            subtitle: '10I',
            periodHeader: l10n.lessonPeriod,
            dayHeads: [
              for (final d in days)
                exportDayHead(l10n, fmt, d, single: days.length == 1),
            ],
            rows: rows,
            accentArgb: ink.accent.toARGB32(),
            onAccentArgb: ink.onAccent.toARGB32(),
            landscape: week,
            block: ink.block,
            partFillArgb: ink.partFill?.toARGB32(),
            onPartFillArgb: ink.onPartFill?.toARGB32(),
            paperArgb: ink.paper?.toARGB32(),
            labelFont: ink.block ? _font('Tiny5-Regular.ttf') : null,
            cornerImage: ink.block && corner.existsSync()
                ? corner.readAsBytesSync()
                : null,
          );
          Directory(_out).createSync(recursive: true);
          // Theme bloom giữ tên file cũ để so với bản gốc.
          final prefix = theme == 'bloom' ? 'pdf' : 'pdf-$theme';
          File('$_out/$prefix-$lang-${week ? 'tuan' : 'ngay'}.pdf')
              .writeAsBytesSync(bytes);
        });
      }
    }
  }
}
