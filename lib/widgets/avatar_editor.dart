import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/avatar.dart';
import '../screens/avatar_crop_screen.dart';
import '../style/tokens.dart';
import 'common.dart';
import 'profile_avatar.dart';

/// Chọn, đổi và xóa ảnh đại diện của một hồ sơ (BR-21).
///
/// Nằm trong biểu mẫu sửa hồ sơ. Lỗi hiện ngay dưới nút (không dùng SnackBar,
/// vì SnackBar nằm sau bảng nhập nên bị che mất).
///
/// Ảnh chọn qua bộ chọn ảnh của hệ điều hành, nên app không xin quyền Thư viện
/// ảnh. Mọi thay đổi lưu ngay, không đợi nút Lưu của biểu mẫu.
class AvatarEditor extends StatefulWidget {
  const AvatarEditor({
    super.key,
    required this.controller,
    required this.profileId,
  });

  final AppController controller;
  final String profileId;

  @override
  State<AvatarEditor> createState() => _AvatarEditorState();
}

class _AvatarEditorState extends State<AvatarEditor> {
  bool _busy = false;
  String? _error;

  Future<void> _choose() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final c = widget.controller;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final bytes = await c.photoPicker.pickImage();
      // Người dùng bấm Hủy ở bộ chọn ảnh: không có gì để làm.
      if (bytes == null || !mounted) return;
      final result = await AvatarCropScreen.open(
        context,
        bytes,
        initialShape: c.avatarShapeOf(widget.profileId) ?? AvatarShape.circle,
      );
      if (result == null || !mounted) return;
      final ok = await c.setAvatar(widget.profileId, result.png, result.shape);
      if (!ok && mounted) setState(() => _error = l10n.avatarSaveFailed);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.avatarPickFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.avatarRemoveTitle,
      message: l10n.avatarRemoveBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok || !mounted) return;
    await widget.controller.removeAvatar(widget.profileId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final has = widget.controller.avatarBytes(widget.profileId) != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
              child: Text(
                l10n.avatarTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            Row(
              children: [
                ProfileAvatar(
                  controller: widget.controller,
                  profileId: widget.profileId,
                  size: 72,
                ),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.xs,
                    children: [
                      FilledButton.tonal(
                        onPressed: _busy ? null : _choose,
                        child: Text(has ? l10n.avatarChange : l10n.avatarChoose),
                      ),
                      if (has)
                        TextButton(
                          onPressed: _busy ? null : _remove,
                          style: TextButton.styleFrom(
                            foregroundColor: t.danger,
                          ),
                          child: Text(l10n.avatarRemove),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm, left: 2),
              child: Text(
                l10n.avatarHelp,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
              ),
            ),
            if (_error != null) FieldError(_error!),
            const SizedBox(height: Insets.md),
          ],
        );
      },
    );
  }
}
