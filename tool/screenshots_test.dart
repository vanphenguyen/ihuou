// Vẽ các màn hình của app ra file PNG, dùng đúng phông thật.
//
// Không phải test kiểm tra đúng/sai, nên KHÔNG nằm trong thư mục test/ và
// không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/screenshots_test.dart --update-goldens
//   flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
//
// Ảnh thô ra ở tool/screenshots/raw/. Sau đó chạy:
//
//   python tool/make_store_shots.py
//
// để đóng khung và đổi về đúng kích thước App Store Connect yêu cầu.

// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/exams_screen.dart';
import 'package:ihuou/screens/supplies_screen.dart';
import 'package:ihuou/screens/theme_picker_screen.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Hai import dưới đây lấy từ gói nền của shared_preferences, chỉ để thay chỗ
// lưu bằng bộ nhớ tạm khi chụp ảnh. Đây là file công cụ, không nằm trong app
// phát hành, nên chấp nhận phá hai luật import này.
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Ngày dùng cho mọi ảnh: thứ Hai 23/11/2026.
///
/// Chốt một ngày cố định để ảnh lần nào chụp cũng giống nhau, và để các ảnh
/// trong cùng một bộ khớp nhau (BRD mục 2.3).
const _today = DateKey(2026, 11, 23);

/// Chụp cho máy nào: 'phone' (mặc định) hoặc 'ipad'.
const _device = String.fromEnvironment('DEVICE', defaultValue: 'phone');

final _isIpad = _device == 'ipad';

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final name in const [
    'Nunito-400.ttf',
    'Nunito-600.ttf',
    'Nunito-700.ttf',
    'Nunito-800.ttf',
    'Nunito-900.ttf',
  ]) {
    final bytes = File('assets/fonts/$name').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

/// Hồ sơ mẫu, đã nạp sẵn và đã qua màn hình chào.
Future<AppController> _controller(String lang) async {
  // Dùng bộ nhớ tạm thay cho ổ đĩa: test không có chỗ ghi thật.
  SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();

  final controller = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    // Tắt hai thứ cần nền tảng thật, nếu không mỗi lần ghi dữ liệu sẽ cố gọi
    // plugin và báo lỗi.
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
  );
  await controller.restore(SampleData.appData(today: _today));
  await controller.setLanguage(lang);
  return controller;
}

void main() {
  setUpAll(_loadFonts);

  /// Đặt kích thước màn hình và vùng bị khuyết (tai thỏ, vạch home).
  void sizeScreen(WidgetTester tester) {
    if (_isIpad) {
      // iPad Pro 13 inch: 1032 x 1376 điểm ở 2x, ra đúng 2064 x 2752 mà App
      // Store Connect yêu cầu.
      tester.view.physicalSize = const Size(2064, 2752);
      tester.view.devicePixelRatio = 2;
      tester.view.padding = const FakeViewPadding(top: 24 * 2, bottom: 20 * 2);
      tester.view.viewPadding = const FakeViewPadding(
        top: 24 * 2,
        bottom: 20 * 2,
      );
    } else {
      // iPhone 17 Pro Max: 430 x 932 điểm ở 3x, ra 1290 x 2796.
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
      tester.view.viewPadding = const FakeViewPadding(
        top: 62 * 3,
        bottom: 34 * 3,
      );
    }
    addTearDown(tester.view.reset);
  }

  /// Dựng app rồi chờ cho mọi hiệu ứng chạy xong.
  Future<AppController> boot(WidgetTester tester, String lang) async {
    sizeScreen(tester);
    final controller = await _controller(lang);
    await tester.pumpWidget(IHuouApp(controller: controller));
    await tester.pumpAndSettle();
    return controller;
  }

  Future<void> save(WidgetTester tester, String lang, String name) async {
    await tester.pumpAndSettle();
    final prefix = _isIpad ? 'ipad' : 'iphone';
    await expectLater(
      find.byType(IHuouApp),
      matchesGoldenFile('screenshots/raw/$prefix-$lang-$name.png'),
    );
  }

  /// Chuyển thẻ ở thanh dưới theo thứ tự, không dựa vào chữ nên không phụ
  /// thuộc ngôn ngữ.
  Future<void> openTab(WidgetTester tester, int index) async {
    final bar = find.byType(NavigationBar);
    expect(bar, findsOneWidget, reason: 'không thấy thanh thẻ ở dưới');
    final destinations = find.descendant(
      of: bar,
      matching: find.byType(NavigationDestination),
    );
    await tester.tap(destinations.at(index));
    await tester.pumpAndSettle();
  }

  /// Mở một màn hình phụ. Đẩy thẳng vào Navigator, chắc chắn hơn là bấm lần
  /// lượt qua danh sách trong thẻ "Thêm".
  Future<void> push(WidgetTester tester, Widget screen) async {
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  for (final lang in const ['vi', 'en']) {
    group('ảnh App Store ($_device, $lang)', () {
      testWidgets('1 hôm nay', (tester) async {
        await boot(tester, lang);
        await save(tester, lang, '1-today');
      });

      testWidgets('2 thời khóa biểu', (tester) async {
        await boot(tester, lang);
        await openTab(tester, 1);
        await save(tester, lang, '2-timetable');
      });

      testWidgets('3 bài tập', (tester) async {
        await boot(tester, lang);
        await openTab(tester, 2);
        await save(tester, lang, '3-homework');
      });

      testWidgets('4 kiểm tra', (tester) async {
        final c = await boot(tester, lang);
        await push(tester, ExamsScreen(controller: c));
        await save(tester, lang, '4-exams');
      });

      testWidgets('5 đồ dùng', (tester) async {
        final c = await boot(tester, lang);
        await push(tester, SuppliesScreen(controller: c));
        await save(tester, lang, '5-supplies');
      });

      testWidgets('6 giao diện', (tester) async {
        final c = await boot(tester, lang);
        await push(tester, ThemePickerScreen(controller: c));
        await save(tester, lang, '6-themes');
      });
    });
  }
}
