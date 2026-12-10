// Ảnh duyệt giao diện mới: 4 thẻ × 3 theme × sáng/tối, iPhone 393x852 @3x.
//
// Không nằm trong test/ nên không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/redesign_shots_test.dart --update-goldens
//   python tool/redesign_sheet.py
//
// Ảnh ra ở tool/redesign_out/, ảnh gộp ở tool/redesign_out/sheet_*.png.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/screens/theme_picker_screen.dart';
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

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    nunito.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await nunito.load();
  // Phông pixel của theme Pixel Pop (nhãn ngắn viết hoa).
  final tiny5 = FontLoader('Tiny5')
    ..addFont(
      Future.value(
        ByteData.view(
          File('assets/fonts/Tiny5-Regular.ttf').readAsBytesSync().buffer,
        ),
      ),
    );
  await tiny5.load();
  // Phông icon thật, nếu không icon vẽ thành ô vuông.
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await loader.load();
  }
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
  return c;
}

Widget _app(Widget home, ThemeSpec spec, bool dark) => MaterialApp(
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

/// Ảnh trong test chỉ giải mã khi chạy "thật", nên nạp trước rồi vẽ lại.
Future<void> _precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  const tabs = ['home', 'timetable', 'tasks', 'more'];

  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      testWidgets('${spec.id} $mode', (tester) async {
        tester.view.physicalSize = const Size(393 * 3, 852 * 3);
        tester.view.devicePixelRatio = 3;
        tester.view.padding = const FakeViewPadding(
          top: 59 * 3,
          bottom: 34 * 3,
        );
        tester.view.viewPadding = const FakeViewPadding(
          top: 59 * 3,
          bottom: 34 * 3,
        );
        addTearDown(tester.view.reset);
        final c = (await tester.runAsync(_sample))!;
        await tester.runAsync(() => c.setTheme(spec.id));

        for (var i = 0; i < tabs.length; i++) {
          await tester.pumpWidget(
            _app(
              HomeShell(key: ValueKey(i), controller: c, initialTab: i),
              spec,
              dark,
            ),
          );
          await tester.pumpAndSettle();
          await _precacheImages(tester);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('redesign_out/${tabs[i]}_${spec.id}_$mode.png'),
          );
        }

        await tester.pumpWidget(
          _app(ThemePickerScreen(controller: c), spec, dark),
        );
        await tester.pumpAndSettle();
        await _precacheImages(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('redesign_out/themes_${spec.id}_$mode.png'),
        );
      });
    }
  }
}
