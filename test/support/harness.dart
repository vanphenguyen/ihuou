// Dựng app với dữ liệu mẫu cho các test chống lỗi quay lại (regression).
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Dịch vụ thông báo giả: trả về kết quả xin quyền đặt sẵn và đếm số lần hỏi.
class FakeNotifications extends NotificationService {
  FakeNotifications({this.answer}) : super(enabled: false);

  bool? answer;
  int asked = 0;

  @override
  Future<bool?> requestPermissionStatus() async {
    asked++;
    return answer;
  }
}

Future<AppController> makeController({
  bool sample = true,
  NotificationService? notifications,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: notifications ?? NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
  );
  if (sample) await c.restore(SampleData.appData(today: DateKey.today()));
  await c.setLanguage('vi');
  return c;
}

/// Dựng một màn hình trong MaterialApp tiếng Việt.
Future<AppController> pumpScreen(
  WidgetTester tester,
  Widget Function(AppController) build, {
  Size size = const Size(375, 667),
  NotificationService? notifications,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final c = (await tester.runAsync(
    () => makeController(notifications: notifications),
  ))!;
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(ThemeCatalog.byId(null), dark: false),
      locale: const Locale('vi'),
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: build(c),
    ),
  );
  await tester.pumpAndSettle();
  return c;
}

AppLocalizations l10nOf(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first));

bool sheetOpen() => find.byType(BottomSheet).evaluate().isNotEmpty;
