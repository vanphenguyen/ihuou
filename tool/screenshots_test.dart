// Vẽ 6 màn hình App Store của giao diện mới ra file PNG, dùng phông thật.
//
// Không phải test kiểm tra đúng/sai, nên KHÔNG nằm trong thư mục test/ và
// không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/screenshots_test.dart --update-goldens
//   flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
//   python tool/check_shots.py
//   python tool/make_store_shots.py
//
// Giờ trong ảnh luôn là thứ Hai 23/11/2026, 9:50 sáng (đang học tiết 4): mỗi
// test chạy trong `withClock`, và app đọc giờ qua `clock.now()`.
//
// Ảnh thô ra ở tool/screenshots/raw/<máy>-<ngôn ngữ>-<số>-<tên>.png.

// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/logic/avatar_crop.dart';
import 'package:ihuou/logic/avatar_render.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/share_screen.dart';
import 'package:ihuou/screens/theme_picker_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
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

/// Giờ dùng cho mọi ảnh: 9:41, ĐÚNG giờ in trên thanh trạng thái của ảnh
/// (tool/make_store_shots.py vẽ "9:41"), để đồng hồ và thẻ "Đang học" khớp
/// nhau (F25-15). Lúc 9:41 là tiết 3 Hóa học (9:05-9:50) của khung giờ mặc
/// định (BR-25, mục 25.11). Đổi giờ ở đây thì phải đổi chữ trong file Python.
final _now = DateTime(2026, 11, 23, 9, 41);

/// Chạy [body] với đồng hồ đứng yên ở [_now].
///
/// Đặt bên trong từng test: testWidgets tự dựng đồng hồ giả của nó, nên bọc
/// ở ngoài không có tác dụng.
Future<void> _atFixedTime(Future<void> Function() body) =>
    withClock(Clock.fixed(_now), body);

/// Đăng ký một ảnh chụp với đồng hồ cố định.
void _shot(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(name, (tester) => _atFixedTime(() => body(tester)));

/// Chụp cho máy nào: 'phone' (mặc định) hoặc 'ipad'.
const _device = String.fromEnvironment('DEVICE', defaultValue: 'phone');

final _isIpad = _device == 'ipad';

/// Ảnh nguồn để làm avatar cho hồ sơ mẫu. Để trống (mặc định) thì ảnh chụp dùng
/// hình linh vật mặc định, đúng như bộ ảnh đang nằm trong repo.
///
/// Ảnh khuôn mặt thật KHÔNG được ghi vào repo (GitHub công khai). Khi dùng, đặt
/// RAW_DIR trỏ ra ngoài thư mục dự án, ví dụ:
///   --dart-define=AVATAR_SRC=D:\WORK\AI\tools\tmp\avatar\src.png
///   --dart-define=RAW_DIR=../../../../tools/tmp/store-avatar/raw
const _avatarSrc = String.fromEnvironment('AVATAR_SRC');

/// Thư mục ảnh thô, tính từ thư mục tool/. Mặc định là thư mục đã bị .gitignore.
const _rawDir = String.fromEnvironment(
  'RAW_DIR',
  defaultValue: 'screenshots/raw',
);

/// Vùng cắt đã căn vào mặt cho ảnh 2048x2048 (cùng giá trị với avatar_try_test).
const _faceCrop = AvatarCrop(center: Offset(1000, 600), zoom: 2.0);

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();

  // Phông icon thật, nếu không icon vẽ thành ô vuông.
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (!icons.existsSync()) {
    throw StateError('Không thấy phông icon: ${icons.path}');
  }
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
  await iconLoader.load();
}

/// Hồ sơ mẫu Hoàng Thu Hương, 10I, THPT Triệu Quang Phục; theme mặc định
/// (Little Forest), đã qua màn hình chào.
Future<AppController> _controller(String lang) async {
  // Dùng bộ nhớ tạm thay cho ổ đĩa: test không có chỗ ghi thật.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();

  final controller = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    // Tắt hai thứ cần nền tảng thật, nếu không mỗi lần ghi dữ liệu sẽ cố gọi
    // plugin và báo lỗi.
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    // Không ghi file ảnh thật khi chụp ảnh store.
    avatarStorage: MemoryAvatarStorage(),
  );
  await controller.restore(SampleData.appData(today: _today));
  await controller.setLanguage(lang);
  if (_avatarSrc.isNotEmpty) {
    // Đúng đường của app: giải mã, cắt, mã hóa PNG rồi lưu vào hồ sơ.
    final image = await decodeAvatarSource(File(_avatarSrc).readAsBytesSync());
    final png = await renderAvatarPng(image, _faceCrop, AvatarShape.circle);
    image.dispose();
    await controller.setAvatar(
      controller.activeProfile!.id,
      png,
      AvatarShape.circle,
    );
  }
  return controller;
}

void main() {
  setUpAll(_loadFonts);

  /// Đặt kích thước màn hình và vùng bị khuyết (tai thỏ, vạch home).
  void sizeScreen(WidgetTester tester) {
    if (_isIpad) {
      // iPad Pro 13 inch: 1032 x 1376 điểm ở 2x, ra đúng 2064 x 2752.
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
    // Giao diện sáng.
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  }

  /// Ảnh trong test chỉ giải mã khi chạy "thật", nên nạp trước rồi vẽ lại.
  Future<void> precache(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pumpAndSettle();
  }

  /// Dựng app rồi chờ cho mọi hiệu ứng chạy xong.
  Future<AppController> boot(WidgetTester tester, String lang) async {
    // App lấy "hôm nay" qua clock. Nếu đồng hồ không đúng ngày đã chốt thì
    // dữ liệu mẫu (dựng theo _today) lệch với app, ảnh sai mà không ai biết.
    expect(DateKey.today(), _today, reason: 'đồng hồ cố định không có tác dụng');
    sizeScreen(tester);
    final controller = (await tester.runAsync(() => _controller(lang)))!;
    await tester.pumpWidget(IHuouApp(controller: controller));
    await tester.pumpAndSettle();
    await precache(tester);
    return controller;
  }

  AppLocalizations l10nOf(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(Scaffold).first));

  Future<void> save(WidgetTester tester, String lang, String name) async {
    await precache(tester);
    final prefix = _isIpad ? 'ipad' : 'iphone';
    await expectLater(
      find.byType(IHuouApp),
      matchesGoldenFile('$_rawDir/$prefix-$lang-$name.png'),
    );
  }

  /// Chuyển thẻ theo thứ tự (thanh dưới trên iPhone, thanh bên trên iPad),
  /// không dựa vào chữ nên không phụ thuộc ngôn ngữ.
  Future<void> openTab(WidgetTester tester, int index) async {
    final Finder items;
    if (_isIpad) {
      final rail = find.byType(NavigationRail);
      expect(rail, findsOneWidget, reason: 'không thấy thanh bên');
      // Bấm vào chữ của mục thứ index trong thanh bên.
      final labels = (tester.widget<NavigationRail>(rail)).destinations;
      final text = (labels[index].label as Text).data!;
      items = find.descendant(of: rail, matching: find.text(text));
    } else {
      final bar = find.byType(NavigationBar);
      expect(bar, findsOneWidget, reason: 'không thấy thanh thẻ ở dưới');
      items = find
          .descendant(of: bar, matching: find.byType(NavigationDestination))
          .at(index);
    }
    await tester.tap(items);
    await tester.pumpAndSettle();
  }

  /// Bấm nút chia đoạn "Ngày"/"Tuần" ở thẻ Lịch học.
  Future<void> pickSegment(WidgetTester tester, String label) async {
    final f = find.text(label);
    expect(f, findsWidgets, reason: 'không thấy nút "$label"');
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  /// Mở một màn hình phụ. Đẩy thẳng vào Navigator, chắc chắn hơn là bấm lần
  /// lượt qua danh sách trong thẻ "Khác".
  Future<void> push(WidgetTester tester, Widget screen) async {
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    await tester.pumpAndSettle();
  }

  for (final lang in const ['vi', 'en']) {
    group('ảnh App Store ($_device, $lang)', () {
      _shot('1 trang chủ', (tester) async {
        await boot(tester, lang);
        await save(tester, lang, '1-home');
      });

      _shot('2 lịch học theo ngày', (tester) async {
        await boot(tester, lang);
        await openTab(tester, 1);
        await pickSegment(tester, l10nOf(tester).timetableDayView);
        await save(tester, lang, '2-day');
      });

      _shot('3 lịch tuần', (tester) async {
        await boot(tester, lang);
        await openTab(tester, 1);
        await pickSegment(tester, l10nOf(tester).timetableWeekView);
        await save(tester, lang, '3-week');
      });

      _shot('4 việc cần làm', (tester) async {
        await boot(tester, lang);
        await openTab(tester, 2);
        await save(tester, lang, '4-tasks');
      });

      _shot('5 chia sẻ thời khóa biểu', (tester) async {
        final c = await boot(tester, lang);
        await push(tester, ShareScreen(controller: c));
        await save(tester, lang, '5-share');
      });

      _shot('6 chọn giao diện', (tester) async {
        final c = await boot(tester, lang);
        await push(tester, ThemePickerScreen(controller: c));
        await save(tester, lang, '6-themes');
      });
    });
  }
}
