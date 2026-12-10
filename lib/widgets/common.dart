import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../style/glass.dart';
import '../style/mascot.dart';
import '../style/tokens.dart';

export '../style/mascot.dart' show MascotPose;

/// Tiêu đề của một nhóm nội dung.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing, this.subtitle});

  final String title;
  final Widget? trailing;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.only(
        left: Insets.xs,
        right: Insets.xs,
        bottom: Insets.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle!,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: t.secondaryLabel),
                    ),
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Màn hình hoặc danh sách chưa có dữ liệu.
///
/// BRD 8.6 yêu cầu trạng thái rỗng cũng phải dịch, nên luôn truyền chuỗi đã
/// dịch vào đây.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.title,
    this.hint,
    this.icon,
    this.action,
    this.pose = MascotPose.sitReading,
  });

  final String title;
  final String? hint;

  /// Giữ cho tương thích với màn hình cũ. Linh vật đã thay chỗ của icon.
  final IconData? icon;
  final Widget? action;

  /// Tư thế linh vật nhỏ phía trên chữ. Null thì không vẽ linh vật.
  final MascotPose? pose;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final p = pose;
    // Cuộn được: ở cỡ chữ lớn nhất, chữ cộng linh vật có thể cao hơn chỗ trống.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Insets.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (p != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.md),
                child: Mascot(p, size: 96),
              )
            else if (icon != null)
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.md),
                child: Icon(icon, size: 44, color: t.secondaryLabel),
              ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: Text(
                  hint!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: t.secondaryLabel),
                ),
              ),
            if (action != null)
              Padding(
                padding: const EdgeInsets.only(top: Insets.lg),
                child: action,
              ),
          ],
        ),
      ),
    );
  }
}

/// Dấu màu nhận diện môn học.
///
/// Luôn đi kèm chữ: BRD 8.7 không cho dùng màu làm tín hiệu duy nhất.
class ColorDot extends StatelessWidget {
  const ColorDot(this.color, {super.key, this.size = 10});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    // Pixel Pop: chấm vuông như điểm ảnh. Theme cũ: chấm tròn như trước.
    decoration: BoxDecoration(
      color: color,
      shape: context.glass.square ? BoxShape.rectangle : BoxShape.circle,
    ),
  );
}

/// Nhãn nhỏ cho trạng thái: nghỉ, đã đổi, học bù, quá hạn.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final bg = Color.alphaBlend(color.withValues(alpha: 0.14), t.card);
    // Màu do chỗ gọi truyền vào có thể quá nhạt: chỉnh cho chữ đủ 4,5:1.
    final fg = readableOn(color, bg);
    // Theme cũ: đúng viên thuốc như trước. Pixel Pop: nhãn vuông viền mảnh.
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: bg,
        shape: t.pill(side: t.square ? t.thin(fg) : BorderSide.none),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null)
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(icon, size: 16, color: fg),
              ),
            // Phải bọc [Flexible]: nhãn này hay nằm trong ô lịch rất hẹp, mà
            // chữ tiếng Anh dài hơn tiếng Việt ("Cancelled" so với "Nghỉ").
            // Không bọc thì chữ tràn ra ngoài ô. Cho xuống dòng chứ không cắt
            // chữ, vì mất chữ là mất thông tin trạng thái.
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Một dòng trong danh sách cài đặt.
///
/// Không đặt chiều cao cố định: ở cỡ chữ lớn nhất của iOS, chữ Body lên tới
/// 53pt nên dòng phải tự cao theo nội dung.
class AppRow extends StatelessWidget {
  const AppRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Insets.screen,
          vertical: Insets.md,
        ),
        child: Row(
          children: [
            if (leading != null)
              Padding(
                padding: const EdgeInsets.only(right: Insets.md),
                child: leading!,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.bodyLarge),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        subtitle!,
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: t.secondaryLabel),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              Padding(
                padding: const EdgeInsets.only(left: Insets.sm),
                child: trailing!,
              ),
          ],
        ),
      ),
    );
  }
}

/// Nhóm các dòng cài đặt trong một thẻ, có đường kẻ mảnh giữa các dòng.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        items.add(
          Padding(
            padding: const EdgeInsets.only(left: Insets.screen),
            child: Divider(height: 0.5, thickness: 0.5, color: t.separator),
          ),
        );
      }
      items.add(children[i]);
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(mainAxisSize: MainAxisSize.min, children: items),
    );
  }
}

/// Hỏi xác nhận trước một việc không lấy lại được.
///
/// BRD quy tắc 7.11 bắt buộc xác nhận với mọi thao tác xóa, thay thế hoặc khôi
/// phục dữ liệu diện rộng.
///
/// Hộp thích ứng theo nền tảng (Đợt 2, mục 2.2b): iPhone và iPad vẽ hộp kiểu
/// iOS (`CupertinoAlertDialog`), nền tảng khác vẽ hộp Material như cũ. Giữ
/// nguyên: luôn có nút Hủy ở bên trái, nút xóa màu `t.danger`, đóng hộp mà
/// không chọn thì trả về `false`.
///
/// Theo Apple HIG (Alerts): nút mặc định (chữ đậm) không được là nút xóa, nên
/// khi [destructive] thì nút Hủy là nút mặc định.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = true,
}) async {
  final t = context.glass;
  final platform = Theme.of(context).platform;
  final isIos =
      platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  // Hộp kiểu iOS tự đặt phông hệ thống riêng; chỉ đổi phông cho khớp phần còn
  // lại của app (Nunito, có đủ dấu tiếng Việt), giữ nguyên cỡ và độ đậm.
  const font = TextStyle(fontFamily: 'Nunito');
  final confirmColor = destructive ? t.danger : t.accent;

  // Hộp kiểu iOS có nền BÁN TRONG SUỐT (80% xám nhạt hoặc xám đậm, do gói
  // cupertino_ui tự vẽ, có làm mờ phía sau), nên màu nền thật của nó đổi theo
  // thứ nằm phía sau. Hộp Material cũ thì nền đặc `t.card`. Đo thật: nút "Hủy"
  // của Little Forest sáng chỉ đạt 4,51:1 trên trang trống và 3,93:1 khi phía
  // sau có mảng tối. Để chữ nút luôn đọc được (>= 4,5:1) dù phía sau là gì, đo
  // trên nền XẤU NHẤT mà hộp có thể có, rồi chỉnh màu nút cho đạt:
  //  - sáng: hộp phủ lên nền đen hoàn toàn = 80% của F2F2F2 = C2C2C2;
  //  - tối: lớp phủ mờ của iOS làm tối nền phía sau nên khó hơn 404040.
  // `readableOn` giữ nguyên sắc, chỉ đậm thêm một chút khi cần (tối đa khoảng
  // 25% về phía đen). Nền thường (trang trống) vẫn đạt dư. Kiểm ở
  // test/ios_dialog_contrast_test.dart.
  final iosFloor = t.isDark ? const Color(0xFF404040) : const Color(0xFFC2C2C2);
  final iosCancel = readableOn(t.accent, iosFloor);
  final iosConfirm = readableOn(confirmColor, iosFloor);

  final answer = await showAdaptiveDialog<bool>(
    context: context,
    // Chạm ra ngoài hộp = Hủy, như hộp xác nhận cũ (showAdaptiveDialog mặc
    // định không cho đóng kiểu này trên iOS).
    barrierDismissible: true,
    builder: (context) => AlertDialog.adaptive(
      title: Text(title, style: font),
      content: Text(message, style: font),
      actions: isIos
          ? [
              CupertinoDialogAction(
                isDefaultAction: destructive,
                textStyle: font.copyWith(color: iosCancel),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelLabel),
              ),
              CupertinoDialogAction(
                isDefaultAction: !destructive,
                isDestructiveAction: destructive,
                // Không dùng đỏ hệ thống của iOS (tương phản không đo được);
                // dùng `t.danger` của theme, đã chỉnh cho đạt 4,5:1.
                textStyle: font.copyWith(color: iosConfirm),
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(confirmLabel),
              ),
            ]
          : [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(cancelLabel),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                style: TextButton.styleFrom(foregroundColor: confirmColor),
                child: Text(confirmLabel),
              ),
            ],
    ),
  );
  return answer ?? false;
}

/// Theo dõi xem các ô nhập chữ trong một bảng nhập đã bị sửa chưa.
///
/// [AppField] tự đăng ký ô của nó vào đây khi nằm trong [showFormSheet], nên
/// các form dùng [AppField] không phải nối thêm gì. Mốc so sánh là chữ có sẵn
/// lúc ô hiện lần đầu: mở form sửa rồi không đổi gì thì vẫn là "chưa sửa".
class FormDirtyTracker {
  final Map<TextEditingController, String> _initial = {};

  void register(TextEditingController c) =>
      _initial.putIfAbsent(c, () => c.text);

  bool get isDirty => _initial.entries.any((e) => e.key.text != e.value);
}

/// Đưa [FormDirtyTracker] xuống các ô nhập bên trong một bảng nhập.
class FormDirtyScope extends InheritedWidget {
  const FormDirtyScope({
    super.key,
    required this.tracker,
    required super.child,
  });

  final FormDirtyTracker tracker;

  static FormDirtyTracker? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FormDirtyScope>()?.tracker;

  @override
  bool updateShouldNotify(FormDirtyScope oldWidget) =>
      tracker != oldWidget.tracker;
}

/// Mở một bảng nhập liệu trượt lên từ dưới.
///
/// Dùng cho mọi biểu mẫu thêm/sửa, để bàn phím không che nội dung. Đóng được
/// bằng nút Hủy (bên trái), vuốt xuống, chạm ra ngoài hoặc phím Back.
///
/// Trước đây bảng khóa hết các cách đóng trừ nút, vì vuốt nhầm từng làm mất
/// chữ đang gõ. Nay mọi cách đóng đều đi qua một chỗ: form chưa sửa thì đóng
/// ngay, đã sửa thì hỏi "Bỏ thay đổi?" (Apple HIG: sheets).
///
/// "Đã sửa" tính theo các [AppField] trong form, cộng thêm [isDirty] nếu form
/// có thay đổi không phải chữ (chọn ngày, công tắc...). Null nghĩa là chỉ tính
/// theo các ô chữ.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext) builder,
  bool Function()? isDirty,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Chạm ra ngoài đi qua PopScope bên dưới (barrier gọi maybePop).
    isDismissible: true,
    // Tự xử lý vuốt xuống: kéo gốc của bảng gọi Navigator.pop thẳng, bỏ qua
    // PopScope nên không hỏi xác nhận được.
    enableDrag: false,
    builder: (context) =>
        _FormSheet(title: title, builder: builder, isDirty: isDirty),
  );
}

class _FormSheet extends StatefulWidget {
  const _FormSheet({required this.title, required this.builder, this.isDirty});

  final String title;
  final Widget Function(BuildContext) builder;
  final bool Function()? isDirty;

  @override
  State<_FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<_FormSheet> {
  final FormDirtyTracker _tracker = FormDirtyTracker();
  bool _asking = false;
  double _dragged = 0;

  bool get _dirty => (widget.isDirty?.call() ?? false) || _tracker.isDirty;

  /// Bọc [child] để vuốt xuống đủ xa hoặc đủ nhanh thì đóng bảng.
  ///
  /// Đặt cả quanh bảng lẫn riêng quanh vạch kéo: form dài thì vùng cuộn bên
  /// trong thắng cử chỉ, nên vạch kéo là chỗ chắc chắn vuốt được.
  Widget _closeOnSwipeDown(Widget child) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onVerticalDragStart: (_) => _dragged = 0,
    onVerticalDragUpdate: (d) => _dragged += d.primaryDelta ?? 0,
    onVerticalDragEnd: (d) {
      if (_dragged > 80 || d.velocity.pixelsPerSecond.dy > 700) {
        _requestClose();
      }
    },
    child: child,
  );

  /// Chỗ duy nhất đóng bảng theo yêu cầu của người dùng.
  Future<void> _requestClose() async {
    if (_asking) return;
    final navigator = Navigator.of(context);
    if (!_dirty) {
      navigator.pop();
      return;
    }
    _asking = true;
    final l10n = AppLocalizations.of(context);
    final discard = await confirmAction(
      context,
      title: l10n.formDiscardTitle,
      message: l10n.formDiscardMessage,
      confirmLabel: l10n.formDiscardConfirm,
      cancelLabel: l10n.formKeepEditing,
    );
    _asking = false;
    if (discard && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestClose();
      },
      // Vùng cuộn bên trong thắng khi nội dung dài và đang cuộn, nên cuộn form
      // không đóng nhầm bảng.
      child: _closeOnSwipeDown(
        Padding(
          // Chừa chỗ cho bàn phím.
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(Insets.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Vạch kéo: chỗ chắc chắn vuốt xuống được, kể cả form dài.
                  _closeOnSwipeDown(
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: Insets.md),
                        decoration: ShapeDecoration(
                          color: t.tertiaryLabel,
                          shape: t.pill(),
                        ),
                      ),
                    ),
                  ),
                  // Mẫu iOS: Hủy bên trái, tiêu đề ở giữa phần còn lại. Không
                  // đặt ô đệm bên phải để tiêu đề dài không bị bóp hẹp.
                  Padding(
                    padding: const EdgeInsets.only(bottom: Insets.screen),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: _requestClose,
                          child: Text(l10n.actionCancel),
                        ),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              widget.title,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  FormDirtyScope(
                    tracker: _tracker,
                    child: Builder(builder: widget.builder),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Câu báo lỗi chữ đỏ, đặt ngay dưới chỗ bị sai trong biểu mẫu.
///
/// Không dùng SnackBar trong bảng nhập: SnackBar nằm ở màn hình phía sau nên
/// bị bảng nhập che mất, người dùng tưởng nút Lưu không chạy.
class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final color = t.danger;
    return Padding(
      padding: const EdgeInsets.only(
        top: Insets.xs,
        bottom: Insets.md,
        left: 2,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: Insets.xs),
            child: Icon(Icons.error_outline, size: 18, color: color),
          ),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ô nhập chữ dùng chung cho các biểu mẫu.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.help,
    this.maxLines = 1,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.sentences,
    this.error,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? help;

  /// Lỗi của riêng ô này, hiện ngay dưới ô (không gom về cuối biểu mẫu).
  final String? error;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Trong bảng nhập: báo cho bảng biết ô này để nó tính được "đã sửa chưa".
    FormDirtyScope.maybeOf(context)?.register(controller);
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          TextField(
            controller: controller,
            maxLines: maxLines,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            onChanged: onChanged,
            decoration: InputDecoration(hintText: hint, errorText: error),
          ),
          if (help != null)
            Padding(
              padding: const EdgeInsets.only(top: Insets.xs, left: 2),
              child: Text(
                help!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: t.secondaryLabel),
              ),
            ),
        ],
      ),
    );
  }
}
