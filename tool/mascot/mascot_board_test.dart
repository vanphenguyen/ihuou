// Tạo bảng duyệt 3 phương án linh vật.
// Chạy: flutter test tool/mascot/mascot_board_test.dart --update-goldens
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mascot_painters.dart';

const _ink = Color(0xFF2B2A28);
const _muted = Color(0xFF6E6A64);

TextStyle _t(double size, FontWeight w, [Color c = _ink]) => TextStyle(
      fontFamily: 'Nunito',
      fontSize: size,
      fontWeight: w,
      color: c,
      height: 1.25,
    );

Widget _icon(MascotOption o, double size) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.225),
            child: SizedBox(
              width: size,
              height: size,
              child: CustomPaint(
                painter: MascotPainter(o.paint,
                    background: Color(o.iconBg), inset: 0.06),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('${size.round()} pt', style: _t(20, FontWeight.w600, _muted)),
        ],
      ),
    );

Widget _column(MascotOption o) => Container(
      width: 740,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(o.title, style: _t(46, FontWeight.w800)),
          const SizedBox(height: 6),
          Text(o.subtitle, style: _t(26, FontWeight.w600, _muted)),
          const SizedBox(height: 28),
          Container(
            height: 560,
            decoration: BoxDecoration(
              color: Color(o.stage),
              borderRadius: BorderRadius.circular(32),
            ),
            child: CustomPaint(
              painter: MascotPainter(o.paint, inset: 0.04),
              size: Size.infinite,
            ),
          ),
          const SizedBox(height: 28),
          Text('App icon ở các cỡ', style: _t(26, FontWeight.w700)),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final s in const [180.0, 120.0, 60.0, 40.0]) _icon(o, s),
            ],
          ),
          const SizedBox(height: 28),
          for (final n in o.notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('•  $n', style: _t(25, FontWeight.w600)),
            ),
        ],
      ),
    );

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800']) {
    loader.addFont(rootBundle.load('assets/fonts/Nunito-$w.ttf'));
  }
  await loader.load();
}

void main() {
  testWidgets('mascot board', (tester) async {
    await _loadFonts();
    tester.view.physicalSize = const Size(2400, 1560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: Container(
            color: const Color(0xFFF3EFE8),
            padding: const EdgeInsets.fromLTRB(30, 34, 30, 30),
            child: Column(
              children: [
                Text('iHuou · 3 phương án linh vật hươu con',
                    style: _t(52, FontWeight.w800)),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final o in mascotOptions) _column(o)],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('out/mascot_board.png'),
    );
  });
}
