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
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.card,
        shape: RoundedSuperellipseBorder(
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
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final VoidCallback? onTap;
  final BorderSide? border;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Thẻ nào cũng có viền mảnh, giống bản mẫu đã duyệt: nền thẻ trắng trên
    // nền nhạt rất dễ lẫn nếu thiếu viền.
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border ?? BorderSide(color: t.separator),
    );
    return Material(
      color: color ?? t.card,
      shape: shape,
      clipBehavior: Clip.antiAlias,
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
  Widget build(BuildContext context) =>
      ColoredBox(color: context.glass.background, child: child);
}
