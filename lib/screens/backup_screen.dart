import 'dart:io';

import 'package:file_selector/file_selector.dart' show openFile;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/date_key.dart';
import '../services/avatar_backup.dart';
import '../services/store.dart';
import '../services/temp_files.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Sao lưu và khôi phục toàn bộ dữ liệu app (BR-19).
///
/// KHÁC với màn hình Chia sẻ: bản sao lưu mang đủ mọi thứ, kể cả tên và tên
/// trường; bản chia sẻ thì cố tình bỏ các thông tin đó. Màn hình này nói rõ sự
/// khác nhau đó cho người dùng (BR-19).
class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  /// Dữ liệu đọc từ file, chưa ghi vào máy (BRD quy tắc 7.6).
  ImportPreview? _preview;

  /// Chuỗi gốc của file đã đọc, để lấy ảnh đại diện khi khôi phục (BR-21).
  String? _rawImport;

  /// Công tắc "Kèm ảnh đại diện" khi sao lưu. Mặc định bật (BR-21).
  bool _includeAvatars = true;

  /// Câu lỗi đã dịch khi file không dùng được.
  String? _error;

  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final size = MediaQuery.of(context).size;
    // iPad cần điểm mở cho bảng chia sẻ của iOS.
    final origin = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 1,
      height: 1,
    );
    final json = widget.controller.exportJson(includeAvatars: _includeAvatars);

    setState(() => _busy = true);
    File? file;
    try {
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/ihuou-backup-${DateKey.today().iso}.json');
      await file.writeAsString(json);
      final result = await Share.shareXFiles(
        [XFile(file.path)],
        subject: l10n.backupTitle,
        sharePositionOrigin: origin,
      );
      // Người dùng bấm hủy bảng chia sẻ thì file chưa được lưu đi đâu, nên
      // không được báo "đã tạo file" (A-24).
      if (result.status == ShareResultStatus.success) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.backupExportDone)),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errorSomethingWrong)),
      );
    } finally {
      // File sao lưu (có thể kèm ảnh đại diện) không được nằm lại trong máy
      // sau khi bảng chia sẻ đóng (F-19).
      await deleteTempFile(file);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final picked = await openFile();
      if (picked == null) return;
      // Kiểm kích thước TRƯỚC khi đọc: file quá lớn mà đọc hết vào bộ nhớ thì
      // app treo hoặc bị hệ điều hành tắt.
      if (await picked.length() > AppStore.maxBackupBytes) {
        if (!mounted) return;
        setState(() {
          _preview = null;
          _rawImport = null;
          _error = l10n.noticeImportTooBig;
        });
        return;
      }
      final raw = await picked.readAsString();
      if (!mounted) return;
      final result = inspectImport(raw);
      setState(() {
        _preview = result.ok ? result : null;
        _rawImport = result.ok ? raw : null;
        _error = result.ok ? null : _errorText(l10n, result.error);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _preview = null;
        _rawImport = null;
        _error = l10n.receiveErrorNotReadable;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Mã lỗi của phần lõi đổi thành câu đã dịch.
  String _errorText(AppLocalizations l10n, ImportError? error) =>
      switch (error) {
        ImportError.empty => l10n.receiveErrorEmpty,
        ImportError.tooNew => l10n.receiveErrorTooNew,
        _ => l10n.receiveErrorNotReadable,
      };

  Future<void> _restore() async {
    final data = _preview?.data;
    if (data == null) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // Khôi phục là thay sạch dữ liệu đang có, nên bắt buộc hỏi lại
    // (BRD quy tắc 7.11).
    final ok = await confirmAction(
      context,
      title: l10n.backupRestoreTitle,
      message: l10n.backupRestoreBody,
      confirmLabel: l10n.actionConfirm,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;

    setState(() => _busy = true);
    try {
      // Ảnh đại diện (nếu file có kèm) chỉ được nhận cho hồ sơ có trong file.
      final avatars = extractAvatars(
        _rawImport ?? '',
        data.profiles.map((p) => p.id).toSet(),
      );
      await widget.controller.restore(data, avatars: avatars);
      messenger.showSnackBar(SnackBar(content: Text(l10n.backupRestoreDone)));
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errorSomethingWrong)),
      );
    } finally {
      // Dù thành công hay lỗi, nút không được kẹt ở trạng thái đang xử lý.
      if (mounted) {
        setState(() {
          _busy = false;
          _preview = null;
          _rawImport = null;
          _error = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final preview = _preview;

    final body = ListView(
      padding: const EdgeInsets.all(Insets.screen),
      children: [
        Text(l10n.backupIntro, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: Insets.lg),

        // Nói thẳng chỗ khác nhau giữa sao lưu và chia sẻ, để người dùng không
        // gửi file sao lưu cho bạn bè (BR-19).
        RowGroup(
          children: [
            AppRow(
              title: l10n.backupTitle,
              subtitle: l10n.backupWarning,
              leading: Icon(
                Icons.lock_outline,
                // Cam của theme (>= 3:1 trên thẻ), không dùng cam Apple (L-02).
                color: t.warning,
              ),
            ),
            AppRow(
              title: l10n.shareTitle,
              subtitle: l10n.sharePrivacyNote,
              // Dòng giải thích, không phải nút: dùng icon thông tin, không
              // dùng icon QR (app chưa có QR).
              leading: Icon(Icons.info_outline, color: t.accent),
            ),
          ],
        ),
        const SizedBox(height: Insets.lg),

        SectionHeader(l10n.backupExport),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.backupNoCloudNote,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: t.secondaryLabel),
              ),
              // Công tắc chỉ hiện khi có hồ sơ dùng ảnh đại diện tự chọn.
              if (widget.controller.hasAnyAvatar) ...[
                const SizedBox(height: Insets.sm),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _includeAvatars,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _includeAvatars = v),
                  title: Text(l10n.backupIncludeAvatars),
                  subtitle: Text(l10n.backupIncludeAvatarsHelp),
                ),
              ],
              const SizedBox(height: Insets.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _export,
                  icon: const Icon(Icons.ios_share_outlined),
                  label: Text(l10n.backupExport),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Insets.lg),

        SectionHeader(l10n.backupImport),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.tonalIcon(
            onPressed: _busy ? null : _pickFile,
            icon: const Icon(Icons.folder_open_outlined),
            label: Text(l10n.receivePickFile),
          ),
        ),

        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.lg),
            child: AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: Insets.md),
                    child: Icon(
                      Icons.error_outline,
                      color: t.danger,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _error!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (preview != null) ...[
          const SizedBox(height: Insets.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.backupProfilesInFile(preview.profileCount),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: Insets.sm),
                for (final p in preview.data!.profiles)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Insets.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.displayName,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            [
                              l10n.gradeLabel(p.grade),
                              l10n.todayLessonsCount(p.lessons.length),
                              l10n.receivePreviewSubjects(p.subjects.length),
                            ].join(' · '),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: t.secondaryLabel),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: Insets.sm),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _restore,
                    icon: const Icon(Icons.restore_outlined),
                    label: Text(l10n.backupImport),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: Insets.xl),
      ],
    );

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.backupTitle)),
      body: GlassBackdrop(child: _constrain(context, body)),
    );
  }
}

/// iPad: giữ nội dung trong khoảng 700pt và căn giữa cho dễ đọc.
Widget _constrain(BuildContext context, Widget child) {
  if (MediaQuery.of(context).size.width <= 700) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}
