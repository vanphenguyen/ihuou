// Ảnh trước/sau cho Đợt 2 sửa giao diện theo review Apple HIG (08/12/2026).
//
// Cùng một file chạy cho cả hai giai đoạn, phân biệt bằng PHASE:
//   flutter test tool/hig_review_shots2_test.dart --update-goldens --dart-define=PHASE=truoc
//   flutter test tool/hig_review_shots2_test.dart --update-goldens --dart-define=PHASE=sau
//
// Ảnh ra ở tool/redesign_out/hig2_<tên>_<truoc|sau>.png (thư mục đã bị
// .gitignore). Mọi ảnh dựng ở nền tảng iOS (Theme.platform = iOS), vì công tắc
// và hộp thoại chỉ đổi kiểu trên iOS. Đồng hồ đứng yên ở 9:41 thứ Hai 23/11/2026
// (đang tiết 3 Hóa học), giống ảnh App Store.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/screens/reminders_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const _phase = String.fromEnvironment('PHASE', defaultValue: 'truoc');
const _today = DateKey(2026, 11, 23);
final _now = DateTime(2026, 11, 23, 9, 41);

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

Future<AppController> _controller() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
  await c.restore(SampleData.appData(today: _today), askPermission: false);
  await c.setLanguage('vi');
  return c;
}

/// MaterialApp tiếng Việt, theme mặc định, nền tảng iOS.
///
/// [oldTouchEffect] vẽ lại hiệu ứng chạm CŨ (gợn sóng InkSparkle cùng màu
/// nhấn mặc định của ThemeData) chỉ để chụp ảnh "trước" của mục 2.2c. Mã cũ
/// không còn trong `lib/`, nên đây là bản dựng lại, không phải chụp từ mã cũ.
Widget _app(Widget home, {bool oldTouchEffect = false}) {
  var base = buildAppTheme(ThemeCatalog.byId(null), dark: false);
  if (oldTouchEffect) {
    base = base.copyWith(
      splashFactory: InkSparkle.splashFactory,
      highlightColor: ThemeData(useMaterial3: true).highlightColor,
    );
  }
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: base.copyWith(platform: TargetPlatform.iOS),
    locale: const Locale('vi'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
}

Future<void> _precache(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _shot(WidgetTester tester, String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('redesign_out/hig2_${name}_$_phase.png'),
);

void _test(String name, Future<void> Function(WidgetTester) body) =>
    testWidgets(
      '$name ($_phase)',
      (tester) => withClock(Clock.fixed(_now), () => body(tester)),
    );

/// Màn chỉ có một nút mở hộp xác nhận xóa thật của app (`confirmAction`).
class _DialogHost extends StatelessWidget {
  const _DialogHost();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => confirmAction(
            context,
            title: l.editionDeleteTitle,
            message: l.editionDeleteBody(12),
            confirmLabel: l.actionDelete,
            cancelLabel: l.actionCancel,
          ),
          child: const Text('Mở'),
        ),
      ),
    );
  }
}

void main() {
  setUpAll(_loadFonts);

  // 2.1 và 2.3: thẻ Trang chủ (dòng "Đang học...") và thanh tab, tab Khác
  // chưa chọn. Ảnh 'tab_khac_chon' là cùng màn với tab Khác đang chọn.
  _test('trang chủ', (tester) async {
    _phone(tester);
    final c = await _controller();
    await tester.pumpWidget(_app(HomeShell(controller: c)));
    await tester.pumpAndSettle();
    await _precache(tester);
    await _shot(tester, 'home');
  });

  _test('thanh tab, Khác đang chọn', (tester) async {
    _phone(tester);
    final c = await _controller();
    await tester.pumpWidget(_app(HomeShell(controller: c, initialTab: 3)));
    await tester.pumpAndSettle();
    await _precache(tester);
    await _shot(tester, 'tab_khac_chon');
  });

  // 2.2a và 2.2c: màn Nhắc nhở (công tắc), và lúc đang nhấn giữ một dòng.
  _test('nhắc nhở', (tester) async {
    _phone(tester);
    final c = await _controller();
    await tester.pumpWidget(_app(RemindersScreen(controller: c)));
    await tester.pumpAndSettle();
    await _shot(tester, 'nhacnho');
  });

  // 2.2c: nhấn giữ hàng "Nhắc lúc 20:00" (có mũi tên, chắc chắn bấm được).
  // Chạy riêng được bằng --plain-name "nhấn giữ (truoc)" để KHÔNG chụp đè các
  // ảnh "trước" khác (mã cũ không còn trong lib, ảnh đó chụp một lần ở Bước 0).
  //
  // Phải bơm HAI khung hình: khung đầu chỉ khởi động animation của lớp phủ (độ
  // đậm 0). Bản chụp đầu tiên bơm một khung nên ảnh nhấn giữ trùng ảnh thường.
  _test('nhấn giữ', (tester) async {
    _phone(tester);
    final c = await _controller();
    await tester.pumpWidget(
      _app(RemindersScreen(controller: c), oldTouchEffect: _phase == 'truoc'),
    );
    await tester.pumpAndSettle();
    final chevron = find.byIcon(Icons.chevron_right).first;
    final g = await tester.startGesture(
      tester.getCenter(chevron) - const Offset(200, 0),
    );
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 300));
    await _shot(tester, 'chamgiu');
    await g.up();
    await tester.pumpAndSettle();
  });

  // 2.2b: hộp xác nhận xóa.
  _test('hộp xác nhận xóa', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(const _DialogHost()));
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await _shot(tester, 'hopthoai');
  });
}
