import 'package:material_ui/material_ui.dart';

import '../style/tokens.dart';
import 'subject_icon.dart';

export 'subject_icon.dart';

/// Các mảnh giao diện theo bản mẫu đã duyệt (tool/mockup/).
///
/// Nền đặc, viền mảnh, chữ thường 17pt, chữ phụ ít nhất 13pt. Không đặt chiều
/// cao cố định cho chỗ có chữ: chỉ đặt chiều cao *tối thiểu* 44pt cho vùng bấm.

/// Kiểu chữ Nunito với cỡ và độ đậm cho trước.
TextStyle uiText(double size, FontWeight weight, Color color) => TextStyle(
  fontFamily: 'Nunito',
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: 1.25,
);

/// Tiêu đề lớn đầu thẻ, kèm nút tròn ở bên phải nếu có.
class PageHeader extends StatelessWidget {
  const PageHeader(
    this.title, {
    super.key,
    this.actionIcon,
    this.actionTooltip,
    this.onAction,
    this.trailing,
  });

  final String title;
  final IconData? actionIcon;
  final String? actionTooltip;
  final VoidCallback? onAction;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(header: true, child: _PageTitle(title, t.label)),
          ),
          ?trailing,
          if (actionIcon != null)
            RoundButton(
              icon: actionIcon!,
              tooltip: actionTooltip,
              onPressed: onAction,
              filled: true,
            ),
        ],
      ),
    );
  }
}

/// Chữ tiêu đề trang: xuống tối đa 2 dòng, ngắt theo từ.
///
/// Trước đây tiêu đề bị ép vào một dòng bằng FittedBox, nên ở cỡ chữ hệ thống
/// lớn nó bị thu nhỏ quá tay: đo thật với phông Nunito, "Việc cần làm" ở chữ
/// x3 trên iPhone 375pt chỉ còn khoảng 39pt trong khi chữ thân bài là 51pt
/// (Apple HIG, Typography: giữ thứ bậc thông tin ở mọi cỡ chữ).
///
/// Cách làm, theo thứ tự: (1) 30pt nếu vừa một dòng; (2) một dòng nếu chỉ cần
/// thu nhẹ, không dưới [_oneLineFloor] (giữ cách cũ ở chữ thường); (3) hai
/// dòng, giữ 30pt nếu vừa, không thì thu nhỏ nhưng không dưới [_floorSize]
/// (lớn hơn rõ chữ thân bài 17pt); (4) dưới mức đó thì cho thêm dòng thay vì
/// thu nhỏ tiếp. Chỉ khi một từ đơn vẫn không vừa chiều ngang thì mới thu nhỏ
/// dưới sàn, vì không được gãy giữa chữ ("Schedul / e", L-07).
class _PageTitle extends StatelessWidget {
  const _PageTitle(this.title, this.color);

  final String title;
  final Color color;

  static const double _size = 30;

  /// Cỡ nhỏ nhất khi chỉ cần thu nhẹ để giữ một dòng (khoảng 87% của 30pt).
  static const double _oneLineFloor = 26;

  /// Cỡ nhỏ nhất khi chỉ cần thu cho vừa 2 dòng (cỡ Title 3 của iOS).
  static const double _floorSize = 20;

  /// Cỡ nhỏ nhất tuyệt đối, khi một từ đơn không vừa ngay cả ở [_floorSize].
  static const double _minSize = 10;

  static const int _maxLines = 2;

  /// Chọn cỡ chữ (trước khi nhân hệ số chữ hệ thống) và có giới hạn 2 dòng hay
  /// không. Đo bằng [TextPainter] với đúng bộ phóng chữ của máy.
  static ({double size, bool limitLines}) fit(
    String title,
    double width,
    TextScaler scaler,
    TextDirection dir,
    TextStyle base,
  ) {
    if (!width.isFinite) return (size: _size, limitLines: false);
    final words = title.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);

    // Đo bằng đúng kiểu chữ sẽ vẽ: chữ thật thừa hưởng DefaultTextStyle (có
    // thể có letterSpacing), nên đo thiếu phần đó thì từ vừa sát mép sẽ bị gãy.
    TextPainter painter(String text, double size, {int? maxLines}) =>
        TextPainter(
          text: TextSpan(
            text: text,
            style: base.merge(
              uiText(size, FontWeight.w900, const Color(0xFF000000)),
            ),
          ),
          textDirection: dir,
          textScaler: scaler,
          maxLines: maxLines,
        );

    bool wordsFit(double size) {
      for (final w in words) {
        final p = painter(w, size)..layout();
        final wide = p.width;
        p.dispose();
        if (wide > width) return false;
      }
      return true;
    }

    bool fits(double size, int lines) {
      final p = painter(title, size, maxLines: lines)..layout(maxWidth: width);
      final ok = !p.didExceedMaxLines;
      p.dispose();
      return ok;
    }

    bool oneLine(double size) => wordsFit(size) && fits(size, 1);
    bool ok(double size) => wordsFit(size) && fits(size, _maxLines);

    // Cỡ lớn nhất trong [lo, hi] thỏa [test], biết test(lo) đúng.
    double largest(double lo, double hi, bool Function(double) test) {
      for (var i = 0; i < 10; i++) {
        final mid = (lo + hi) / 2;
        if (test(mid)) {
          lo = mid;
        } else {
          hi = mid;
        }
      }
      return lo;
    }

    // 1) Vừa một dòng ở cỡ đầy đủ.
    if (oneLine(_size)) return (size: _size, limitLines: true);
    // 2) Một dòng nếu chỉ cần thu nhẹ. Giữ cách cũ ở chữ thường, để tiêu đề
    //    ngắn không bị ngắt dòng vô cớ trên iPhone 375pt (nút "Lịch thi" cạnh
    //    tiêu đề "Việc cần làm" chỉ làm tiêu đề thu còn khoảng 28pt).
    if (oneLine(_oneLineFloor)) {
      return (size: largest(_oneLineFloor, _size, oneLine), limitLines: true);
    }
    // 3) Chữ hệ thống lớn: xuống 2 dòng thay vì thu nhỏ nhiều.
    if (ok(_size)) return (size: _size, limitLines: true);
    if (ok(_floorSize)) {
      return (size: largest(_floorSize, _size, ok), limitLines: true);
    }
    // Hai dòng không đủ ở cỡ sàn: giữ cỡ sàn, cho thêm dòng nếu cần.
    if (wordsFit(_floorSize)) return (size: _floorSize, limitLines: false);
    // Một từ đơn không vừa: thu nhỏ vừa đủ để từ đó nằm gọn một dòng.
    if (!wordsFit(_minSize)) return (size: _minSize, limitLines: false);
    return (size: largest(_minSize, _floorSize, wordsFit), limitLines: false);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final dir = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final f = fit(
          title,
          box.maxWidth,
          scaler,
          dir,
          DefaultTextStyle.of(context).style,
        );
        return Text(
          title,
          maxLines: f.limitLines ? _maxLines : null,
          style: uiText(f.size, FontWeight.w900, color),
        );
      },
    );
  }
}

/// Nút tròn 44pt: nút Thêm (đặc) hoặc nút mũi tên (viền).
///
/// Có [label] thì nút thành viên thuốc "icon + chữ ngắn", để người dùng khỏi
/// phải đoán hai tờ giấy hay hình lịch nghĩa là gì (B5). Chữ ngắn chỉ hiện khi
/// cỡ chữ của máy dưới 1,5 lần: chữ to thì quay về nút tròn chỉ có icon, để
/// thanh tiêu đề không tràn. Dù hiện chữ hay không, [tooltip] vẫn là nhãn đầy đủ
/// cho VoiceOver.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    this.tooltip,
    this.onPressed,
    this.filled = false,
    this.label,
  });

  final IconData icon;
  final String? tooltip;
  final VoidCallback? onPressed;
  final bool filled;

  /// Chữ ngắn cạnh icon, ví dụ "Chép ngày". Null thì nút chỉ có icon.
  final String? label;

  /// Từ cỡ chữ này trở lên thì bỏ chữ ngắn, chỉ giữ icon.
  static const double hideLabelFromScale = 1.5;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final showLabel =
        label != null &&
        MediaQuery.textScalerOf(context).scale(10) < 10 * hideLabelFromScale;
    // Nút đặc: theme cũ dùng màu nhấn như trước; Pixel Pop dùng khối xanh lá
    // có viền dày và bóng đặc (ảnh mẫu bản 2, nút "+").
    final bg = filled ? (t.shape.fillNow ?? t.accent) : t.card;
    final fg = filled ? (t.shape.onFill ?? t.onAccent) : t.label;
    final side = filled ? BorderSide.none : BorderSide(color: t.separator);
    if (showLabel) {
      final pill = Material(
        color: bg,
        shape: t.pill(side: side, raised: filled),
        clipBehavior: t.clip,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: fg),
                  const SizedBox(width: 6),
                  Text(
                    label!,
                    maxLines: 1,
                    softWrap: false,
                    style: uiText(15, FontWeight.w800, fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      // VoiceOver đọc nhãn đầy đủ (tooltip), không đọc chữ ngắn.
      return Semantics(
        button: true,
        label: tooltip ?? label,
        excludeSemantics: true,
        onTap: onPressed,
        child: Tooltip(message: tooltip ?? label!, child: pill),
      );
    }
    final button = Material(
      color: bg,
      shape: t.circle(side: side, raised: filled),
      clipBehavior: t.clip,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: Insets.minTouch,
          height: Insets.minTouch,
          child: Icon(icon, size: 26, color: fg),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }
}

/// Nút chuyển 2-3 lựa chọn dạng viên thuốc (Ngày/Tuần, Tất cả/Bài tập...).
class PillSegments<T> extends StatelessWidget {
  const PillSegments({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Theme cũ: đúng viên thuốc như trước (t.pill trả về StadiumBorder).
    // Pixel Pop: khung vuông viền mảnh, mục đang chọn là khối vàng viền dày có
    // bóng đặc, nhãn viết hoa bằng phông pixel.
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: t.card,
        shape: t.pill(side: BorderSide(color: t.separator)),
      ),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: Semantics(
                selected: value == selected,
                button: true,
                child: Material(
                  color: value == selected ? t.blockFill : Colors.transparent,
                  shape: t.pill(raised: value == selected),
                  clipBehavior: t.clip,
                  child: InkWell(
                    onTap: () => onChanged(value),
                    child: ConstrainedBox(
                      // Vùng bấm tối thiểu 44pt (L-08).
                      constraints: const BoxConstraints(
                        minHeight: Insets.minTouch,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 6,
                        ),
                        // Chữ lớn: thu nhỏ nhãn cho vừa, không gãy giữa chữ
                        // ("Home / work", L-16).
                        child: _FitLabel(
                          child: Text(
                            t.caps(label),
                            semanticsLabel: t.capsSemantics(label),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: t.pixelLabel(
                              uiText(
                                15,
                                FontWeight.w800,
                                value == selected
                                    ? t.onBlockFill
                                    : t.secondaryLabel,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tiêu đề một mục ("Lịch hôm nay"), kèm chữ bấm được ở bên phải.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              // Pixel Pop: "LỊCH HÔM NAY" viết hoa bằng phông pixel (ảnh mẫu
              // bản 2). Theme cũ: đúng Nunito 20 như trước.
              child: Text(
                t.caps(title),
                semanticsLabel: t.capsSemantics(title),
                style: t.pixelLabel(
                  uiText(20, FontWeight.w800, t.label),
                  size: 18,
                ),
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: Text(
                t.caps(action!),
                semanticsLabel: t.capsSemantics(action!),
                style: t.pixelLabel(uiText(15, FontWeight.w700, t.accent)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Nhãn nhóm nhỏ ("Buổi sáng", "Học tập").
class GroupLabel extends StatelessWidget {
  const GroupLabel(this.label, {super.key, this.color, this.line = false});

  final String label;
  final Color? color;

  /// Có đường kẻ chạy tiếp bên phải hay không.
  final bool line;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Pixel Pop: "BUỔI SÁNG" viết hoa bằng phông pixel, màu chữ chính (ảnh
    // mẫu bản 2). Theme cũ: đúng như trước.
    final text = Semantics(
      header: true,
      child: Text(
        t.caps(label),
        semanticsLabel: t.capsSemantics(label),
        style: t.pixelLabel(
          uiText(
            15,
            FontWeight.w800,
            color ?? (t.square ? t.label : t.secondaryLabel),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 10, 0, 8),
      child: line
          ? Row(
              children: [
                Flexible(child: text),
                const SizedBox(width: 10),
                Expanded(child: Container(height: 1, color: t.separator)),
              ],
            )
          : text,
    );
  }
}

/// Viên nhãn có chữ ("Đang học", "Nghỉ"). Chữ luôn đủ tương phản với nền.
class TagChip extends StatelessWidget {
  const TagChip(this.label, {super.key, required this.bg, required this.fg});

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Theme cũ: đúng viên thuốc không viền như trước. Pixel Pop: nhãn vuông
    // viền mảnh, chữ pixel viết hoa ("ĐANG HỌC").
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: bg,
        shape: t.pill(
          side: t.square ? BorderSide(color: t.label) : BorderSide.none,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          t.caps(label),
          semanticsLabel: t.capsSemantics(label),
          style: t.pixelLabel(
            uiText(13, FontWeight.w800, readableOn(fg, bg)),
            size: 14,
          ),
        ),
      ),
    );
  }
}

/// Ô vuông icon môn học: icon màu môn trên nền màu môn pha nhạt.
class SubjectTile extends StatelessWidget {
  const SubjectTile({
    super.key,
    required this.colorValue,
    required this.name,
    this.size = 44,
  });

  /// Màu môn (ARGB). Null khi tiết trống hoặc không rõ môn.
  final int? colorValue;
  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final c = colorValue;
    // Pixel Pop: khối màu môn ĐẶC (màu người dùng chọn, không đổi) có viền,
    // icon đen hoặc trắng tự chọn cho đủ tương phản ([inkOnColor]).
    if (t.shape.solidSubjects) {
      final fill = c == null ? t.background : Color(c).withAlpha(255);
      return ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: ShapeDecoration(
            color: fill,
            shape: t.box(0, side: t.thin(t.label)),
          ),
          child: Icon(
            subjectIcon(name),
            color: c == null ? t.secondaryLabel : inkOnColor(fill),
            size: size * 0.55,
          ),
        ),
      );
    }
    final ink = c == null ? t.secondaryLabel : t.subjectTileInk(c);
    final fill = c == null ? t.background : t.subjectFill(c);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: ShapeDecoration(
          color: fill,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(size * 0.32),
          ),
        ),
        child: Icon(subjectIcon(name), color: ink, size: size * 0.55),
      ),
    );
  }
}

/// Đặt nhãn ở giữa; nếu nhãn rộng hơn chỗ trống thì thu nhỏ cho vừa một dòng.
class _FitLabel extends StatelessWidget {
  const _FitLabel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: FittedBox(fit: BoxFit.scaleDown, child: child),
  );
}
