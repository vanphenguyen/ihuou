// Chụp màn Nhắc nhở khi máy có hai hồ sơ, kèm nút "Gửi thông báo thử".
//
// Không nằm trong test/ nên không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/reminders_shot_test.dart
//
// Ảnh ghi ra D:\WORK\AI\tools\tmp\shots-reminders\ (ngoài thư mục dự án).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/screens/reminders_screen.dart';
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

const _outDir = r'D:\WORK\AI\tools\tmp\shots-reminders';

class _SentFake extends NotificationService {
  _SentFake() : super(enabled: false);

  @override
  Future<TestNotificationResult> sendTest({String? languageCode}) async =>
      TestNotificationResult.sent;
}

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    nunito.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await nunito.load();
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

Future<void> _save(WidgetTester tester, GlobalKey key, String name) async {
  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  Directory(_outDir).createSync(recursive: true);
  File('$_outDir\\$name.png').writeAsBytesSync(bytes!);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('màn Nhắc nhở, hai hồ sơ', (tester) async {
    tester.view.physicalSize = const Size(393 * 2, 1900 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final c = AppController(
      store: AppStore(prefs: SharedPreferencesAsync()),
      notifications: _SentFake(),
      widgets: const WidgetBridge(enabled: false),
      avatarStorage: MemoryAvatarStorage(),
    );
    await c.loadSample();
    await c.addProfile(
      const StudentProfile(
        id: 'binh',
        displayName: 'Bình',
        level: EducationLevel.secondary,
        grade: 7,
      ),
      makeActive: false,
    );

    final key = GlobalKey();
    final spec = ThemeCatalog.byId(null);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(spec, dark: false),
        locale: const Locale('vi'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: RepaintBoundary(
          key: key,
          child: RemindersScreen(controller: c),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _save(tester, key, 'nhac-nho-2-ho-so');

    final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));
    await tester.tap(find.text(l.remindersTestButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await _save(tester, key, 'nhac-nho-sau-khi-gui-thu');
  });
}
