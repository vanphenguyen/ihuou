import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../logic/avatar_crop.dart';
import '../models/avatar.dart';

/// Vẽ khung cắt ảnh đại diện: ảnh gốc theo [crop], rồi phủ tối phần nằm ngoài
/// khung tròn hoặc vuông bo góc.
///
/// Cả khung là vùng sẽ được lưu (xem `AvatarCrop.sourceRect`). Phần bị phủ tối
/// ở bốn góc chính là phần sẽ trong suốt (khung tròn) hoặc bị bo bỏ khi hiển
/// thị (khung vuông), nên người dùng thấy đúng kết quả cuối.
class AvatarCropPainter extends CustomPainter {
  const AvatarCropPainter({
    required this.image,
    required this.crop,
    required this.shape,
    required this.scrim,
    required this.outline,
  });

  final ui.Image image;
  final AvatarCrop crop;
  final AvatarShape shape;

  /// Màu phủ ngoài khung.
  final Color scrim;

  /// Màu viền khung.
  final Color outline;

  /// Độ bo góc của khung vuông, theo cạnh. Trùng với `AvatarView`.
  static const double squareRadiusFactor = 0.28;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final source = crop.sourceRect(
      Size(image.width.toDouble(), image.height.toDouble()),
    );
    canvas.drawImageRect(
      image,
      source,
      bounds,
      Paint()
        ..isAntiAlias = true
        ..filterQuality = FilterQuality.medium,
    );

    final hole = _hole(bounds);
    final mask = Path.combine(
      PathOperation.difference,
      Path()..addRect(bounds),
      hole,
    );
    canvas.drawPath(mask, Paint()..color = scrim);
    canvas.drawPath(
      hole,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = outline,
    );
  }

  Path _hole(Rect bounds) {
    if (shape == AvatarShape.circle) return Path()..addOval(bounds);
    return Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          bounds,
          Radius.circular(bounds.width * squareRadiusFactor),
        ),
      );
  }

  @override
  bool shouldRepaint(AvatarCropPainter old) =>
      old.image != image ||
      old.crop != crop ||
      old.shape != shape ||
      old.scrim != scrim ||
      old.outline != outline;
}
