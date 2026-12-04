import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';

/// Hiện thông báo của [AppController.notice] dưới dạng một dòng báo ở đáy màn
/// hình: lưu bị lỗi, hoặc dữ liệu cũ không đọc được.
///
/// Đặt bên trong MaterialApp (làm `home`) để tìm được ScaffoldMessenger và
/// ngôn ngữ đang chọn. Thông báo chỉ hiện một lần rồi được xóa khỏi controller.
class NoticeHost extends StatefulWidget {
  const NoticeHost({super.key, required this.controller, required this.child});

  final AppController controller;
  final Widget child;

  @override
  State<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends State<NoticeHost> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_check);
    // Thông báo có thể đã có sẵn từ lúc nạp dữ liệu, trước khi widget này dựng.
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    widget.controller.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final notice = widget.controller.notice;
    if (notice == null) return;
    widget.controller.clearNotice();
    // Hiện sau khung hình hiện tại: _check có thể chạy giữa lúc đang dựng.
    // Yêu cầu thêm một khung hình để chắc chắn callback bên dưới được chạy,
    // vì addPostFrameCallback tự nó không đánh thức bộ vẽ.
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      if (messenger == null) return;
      final l10n = AppLocalizations.of(context);
      final (text, seconds) = switch (notice) {
        AppNotice.saveFailed => (l10n.noticeSaveFailed, 6),
        // Báo nặng hơn: người dùng cần đọc kỹ và biết dữ liệu còn trong máy.
        AppNotice.dataRecovered => (l10n.noticeDataRecovered, 15),
        AppNotice.bellDropped => (l10n.noticeBellDropped, 10),
      };
      messenger.showSnackBar(
        SnackBar(content: Text(text), duration: Duration(seconds: seconds)),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
