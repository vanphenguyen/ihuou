// Ảnh duyệt theme Pixel Pop: Lịch học tuần và màn Xuất và in, sáng và tối,
// iPhone 393x852 @3x. Các màn còn lại (Trang chủ, Lịch học ngày, Việc cần làm,
// Khác, Chọn theme) lấy từ tool/redesign_shots_test.dart.
//
// Không nằm trong test/ nên không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/pixel_shots_test.dart --update-goldens
//
// Ảnh ra ở D:\WORK\AI\tools\tmp\pixel_theme_shots\ (ngoài repo).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/screens/export_screen.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _out = '../../../../tools/tmp/pixel_theme_shots';

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File(f).readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}

Future<void> _loadFonts() async {
  await _font('Nunito', [
    for (final w in const ['400', '600', '700', '800', '900'])
      'assets/fonts/Nunito-$w.ttf',
  ]);
  await _font('Tiny5', ['assets/fonts/Tiny5-Regular.ttf']);
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons =
      '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf';
  if (File(icons).existsSync()) await _font('MaterialIcons', [icons]);
}

Future<AppController> _sample() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
  await c.loadSample();
  await c.setTheme(ThemeCatalog.pixelId);
  return c;
}

Widget _app(Widget home, bool dark) {
  final spec = ThemeCatalog.byId(ThemeCatalog.pixelId);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(spec, dark: false),
    darkTheme: buildAppTheme(spec, dark: true),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('vi'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

Future<void> _precache(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
}

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';

    testWidgets('lịch tuần $mode', (tester) async {
      _phone(tester);
      final c = (await tester.runAsync(_sample))!;
      await tester.pumpWidget(
        _app(HomeShell(controller: c, initialTab: 1), dark),
      );
      await tester.pumpAndSettle();
      // Nhãn nút chuyển viết hoa ở theme pixel.
      await tester.tap(find.text('TUẦN'));
      await tester.pumpAndSettle();
      await _precache(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/week_pixel_$mode.png'),
      );
    });

    testWidgets('xuất và in $mode', (tester) async {
      _phone(tester);
      final c = (await tester.runAsync(_sample))!;
      await tester.pumpWidget(_app(ExportScreen(controller: c), dark));
      await tester.pumpAndSettle();
      await _precache(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/export_screen_pixel_$mode.png'),
      );
    });
  }
}
