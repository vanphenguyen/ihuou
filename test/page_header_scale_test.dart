// Mục 1.4: tiêu đề trang không được nhỏ hơn chữ thân bài khi chữ hệ thống lớn,
// và không được gãy giữa chữ (L-07: "Schedul / e").
//
// Đo trên màn "Việc cần làm" (tiêu đề có hai nút bên phải), là chỗ chật nhất.
// Cỡ chữ iOS lớn nhất (AX5): Body 53pt so với 17pt, khoảng x3,12.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:ihuou/widgets/ui_kit.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    nunito.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await nunito.load();
}

Widget _page(String title, double scale) => wrapApp(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              PageHeader(
                title,
                actionIcon: Icons.add,
                actionTooltip: 'Thêm',
                trailing: const Padding(
                  padding: EdgeInsets.only(right: Insets.sm),
                  child: RoundButton(
                    icon: Icons.event_outlined,
                    tooltip: 'Lịch',
                  ),
                ),
              ),
              Text(
                'Chữ thân bài',
                style: uiText(17, FontWeight.w400, Colors.black),
              ),
            ],
          ),
        ),
      ),
    ),
  ),
);

/// Số dòng một đoạn chữ đang chiếm.
int _lineCount(WidgetTester tester, Finder f) {
  final p = tester.renderObject<RenderParagraph>(f);
  return p
      .getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: p.text.toPlainText().length),
      )
      .map((b) => b.top.round())
      .toSet()
      .length;
}

void main() {
  setUpAll(_loadFonts);

  const titles = [
    'Việc cần làm',
    'Lịch học',
    'Khác',
    'To do',
    'Schedule',
    'More',
  ];
  for (final width in [320.0, 375.0, 430.0]) {
    for (final scale in [1.0, 2.0, 3.0, 3.12]) {
      testWidgets('đo tiêu đề: màn rộng $width, chữ x$scale', (tester) async {
        tester.view.physicalSize = Size(width, 667) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        for (final title in titles) {
          await tester.pumpWidget(_page(title, scale));
          await tester.pumpAndSettle();
          final text = tester.widget<Text>(find.text(title));
          final size = text.style!.fontSize!;
          final lines = _lineCount(tester, find.text(title));
          final words = title.split(' ').length;
          // ignore: avoid_print
          print(
            'DO rộng ${width.toInt()} x$scale "$title": '
            'cỡ chữ $size (thân bài 17), $lines dòng, $words từ',
          );
          // 1) Không gãy giữa chữ: số dòng không nhiều hơn số từ.
          expect(
            lines,
            lessThanOrEqualTo(words),
            reason: '"$title" bị gãy giữa chữ ($lines dòng, $words từ)',
          );
          // 2) Tiêu đề nhiều từ không bị bóp nhỏ: luôn >= 20pt (trước khi nhân
          // hệ số chữ), lớn hơn rõ chữ thân bài 17pt. Chỉ từ đơn quá dài mới
          // được nhỏ hơn, vì không được gãy giữa chữ.
          if (words > 1) {
            expect(
              size,
              greaterThanOrEqualTo(20),
              reason: '"$title" bị bóp còn $size (rộng $width, x$scale)',
            );
          }
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
