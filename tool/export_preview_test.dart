// Vẽ tờ xuất thời khóa biểu (ExportSheet) ra PNG để xem bằng mắt.
//
// Không nằm trong test/ nên không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/export_preview_test.dart --update-goldens
//
// Ảnh ra ở D:\WORK\AI\tools\tmp\export-preview\ (ngoài repo).

// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/export_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/widgets/export_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _today = DateKey(2026, 11, 23);
final _now = DateTime(2026, 11, 23, 9, 41);
const _out = '../../../../tools/tmp/export-preview';

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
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
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
  await iconLoader.load();
}

Future<AppController> _controller(String lang, String theme) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final controller = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
  await controller.restore(SampleData.appData(today: _today));
  await controller.setLanguage(lang);
  if (theme != 'default') await controller.setTheme(theme);
  return controller;
}

void main() {
  setUpAll(_loadFonts);

  for (final lang in const ['vi', 'en']) {
    for (final theme in const ['default', 'bloom', 'explorer', 'pixel']) {
      for (final dark in const [false, true]) {
        final mode = dark ? 'toi' : 'sang';
        testWidgets('tờ xuất $lang $theme $mode', (tester) async {
          await withClock(Clock.fixed(_now), () async {
            tester.view.physicalSize = const Size(1440, 3400);
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            // Chế độ của MÁY. Tờ xuất phải luôn ra nền sáng.
            tester.platformDispatcher.platformBrightnessTestValue = dark
                ? Brightness.dark
                : Brightness.light;
            addTearDown(
              tester.platformDispatcher.clearPlatformBrightnessTestValue,
            );

            final c = (await tester.runAsync(() => _controller(lang, theme)))!;
            await tester.pumpWidget(IHuouApp(controller: c));
            await tester.pumpAndSettle();
            tester
                .state<NavigatorState>(find.byType(Navigator).first)
                .push(
                  MaterialPageRoute<void>(
                    builder: (_) => ExportScreen(controller: c),
                  ),
                );
            await tester.pumpAndSettle();
            await tester.runAsync(() async {
              for (final e in find.byType(Image).evaluate()) {
                await precacheImage((e.widget as Image).image, e);
              }
            });
            await tester.pumpAndSettle();
            await expectLater(
              find.byType(ExportSheet),
              matchesGoldenFile('$_out/sheet-$lang-$theme-$mode.png'),
            );
            // Bản một ngày: khổ dọc, hẹp hơn bản tuần.
            // Theme pixel: chụp bản một ngày ở cả máy Sáng và máy Tối, để
            // thấy tờ vẫn dùng bảng màu Sáng. Tên file theme mặc định giữ
            // nguyên như cũ để so với ảnh gốc.
            if ((!dark && theme == 'default') || theme == 'pixel') {
              await tester.tap(
                find.text(
                  AppLocalizations.of(tester.element(find.byType(ExportScreen)))
                      .exportRangeDay,
                ),
              );
              await tester.pumpAndSettle();
              await expectLater(
                find.byType(ExportSheet),
                matchesGoldenFile(
                  theme == 'default'
                      ? '$_out/sheet-$lang-ngay.png'
                      : '$_out/sheet-$lang-$theme-ngay-$mode.png',
                ),
              );
            }
          });
        });
      }
    }
  }
}
