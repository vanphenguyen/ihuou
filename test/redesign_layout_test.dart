// Kiểm tra bố cục mới: 4 thẻ × 3 theme × sáng/tối × iPhone SE/iPad ×
// chữ 1,0 và 2,0 lần. Không được tràn chữ hay báo lỗi nào.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/screens/theme_picker_screen.dart';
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

Future<AppController> _sample() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
  );
  await c.loadSample();
  return c;
}

Widget _app(Widget home, String themeId, bool dark, double scale) {
  final spec = ThemeCatalog.byId(themeId);
  return MaterialApp(
    theme: buildAppTheme(spec, dark: false),
    darkTheme: buildAppTheme(spec, dark: true),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('vi'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: home,
  );
}

void main() {
  const sizes = {'iphone-se': Size(375, 667), 'ipad': Size(1024, 1366)};

  group('mã theme cũ không làm app lỗi', () {
    test('mã cũ đổi sang theme mới, mã lạ về mặc định', () {
      // Theme mới thêm ở CUỐI danh sách, thứ tự ba theme cũ không đổi.
      expect(ThemeCatalog.all.map((t) => t.id), [
        'default',
        'bloom',
        'explorer',
        'pixel',
      ]);
      expect(ThemeCatalog.byId('pixel').id, 'pixel');
      expect(ThemeCatalog.byId('blossom').id, 'bloom');
      expect(ThemeCatalog.byId('ink').id, 'explorer');
      expect(ThemeCatalog.byId('ocean').id, 'explorer');
      for (final id in ['mint', 'leaf', 'sunrise', 'grape', 'xyz', '', null]) {
        expect(ThemeCatalog.byId(id).id, 'default');
      }
    });

    test('không còn kính mờ trong mọi theme', () {
      for (final spec in ThemeCatalog.all) {
        for (final dark in [false, true]) {
          expect(spec.tokens(dark: dark).glassSigma, 0);
        }
      }
    });
  });

  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      for (final size in sizes.entries) {
        for (final scale in [1.0, 2.0]) {
          final name =
              '${spec.id} ${dark ? 'tối' : 'sáng'} ${size.key} chữ x$scale';
          testWidgets('4 thẻ không tràn: $name', (tester) async {
            tester.view.physicalSize = size.value * 2;
            tester.view.devicePixelRatio = 2;
            addTearDown(tester.view.reset);
            final c = (await tester.runAsync(_sample))!;
            await tester.runAsync(() => c.setTheme(spec.id));
            for (var tab = 0; tab < 4; tab++) {
              await tester.pumpWidget(
                _app(
                  HomeShell(
                    key: ValueKey('$name-$tab'),
                    controller: c,
                    initialTab: tab,
                  ),
                  spec.id,
                  dark,
                  scale,
                ),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull, reason: 'thẻ $tab');
            }
          });
        }
      }
    }
  }

  testWidgets('màn chọn giao diện chỉ có 3 theme, chữ to không tràn', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final c = (await tester.runAsync(_sample))!;
    await tester.pumpWidget(
      _app(ThemePickerScreen(controller: c), 'default', false, 2.0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Khu rừng nhỏ'), findsOneWidget);
    expect(find.textContaining('Sắp có'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
