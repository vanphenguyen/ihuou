import 'dart:async';

import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../models/date_key.dart';

/// Theo dõi thời gian trôi qua khi app vẫn mở hoặc nằm ở nền.
///
/// Hai việc cần làm:
///  1. Qua nửa đêm khi app đang mở: màn hình "hôm nay" phải sang ngày mới, và
///     lời nhắc phải xếp lại.
///  2. App quay lại từ nền sau nhiều giờ hoặc nhiều ngày: lời nhắc chỉ được xếp
///     cho 14 ngày tới tính từ lúc xếp, nên không xếp lại thì sẽ cạn dần.
///
/// Không có tiến trình chạy ngầm: iOS không cho app tự chạy khi đang ở nền. Việc
/// xếp lại chỉ xảy ra khi người dùng mở app.
class ClockWatcher extends StatefulWidget {
  const ClockWatcher({super.key, required this.controller, required this.child});

  final AppController controller;
  final Widget child;

  /// Quay lại từ nền sau ít hơn khoảng này (cùng ngày) thì không xếp lại lời
  /// nhắc, để mở app liên tục không tốn công.
  static const Duration resumeCooldown = Duration(hours: 1);

  @override
  State<ClockWatcher> createState() => _ClockWatcherState();
}

class _ClockWatcherState extends State<ClockWatcher>
    with WidgetsBindingObserver {
  Timer? _timer;

  // KHÔNG dùng `late` cho hai trường này. `late` với giá trị khởi tạo chỉ được
  // tính ở lần đọc đầu tiên. Lần đọc đầu tiên lại nằm trong `_check`, tức là
  // SAU nửa đêm, nên `_day` lấy ngay ngày mới và coi như "chưa đổi ngày", còn
  // `_lastRefresh` lấy luôn giờ hiện tại nên không bao giờ "đã cũ". Kết quả là
  // lần qua đêm đầu tiên không làm mới lời nhắc.
  DateKey _day = DateKey.today();
  DateTime _lastRefresh = clock.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _arm();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  /// Hẹn giờ tới ngay sau nửa đêm kế tiếp.
  void _arm() {
    _timer?.cancel();
    final now = clock.now();
    final next = DateTime(now.year, now.month, now.day + 1, 0, 1);
    _timer = Timer(next.difference(now), () {
      _check(force: false);
      _arm();
    });
  }

  void _check({required bool force}) {
    if (!mounted) return;
    final now = clock.now();
    final today = DateKey.fromDateTime(now);
    final dayChanged = today != _day;
    final stale = now.difference(_lastRefresh) >= ClockWatcher.resumeCooldown;
    if (!dayChanged && !force && !stale) return;
    _day = today;
    _lastRefresh = now;
    widget.controller.refreshClock();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Cũng đặt lại hẹn giờ: đồng hồ có thể đã chạy lệch lúc app ở nền.
      _arm();
      _check(force: false);
      // Người dùng có thể vừa bật hoặc tắt thông báo trong Cài đặt của iPhone.
      // Chỉ ĐỌC quyền, không hiện hộp thoại xin quyền (A2).
      widget.controller.refreshNotificationPermission();
    }
  }

  /// Đổi ngôn ngữ của máy: chữ trong thông báo đã xếp sẵn vẫn là ngôn ngữ cũ,
  /// nên phải xếp lại (khi người dùng để ngôn ngữ app là "theo máy").
  @override
  void didChangeLocales(List<Locale>? locales) => _check(force: true);

  @override
  Widget build(BuildContext context) => widget.child;
}
