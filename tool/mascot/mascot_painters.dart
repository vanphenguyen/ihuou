// Ba phương án linh vật hươu con iHuou, vẽ bằng code để chủ dự án duyệt.
// Chỉ dùng cho ảnh duyệt mẫu; chưa dùng trong app.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

typedef MascotPaint = void Function(Canvas canvas);

/// Vẽ linh vật trong khung 1000x1000, căn giữa và co theo kích thước.
class MascotPainter extends CustomPainter {
  MascotPainter(this.paintFn, {this.background, this.inset = 0});

  final MascotPaint paintFn;
  final Color? background;

  /// Phần lề (0..0.3) để linh vật không chạm mép icon.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (background != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = background!);
    }
    final box = math.min(size.width, size.height) * (1 - inset * 2);
    final s = box / 1000;
    canvas.save();
    canvas.translate((size.width - box) / 2, (size.height - box) / 2);
    canvas.scale(s);
    paintFn(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MascotPainter oldDelegate) => false;
}

class MascotOption {
  const MascotOption({
    required this.title,
    required this.subtitle,
    required this.paint,
    required this.stage,
    required this.iconBg,
    required this.notes,
  });

  final String title;
  final String subtitle;
  final MascotPaint paint;
  final int stage;
  final int iconBg;
  final List<String> notes;
}

final mascotOptions = <MascotOption>[
  const MascotOption(
    title: 'A · Tròn mềm',
    subtitle: 'Phẳng, không viền, má hồng',
    paint: paintOptionA,
    stage: 0xFFEAF5E1,
    iconBg: 0xFFBFE3A5,
    notes: [
      'Gạc ngắn bo tròn như hươu con',
      'Có đốm trắng trên trán (đốm hươu con)',
      'Nền icon: xanh lá non (Little Forest)',
    ],
  ),
  const MascotOption(
    title: 'B · Sticker vui',
    subtitle: 'Viền nâu đậm, cười hé miệng',
    paint: paintOptionB,
    stage: 0xFFFFF3D6,
    iconBg: 0xFFFFD66E,
    notes: [
      'Mắt to hai điểm sáng, có chỏm lông',
      'Một chiếc lá non trên gạc phải',
      'Nền icon: vàng nắng',
    ],
  ),
  const MascotOption(
    title: 'C · Tối giản',
    subtitle: 'Hình học, ít chi tiết',
    paint: paintOptionC,
    stage: 0xFF24524A,
    iconBg: 0xFF24524A,
    notes: [
      'Tai hình lá, gạc chữ Y đơn giản',
      'Ít trẻ con, hợp học sinh lớn, phụ huynh',
      'Nền icon: xanh rêu đậm',
    ],
  ),
];

Paint _fill(int c) => Paint()
  ..color = Color(c)
  ..isAntiAlias = true;

Paint _stroke(int c, double w) => Paint()
  ..color = Color(c)
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round
  ..isAntiAlias = true;

void _oval(Canvas c, double cx, double cy, double w, double h, Paint p,
    {double rot = 0}) {
  c.save();
  c.translate(cx, cy);
  c.rotate(rot);
  c.drawOval(Rect.fromCenter(center: Offset.zero, width: w, height: h), p);
  c.restore();
}

const _sides = [-1.0, 1.0];

/// A: phẳng, mềm, không viền.
void paintOptionA(Canvas c) {
  const fur = 0xFFC98A55, cream = 0xFFFFF1DC, antler = 0xFFEBCB97;
  const innerEar = 0xFFF6B9A8, eye = 0xFF3A2A21, nose = 0xFF4A3127;

  final a = _stroke(antler, 34);
  for (final m in _sides) {
    final x = 500 + m * 120;
    c.drawPath(
        Path()
          ..moveTo(x, 390)
          ..quadraticBezierTo(x + m * 10, 290, x - m * 5, 215),
        a);
    c.drawLine(Offset(x + m * 3, 285), Offset(x + m * 58, 248), a);
  }
  for (final m in _sides) {
    _oval(c, 500 + m * 255, 430, 120, 230, _fill(fur), rot: m * 1.05);
    _oval(c, 500 + m * 255, 430, 64, 148, _fill(innerEar), rot: m * 1.05);
  }
  _oval(c, 500, 575, 520, 480, _fill(fur));
  for (final p in const [Offset(468, 398), Offset(532, 398), Offset(500, 436)]) {
    c.drawCircle(p, 13, _fill(cream));
  }
  _oval(c, 500, 682, 300, 200, _fill(cream));
  for (final m in _sides) {
    final x = 500 + m * 105;
    _oval(c, x, 560, 74, 92, _fill(eye));
    c.drawCircle(Offset(x - 12, 538), 15, _fill(0xFFFFFFFF));
    c.drawCircle(Offset(x + 14, 578), 7, _fill(0xFFFFFFFF));
    _oval(c, 500 + m * 178, 640, 82, 46, _fill(0x88F49A92));
  }
  _oval(c, 500, 640, 70, 46, _fill(nose));
  c.drawCircle(const Offset(486, 632), 8, _fill(0x66FFFFFF));
  c.drawPath(
      Path()
        ..moveTo(462, 690)
        ..quadraticBezierTo(500, 722, 538, 690),
      _stroke(nose, 10));
}

/// B: sticker có viền, vui hơn.
void paintOptionB(Canvas c) {
  const line = 0xFF4B2E22, fur = 0xFFB86B3D, cream = 0xFFFFF4E2;
  const antler = 0xFFF0CF96, inner = 0xFFF7B2A4, leaf = 0xFF79C26E;
  final o = _stroke(line, 14);

  for (final m in _sides) {
    final x = 500 + m * 125;
    final p = Path()
      ..moveTo(x, 400)
      ..lineTo(x - m * 6, 232)
      ..moveTo(x - m * 3, 292)
      ..lineTo(x + m * 58, 252);
    c.drawPath(p, _stroke(line, 64));
    c.drawPath(p, _stroke(antler, 38));
  }
  final leafPath = Path()
    ..moveTo(684, 246)
    ..quadraticBezierTo(728, 170, 800, 196)
    ..quadraticBezierTo(760, 270, 684, 246)
    ..close();
  c.drawPath(leafPath, _fill(leaf));
  c.drawPath(leafPath, _stroke(line, 10));
  c.drawLine(const Offset(700, 240), const Offset(778, 204),
      _stroke(0xFF4E8F47, 6));

  for (final m in _sides) {
    _oval(c, 500 + m * 268, 448, 130, 240, _fill(fur), rot: m * 1.05);
    _oval(c, 500 + m * 268, 448, 130, 240, o, rot: m * 1.05);
    _oval(c, 500 + m * 268, 448, 62, 148, _fill(inner), rot: m * 1.05);
  }
  final head = Path()
    ..addOval(Rect.fromCenter(
        center: const Offset(500, 585), width: 560, height: 470));
  c.drawPath(head, _fill(fur));
  c.drawPath(head, o);
  final tuft = Path()
    ..moveTo(448, 368)
    ..quadraticBezierTo(476, 296, 500, 350)
    ..quadraticBezierTo(526, 292, 554, 368);
  c.drawPath(Path.from(tuft)..close(), _fill(fur));
  c.drawPath(tuft, _stroke(line, 12));

  _oval(c, 500, 692, 320, 210, _fill(cream));
  _oval(c, 500, 692, 320, 210, _stroke(line, 10));
  for (final m in _sides) {
    final x = 500 + m * 112;
    _oval(c, x, 562, 92, 112, _fill(line));
    c.drawCircle(Offset(x - 16, 536), 19, _fill(0xFFFFFFFF));
    c.drawCircle(Offset(x + 16, 586), 9, _fill(0xFFFFFFFF));
    _oval(c, 500 + m * 190, 648, 84, 48, _fill(0x99F38E86));
  }
  _oval(c, 500, 648, 78, 50, _fill(line));
  c.drawCircle(const Offset(485, 640), 9, _fill(0x77FFFFFF));
  final mouth = Path()
    ..moveTo(456, 696)
    ..quadraticBezierTo(500, 768, 544, 696)
    ..close();
  c.drawPath(mouth, _fill(0xFF6B2E26));
  c.save();
  c.clipPath(mouth);
  _oval(c, 500, 740, 64, 44, _fill(0xFFF28C8C));
  c.restore();
  c.drawPath(mouth, _stroke(line, 9));
}

/// C: hình học tối giản.
void paintOptionC(Canvas c) {
  const fur = 0xFFD99A5B, inner = 0xFFF3CFA6, cream = 0xFFF8EBD6;
  const antler = 0xFFF1D7AE, eye = 0xFF2E2420, nose = 0xFF4A3022;

  final a = _stroke(antler, 30);
  for (final m in _sides) {
    final x = 500 + m * 112;
    c.drawLine(Offset(x, 380), Offset(x, 240), a);
    c.drawLine(Offset(x, 300), Offset(x + m * 62, 240), a);
  }
  for (final m in _sides) {
    c.save();
    c.translate(500 + m * 238, 452);
    c.rotate(m * 0.95);
    final ear = Path()
      ..moveTo(0, -122)
      ..quadraticBezierTo(74, 0, 0, 122)
      ..quadraticBezierTo(-74, 0, 0, -122)
      ..close();
    c.drawPath(ear, _fill(fur));
    c.scale(0.55);
    c.drawPath(ear, _fill(inner));
    c.restore();
  }
  c.drawCircle(const Offset(500, 578), 248, _fill(fur));
  for (final p in const [Offset(478, 400), Offset(522, 400), Offset(500, 432)]) {
    c.drawCircle(p, 11, _fill(cream));
  }
  _oval(c, 500, 684, 292, 196, _fill(cream));
  for (final m in _sides) {
    final x = 500 + m * 96;
    c.drawCircle(Offset(x, 562), 28, _fill(eye));
    c.drawCircle(Offset(x - 9, 553), 7, _fill(0xFFFFFFFF));
  }
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: const Offset(500, 642), width: 60, height: 38),
          const Radius.circular(19)),
      _fill(nose));
  c.drawPath(
      Path()
        ..moveTo(474, 692)
        ..quadraticBezierTo(500, 710, 526, 692),
      _stroke(nose, 8));
}
