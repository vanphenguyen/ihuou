import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../logic/share_codec.dart';
import '../services/temp_files.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Cách gửi thời khóa biểu đi.
///
/// Mã QR tạm ẩn: app chưa có máy quét QR, nên người nhận quét bằng camera
/// iPhone chỉ thấy một chuỗi chữ và báo lỗi. Bật lại khi đã có phần quét.
enum _ShareWay { code, file }

/// Chia sẻ thời khóa biểu ngoại tuyến: mã QR, chuỗi mã, hoặc file (BR-11).
///
/// Không có máy chủ và không gửi gì ra Internet. Bản chia sẻ cố tình thiếu tên
/// học sinh, tên trường và ghi chú riêng (BRD quy tắc 7.7, 7.8).
class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  _ShareWay _way = _ShareWay.code;

  /// Chuỗi chia sẻ, mã hóa một lần lúc mở màn hình.
  ///
  /// Chuỗi không đổi khi người dùng chuyển qua lại giữa ba cách gửi, nên không
  /// mã hóa lại ở mỗi lần vẽ.
  String _payload = '';

  bool _copied = false;
  bool _busy = false;

  /// Hiện cả chuỗi mã hay chỉ vài dòng đầu (B6). Chuỗi mã dài cả nửa màn hình
  /// và người dùng không cần đọc nó: họ chỉ cần bấm sao chép.
  bool _showFullCode = false;

  /// Kèm tên giáo viên (BR-23). Mặc định tắt: tên giáo viên là thông tin của
  /// người khác, chỉ gửi khi người dùng tự bật.
  bool _includeTeachers = false;

  @override
  void initState() {
    super.initState();
    _rebuildPayload();
  }

  /// Mã hóa lại chuỗi chia sẻ theo lựa chọn hiện tại.
  void _rebuildPayload() {
    final profile = widget.controller.activeProfile;
    _payload = profile != null && profile.lessons.isNotEmpty
        ? ShareCodec.encode(profile, includeTeachers: _includeTeachers)
        : '';
    _copied = false;
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _payload));
    if (!mounted) return;
    setState(() => _copied = true);
  }

  Future<void> _shareFile() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // iPad bắt buộc có điểm mở cho bảng chia sẻ; thiếu thì iOS không hiện được.
    final size = MediaQuery.of(context).size;
    final origin = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 1,
      height: 1,
    );

    setState(() => _busy = true);
    File? file;
    try {
      final dir = await getTemporaryDirectory();
      file = File('${dir.path}/ihuou-tkb.txt');
      await file.writeAsString(_payload);
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: l10n.shareTitle,
        sharePositionOrigin: origin,
      );
    } catch (_) {
      // Ghi file lỗi thì chỉ báo một câu, không làm app văng (BRD 8.3).
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errorSomethingWrong)),
      );
    } finally {
      // File chia sẻ không được nằm lại trong thư mục tạm (F-19).
      await deleteTempFile(file);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final profile = widget.controller.activeProfile;

    final Widget body;
    if (profile == null || _payload.isEmpty) {
      body = EmptyState(
        title: l10n.shareNothingToShare,
        hint: l10n.timetableEmptyHint,
        icon: Icons.qr_code_2_outlined,
      );
    } else {
      body = ListView(
        padding: const EdgeInsets.all(Insets.screen),
        children: [
          Text(l10n.shareIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: Insets.md),

          // Lý do bản chia sẻ "thiếu" thông tin: để riêng tư. Đặt ngay đầu
          // màn hình cho người dùng yên tâm.
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: Insets.md),
                  child: Icon(Icons.lock_outline, color: t.accent),
                ),
                Expanded(
                  child: Text(
                    l10n.sharePrivacyNote,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Insets.md),

          // Thứ tự: chọn cách gửi, chọn có kèm giáo viên không, rồi nút bấm
          // ngay bên dưới (B6). Trước đây nút nằm dưới cả khối mã dài.
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final way in _ShareWay.values)
                ChoiceChip(
                  label: Text(_wayLabel(l10n, way)),
                  selected: _way == way,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _way = way),
                ),
            ],
          ),
          const SizedBox(height: Insets.md),

          // Công tắc kèm tên giáo viên, mặc định tắt (BR-23).
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.screen,
              vertical: Insets.xs,
            ),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _includeTeachers,
              onChanged: (v) => setState(() {
                _includeTeachers = v;
                _rebuildPayload();
              }),
              title: Text(l10n.shareIncludeTeachers),
              subtitle: Text(l10n.shareIncludeTeachersHelp),
            ),
          ),
          const SizedBox(height: Insets.lg),

          switch (_way) {
            _ShareWay.code => _codeSection(context, l10n),
            _ShareWay.file => _fileSection(context, l10n),
          },
          const SizedBox(height: Insets.xl),
        ],
      );
    }

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.shareTitle)),
      body: GlassBackdrop(child: _constrain(context, body)),
    );
  }

  String _wayLabel(AppLocalizations l10n, _ShareWay way) => switch (way) {
    _ShareWay.code => l10n.shareByCode,
    _ShareWay.file => l10n.shareByFile,
  };

  Widget _codeSection(BuildContext context, AppLocalizations l10n) {
    final t = context.glass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Nút chính nằm ngay dưới công tắc giáo viên (B6).
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: _copyCode,
            icon: Icon(_copied ? Icons.check : Icons.copy_outlined),
            label: Text(_copied ? l10n.actionCopied : l10n.shareCopyCode),
          ),
        ),
        const SizedBox(height: Insets.sm),
        Text(
          l10n.shareCodeHelp,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
        ),
        const SizedBox(height: Insets.md),
        // Chuỗi mã chỉ để đối chiếu bằng mắt: thu còn 3 dòng, bấm "Xem toàn bộ
        // mã" mới mở hết. Chuỗi thật vẫn nguyên vẹn khi sao chép.
        AppCard(
          child: _showFullCode
              ? SelectableText(_payload, style: _codeStyle(context))
              : Text(
                  _payload,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: _codeStyle(context),
                ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => setState(() => _showFullCode = !_showFullCode),
            child: Text(
              _showFullCode ? l10n.shareHideFullCode : l10n.shareShowFullCode,
            ),
          ),
        ),
      ],
    );
  }

  /// Kiểu chữ của chuỗi mã: giãn chữ cho dễ phân biệt ký tự giống nhau.
  TextStyle? _codeStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall?.copyWith(
        letterSpacing: 0.6,
        height: 1.5,
      );

  Widget _fileSection(BuildContext context, AppLocalizations l10n) {
    final t = context.glass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: _busy ? null : _shareFile,
            icon: const Icon(Icons.ios_share_outlined),
            label: Text(l10n.actionShare),
          ),
        ),
        const SizedBox(height: Insets.md),
        Text(
          l10n.shareFileHelp,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
        ),
      ],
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
