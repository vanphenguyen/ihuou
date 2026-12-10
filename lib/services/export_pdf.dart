import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../logic/export_table.dart';
import '../style/tokens.dart' show inkOnColor;

/// Dựng file PDF thời khóa biểu, cùng bố cục với tờ ảnh (`ExportSheet`):
/// tiêu đề màu theme, mỗi buổi một bảng bo góc, ô môn có màu nhạt theo môn.
///
/// Hàm thuần: không đọc theme hay ngôn ngữ, mọi chữ do người gọi truyền vào.
Future<Uint8List> buildTimetablePdf({
  required pw.Font base,
  required pw.Font bold,
  required String title,
  required String subtitle,
  required String periodHeader,
  required List<String> dayHeads,
  required List<ExportRow> rows,
  required int accentArgb,
  required int onAccentArgb,
  required bool landscape,
  String? qrData,
  String? qrHelp,
  // Kiểu khối (theme Pixel Pop). Mọi tham số dưới đây có mặc định giữ đúng
  // kết quả cũ: ba theme cũ không truyền gì nên PDF giống hệt trước.
  bool block = false,
  int? partFillArgb,
  int? onPartFillArgb,
  int? paperArgb,
  pw.Font? labelFont,
  // Ảnh linh vật ở góc tờ (chỉ kiểu khối). KHÔNG BAO GIỜ truyền ảnh đại
  // diện vào đây (BR-21): chỗ gọi chỉ đọc ảnh từ assets/mascot/.
  Uint8List? cornerImage,
}) async {
  final accent = _color(accentArgb);
  final onAccent = _color(onAccentArgb);
  final style = block
      ? _Block(
          partFill: _color(partFillArgb ?? accentArgb),
          onPartFill: _color(onPartFillArgb ?? onAccentArgb),
          paper: _color(paperArgb ?? 0xFFFFFFFF),
          label: labelFont ?? bold,
        )
      : null;
  final format = landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4;

  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: base, bold: bold),
  );

  final sections = <List<ExportRow>>[];
  for (final row in rows) {
    if (row.isPartHeader) {
      sections.add([row]);
    } else if (sections.isNotEmpty) {
      sections.last.add(row);
    }
  }

  doc.addPage(
    pw.MultiPage(
      // Theme cũ: đúng ba tham số như trước. Kiểu khối: cùng khổ giấy và lề,
      // thêm nền kem phủ cả trang (giấy vẫn là nền sáng).
      pageFormat: style == null ? format : null,
      margin: style == null ? const pw.EdgeInsets.all(24) : null,
      pageTheme: style == null
          ? null
          : pw.PageTheme(
              pageFormat: format,
              margin: const pw.EdgeInsets.all(24),
              buildBackground: (_) => pw.FullPage(
                ignoreMargins: true,
                child: pw.Container(color: style.paper),
              ),
            ),
      build: (context) => style != null
          ? _blockPage(
              style,
              base: base,
              bold: bold,
              title: title,
              subtitle: subtitle,
              periodHeader: periodHeader,
              dayHeads: dayHeads,
              sections: sections,
              cornerImage: cornerImage,
              qrData: qrData,
              qrHelp: qrHelp,
            )
          : [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          title.toUpperCase(),
                          style: pw.TextStyle(
                            fontSize: 22,
                            font: bold,
                            color: accent,
                          ),
                        ),
                        pw.SizedBox(height: 6),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: pw.BoxDecoration(
                            borderRadius: pw.BorderRadius.circular(12),
                            border: pw.Border.all(color: accent, width: 1),
                          ),
                          child: pw.Text(
                            subtitle,
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 12),
              for (var i = 0; i < sections.length; i++) ...[
                // Khoảng cách chỉ nằm GIỮA các bảng, không sau bảng cuối: khoảng
                // trống thừa ở cuối làm trang A4 ngang tràn ra một trang trắng.
                if (i > 0) pw.SizedBox(height: 12),
                _label(sections[i].first.label, bold, accent, onAccent),
                pw.SizedBox(height: 5),
                _table(
                  sections[i].skip(1).toList(),
                  base: base,
                  bold: bold,
                  accent: accent,
                  periodHeader: periodHeader,
                  dayHeads: dayHeads,
                ),
              ],
              if (qrData != null) ...[
                pw.SizedBox(height: 12),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: qrData,
                      drawText: false,
                      width: 80,
                      height: 80,
                    ),
                    pw.SizedBox(width: 10),
                    pw.Expanded(
                      child: pw.Text(
                        qrHelp ?? '',
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ],
            ],
    ),
  );
  return doc.save();
}

PdfColor _color(int argb) => PdfColor(
  ((argb >> 16) & 0xFF) / 255,
  ((argb >> 8) & 0xFF) / 255,
  (argb & 0xFF) / 255,
);

/// Pha màu với nền trắng (giấy in), [strength] 0..1.
PdfColor _tint(PdfColor c, double strength) => PdfColor(
  1 - (1 - c.red) * strength,
  1 - (1 - c.green) * strength,
  1 - (1 - c.blue) * strength,
);

pw.Widget _label(String text, pw.Font bold, PdfColor accent, PdfColor on) =>
    pw.Align(
      alignment: pw.Alignment.centerLeft,
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: pw.BoxDecoration(
          color: accent,
          borderRadius: pw.BorderRadius.circular(12),
        ),
        child: pw.Text(
          text,
          style: pw.TextStyle(fontSize: 11, font: bold, color: on),
        ),
      ),
    );

pw.Widget _table(
  List<ExportRow> lessons, {
  required pw.Font base,
  required pw.Font bold,
  required PdfColor accent,
  required String periodHeader,
  required List<String> dayHeads,
}) {
  final line = pw.BorderSide(color: _tint(accent, 0.4), width: 0.5);
  final headBg = _tint(accent, 0.18);

  pw.Widget head(String s) => pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      s,
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(fontSize: 9.5, font: bold),
    ),
  );

  pw.Widget period(String label) {
    final parts = label.split('\n');
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            parts.first,
            style: pw.TextStyle(fontSize: 9.5, font: bold, color: accent),
          ),
          if (parts.length > 1)
            pw.Text(
              parts.skip(1).join('\n'),
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
            ),
        ],
      ),
    );
  }

  pw.Widget cell(ExportCell c) {
    if (c.isEmpty) {
      return pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          '–',
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey500),
        ),
      );
    }
    final tint = c.colorValue == null ? accent : _color(c.colorValue!);
    return pw.Container(
      alignment: pw.Alignment.center,
      color: _tint(tint, c.cancelled ? 0.08 : 0.22),
      padding: const pw.EdgeInsets.all(5),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            c.subject,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 9.5,
              font: bold,
              color: c.cancelled ? PdfColors.grey700 : PdfColors.black,
              decoration: c.cancelled ? pw.TextDecoration.lineThrough : null,
            ),
          ),
          if (c.teacher != null)
            pw.Text(
              c.teacher!,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(
                fontSize: 7.5,
                color: PdfColors.grey800,
              ),
            ),
          if (c.marker != null)
            pw.Text(
              c.marker!,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 7.5, font: bold),
            ),
          if (c.time != null)
            pw.Text(
              c.time!,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 7, color: PdfColors.grey700),
            ),
        ],
      ),
    );
  }

  return pw.Container(
    decoration: pw.BoxDecoration(
      borderRadius: pw.BorderRadius.circular(10),
      border: pw.Border.all(color: accent, width: 1),
    ),
    child: pw.ClipRRect(
      horizontalRadius: 10,
      verticalRadius: 10,
      child: pw.Table(
        border: pw.TableBorder(horizontalInside: line, verticalInside: line),
        // `full`: ô cao bằng cả hàng, màu nền phủ kín, không so le.
        defaultVerticalAlignment: pw.TableCellVerticalAlignment.full,
        columnWidths: {
          // Cố định để bảng sáng và bảng chiều có các cột ngày thẳng hàng.
          0: const pw.FixedColumnWidth(52),
          for (var i = 1; i <= dayHeads.length; i++)
            i: const pw.FlexColumnWidth(),
        },
        children: [
          pw.TableRow(
            repeat: true,
            decoration: pw.BoxDecoration(color: headBg),
            children: [head(periodHeader), for (final d in dayHeads) head(d)],
          ),
          for (final row in lessons)
            pw.TableRow(
              children: [period(row.label), for (final c in row.cells) cell(c)],
            ),
        ],
      ),
    ),
  );
}

// --- Kiểu khối (theme Pixel Pop) ---------------------------------------------
//
// Góc vuông, viền đen dày cho khung bảng và nhãn buổi, viền mảnh cho ô, ô môn
// là khối màu đặc (màu người dùng chọn, không đổi). Bóng đặc vẽ bằng một hình
// chữ nhật đen lệch phải và xuống dưới ([_shadowed]), không làm mờ.

/// Màu và phông của kiểu khối.
class _Block {
  const _Block({
    required this.partFill,
    required this.onPartFill,
    required this.paper,
    required this.label,
  });

  /// Nền nhãn buổi (vàng) và chữ trên nó.
  final PdfColor partFill;
  final PdfColor onPartFill;

  /// Nền tờ giấy (kem sáng).
  final PdfColor paper;

  /// Phông nhãn ngắn viết hoa (Tiny5, có đủ dấu tiếng Việt).
  final pw.Font label;
}

final PdfColor _ink = PdfColor.fromInt(0xFF111111);
final PdfColor _ink2 = PdfColor.fromInt(0xFF544A3C);
const double _thick = 2.5;
const double _thin = 0.8;

/// Màu chữ đặt trên ô màu môn: đen hoặc trắng, chọn cho đủ 4,5:1.
PdfColor _inkOn(int argb) => _color(inkOnColor(Color(argb)).toARGB32());

/// Bóng đặc: hình chữ nhật đen lệch [offset] sang phải và xuống dưới.
///
/// Trong `pw.Stack`, trục y tính từ DƯỚI lên: `Positioned.fill` với
/// `top: offset, bottom: 0` là hình thấp hơn đỉnh [offset]. Khối chính có lề
/// phải và lề dưới bằng [offset] nên bóng chỉ lộ ra ở hai cạnh đó.
pw.Widget _shadowed(pw.Widget child, {double offset = 4}) => pw.Stack(
  children: [
    pw.Positioned.fill(
      left: offset,
      top: offset,
      right: 0,
      bottom: 0,
      child: pw.Container(color: _ink),
    ),
    pw.Container(
      margin: pw.EdgeInsets.only(right: offset, bottom: offset),
      child: child,
    ),
  ],
);

pw.Widget _blockLabel(String text, _Block s) => pw.Align(
  alignment: pw.Alignment.centerLeft,
  child: _shadowed(
    pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: pw.BoxDecoration(
        color: s.partFill,
        border: pw.Border.all(color: _ink, width: _thick),
      ),
      child: pw.Text(
        text.toUpperCase(),
        style: pw.TextStyle(fontSize: 11, font: s.label, color: s.onPartFill),
      ),
    ),
    offset: 3,
  ),
);

pw.Widget _blockTable(
  List<ExportRow> lessons,
  _Block s, {
  required pw.Font base,
  required pw.Font bold,
  required String periodHeader,
  required List<String> dayHeads,
}) {
  final line = pw.BorderSide(color: _ink, width: _thin);

  pw.Widget head(String text) => pw.Container(
    alignment: pw.Alignment.center,
    padding: const pw.EdgeInsets.all(5),
    child: pw.Text(
      text.toUpperCase(),
      textAlign: pw.TextAlign.center,
      style: pw.TextStyle(fontSize: 9.5, font: s.label, color: _ink),
    ),
  );

  pw.Widget period(String label) {
    final parts = label.split('\n');
    return pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 5),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            parts.first.toUpperCase(),
            style: pw.TextStyle(fontSize: 9.5, font: s.label, color: _ink),
          ),
          if (parts.length > 1)
            pw.Text(
              parts.skip(1).join('\n'),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 7, font: base, color: _ink2),
            ),
        ],
      ),
    );
  }

  pw.Widget cell(ExportCell c) {
    if (c.isEmpty) {
      return pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          '–',
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(fontSize: 9, color: _ink2),
        ),
      );
    }
    // Tiết nghỉ: nền trắng, chữ gạch ngang, để khác hẳn tiết học thật.
    final solid = !c.cancelled && c.colorValue != null;
    final fill = solid ? _color(c.colorValue!) : PdfColors.white;
    final on = solid ? _inkOn(c.colorValue!) : _ink;
    return pw.Container(
      alignment: pw.Alignment.center,
      color: fill,
      padding: const pw.EdgeInsets.all(5),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Text(
            c.subject,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: 9.5,
              font: bold,
              color: c.cancelled ? _ink2 : on,
              decoration: c.cancelled ? pw.TextDecoration.lineThrough : null,
            ),
          ),
          if (c.teacher != null)
            pw.Text(
              c.teacher!,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 7.5, font: base, color: on),
            ),
          if (c.marker != null)
            pw.Text(
              c.marker!.toUpperCase(),
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 7.5, font: s.label, color: on),
            ),
          if (c.time != null)
            pw.Text(
              c.time!,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 7, font: base, color: on),
            ),
        ],
      ),
    );
  }

  return pw.Container(
    // Lề bằng nửa viền: viền PDF vẽ giữa mép, nửa trong không đè lên ô.
    padding: const pw.EdgeInsets.all(_thick / 2),
    decoration: pw.BoxDecoration(
      color: PdfColors.white,
      border: pw.Border.all(color: _ink, width: _thick),
    ),
    child: pw.Table(
      border: pw.TableBorder(horizontalInside: line, verticalInside: line),
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.full,
      columnWidths: {
        // Rộng hơn bản cũ (52) vì chữ pixel rộng hơn Nunito.
        0: const pw.FixedColumnWidth(60),
        for (var i = 1; i <= dayHeads.length; i++)
          i: const pw.FlexColumnWidth(),
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(
            color: s.paper,
            border: pw.Border(bottom: line),
          ),
          children: [head(periodHeader), for (final d in dayHeads) head(d)],
        ),
        for (final row in lessons)
          pw.TableRow(
            children: [period(row.label), for (final c in row.cells) cell(c)],
          ),
      ],
    ),
  );
}

/// Nội dung trang PDF kiểu khối. Góc tờ chỉ có linh vật ([cornerImage]),
/// không bao giờ có ảnh đại diện (BR-21).
List<pw.Widget> _blockPage(
  _Block s, {
  required pw.Font base,
  required pw.Font bold,
  required String title,
  required String subtitle,
  required String periodHeader,
  required List<String> dayHeads,
  required List<List<ExportRow>> sections,
  Uint8List? cornerImage,
  String? qrData,
  String? qrHelp,
}) => [
  pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Tiêu đề lớn giữ Nunito như trong app.
            pw.Text(
              title.toUpperCase(),
              style: pw.TextStyle(fontSize: 22, font: bold, color: _ink),
            ),
            pw.SizedBox(height: 6),
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 3,
              ),
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(color: _ink, width: _thin),
              ),
              child: pw.Text(
                subtitle,
                style: pw.TextStyle(fontSize: 10, font: base, color: _ink),
              ),
            ),
          ],
        ),
      ),
      if (cornerImage != null) ...[
        pw.SizedBox(width: 10),
        _shadowed(
          pw.Container(
            width: 60,
            height: 60,
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              border: pw.Border.all(color: _ink, width: _thick),
            ),
            child: pw.Image(
              pw.MemoryImage(cornerImage),
              fit: pw.BoxFit.contain,
            ),
          ),
          offset: 3,
        ),
      ],
    ],
  ),
  pw.SizedBox(height: 14),
  for (var i = 0; i < sections.length; i++) ...[
    if (i > 0) pw.SizedBox(height: 14),
    _blockLabel(sections[i].first.label, s),
    pw.SizedBox(height: 6),
    _shadowed(
      _blockTable(
        sections[i].skip(1).toList(),
        s,
        base: base,
        bold: bold,
        periodHeader: periodHeader,
        dayHeads: dayHeads,
      ),
    ),
  ],
  if (qrData != null) ...[
    pw.SizedBox(height: 12),
    pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: qrData,
          drawText: false,
          width: 80,
          height: 80,
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          child: pw.Text(qrHelp ?? '', style: const pw.TextStyle(fontSize: 9)),
        ),
      ],
    ),
  ],
];
