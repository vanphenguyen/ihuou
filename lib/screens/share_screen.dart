import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../logic/share_codec.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Cách gửi thời khóa biểu đi.
enum _ShareWay { qr, code, file }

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
  _ShareWay _way = _ShareWay.qr;

  /// Chuỗi chia sẻ, mã hóa một lần lúc mở màn hình.
  ///
  /// Chuỗi không đổi khi người dùng chuyển qua lại giữa ba cách gửi, nên không
  /// mã hóa lại ở mỗi lần vẽ.
  String _payload = '';

  bool _copied = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.controller.activeProfile;
    if (profile != null && profile.lessons.isNotEmpty) {
      _payload = ShareCodec.encode(profile);
    }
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
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ihuou-tkb.txt');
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
          const SizedBox(height: Insets.lg),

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
          const SizedBox(height: Insets.lg),

          switch (_way) {
            _ShareWay.qr => _qrSection(context, l10n),
            _ShareWay.code => _codeSection(context, l10n),
            _ShareWay.file => _fileSection(context, l10n),
          },
          const SizedBox(height: Insets.xl),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shareTitle)),
      body: GlassBackdrop(child: _constrain(context, body)),
    );
  }

  String _wayLabel(AppLocalizations l10n, _ShareWay way) => switch (way) {
    _ShareWay.qr => l10n.shareByQr,
    _ShareWay.code => l10n.shareByCode,
    _ShareWay.file => l10n.shareByFile,
  };

  Widget _qrSection(BuildContext context, AppLocalizations l10n) {
    final t = context.glass;

    // Chuỗi dài quá thì một mã QR không chứa hết. Cắt bớt dữ liệu là sai
    // (BR-11), nên chuyển người dùng sang chuỗi mã hoặc file.
    if (_payload.length > ShareCodec.qrSafeLimit) {
      return AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: Insets.md),
                  child: Icon(
                    Icons.info_outline,
                    color: t.isDark
                        ? AppleColors.orangeDark
                        : AppleColors.orangeLight,
                  ),
                ),
                Expanded(
                  child: Text(
                    l10n.shareTooBigForQr,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Insets.md),
            Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                FilledButton.tonal(
                  onPressed: () => setState(() => _way = _ShareWay.code),
                  child: Text(l10n.shareByCode),
                ),
                FilledButton.tonal(
                  onPressed: () => setState(() => _way = _ShareWay.file),
                  child: Text(l10n.shareByFile),
                ),
              ],
            ),
          ],
        ),
      );
    }

    final width = MediaQuery.of(context).size.width;
    final maxWidth = width > 700 ? 700.0 : width;
    final qrSize = (maxWidth - 96).clamp(160.0, 280.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mã QR phải là module đen trên nền trắng để điện thoại quét được,
        // nên thẻ này giữ màu sáng cả ở chế độ tối.
        AppCard(
          color: AppleColors.cardLight,
          child: Center(
            child: QrImageView(
              data: _payload,
              size: qrSize,
              backgroundColor: AppleColors.cardLight,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppleColors.labelLight,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppleColors.labelLight,
              ),
            ),
          ),
        ),
        const SizedBox(height: Insets.md),
        Text(
          l10n.shareQrHelp,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.glass.secondaryLabel,
          ),
        ),
      ],
    );
  }

  Widget _codeSection(BuildContext context, AppLocalizations l10n) {
    final t = context.glass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: SelectableText(
            _payload,
            // Chuỗi mã đọc bằng mắt để đối chiếu, nên giãn chữ cho dễ phân
            // biệt ký tự giống nhau.
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              letterSpacing: 0.6,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: Insets.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: FilledButton.icon(
            onPressed: _copyCode,
            icon: Icon(_copied ? Icons.check : Icons.copy_outlined),
            label: Text(_copied ? l10n.actionCopied : l10n.actionCopy),
          ),
        ),
        const SizedBox(height: Insets.md),
        Text(
          l10n.shareCodeHelp,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
        ),
      ],
    );
  }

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
