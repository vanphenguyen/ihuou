import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Một mặt kính theo kiểu Liquid Glass của iOS.
///
/// Cách vẽ: cắt góc squircle, làm mờ phần phía sau, tăng độ rực màu, phủ một
/// lớp sáng dần từ trên xuống, rồi viền một đường mảnh.
///
/// GIÁ PHẢI TRẢ: mỗi mặt kính tốn **một lần sao chép nền**. Cả một khung hình
/// chỉ nên có 1-2 lần. **Không bao giờ** đặt widget này trong từng dòng của
/// [ListView]: mỗi dòng sẽ là một lần sao chép và app sẽ giật.
///
/// Khi người dùng bật "Giảm độ trong suốt" của iOS, widget tự vẽ nền đặc thay
/// vì làm mờ (BRD 8.7 về khả năng tiếp cận).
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

    // Người dùng tắt hiệu ứng trong suốt, hoặc chỗ gọi yêu cầu nền đặc.
    final reduceTransparency = MediaQuery.maybeOf(context) != null &&
        MediaQuery.of(context).highContrast;
    if (opaque || reduceTransparency) {
      return DecoratedBox(
        decoration: ShapeDecoration(
          color: t.card,
          shape: RoundedSuperellipseBorder(
            borderRadius: borderRadius,
            side: BorderSide(color: t.separator, width: 0.5),
          ),
        ),
        child: content,
      );
    }

    return ClipRSuperellipse(
      borderRadius: borderRadius,
      child: BackdropFilter(
        // compose: làm mờ và tăng độ rực trong cùng một bước, nên chỉ tốn một
        // lần sao chép nền thay vì hai.
        filter: ui.ImageFilter.compose(
          outer: ui.ColorFilter.matrix(_saturationMatrix(t.saturation)),
          inner: ui.ImageFilter.blur(
            sigmaX: sigma ?? t.glassSigma,
            sigmaY: sigma ?? t.glassSigma,
            // Không có clamp thì mép vùng mờ bị viền tối.
            tileMode: TileMode.clamp,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: t.glassTint,
            borderRadius: borderRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: t.isDark
                  ? const [Color(0x24FFFFFF), Color(0x05FFFFFF)]
                  : const [Color(0x5CFFFFFF), Color(0x0AFFFFFF)],
            ),
            border: Border.all(color: t.glassBorder, width: 0.5),
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Ma trận tăng độ rực màu, giữ nguyên độ sáng (trọng số Rec. 709).
List<double> _saturationMatrix(double s) {
  const lr = 0.2126, lg = 0.7152, lb = 0.0722;
  return <double>[
    (1 - s) * lr + s, (1 - s) * lg, (1 - s) * lb, 0, 0, //
    (1 - s) * lr, (1 - s) * lg + s, (1 - s) * lb, 0, 0, //
    (1 - s) * lr, (1 - s) * lg, (1 - s) * lb + s, 0, 0, //
    0, 0, 0, 1, 0, //
  ];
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
    final shape = RoundedSuperellipseBorder(
      borderRadius: BorderRadius.circular(radius),
      side: border ?? BorderSide.none,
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

/// Nền chuyển màu nhạt phía sau lớp kính.
///
/// Lớp kính chỉ ra dáng khi phía sau có màu để làm mờ, nên các màn hình chính
/// đặt nền này ở dưới cùng.
class GlassBackdrop extends StatelessWidget {
  const GlassBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: t.isDark
              ? [
                  Color.alphaBlend(t.accent.withValues(alpha: 0.18), t.background),
                  t.background,
                ]
              : [
                  Color.alphaBlend(t.accent.withValues(alpha: 0.12), t.background),
                  t.background,
                ],
        ),
      ),
      child: child,
    );
  }
}
