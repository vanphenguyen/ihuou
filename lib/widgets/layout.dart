import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../style/tokens.dart';

/// Bố cục cho màn hình rộng (iPad).

/// Bề rộng tối đa của cột nội dung ở màn con (chữ quá dài rất khó đọc).
const double contentMaxWidth = 700;

/// Từ bề rộng này trở lên (iPad ngang), trang chính chia 2 cột (L-14).
const double wideLayoutMin = 1000;

/// Bề rộng tối đa mỗi cột khi chia 2 cột.
const double twoColumnMaxWidth = 520;

/// Khoảng cách giữa 2 cột.
const double twoColumnGap = 24;

/// Lề trái/phải để AppBar thẳng hàng với cột nội dung [contentMaxWidth]
/// nằm giữa màn hình (L-11). Màn hẹp: lề thường của AppBar (16).
double contentSideInset(double width, {double maxWidth = contentMaxWidth}) =>
    math.max(Insets.screen, (width - maxWidth) / 2 + Insets.screen);

/// AppBar của màn con, tiêu đề và nút thẳng lề với cột nội dung giữa màn.
///
/// Dùng giống `AppBar(title: ..., actions: ...)`. Trên iPhone kết quả giống
/// hệt AppBar thường.
class ContentAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ContentAppBar({
    super.key,
    required this.title,
    this.actions,
    this.bottom,
    this.maxWidth = contentMaxWidth,
  });

  final Widget title;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final double maxWidth;

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth.isFinite
          ? box.maxWidth
          : MediaQuery.sizeOf(context).width;
      final inset = contentSideInset(width, maxWidth: maxWidth);
      final canPop = ModalRoute.of(context)?.impliesAppBarDismissal ?? false;
      // Màn rộng: nút Quay lại nằm trong lề, sát mép trái cột nội dung, để
      // tiêu đề bắt đầu đúng chỗ nội dung bắt đầu.
      final roomy = canPop && inset >= kToolbarHeight + Insets.screen;
      return AppBar(
        leading: roomy
            ? const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BackButton(),
              )
            : null,
        leadingWidth: roomy ? inset : null,
        titleSpacing: roomy ? 0 : (canPop ? null : inset),
        title: title,
        actions: [
          ...?actions,
          SizedBox(width: math.max(0.0, inset - 8)),
        ],
        bottom: bottom,
      );
    },
  );
}

/// Hai cột cuộn độc lập cho iPad ngang: cột trái nội dung chính, cột phải
/// thông tin phụ. Màn hẹp hơn [wideLayoutMin] thì không dùng widget này.
class TwoColumnScroll extends StatelessWidget {
  const TwoColumnScroll({
    super.key,
    required this.left,
    required this.right,
    this.padding = const EdgeInsets.fromLTRB(20, 4, 20, Insets.xl),
  });

  final List<Widget> left;
  final List<Widget> right;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: twoColumnMaxWidth * 2 + twoColumnGap + 40,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              padding: padding.copyWith(right: twoColumnGap / 2),
              children: left,
            ),
          ),
          Expanded(
            child: ListView(
              padding: padding.copyWith(left: twoColumnGap / 2),
              children: right,
            ),
          ),
        ],
      ),
    ),
  );
}
