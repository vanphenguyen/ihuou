// Chụp màn "Khung giờ các tiết" để so trước và sau khi đổi chữ (F25-12).
// Không phải ảnh App Store. Ảnh ghi ra NGOÀI repo:
//   flutter test tool/periods_shot_test.dart --update-goldens --dart-define=TAG=before
// Ảnh: D:\WORK\AI\tools\tmp\periods-shot\<tag>-<thpt|primary>-<lang>.png
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/screens/periods_screen.dart';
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

const _out = '../../../../tools/tmp/periods-shot';
const _tag = String.fromEnvironment('TAG', defaultValue: 'after');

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

/// Hồ sơ mẫu (THPT, có khung giờ theo trường). [primary] thì thêm và mở một
/// hồ sơ tiểu học mới (chưa có khung giờ theo trường).
Future<AppController> _controller(String lang, {required bool primary}) async {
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
  if (primary) {
    await c.addProfile(
      StudentProfile.create(
        displayName: 'An',
        level: EducationLevel.primary,
        grade: 3,
      ),
    );
  }
  return c;
}

void main() {
  setUpAll(_loadFonts);

  for (final lang in const ['vi', 'en']) {
    for (final primary in const [false, true]) {
      final who = primary ? 'primary' : 'thpt';
      testWidgets('khung giờ các tiết ($who, $lang)', (tester) async {
        tester.view.physicalSize = const Size(860, 3000);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final c = (await tester.runAsync(
          () => _controller(lang, primary: primary),
        ))!;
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
            home: PeriodsScreen(controller: c),
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$_out/$_tag-$who-$lang.png'),
        );
      });
    }
  }
}
