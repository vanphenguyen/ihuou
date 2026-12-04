// Chụp màn "Sửa khung giờ" của hồ sơ mẫu để chủ dự án xem dòng "Truy bài"
// (BR-25, mục 25.11). Không phải ảnh App Store. Ảnh ghi ra NGOÀI repo:
//   flutter test tool/bell_edit_shot_test.dart --update-goldens
// Ảnh: D:\WORK\AI\tools\tmp\bell-shot\bell-edit-<lang>.png
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/bell_defaults.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/bell_edit_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// File công cụ, không nằm trong app phát hành.
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _out = '../../../../tools/tmp/bell-shot';

Future<void> _loadFonts() async {
  final loader = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
  await iconLoader.load();
}

Future<AppController> _controller(String lang) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
  await c.restore(
    SampleData.appData(today: const DateKey(2026, 11, 23)),
    askPermission: false,
  );
  await c.setLanguage(lang);
  return c;
}

void main() {
  setUpAll(_loadFonts);

  for (final lang in const ['vi', 'en']) {
    testWidgets('màn sửa khung giờ ($lang)', (tester) async {
      // 430 điểm rộng như iPhone, cao đủ để thấy cả bản xem trước.
      tester.view.physicalSize = const Size(860, 4400);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      final c = (await tester.runAsync(() => _controller(lang)))!;
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(ThemeCatalog.byId(null), dark: false),
          locale: Locale(lang),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: BellEditScreen(
            controller: c,
            scheduleId: BellDefaults.scheduleId,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/bell-edit-$lang.png'),
      );

      // Hộp sửa Tiết 2: dòng "Giờ bắt đầu" (F25-02), rồi gõ sai để thấy lỗi
      // (F25-11).
      final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));
      await tester.tap(find.text(l.periodLabel(2)).first);
      await tester.pumpAndSettle();
      final dialog = find.byType(AlertDialog);
      await tester.enterText(
        find.descendant(of: dialog, matching: find.byType(TextField)).first,
        'abc',
      );
      await tester.tap(
        find.descendant(of: dialog, matching: find.text(l.actionConfirm)),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$_out/bell-period-$lang.png'),
      );
    });
  }
}
