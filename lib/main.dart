import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'app_controller.dart';

/// Bật khi chụp ảnh cho App Store: nạp dữ liệu mẫu và bỏ màn hình chào.
///
/// Dùng `flutter test tool/screenshots_test.dart`, hoặc
/// `flutter run --dart-define=SCREENSHOTS=true` để xem thử.
const bool kScreenshotMode = bool.fromEnvironment('SCREENSHOTS');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // iPhone dùng màn hình dọc. iPad cho quay ngang, vì bảng lịch tuần rộng hợp
  // với màn hình ngang và Apple xét cả bố cục iPad (điều 4.0).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Nạp dữ liệu ngày giờ của mọi ngôn ngữ trước khi đặt lịch nhắc: chữ trong
  // thông báo dùng Fmt, có thể chạy trước khi giao diện kịp nạp dữ liệu này.
  await initializeDateFormatting();

  final controller = AppController();
  if (kScreenshotMode) {
    await controller.loadSample();
  } else {
    await controller.load();
  }

  runApp(IHuouApp(controller: controller));
}
