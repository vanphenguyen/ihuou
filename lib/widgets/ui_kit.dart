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
            child: Semantics(
              header: true,
              // Chữ lớn (2,0): thu nhỏ cho vừa một dòng thay vì gãy giữa
              // chữ "Schedul / e" (L-07).
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  title,
                  maxLines: 1,
                  softWrap: false,
                  style: uiText(30, FontWeight.w900, t.label),
                ),
              ),
            ),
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
        MediaQuery.textScalerOf(context).scale(10) <
            10 * hideLabelFromScale;
    if (showLabel) {
      final pill = Material(
        color: filled ? t.accent : t.card,
        shape: StadiumBorder(
          side: filled ? BorderSide.none : BorderSide(color: t.separator),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: Insets.minTouch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 22, color: filled ? t.onAccent : t.label),
                  const SizedBox(width: 6),
                  Text(
                    label!,
                    maxLines: 1,
                    softWrap: false,
                    style: uiText(
                      15,
                      FontWeight.w800,
                      filled ? t.onAccent : t.label,
                    ),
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
      color: filled ? t.accent : t.card,
      shape: CircleBorder(
        side: filled ? BorderSide.none : BorderSide(color: t.separator),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: Insets.minTouch,
          height: Insets.minTouch,
          child: Icon(icon, size: 26, color: filled ? t.onAccent : t.label),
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
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: t.card,
        shape: StadiumBorder(side: BorderSide(color: t.separator)),
      ),
      child: Row(
        children: [
          for (final (value, label) in options)
            Expanded(
              child: Semantics(
                selected: value == selected,
                button: true,
                child: Material(
                  color: value == selected ? t.accent : Colors.transparent,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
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
                            label,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            style: uiText(
                              15,
                              FontWeight.w800,
                              value == selected
                                  ? t.onAccent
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
              child: Text(title, style: uiText(20, FontWeight.w800, t.label)),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: Text(action!, style: uiText(15, FontWeight.w700, t.accent)),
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
    final text = Semantics(
      header: true,
      child: Text(
        label,
        style: uiText(15, FontWeight.w800, color ?? t.secondaryLabel),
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
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      child: Text(
        label,
        style: uiText(13, FontWeight.w800, readableOn(fg, bg)),
      ),
    ),
  );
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
