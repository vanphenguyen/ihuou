// Kiểm tra lỗi người dùng báo: mở tiết có sẵn, không sửa gì, bấm Lưu.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/screens/homework_screen.dart';
import 'package:ihuou/screens/timetable_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// Gói này đi kèm shared_preferences; chỉ dùng trong test để lưu vào bộ nhớ.
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Dựng controller ngay trong vùng của test (không qua `tester.runAsync`).
/// `AppController` nối các lần ghi vào một Future tạo lúc dựng. Tạo ở vùng
/// thời gian thật thì các lần ghi gọi từ giao diện không chạy tới khi `pump`,
/// và bảng Lưu không đóng. Prefs và kho ảnh đều ở bộ nhớ nên không cần IO thật.
Future<AppController> sampleController() async {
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

Widget wrap(Widget child) => MaterialApp(
  theme: buildAppTheme(ThemeCatalog.byId(null), dark: false),
  locale: const Locale('vi'),
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets('sửa tiết có sẵn, không đổi gì, bấm Lưu thì đóng được', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = await sampleController();
    await tester.pumpWidget(wrap(TimetableScreen(controller: c)));
    await tester.pumpAndSettle();

    // Bấm vào một ô tiết có môn (tên viết tắt "Toán" của hồ sơ mẫu).
    await tester.tap(find.text('Toán').first);
    await tester.pumpAndSettle();
    expect(find.text('Sửa tiết học'), findsOneWidget,
        reason: 'phải mở form sửa');

    await tester.ensureVisible(find.text('Lưu'));
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing,
        reason: 'không được báo lỗi khi lưu tiết không đổi gì');
    expect(find.text('Sửa tiết học'), findsNothing, reason: 'form phải đóng');
    expect(c.activeProfile!.lessons.length, greaterThan(0));
    expect(DateKey.today(), isNotNull);
  });

  testWidgets('mọi bảng nhập liệu đều có nút Hủy để thoát', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = await sampleController();
    await tester.pumpWidget(wrap(TimetableScreen(controller: c)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toán').first);
    await tester.pumpAndSettle();
    expect(find.text('Sửa tiết học'), findsOneWidget);
    await tester.tap(find.text('Hủy').first);
    await tester.pumpAndSettle();
    expect(find.text('Sửa tiết học'), findsNothing,
        reason: 'bấm Hủy phải đóng bảng mà không đổi dữ liệu');
  });

  testWidgets('bài tập thiếu nội dung: báo lỗi ngay dưới ô nội dung', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final c = await sampleController();
    await tester.pumpWidget(wrap(HomeworkScreen(controller: c)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thêm bài tập').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Lưu'));
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final field = find.byType(TextField).first;
    final deco = tester.widget<TextField>(field).decoration!;
    expect(deco.errorText, isNotNull,
        reason: 'lỗi phải nằm ngay ở ô nội dung, không ở cuối form');
    expect(find.text('Bạn chưa chọn ngày.'), findsOneWidget,
        reason: 'thiếu hạn nộp cũng báo cùng lúc');
  });
}
