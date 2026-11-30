// Linh vật hươu con iHuou dùng trong màn hình (kiểu chibi, tô bóng mềm).
// Vẽ hoàn toàn bằng code trong khung 1000x1000.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

enum DeerPose { reading, wave, cheer }

enum DeerAccessory { none, leaf, flower, scarf }

const _furLight = Color(0xFFFFD9A6);
const _furMid = Color(0xFFF7B676);
const _furDark = Color(0xFFE59656);
const _line = Color(0x99A85A28);
const _cream = Color(0xFFFFF7EA);
const _creamShade = Color(0xFFF6DDBA);
const _antlerLight = Color(0xFFC48A52);
const _antlerDark = Color(0xFF8A5830);
const _pupil = Color(0xFF241309);

class DeerPainter extends CustomPainter {
  DeerPainter({
    this.pose = DeerPose.reading,
    this.accessory = DeerAccessory.none,
    this.wink = false,
    this.headOnly = false,
    this.book = const Color(0xFF2E9E6E),
  });

  final DeerPose pose;
  final DeerAccessory accessory;
  final bool wink;
  final bool headOnly;
  final Color book;

  @override
  void paint(Canvas canvas, Size size) {
    final region = headOnly
        ? const Rect.fromLTRB(110, 50, 890, 660)
        : const Rect.fromLTRB(120, 50, 880, 940);
    final s = math.min(size.width / region.width, size.height / region.height);
    canvas.save();
    canvas.translate(
      (size.width - region.width * s) / 2 - region.left * s,
      (size.height - region.height * s) / 2 - region.top * s,
    );
    canvas.scale(s);
    _draw(canvas);
    canvas.restore();
  }

  void _draw(Canvas c) {
    if (!headOnly) {
      _oval(c, const Offset(500, 908), 320, 34,
          Paint()
            ..color = const Color(0x22000000)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    }
    _antlers(c);
    _ears(c);
    if (!headOnly) {
      // Thân thu nhỏ quanh cổ để đầu to hơn hẳn thân (tỉ lệ chibi).
      c.save();
      c.translate(500, 600);
      c.scale(0.8);
      c.translate(-500, -600);
      _body(c);
      if (pose == DeerPose.reading) _book(c);
      _arms(c);
      if (accessory == DeerAccessory.scarf) _scarf(c);
      c.restore();
    }
    _head(c);
    _tuft(c);
    _face(c);
    _accessory(c);
  }

  // ---------- phần đầu ----------

  void _antlers(Canvas c) {
    for (final m in const [-1.0, 1.0]) {
      double x(double v) => 500 + m * v;
      final p = Path()
        ..moveTo(x(100), 215)
        ..quadraticBezierTo(x(108), 150, x(124), 96)
        ..moveTo(x(110), 152)
        ..quadraticBezierTo(x(148), 146, x(170), 112);
      c.drawPath(p, _stroke(_antlerDark, 48));
      c.drawPath(p, _stroke(_antlerLight, 32));
      c.drawCircle(Offset(x(121), 104), 7,
          Paint()..color = const Color(0x55FFFFFF));
    }
  }

  void _tuft(Canvas c) {
    // Chỏm lông vẽ sau đầu nên luôn nằm trên đỉnh đầu.
    final p = Path()
      ..moveTo(446, 196)
      ..quadraticBezierTo(440, 120, 486, 132)
      ..quadraticBezierTo(500, 82, 526, 136)
      ..quadraticBezierTo(570, 124, 556, 196)
      ..quadraticBezierTo(500, 212, 446, 196)
      ..close();
    c.drawPath(p, _grad(p.getBounds(), [_furLight, _furMid]));
    c.drawPath(p, _stroke(_line, 7));
  }

  void _ears(Canvas c) {
    for (final m in const [-1.0, 1.0]) {
      c.save();
      c.translate(500 + m * 270, 372);
      c.rotate(m * 1.5);
      final r = Rect.fromCenter(center: Offset.zero, width: 124, height: 196);
      c.drawOval(r, _grad(r, [_furLight, _furDark]));
      c.drawOval(r, _stroke(_line, 7));
      final ir =
          Rect.fromCenter(center: const Offset(0, 10), width: 68, height: 130);
      c.drawOval(
          ir,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xFFFFD3C8), Color(0xFFF5A090)],
            ).createShader(ir));
      c.restore();
    }
  }

  void _head(Canvas c) {
    const r = Rect.fromLTWH(210, 160, 580, 480);
    c.drawOval(
        r, _grad(r, [_furLight, _furMid, _furDark], stops: const [0, .6, 1]));
    c.drawOval(r, _stroke(_line, 7));
  }

  void _face(Canvas c) {
    // đốm hươu con trên trán
    for (final p in const [
      Offset(468, 236),
      Offset(500, 222),
      Offset(532, 236),
    ]) {
      c.drawCircle(p, 13, Paint()..color = _cream);
    }
    // mõm nhỏ, nằm thấp
    const mz = Rect.fromLTWH(372, 478, 256, 156);
    c.drawOval(
        mz,
        _grad(mz, [_cream, _cream, _creamShade],
            stops: const [0, .65, 1], center: const Alignment(0, -0.6)));
    // má hồng
    for (final m in const [-1.0, 1.0]) {
      final ctr = Offset(500 + m * 206, 532);
      final cr = Rect.fromCenter(center: ctr, width: 116, height: 72);
      c.drawOval(
          cr,
          Paint()
            ..shader = const RadialGradient(
              colors: [Color(0xAAFF8A86), Color(0x00FF8A86)],
            ).createShader(cr));
      for (var i = 0; i < 2; i++) {
        final dx = ctr.dx - 14 + i * 22;
        c.drawLine(Offset(dx, ctr.dy - 8), Offset(dx - 10, ctr.dy + 8),
            _stroke(const Color(0x88FFFFFF), 6));
      }
    }
    // mắt to
    _eye(c, const Offset(398, 438), false, -1);
    _eye(c, const Offset(602, 438), wink, 1);
    // mũi
    const nr = Rect.fromLTWH(470, 504, 60, 40);
    c.drawOval(
        nr, _grad(nr, [const Color(0xFF6A4030), const Color(0xFF341C10)]));
    _oval(c, const Offset(490, 513), 20, 10,
        Paint()..color = const Color(0xAAFFFFFF));
    // miệng nhỏ cười hé
    const mouthLine = Color(0xFF6A2A1E);
    c.drawLine(const Offset(500, 544), const Offset(500, 562),
        _stroke(mouthLine, 5));
    final mouth = Path()
      ..moveTo(470, 560)
      ..quadraticBezierTo(500, 570, 530, 560)
      ..quadraticBezierTo(524, 602, 500, 604)
      ..quadraticBezierTo(476, 602, 470, 560)
      ..close();
    c.drawPath(mouth, Paint()..color = const Color(0xFF8A3328));
    c.save();
    c.clipPath(mouth);
    _oval(c, const Offset(500, 600), 46, 30,
        Paint()..color = const Color(0xFFFF9A9A));
    c.restore();
    c.drawPath(mouth, _stroke(mouthLine, 5));
  }

  void _eye(Canvas c, Offset o, bool closed, double side) {
    if (closed) {
      final p = Path()
        ..moveTo(o.dx - 50, o.dy + 14)
        ..quadraticBezierTo(o.dx, o.dy - 36, o.dx + 50, o.dy + 14);
      c.drawPath(p, _stroke(_pupil, 16));
      return;
    }
    final r = Rect.fromCenter(center: o, width: 146, height: 166);
    c.drawOval(r, Paint()..color = _pupil);
    final iris =
        Rect.fromCenter(center: o.translate(0, 20), width: 104, height: 104);
    c.drawOval(
        iris,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(0, 0.5),
            colors: [Color(0xFF9A5A2E), Color(0x00241309)],
          ).createShader(iris));
    // ba đốm sáng to, cùng hướng đèn cho hai mắt
    c.drawCircle(o.translate(-26, -38), 34, Paint()..color = const Color(0xFFFFFFFF));
    c.drawCircle(o.translate(30, 38), 15, Paint()..color = const Color(0xEEFFFFFF));
    c.drawCircle(o.translate(36, -46), 9, Paint()..color = const Color(0xCCFFFFFF));
  }

  void _accessory(Canvas c) {
    switch (accessory) {
      case DeerAccessory.leaf:
        final p = Path()
          ..moveTo(640, 132)
          ..quadraticBezierTo(668, 62, 744, 78)
          ..quadraticBezierTo(716, 146, 640, 132)
          ..close();
        c.drawPath(p,
            _grad(p.getBounds(), [const Color(0xFFA6E07C), const Color(0xFF4FA845)]));
        c.drawLine(const Offset(650, 126), const Offset(726, 86),
            _stroke(const Color(0xFF3E8A3A), 6));
      case DeerAccessory.flower:
        const ctr = Offset(700, 238);
        for (var i = 0; i < 5; i++) {
          final a = i * 2 * math.pi / 5 - math.pi / 2;
          c.drawCircle(ctr + Offset(30 * math.cos(a), 30 * math.sin(a)), 25,
              Paint()..color = const Color(0xFFFF9EC4));
        }
        c.drawCircle(ctr, 17, Paint()..color = const Color(0xFFFFD35C));
      case DeerAccessory.scarf:
      case DeerAccessory.none:
        break;
    }
  }

  // ---------- phần thân (chibi: thân ngắn, chân tròn) ----------

  void _body(Canvas c) {
    for (final m in const [-1.0, 1.0]) {
      final leg = Rect.fromCenter(
          center: Offset(500 + m * 78, 930), width: 120, height: 100);
      c.drawOval(leg, _grad(leg, [_furMid, _furDark]));
      c.drawOval(leg, _stroke(_line, 6));
      _oval(c, Offset(500 + m * 78, 962), 92, 34,
          Paint()..color = const Color(0xFF7A4628));
    }
    const r = Rect.fromLTWH(340, 600, 320, 350);
    c.drawOval(r, _grad(r, [_furLight, _furMid, _furDark], stops: const [0, .5, 1]));
    c.drawOval(r, _stroke(_line, 7));
    const belly = Rect.fromLTWH(410, 680, 180, 230);
    c.drawOval(belly, _grad(belly, [_cream, _creamShade]));
  }

  void _arms(Canvas c) {
    switch (pose) {
      case DeerPose.reading:
        // hai tay ôm sách ở mép dưới
        _arm(c, const Offset(380, 700), const Offset(410, 852));
        _arm(c, const Offset(620, 700), const Offset(590, 852));
      case DeerPose.wave:
        _arm(c, const Offset(378, 710), const Offset(392, 860));
        _arm(c, const Offset(622, 690), const Offset(748, 560));
      case DeerPose.cheer:
        _arm(c, const Offset(378, 690), const Offset(256, 560));
        _arm(c, const Offset(622, 690), const Offset(744, 560));
    }
  }

  void _arm(Canvas c, Offset from, Offset to) {
    c.drawLine(from, to, _stroke(_line, 74));
    c.drawLine(from, to, _stroke(_furMid, 60));
    final hand = Rect.fromCircle(center: to, radius: 38);
    c.drawOval(hand, _grad(hand, [_furLight, _furDark]));
    c.drawOval(hand, _stroke(_line, 6));
  }

  void _book(Canvas c) {
    final hsl = HSLColor.fromColor(book);
    final shade =
        hsl.withLightness((hsl.lightness - 0.14).clamp(0.0, 1.0)).toColor();
    c.save();
    c.translate(500, 790);
    c.rotate(-0.06);
    const cover = Rect.fromLTWH(-132, -96, 264, 186);
    c.drawRRect(
        RRect.fromRectAndRadius(cover.translate(0, 12), const Radius.circular(26)),
        Paint()..color = shade);
    c.drawRRect(RRect.fromRectAndRadius(cover, const Radius.circular(26)),
        _grad(cover, [book, shade]));
    const page = Rect.fromLTWH(-112, -78, 224, 146);
    c.drawRRect(RRect.fromRectAndRadius(page, const Radius.circular(16)),
        Paint()..color = const Color(0xFFFFFDF7));
    c.drawLine(const Offset(0, -78), const Offset(0, 68),
        _stroke(const Color(0xFFD9D0BF), 5));
    for (var i = 0; i < 3; i++) {
      final y = -44.0 + i * 32;
      final lp = _stroke(const Color(0xFFE3DBCC), 8);
      c.drawLine(Offset(-88, y), Offset(-24, y), lp);
      c.drawLine(Offset(24, y), Offset(88, y), lp);
    }
    // ngôi sao nhỏ trên bìa
    c.drawCircle(const Offset(0, 74), 9, Paint()..color = const Color(0xFFFFD35C));
    c.restore();
  }

  void _scarf(Canvas c) {
    final band = Path()
      ..moveTo(352, 620)
      ..quadraticBezierTo(500, 690, 648, 620)
      ..lineTo(652, 664)
      ..quadraticBezierTo(500, 736, 348, 664)
      ..close();
    c.drawPath(band, Paint()..color = const Color(0xFF2F6FD6));
    c.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(566, 650, 58, 120), const Radius.circular(22)),
        Paint()..color = const Color(0xFF2558B0));
  }

  @override
  bool shouldRepaint(covariant DeerPainter old) =>
      old.pose != pose ||
      old.accessory != accessory ||
      old.wink != wink ||
      old.headOnly != headOnly ||
      old.book != book;
}

Paint _stroke(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

/// Tô chuyển màu tròn, sáng ở góc trên trái như có đèn chiếu.
Paint _grad(Rect r, List<Color> colors,
        {List<double>? stops,
        Alignment center = const Alignment(-0.3, -0.45)}) =>
    Paint()
      ..isAntiAlias = true
      ..shader = RadialGradient(
        center: center,
        radius: 0.95,
        colors: colors,
        stops: stops,
      ).createShader(r);

void _oval(Canvas c, Offset ctr, double w, double h, Paint p) =>
    c.drawOval(Rect.fromCenter(center: ctr, width: w, height: h), p);
