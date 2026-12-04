// Thử chức năng đổi ảnh đại diện bằng một ảnh thật (BR-21).
//
// Không phải test đúng/sai nên nằm trong tool/, không chạy cùng `flutter test`.
// Chạy riêng:
//
//   flutter test tool/avatar_try_test.dart --update-goldens
//
// Ảnh nguồn lấy từ biến AVATAR_SRC (mặc định: ảnh trong thư mục Downloads).
// Kết quả ghi ra D:\WORK\AI\tools\tmp\avatar\, NẰM NGOÀI thư mục dự án, vì ảnh
// là khuôn mặt thật và repo GitHub là công khai.
//
// Hai việc được thử bằng đúng mã của app:
//  1. màn hình cắt ảnh (AvatarCropScreen) hiện ảnh thật, khung đã căn vào mặt;
//  2. bước lưu (decodeAvatarSource + renderAvatarPng) ra PNG 384x384, cả khung
//     tròn lẫn khung vuông.

import 'dart:io';
import 'dart:ui' as ui;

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
import 'package:ihuou/screens/avatar_crop_screen.dart';
import 'package:ihuou/screens/profiles_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Công cụ, không nằm trong app phát hành nên chấp nhận import gói nền.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _srcPath = String.fromEnvironment(
  'AVATAR_SRC',
  defaultValue: r'C:\Users\phenv\Downloads\Image (7).jfif',
);

const _outDir = String.fromEnvironment(
  'AVATAR_OUT',
  defaultValue: r'D:\WORK\AI\tools\tmp\avatar',
);

/// Vùng cắt đã căn vào mặt (toạ độ trên ảnh gốc 2048 x 2048): lấy từ tóc mái
/// tới cằm, hai bên còn một ít tóc, không có chữ hay người phía sau.
/// Lần thử đầu (tâm 950,540, phóng 2,3) cắt mất cằm và miệng sát đáy khung, nên
/// lùi ra (phóng 2,0) và dời xuống, tâm lệch phải vì mặt nằm hơi bên phải.
const faceCrop = AvatarCrop(center: Offset(1000, 600), zoom: 2.0);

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
  if (!icons.existsSync()) {
    throw StateError('Không thấy phông icon: ${icons.path}');
  }
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
  await iconLoader.load();
}

Future<ui.Image> _decodePng(Uint8List png) async {
  final codec = await ui.instantiateImageCodec(png);
  final frame = await codec.getNextFrame();
  return frame.image;
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('màn hình cắt ảnh hiện ảnh thật, khung căn vào mặt', (
    tester,
  ) async {
    final source = File(_srcPath).readAsBytesSync();
    tester.view.physicalSize = const Size(1290, 2796);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    tester.view.viewPadding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(ThemeCatalog.byId(null), dark: false),
        locale: const Locale('vi'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: AvatarCropScreen(
          source: source,
          initialShape: AvatarShape.circle,
          initialCrop: faceCrop,
        ),
      ),
    );
    // Giải mã ảnh chạy ở luồng thật, nên phải chờ bên ngoài đồng hồ giả.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 3)),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(CustomPaint), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../../../tools/tmp/avatar/crop-screen.png'),
    );
  });

  testWidgets('lưu thành PNG 384x384, cả khung tròn lẫn vuông', (tester) async {
    final source = File(_srcPath).readAsBytesSync();
    Directory(_outDir).createSync(recursive: true);

    await tester.runAsync(() async {
      final image = await decodeAvatarSource(source);
      expect(image.width, greaterThan(0));
      for (final shape in AvatarShape.values) {
        final png = await renderAvatarPng(image, faceCrop, shape);
        expect(looksLikePng(png), isTrue);
        expect(png.length, lessThan(avatarMaxBytes));
        File('$_outDir${Platform.pathSeparator}avatar-${shape.name}.png')
            .writeAsBytesSync(png);

        final back = await _decodePng(png);
        expect(back.width, avatarPixels);
        expect(back.height, avatarPixels);
        if (shape == AvatarShape.circle) {
          // Góc ảnh tròn phải trong suốt, tâm ảnh phải đặc.
          final data = (await back.toByteData())!;
          int alphaAt(int x, int y) => data.getUint8((y * back.width + x) * 4 + 3);
          expect(alphaAt(2, 2), 0, reason: 'góc ảnh tròn phải trong suốt');
          expect(alphaAt(192, 192), 255, reason: 'tâm ảnh phải đặc');
        }
        back.dispose();
      }
      image.dispose();
    });
  });

  testWidgets('app có ảnh đại diện: trang chủ, tab Khác, danh sách hồ sơ', (
    tester,
  ) async {
    final source = File(_srcPath).readAsBytesSync();
    Directory(_outDir).createSync(recursive: true);
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();

    await withClock(Clock.fixed(DateTime(2026, 11, 23, 9, 50)), () async {
      tester.view.physicalSize = const Size(1290, 2796);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(top: 62 * 3, bottom: 34 * 3);
      tester.view.viewPadding = const FakeViewPadding(
        top: 62 * 3,
        bottom: 34 * 3,
      );
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      final controller = (await tester.runAsync(() async {
        final c = AppController(
          store: AppStore(prefs: SharedPreferencesAsync()),
          notifications: NotificationService(enabled: false),
          widgets: const WidgetBridge(enabled: false),
          avatarStorage: MemoryAvatarStorage(),
        );
        await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
        await c.setLanguage('vi');
        // Đúng đường của app: giải mã, cắt, mã hóa PNG, rồi lưu vào hồ sơ.
        final image = await decodeAvatarSource(source);
        final png = await renderAvatarPng(image, faceCrop, AvatarShape.circle);
        image.dispose();
        await c.setAvatar(c.activeProfile!.id, png, AvatarShape.circle);
        return c;
      }))!;

      Future<void> precache() async {
        await tester.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await tester.pumpAndSettle();
      }

      Future<void> shot(String name) async {
        await precache();
        await expectLater(
          find.byType(IHuouApp),
          matchesGoldenFile('../../../../tools/tmp/avatar/$name.png'),
        );
      }

      await tester.pumpWidget(IHuouApp(controller: controller));
      await tester.pumpAndSettle();
      await shot('app-home');

      // Tab "Khác" là thẻ thứ tư ở thanh dưới.
      final bar = find.byType(NavigationBar);
      await tester.tap(
        find
            .descendant(of: bar, matching: find.byType(NavigationDestination))
            .at(3),
      );
      await tester.pumpAndSettle();
      await shot('app-more');

      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => ProfilesScreen(controller: controller),
            ),
          );
      await tester.pumpAndSettle();
      await shot('app-profiles');
    });
  });
}
