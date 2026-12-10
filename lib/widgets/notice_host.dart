import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../style/tokens.dart';

/// Hiện thông báo của [AppController.notice] thành một dải báo cố định ở đầu
/// màn hình: lưu bị lỗi, dữ liệu cũ không đọc được, khung giờ bị bỏ.
///
/// Dải báo **không tự tắt**. Nó chỉ mất khi người dùng bấm "Đã hiểu". Lý do:
/// người đọc chậm hoặc dùng VoiceOver mà lỡ một thông báo tự tắt thì không xem
/// lại được (Apple HIG, Accessibility: tránh view tự đóng theo giờ).
///
/// Nhiều thông báo cùng lúc thì xếp hàng, hiện lần lượt, không bỏ cái nào.
/// Cùng một loại thông báo đang chờ hoặc đang hiện thì không xếp thêm.
///
/// Đặt bên trong MaterialApp (làm `home`) để tìm được ngôn ngữ đang chọn.
/// Thông báo được chuyển từ controller sang hàng đợi này rồi xóa khỏi
/// controller ngay.
class NoticeHost extends StatefulWidget {
  const NoticeHost({super.key, required this.controller, required this.child});

  final AppController controller;
  final Widget child;

  @override
  State<NoticeHost> createState() => _NoticeHostState();
}

class _NoticeHostState extends State<NoticeHost> {
  final List<AppNotice> _queue = [];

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
    if (!_queue.contains(notice)) _queue.add(notice);
    // _check có thể chạy giữa lúc đang dựng: chỉ vẽ lại sau khung hình hiện
    // tại, và yêu cầu thêm một khung hình vì addPostFrameCallback tự nó không
    // đánh thức bộ vẽ.
    WidgetsBinding.instance.ensureVisualUpdate();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  void _acknowledge() => setState(() {
    if (_queue.isNotEmpty) _queue.removeAt(0);
  });

  @override
  Widget build(BuildContext context) {
    final current = _queue.isEmpty ? null : _queue.first;
    // Cấu trúc cây giữ nguyên dù có dải báo hay không, để `child` (khung
    // chính, màn chào) không bị dựng lại từ đầu và mất chỗ đang xem.
    return Column(
      children: [
        if (current == null)
          const SizedBox.shrink()
        else
          NoticeBanner(notice: current, onAcknowledge: _acknowledge),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            // Dải báo đã chừa chỗ cho tai thỏ và thanh trạng thái.
            removeTop: current != null,
            child: widget.child,
          ),
        ),
      ],
    );
  }
}

/// Dải báo một thông báo quan trọng, kèm nút "Đã hiểu".
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.notice,
    required this.onAcknowledge,
  });

  final AppNotice notice;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = switch (notice) {
      AppNotice.saveFailed => l10n.noticeSaveFailed,
      AppNotice.dataRecovered => l10n.noticeDataRecovered,
      AppNotice.bellDropped => l10n.noticeBellDropped,
    };
    // Mất dữ liệu hoặc chưa lưu: đỏ. Việc có thể sửa lại: cam.
    final severe = notice != AppNotice.bellDropped;
    final bg = t.highlight;
    final fg = t.onHighlight;
    // Màu icon do theme đưa vào có thể không đủ 4,5:1 trên nền dải báo.
    final iconColor = readableOn(severe ? t.danger : t.warning, bg);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.45;

    // liveRegion: VoiceOver đọc ngay khi dải báo hiện, không đợi người dùng
    // tự tìm tới.
    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: bg,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.screen,
              Insets.sm,
              Insets.screen,
              Insets.sm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Chữ dài ở cỡ chữ lớn thì cuộn, để nút luôn nằm trong tầm.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: SingleChildScrollView(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 2,
                            right: Insets.sm,
                          ),
                          child: Icon(
                            severe
                                ? Icons.error_outline
                                : Icons.warning_amber_rounded,
                            size: 24,
                            color: iconColor,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            text,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: fg),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: OutlinedButton(
                    onPressed: onAcknowledge,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: fg,
                      side: BorderSide(color: fg),
                      minimumSize: const Size(0, Insets.minTouch),
                    ),
                    child: Text(l10n.noticeAcknowledge),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
