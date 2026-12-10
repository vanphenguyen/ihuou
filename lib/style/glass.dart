import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Một tấm nền đặc có viền mảnh, góc squircle.
///
/// Tên cũ là "kính" (Liquid Glass). Bản thiết kế mới bỏ hẳn làm mờ: học sinh
/// hay dùng iPhone cũ, và chữ trên nền mờ khó đọc. Không còn [BackdropFilter]
/// nên đặt bao nhiêu tấm cũng được.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = Radii.panel,
    this.padding,
    this.sigma,
    this.opaque = false,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Độ mờ riêng. Để null thì lấy theo theme đang dùng.
  final double? sigma;

  /// Vẽ nền đặc, không làm mờ. Dùng cho chỗ nằm trong danh sách cuộn.
  final bool opaque;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final borderRadius = BorderRadius.circular(radius);
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(Insets.screen),
      child: child,
    );

    // Không làm mờ nữa (máy cũ chạy chậm, chữ trên kính khó đọc). Giữ tên lớp
    // để các màn hình cũ vẫn chạy; [sigma] và [opaque] được giữ cho tương
    // thích nhưng không còn tác dụng.
    // Theme cũ: đúng hình squircle viền 1pt như trước. Pixel Pop: góc vuông,
    // viền mảnh 1,4pt.
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.card,
        shape: t.square
            ? t.box(radius, side: BorderSide(color: t.separator))
            : RoundedSuperellipseBorder(
                borderRadius: borderRadius,
                side: BorderSide(color: t.separator),
              ),
      ),
      child: content,
    );
  }
}

/// Thẻ nội dung thường, nền đặc, góc squircle.
///
/// Dùng cho mọi thẻ nằm trong danh sách cuộn. Rẻ hơn [GlassSurface] rất nhiều
/// vì không làm mờ nền.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Insets.screen),
    this.radius = Radii.card,
    this.color,
    this.onTap,
    this.border,
    this.raised = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;
  final BorderSide? border;

  /// Thẻ cần nổi (tiết đang học, thẻ chính đầu Trang chủ). Chỉ có tác dụng ở
  /// theme kiểu khối (Pixel Pop): viền dày màu chữ chính và bóng đặc. Theme cũ
  /// bỏ qua tham số này.
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Thẻ nào cũng có viền mảnh, giống bản mẫu đã duyệt: nền thẻ trắng trên
    // nền nhạt rất dễ lẫn nếu thiếu viền. Theme cũ: đúng squircle như trước.
    final shape = t.box(
      radius,
      side: border ?? BorderSide(color: t.separator),
      raised: raised,
    );
    return Material(
      color: color ?? t.card,
      shape: shape,
      clipBehavior: t.clip,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Nền đặc của màn hình, theo màu nền của theme.
///
/// Trước đây là nền chuyển màu cho lớp kính. Giờ chỉ còn một màu, giữ tên
/// lớp để các màn hình cũ không phải sửa.
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final grid = t.grid;
    // Theme cũ: đúng một ColoredBox như trước.
    if (!t.shape.dotGrid || grid == null) {
      return ColoredBox(color: t.background, child: child);
    }
    // Pixel Pop: lưới chấm thưa 24pt, chỉ để trang trí. Chấm rất nhạt (đo ở
    // test: dưới 1,3:1 so với nền) nên không làm chữ khó đọc.
    return CustomPaint(
      painter: DotGridPainter(background: t.background, dot: grid),
      child: child,
    );
  }
}

/// Vẽ nền một màu kèm lưới chấm vuông thưa (Pixel Pop).
class DotGridPainter extends CustomPainter {
  const DotGridPainter({
    required this.background,
    required this.dot,
    this.step = 24,
    this.size = 1.5,
  });

  final Color background;
  final Color dot;

  /// Khoảng cách giữa hai chấm (pt).
  final double step;

  /// Cạnh của một chấm vuông (pt).
  final double size;

  @override
  void paint(Canvas canvas, Size area) {
    canvas.drawRect(Offset.zero & area, Paint()..color = background);
    final p = Paint()..color = dot;
    for (var y = step / 2; y < area.height; y += step) {
      for (var x = step / 2; x < area.width; x += step) {
        canvas.drawRect(Rect.fromLTWH(x, y, size, size), p);
      }
    }
  }

  @override
  bool shouldRepaint(DotGridPainter old) =>
      old.background != background ||
      old.dot != dot ||
      old.step != step ||
      old.size != size;
}
