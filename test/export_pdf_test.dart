import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/export_table.dart';
import 'package:ihuou/services/export_pdf.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Font _font(String file) => pw.Font.ttf(
  ByteData.view(File('assets/fonts/$file').readAsBytesSync().buffer),
);

void main() {
  const rows = [
    ExportRow(label: 'Buổi sáng', cells: [], isPartHeader: true),
    ExportRow(
      label: 'Tiết 1\n7:15 – 8:00',
      cells: [
        ExportCell(subject: 'Toán', teacher: 'P.Anh', colorValue: 0xFF2196F3),
        ExportCell(subject: 'Lý', marker: 'Nghỉ', cancelled: true),
        ExportCell(),
      ],
    ),
  ];

  test('PDF thời khóa biểu dựng được', () async {
    final bytes = await buildTimetablePdf(
      base: _font('Nunito-400.ttf'),
      bold: _font('Nunito-700.ttf'),
      title: 'Thời khóa biểu',
      subtitle: '10I · Tuần 23/11 – 29/11',
      periodHeader: 'Tiết',
      dayHeads: const ['T2', 'T3', 'T4'],
      rows: rows,
      accentArgb: 0xFF2E7D32,
      onAccentArgb: 0xFFFFFFFF,
      landscape: true,
    );
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });

  test('ô trống không có tên môn', () {
    expect(const ExportCell().isEmpty, isTrue);
    expect(const ExportCell(subject: 'Toán').isEmpty, isFalse);
  });
}
