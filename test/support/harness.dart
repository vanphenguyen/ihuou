// Dựng app với dữ liệu mẫu cho các test chống lỗi quay lại (regression).
// ignore_for_file: depend_on_referenced_packages
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/photo_picker.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Dịch vụ thông báo giả: trả về kết quả xin quyền đặt sẵn và đếm số lần hỏi.
class FakeNotifications extends NotificationService {
  FakeNotifications({this.answer, this.checkAnswer}) : super(enabled: false);

  bool? answer;
  int asked = 0;

  /// Kết quả của việc ĐỌC quyền (không hỏi): true đã cho phép, false chưa được
  /// phép, null máy không đọc được.
  bool? checkAnswer;
  int checked = 0;
  // (checkAnswer nhận qua hàm khởi tạo ở trên)

  /// Lỗi đặt nhắc gần nhất mà dịch vụ giả báo lại (A3).
  ReminderIssue? issue;

  @override
  ReminderIssue? get lastIssue => issue;

  @override
  Future<bool?> requestPermissionStatus() async {
    asked++;
    return answer;
  }

  @override
  Future<bool?> checkPermission() async {
    checked++;
    return checkAnswer;
  }
}

/// Một thứ Hai cố định (23/11/2026, 9 giờ sáng) để test không phụ thuộc ngày
/// chạy. Thứ Hai luôn là ngày học trong dữ liệu mẫu.
final DateTime schoolDayNow = DateTime(2026, 11, 23, 9);

/// Như `testWidgets`, nhưng đồng hồ của app (`clock.now()`, dùng bởi
/// `DateKey.today()`) bị cố định vào [schoolDayNow]. Dùng cho test cần "hôm
/// nay" là ngày có tiết, để test chạy được cả cuối tuần.
///
/// Lưu ý: `tester.runAsync` chạy ngoài zone của `withClock`, nên dữ liệu dựng
/// trong đó phải nhận ngày qua tham số (xem [makeController]); [pumpScreen] đã
/// làm việc này.
void testWidgetsOnSchoolDay(
  String description,
  Future<void> Function(WidgetTester tester) body,
) {
  testWidgets(
    description,
    (tester) => withClock(Clock.fixed(schoolDayNow), () => body(tester)),
  );
}

Future<AppController> makeController({
  bool sample = true,
  NotificationService? notifications,
  DateKey? today,
  PhotoPicker? photoPicker,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: notifications ?? NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    // Test không được ghi file ảnh thật hay gọi path_provider.
    avatarStorage: MemoryAvatarStorage(),
    photoPicker: photoPicker,
  );
  if (sample) {
    // Dựng dữ liệu mẫu, không phải việc khôi phục của người dùng: không hỏi quyền
    // thông báo, để các test đếm số lần hỏi vẫn đếm đúng.
    await c.restore(
      SampleData.appData(today: today ?? DateKey.today()),
      askPermission: false,
    );
  }
  await c.setLanguage('vi');
  return c;
}

/// Đưa hồ sơ đang mở về khung giờ cũ (BR-13): không có khung giờ theo trường,
/// giờ là `PeriodSlot.defaultsFor` của cấp học. Dùng cho test kiểm đường sửa
/// từng tiết hoặc tính tương thích ngược.
///
/// Từ bản 1.4, "khôi phục mặc định" của hồ sơ THCS, THPT trả về khung giờ mặc
/// định có truy bài (BR-25, mục 25.11), không còn là khung cũ, nên phải gỡ
/// khung giờ đó rồi đặt lại giờ cũ.
Future<void> useLegacyPeriods(AppController c) async {
  await c.resetProfileSettings();
  final p = c.activeProfile!;
  for (final s in p.bell.schedules) {
    await c.deleteBellSchedule(s.id);
  }
  await c.setPeriods(PeriodSlot.defaultsFor(p.level));
}

/// Như [useLegacyPeriods], dùng trong `testWidgets`: các lần ghi dữ liệu chạy
/// trong vùng thời gian giả, nên phải `pump` cho tới khi xong.
Future<void> useLegacyPeriodsIn(WidgetTester tester, AppController c) async {
  var finished = false;
  final done = useLegacyPeriods(c).whenComplete(() => finished = true);
  for (var i = 0; i < 200 && !finished; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  await done;
  await tester.pumpAndSettle();
}

/// Dựng một màn hình trong MaterialApp tiếng Việt.
Future<AppController> pumpScreen(
  WidgetTester tester,
  Widget Function(AppController) build, {
  Size size = const Size(375, 667),
  NotificationService? notifications,
  PhotoPicker? photoPicker,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // Dựng controller NGAY TRONG vùng của test, không qua `tester.runAsync`.
  // `AppController._commit` nối đuôi các lần ghi vào một Future tạo lúc dựng.
  // Nếu Future đó sinh ra ở vùng thời gian thật (runAsync), các lần ghi gọi từ
  // giao diện (vùng giả lập) không chạy tới khi `pump`, nên bảng Lưu không
  // đóng. Mọi thứ ở đây là bộ nhớ (prefs và kho ảnh) nên không cần IO thật.
  final c = await makeController(
    notifications: notifications,
    today: DateKey.today(),
    photoPicker: photoPicker,
  );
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

/// Bọc một widget trong MaterialApp tiếng Việt, cho test không cần controller.
Widget wrapApp(Widget home) => MaterialApp(
  theme: buildAppTheme(ThemeCatalog.byId(null), dark: false),
  locale: const Locale('vi'),
  localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

AppLocalizations l10nOf(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first));

bool sheetOpen() => find.byType(BottomSheet).evaluate().isNotEmpty;
