// Mục 1.4: ở cỡ chữ thường, tiêu đề trang phải trông GIỐNG HỆT bản cũ (FittedBox).
// Chỉ khi chữ hệ thống lớn mới được khác. Nhờ vậy ảnh App Store không phải chụp lại.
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

/// Tiêu đề trang cũ: ép một dòng bằng FittedBox. Chép nguyên từ bản trước.
class _OldPageHeader extends StatelessWidget {
  const _OldPageHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                title,
                maxLines: 1,
                softWrap: false,
                style: uiText(30, FontWeight.w900, t.label),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: Insets.sm),
            child: RoundButton(icon: Icons.event_outlined, tooltip: 'Lịch'),
          ),
          const RoundButton(icon: Icons.add, tooltip: 'Thêm', filled: true),
        ],
      ),
    );
  }
}

Widget _page(Widget header, double scale) => wrapApp(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: SafeArea(child: Column(children: [header])),
      ),
    ),
  ),
);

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
  for (final width in [320.0, 375.0, 393.0, 430.0]) {
    for (final scale in [1.0, 1.15]) {
      testWidgets('chữ thường (x$scale), rộng $width: giống bản cũ', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 667) * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        for (final title in titles) {
          await tester.pumpWidget(_page(_OldPageHeader(title), scale));
          await tester.pumpAndSettle();
          final oldText = tester.getRect(find.text(title));
          final oldHeader = tester.getSize(find.byType(_OldPageHeader));

          await tester.pumpWidget(
            _page(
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
              scale,
            ),
          );
          await tester.pumpAndSettle();
          final newText = tester.getRect(find.text(title));
          final newHeader = tester.getSize(find.byType(PageHeader));

          final lines = _lineCount(tester, find.text(title));

          // Sai số nhỏ vì cỡ chữ mới tìm bằng chia đôi (chính xác tới ~0,01pt).
          void near(double a, double b, String what) => expect(
            (a - b).abs(),
            lessThan(0.8),
            reason: '"$title" rộng $width x$scale: $what lệch ($a so với $b)',
          );

          // Không so bề rộng ô chữ: bản cũ đo theo chữ (FittedBox), bản mới đo
          // theo ô chứa, nên khác nhau dù chữ vẽ ra y hệt. Cùng một chuỗi, cùng
          // cao một dòng nghĩa là cùng cỡ chữ, nên so chiều cao.
          //
          // Mọi cỡ chữ: tiêu đề mới không bao giờ nhỏ hơn bản cũ.
          expect(
            newText.height / lines,
            greaterThanOrEqualTo(oldText.height - 0.8),
            reason: '"$title" rộng $width x$scale: nhỏ hơn bản cũ',
          );

          // Chữ cỡ mặc định (ảnh App Store chụp ở cỡ này): giống hệt bản cũ.
          if (scale == 1.0) {
            expect(lines, 1, reason: '"$title" rộng $width: phải một dòng');
            near(newText.left, oldText.left, 'mép trái');
            near(newText.top, oldText.top, 'mép trên');
            near(newText.height, oldText.height, 'chiều cao');
            near(newHeader.height, oldHeader.height, 'chiều cao cả thanh');
          }
        }
      });
    }
  }
}
