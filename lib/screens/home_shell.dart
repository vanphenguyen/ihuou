import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import 'homework_screen.dart';
import 'more_screen.dart';
import 'timetable_screen.dart';
import 'today_screen.dart';

/// Màn hình rộng từ cỡ này trở lên (iPad) dùng thanh bên thay cho thanh dưới.
const double kWideLayout = 700;

/// Khung chính của app: bốn thẻ Trang chủ, Lịch học, Việc cần làm, Khác.
///
/// iPhone: thanh thẻ ở dưới, nền đặc. iPad: cùng bốn mục nhưng nằm ở thanh
/// bên trái, để nội dung không bị kéo giãn hết bề ngang.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller, this.initialTab = 0});

  final AppController controller;

  /// Thẻ mở đầu tiên (0..3). Dùng cho test và ảnh chụp.
  final int initialTab;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _tab = widget.initialTab.clamp(0, 3);

  void _select(int i) => setState(() => _tab = i);

  /// Chiều cao thanh thẻ ở dưới (iPhone), tính theo cỡ chữ của máy (F-36).
  ///
  /// Trước đây là số cố định 72, trái luật "không đặt chiều cao cố định cho
  /// widget có chữ": chữ to thì nhãn tiếng Việt dài ("Việc cần làm") có thể bị
  /// cắt. Nay cao 72pt ở cỡ chữ thường và cao thêm khi chữ to. Dừng ở 1,3 lần
  /// vì nhãn của thanh này cũng chỉ phóng tới 1,3 lần (xem `clamp` trong
  /// [build]), nên cao hơn nữa chỉ thừa chỗ trống.
  double _tabBarHeight(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final shown = scale.clamp(1.0, 1.3).toDouble();
    return 72 + (shown - 1) * 48;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final c = widget.controller;
    final wide = MediaQuery.sizeOf(context).width >= kWideLayout;

    final pages = [
      TodayScreen(controller: c, onOpenTab: _select),
      TimetableScreen(controller: c, preferDayView: !wide),
      HomeworkScreen(controller: c, initialFilter: TaskFilter.all),
      MoreScreen(controller: c),
    ];

    final items = [
      (Icons.home_outlined, Icons.home_rounded, l10n.navHome),
      (
        Icons.calendar_month_outlined,
        Icons.calendar_month_rounded,
        l10n.navSchedule,
      ),
      (Icons.task_alt_outlined, Icons.task_alt_rounded, l10n.navTasks),
      // Icon rỗng khi không chọn, icon đặc khi chọn, như ba tab còn lại
      // (Apple HIG, Tab bars: ưu tiên icon đặc cho tab đang chọn).
      (Icons.pending_outlined, Icons.pending, l10n.navMore),
    ];

    // Giữ trạng thái từng thẻ để quay lại không bị mất chỗ đang xem.
    final body = GlassBackdrop(
      child: SafeArea(
        bottom: false,
        left: !wide,
        child: IndexedStack(index: _tab, children: pages),
      ),
    );

    // Nhãn thẻ giống iOS: không phóng to theo cỡ chữ quá 1,3 lần, nếu không
    // bốn nhãn không vừa một hàng. Nội dung màn hình vẫn phóng to đầy đủ.
    Widget clamp(Widget child) =>
        MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: child);

    if (wide) {
      return Scaffold(
        backgroundColor: t.background,
        body: Row(
          children: [
            clamp(
              SafeArea(
                right: false,
                child: NavigationRail(
                  selectedIndex: _tab,
                  onDestinationSelected: _select,
                  labelType: NavigationRailLabelType.all,
                  minWidth: 96,
                  groupAlignment: -0.85,
                  destinations: [
                    for (final (icon, selected, label) in items)
                      NavigationRailDestination(
                        icon: Icon(icon),
                        selectedIcon: Icon(selected),
                        label: Text(label, textAlign: TextAlign.center),
                        padding: const EdgeInsets.symmetric(vertical: 6),
                      ),
                  ],
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: t.separator),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: t.background,
      body: body,
      bottomNavigationBar: clamp(
        DecoratedBox(
          // Pixel Pop: vạch trên thanh tab dày màu chữ chính (ảnh mẫu bản 2).
          decoration: BoxDecoration(
            border: Border(
              top: t.square ? t.strong : BorderSide(color: t.separator),
            ),
          ),
          child: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: _select,
            // Chiều cao KHÔNG cố định: lớn dần theo cỡ chữ của máy, để nhãn tiếng
            // Việt dài không bị cắt khi chữ to trên iPhone SE (F-36).
            height: _tabBarHeight(context),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              for (final (icon, selected, label) in items)
                NavigationDestination(
                  icon: Icon(icon),
                  selectedIcon: Icon(selected),
                  label: label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
