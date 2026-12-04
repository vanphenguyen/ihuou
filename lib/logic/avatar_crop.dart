import 'dart:math' as math;
import 'dart:ui' show Offset, Rect, Size;

/// Vùng ảnh được chọn làm ảnh đại diện (BR-21).
///
/// Vùng luôn là một hình vuông nằm trọn trong ảnh gốc. Cạnh của nó là cạnh
/// ngắn nhất của ảnh chia cho [zoom], nên thu phóng 1 lần là cắt đủ khổ ảnh và
/// không bao giờ có viền trống. Toàn bộ phép tính nằm ở đây, tách khỏi giao
/// diện, để màn hình cắt ảnh và bước lưu ảnh dùng chung một công thức: người
/// dùng thấy gì trong khung thì lưu đúng như vậy.
class AvatarCrop {
  const AvatarCrop({required this.center, this.zoom = 1});

  /// Tâm vùng cắt, tính bằng điểm ảnh của ảnh gốc.
  final Offset center;

  /// 1 = vùng cắt rộng nhất có thể. Càng lớn càng phóng to.
  final double zoom;

  static const double maxZoom = 6;

  /// Vùng mặc định khi vừa mở ảnh.
  ///
  /// Ảnh ngang lấy giữa ảnh. Ảnh đứng (chân dung) lấy lệch lên trên, vì mặt
  /// người thường nằm ở nửa trên của ảnh đứng.
  factory AvatarCrop.initial(Size image) {
    final side = math.min(image.width, image.height);
    final slackX = image.width - side;
    final slackY = image.height - side;
    return AvatarCrop(
      center: Offset(side / 2 + slackX * 0.5, side / 2 + slackY * 0.25),
    );
  }

  /// Cạnh vùng cắt, tính bằng điểm ảnh của ảnh gốc.
  double side(Size image) => math.min(image.width, image.height) / zoom;

  /// Đưa thu phóng và tâm về khoảng hợp lệ, để vùng cắt không tràn ra ngoài.
  AvatarCrop clamped(Size image) {
    final z = zoom.isNaN ? 1.0 : zoom.clamp(1.0, maxZoom).toDouble();
    final half = math.min(image.width, image.height) / z / 2;
    final cx = center.dx.isNaN ? image.width / 2 : center.dx;
    final cy = center.dy.isNaN ? image.height / 2 : center.dy;
    return AvatarCrop(
      center: Offset(
        cx.clamp(half, image.width - half).toDouble(),
        cy.clamp(half, image.height - half).toDouble(),
      ),
      zoom: z,
    );
  }

  /// Vùng vuông của ảnh gốc sẽ được lưu.
  Rect sourceRect(Size image) {
    final c = clamped(image);
    final s = c.side(image);
    return Rect.fromCenter(center: c.center, width: s, height: s);
  }

  /// Kéo ảnh một đoạn [delta] (điểm ảnh màn hình) trong khung [viewport].
  ///
  /// Ngón tay kéo ảnh sang phải thì vùng cắt dịch sang trái, nên dấu bị đảo.
  AvatarCrop panned(Offset delta, double viewport, Size image) {
    final ratio = side(image) / viewport;
    return AvatarCrop(
      center: center - delta * ratio,
      zoom: zoom,
    ).clamped(image);
  }

  /// Đổi thu phóng sang [newZoom], giữ nguyên điểm ảnh đang nằm dưới
  /// [focal] (toạ độ trong khung, từ 0 tới 1 mỗi chiều).
  AvatarCrop zoomedAt(double newZoom, Offset focal, Size image) {
    final before = clamped(image);
    final oldSide = before.side(image);
    final topLeft = before.center - Offset(oldSide / 2, oldSide / 2);
    final anchor = topLeft + Offset(focal.dx * oldSide, focal.dy * oldSide);
    final next = AvatarCrop(center: before.center, zoom: newZoom).clamped(image);
    final newSide = next.side(image);
    final newTopLeft = anchor - Offset(focal.dx * newSide, focal.dy * newSide);
    return AvatarCrop(
      center: newTopLeft + Offset(newSide / 2, newSide / 2),
      zoom: next.zoom,
    ).clamped(image);
  }

  @override
  bool operator ==(Object other) =>
      other is AvatarCrop && other.center == center && other.zoom == zoom;

  @override
  int get hashCode => Object.hash(center, zoom);

  @override
  String toString() => 'AvatarCrop($center, x$zoom)';
}
