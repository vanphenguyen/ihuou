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
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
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
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: t.secondaryLabel),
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
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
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
    return DecoratedBox(
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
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
                style: Theme.of(
                  context,
                ).textTheme.labelMedium?.copyWith(color: fg),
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
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: t.secondaryLabel,
                        ),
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
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = true,
}) async {
  final t = context.glass;
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(
            foregroundColor: destructive ? t.danger : t.accent,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return answer ?? false;
}

/// Mở một bảng nhập liệu trượt lên từ dưới.
///
/// Dùng cho mọi biểu mẫu thêm/sửa, để bàn phím không che nội dung và người
/// dùng kéo xuống là đóng được.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required String title,
  required Widget Function(BuildContext) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Chạm nhầm ra ngoài hay vuốt xuống lúc cuộn từng làm mất hết chữ đang
    // gõ. Bảng đã có nút Hủy ở trên cùng, nên chỉ đóng bằng nút.
    isDismissible: false,
    enableDrag: false,
    builder: (context) {
      final t = context.glass;
      return Padding(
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
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: Insets.md),
                    decoration: ShapeDecoration(
                      color: t.tertiaryLabel,
                      shape: const StadiumBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.screen),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      // Luôn có lối thoát rõ ràng, không bắt người dùng phải
                      // biết thao tác kéo xuống (Apple HIG: sheets).
                      TextButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(AppLocalizations.of(context).actionCancel),
                      ),
                    ],
                  ),
                ),
                builder(context),
              ],
            ),
          ),
        ),
      );
    },
  );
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
      padding: const EdgeInsets.only(top: Insets.xs, bottom: Insets.md, left: 2),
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
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: color),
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
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
              ),
            ),
        ],
      ),
    );
  }
}
