import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart' show Fmt;
import '../logic/reminder_plan.dart';
import '../models/date_key.dart' show MinuteOfDay;
import '../models/profile.dart';
import 'reminder_sound.dart';

/// Chữ hiển thị của một thông báo, đã dịch sẵn.
@immutable
class NotificationText {
  const NotificationText(this.title, this.body);
  final String title;
  final String body;
}

/// Sinh câu chữ cho từng lời nhắc.
///
/// Tách khỏi phần gửi thông báo để test được mà không cần máy thật. BRD 8.6
/// buộc mọi chữ hiện ra đều phải dịch, kể cả chữ trong thông báo.
/// Giờ trong thông báo ghi giống trong app: "7:00" (vi) hoặc "7:00 AM" (en).
String _time(AppLocalizations l10n, MinuteOfDay? m) =>
    m == null ? '' : Fmt(l10n.localeName).time(m);

/// Chữ của một lời nhắc. Máy có từ hai hồ sơ thì tiêu đề mang tên hồ sơ
/// ("Hương: Sắp tới tiết Toán") để biết là của em nào.
NotificationText reminderText(AppLocalizations l10n, PlannedReminder r) {
  final base = _baseReminderText(l10n, r);
  final name = r.profileName?.trim();
  if (name == null || name.isEmpty) return base;
  return NotificationText(
    l10n.notifTitleForProfile(name, base.title),
    base.body,
  );
}

NotificationText _baseReminderText(AppLocalizations l10n, PlannedReminder r) {
  final subject = r.subjectName ?? '';
  switch (r.kind) {
    case ReminderKind.lesson:
      return NotificationText(
        l10n.notifLessonTitle(subject),
        l10n.notifLessonBody(
          r.periodIndex ?? 0,
          _time(l10n, r.startTime),
        ),
      );
    case ReminderKind.tomorrow:
      final count = r.lessonCount ?? 0;
      return NotificationText(
        l10n.notifTomorrowTitle,
        // Tiết đầu thiếu giờ bắt đầu (tiết chưa có khung giờ): không được ghi
        // "bắt đầu lúc ." với giờ rỗng. Dùng câu chỉ nêu số tiết, lấy từ khóa
        // dịch sẵn có nên không cần thêm chuỗi mới vào .arb.
        r.startTime == null
            ? l10n.homeLessonsOnDay(count)
            : l10n.notifTomorrowBody(count, _time(l10n, r.startTime)),
      );
    case ReminderKind.homework:
      return NotificationText(
        l10n.notifHomeworkTitle,
        // Tên bài tập do người dùng nhập, không dịch.
        l10n.notifHomeworkBody(subject, r.title ?? ''),
      );
    case ReminderKind.exam:
      return NotificationText(
        l10n.notifExamTitle(subject),
        // Nội dung ôn do người dùng nhập; không có thì dùng câu chung.
        (r.title == null || r.title!.trim().isEmpty)
            ? l10n.notifExamBody
            : r.title!,
      );
    case ReminderKind.change:
      return NotificationText(l10n.notifChangeTitle, l10n.notifChangeBody);
  }
}

/// Kết quả nút "Gửi thông báo thử".
enum TestNotificationResult {
  /// Đã gửi một thông báo ngay và hẹn một thông báo sau 1 phút.
  sent,

  /// iPhone chưa cho phép thông báo.
  denied,

  /// Máy này không gửi được thông báo (web, test, máy không phải iPhone).
  unavailable,
}

/// Lần đặt thông báo gần nhất bị lỗi (A3).
///
/// App không được crash vì thông báo, nên lỗi được bắt lại. Nhưng bắt rồi bỏ
/// im lặng thì lần sau trên máy thật không biết vì sao nhắc không tới. Lớp này
/// giữ lại lỗi để màn Nhắc nhở hiện một dòng nhỏ. Chỉ chứa số lượng và thông
/// điệp lỗi của hệ điều hành, không chứa tên hay nội dung của học sinh.
@immutable
class ReminderIssue {
  const ReminderIssue({
    required this.failed,
    required this.total,
    required this.message,
  });

  /// Số lời nhắc không đặt được.
  final int failed;

  /// Số lời nhắc đã cố đặt.
  final int total;

  /// Thông điệp lỗi, đã cắt ngắn.
  final String message;

  /// Cắt thông điệp lỗi cho vừa một dòng nhỏ.
  static String shorten(Object error) {
    final text = error.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.length <= 160 ? text : '${text.substring(0, 157)}...';
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderIssue &&
      other.failed == failed &&
      other.total == total &&
      other.message == message;

  @override
  int get hashCode => Object.hash(failed, total, message);
}

/// Đặt lời nhắc trên máy (BR-07).
///
/// Lời nhắc tạo và hiện **ngay trên máy**, không gửi gì ra Internet, đúng
/// hướng local-first của BRD (DEC-03, DEC-04).
///
/// Cách làm: mỗi lần dữ liệu lịch đổi thì **xóa hết rồi đặt lại**. Nghe như
/// tốn công, nhưng đây là cách duy nhất chắc chắn đúng: sửa một tiết có thể
/// làm đổi hàng chục lời nhắc, dò từng cái để sửa rất dễ sai.
class NotificationService {
  NotificationService({this.enabled = true});

  /// Tắt khi chạy test hoặc trên web.
  final bool enabled;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  /// File âm vui nhộn đã nằm trong `Library/Sounds` chưa. Chưa thì dùng âm
  /// mặc định của iPhone, lời nhắc vẫn tới.
  bool _soundInstalled = false;

  /// Người dùng chọn âm của iHuou (true) hay âm mặc định của iPhone (false).
  /// [AppController] gán trước mỗi lần đặt nhắc. Dùng thuộc tính thay vì thêm
  /// tham số vào [reschedule] để không đổi chữ ký mà các lớp giả trong test
  /// đang override.
  bool useCustomSound = true;

  /// Tên file âm sẽ gắn vào thông báo, hoặc null nếu dùng âm mặc định.
  @visibleForTesting
  String? get soundFileName =>
      (useCustomSound && _soundInstalled) ? ReminderSound.fileName : null;

  ReminderIssue? _issue;

  /// Lỗi của lần đặt lời nhắc gần nhất, hoặc null nếu lần đó trót lọt.
  ReminderIssue? get lastIssue => _issue;

  /// Nạp dữ liệu múi giờ và khai báo với hệ thống. Gọi một lần lúc mở app.
  Future<void> init() async {
    if (!enabled || _ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          iOS: DarwinInitializationSettings(
            // Chưa xin quyền ở đây. Màn hình Nhắc nhở xin quyền khi người dùng
            // thật sự bật một loại nhắc, như vậy hộp thoại của iOS mới xuất
            // hiện đúng lúc người dùng hiểu vì sao cần.
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
      // Chép âm sang Library/Sounds. Lỗi thì chỉ mất âm riêng, không mất nhắc.
      _soundInstalled = await ReminderSound.install();
    } catch (e) {
      // Không có nền tảng (web, test): coi như không có nhắc nhở, và đó là
      // chuyện bình thường nên không ghi là lỗi. Mọi lỗi khác (iPhone thật mà
      // khai báo thất bại) thì ghi lại để màn Nhắc nhở hiện ra.
      if (e is! MissingPluginException) {
        _issue = ReminderIssue(
          failed: 0,
          total: 0,
          message: ReminderIssue.shorten(e),
        );
      }
    }
  }

  /// Đọc trạng thái quyền thông báo, KHÔNG hiện hộp thoại xin quyền (A2).
  ///
  /// Trả về true nếu iPhone đang cho hiện thông báo, false nếu chưa được cho
  /// phép, null nếu máy này không hỏi được (web, test, không phải iPhone).
  ///
  /// iOS gộp "đã từ chối" và "chưa từng hỏi" thành một kết quả: cả hai đều là
  /// "chưa được cho phép", nên ở đây cũng không tách được. Màn Nhắc nhở báo
  /// cảnh cho cả hai, đúng ý: đang bật nhắc mà iPhone chưa cho thì nhắc không
  /// tới.
  Future<bool?> checkPermission() async {
    if (!enabled) return null;
    await init();
    if (!_ready) return null;
    try {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios == null) return null;
      return permissionFromOptions(await ios.checkPermissions());
    } catch (_) {
      return null;
    }
  }

  /// Đổi kết quả đọc quyền của iOS thành true / false / null.
  ///
  ///  - đã cho phép (kể cả cho phép tạm thời): true;
  ///  - đã từ chối HOẶC chưa từng hỏi: false. iOS không phân biệt hai trường
  ///    hợp này ở đây, và cả hai đều nghĩa là nhắc sẽ không tới;
  ///  - không đọc được (null): null.
  ///
  /// Tách ra để test được mà không cần máy thật.
  @visibleForTesting
  static bool? permissionFromOptions(NotificationsEnabledOptions? options) {
    if (options == null) return null;
    return options.isEnabled || options.isProvisionalEnabled;
  }

  /// Xin quyền hiện thông báo. Trả về true nếu người dùng đồng ý.
  Future<bool> requestPermission() async {
    if (!enabled) return false;
    await init();
    try {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final granted = await ios?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Xin quyền, nhưng phân biệt được "không có nền tảng" với "bị từ chối".
  ///
  /// Trả về null khi không hỏi được (web, test, máy không phải iPhone), để
  /// màn hình không báo nhầm "bạn đã tắt thông báo". Trên iOS, nếu người dùng
  /// đã trả lời từ trước thì hệ thống không hỏi lại mà chỉ trả kết quả cũ.
  Future<bool?> requestPermissionStatus() async {
    if (!enabled) return null;
    await init();
    if (!_ready) return null;
    try {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios == null) return null;
      return await ios.requestPermissions(alert: true, badge: true, sound: true);
    } catch (_) {
      return null;
    }
  }

  /// Xóa mọi lời nhắc đang đặt rồi đặt lại theo mọi hồ sơ trên máy.
  ///
  /// [languageCode] là ngôn ngữ đã chọn trong Cài đặt (`vi`, `en`, hoặc null
  /// nghĩa là theo máy). Phải truyền vào vì thông báo được xếp sẵn từ trước;
  /// lúc nó nổ thì không còn `BuildContext` nào để đọc ngôn ngữ.
  Future<void> reschedule(
    List<StudentProfile> profiles, {
    String? languageCode,
    DateTime? now,
  }) async {
    if (!enabled) return;
    await init();
    if (!_ready) return;

    try {
      // Chỉ hủy lời nhắc CHƯA nổ. `cancelAll` còn xóa cả thông báo đã hiện mà
      // người dùng chưa đọc, và nó xảy ra mỗi lần dữ liệu đổi (ví dụ tích một
      // bài tập). Hàm này có từ bản 23 của gói thông báo.
      await _plugin.cancelAllPendingNotifications();
      if (profiles.isEmpty) return;

      final l10n = lookupAppLocalizations(resolveLocale(languageCode));
      // Đọc giờ qua `clock` để test cố định được thời điểm (withClock). Lời
      // nhắc của MỌI hồ sơ: phụ huynh hay tạo hồ sơ cho nhiều con trên một máy.
      final plan = const ReminderPlanner().planAll(
        profiles,
        now: now ?? clock.now(),
      );

      Object? firstError;
      final failed = await scheduleEach(plan, (r) {
        final text = reminderText(l10n, r);
        return _scheduleAt(r.id, text.title, text.body, r.when);
      }, onError: (e) => firstError ??= e);
      if (failed > 0) {
        debugPrint('Không đặt được $failed/${plan.length} lời nhắc.');
        _issue = ReminderIssue(
          failed: failed,
          total: plan.length,
          message: ReminderIssue.shorten(firstError ?? 'unknown'),
        );
      } else {
        _issue = null;
      }
    } catch (e) {
      // Không đặt được lời nhắc thì app vẫn phải chạy bình thường, nhưng phải
      // ghi lại để lần sau trên máy thật còn biết nguyên nhân.
      _issue = ReminderIssue(
        failed: 0,
        total: 0,
        message: ReminderIssue.shorten(e),
      );
    }
  }

  /// Cách hiện thông báo trên iPhone: có chữ, có tiếng, có số trên biểu tượng.
  /// Tiếng là âm vui nhộn của iHuou nếu đã cài được và người dùng chọn; không
  /// thì là âm mặc định của iPhone (`sound` null).
  NotificationDetails get _details => NotificationDetails(
    iOS: DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      sound: soundFileName,
    ),
  );

  /// Mã số của hai thông báo thử, nằm xa dải mã của lời nhắc thật (1..60) để
  /// không đè lên nhau.
  static const int _testNowId = 900001;
  static const int _testLaterId = 900002;

  /// Đặt MỘT thông báo hẹn giờ. Lời nhắc thật và thông báo thử đều đi qua đây,
  /// nên thử được cái này là thử được cái kia.
  Future<void> _scheduleAt(int id, String title, String body, DateTime when) {
    // Mốc giờ truyền theo UTC: thông báo nổ đúng mốc thời gian đã tính, kể cả
    // khi máy đổi múi giờ sau lúc đặt (xem [_instant]).
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _instant(when),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Gửi một thông báo hiện ngay và một thông báo hẹn sau 1 phút (nút "Gửi
  /// thông báo thử" ở màn Nhắc nhở).
  ///
  /// Có nút này vì nhắc thông báo chỉ kiểm được trên iPhone thật, mà người
  /// dùng không thể chờ tới tối mới biết lời nhắc có chạy hay không. Hai thông
  /// báo thử:
  ///  - "hiện ngay" cho biết app gửi được thông báo và quyền đã bật;
  ///  - "hẹn sau 1 phút" đi đúng đường đặt giờ của lời nhắc thật, nên thấy nó
  ///    nghĩa là lời nhắc xếp giờ cũng chạy.
  Future<TestNotificationResult> sendTest({String? languageCode}) async {
    if (!enabled) return TestNotificationResult.unavailable;
    await init();
    if (!_ready) return TestNotificationResult.unavailable;
    try {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      if (ios == null) return TestNotificationResult.unavailable;
      final granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      if (granted != true) return TestNotificationResult.denied;

      final l10n = lookupAppLocalizations(resolveLocale(languageCode));
      await _plugin.show(
        id: _testNowId,
        title: l10n.notifTestTitle,
        body: l10n.notifTestNow,
        notificationDetails: _details,
      );
      await _scheduleAt(
        _testLaterId,
        l10n.notifTestTitle,
        l10n.notifTestLater,
        clock.now().add(const Duration(minutes: 1)),
      );
      _issue = null;
      return TestNotificationResult.sent;
    } catch (e) {
      // Gửi thử lỗi là thông tin quan trọng nhất khi tìm nguyên nhân trên máy
      // thật: giữ lại để màn Nhắc nhở hiện ra.
      _issue = ReminderIssue(
        failed: 1,
        total: 1,
        message: ReminderIssue.shorten(e),
      );
      return TestNotificationResult.unavailable;
    }
  }

  /// Đặt lần lượt từng lời nhắc bằng [schedule]. Một lời nhắc lỗi không được
  /// làm dừng cả vòng: đếm lỗi rồi đặt tiếp các lời nhắc sau. Trả về số lời
  /// nhắc bị lỗi.
  ///
  /// Tách khỏi plugin để test được mà không cần máy thật.
  ///
  /// [onError] nhận từng lỗi, để chỗ gọi giữ lại thông điệp lỗi đầu tiên.
  @visibleForTesting
  static Future<int> scheduleEach(
    List<PlannedReminder> plan,
    Future<void> Function(PlannedReminder) schedule, {
    void Function(Object error)? onError,
  }) async {
    var failed = 0;
    for (final r in plan) {
      try {
        await schedule(r);
      } catch (e) {
        failed++;
        onError?.call(e);
      }
    }
    return failed;
  }

  /// Hủy toàn bộ lời nhắc, dùng khi người dùng tắt hết nhắc nhở.
  Future<void> cancelAll() async {
    if (!enabled) return;
    await init();
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Bỏ qua.
    }
  }

  /// Đổi giờ máy sang mốc thời gian tuyệt đối cho plugin.
  ///
  /// Dùng [tz.UTC] thay vì tra tên múi giờ của máy. Plugin gửi sang iOS cả
  /// giờ lẫn tên múi giờ, và iOS đặt thông báo đúng tại mốc đó. Cùng một mốc
  /// thời gian dù tính theo múi giờ nào, nên không cần thêm gói chỉ để đọc tên
  /// múi giờ của máy (MemoMate dùng `flutter_timezone` cho việc này; mốc nổ
  /// thông báo vẫn như nhau).
  static tz.TZDateTime _instant(DateTime when) =>
      tz.TZDateTime.from(when, tz.UTC);
}

/// Chọn ngôn ngữ cho thông báo.
///
/// [languageCode] null nghĩa là người dùng để "theo máy"; khi đó lấy ngôn ngữ
/// hệ thống, và chỉ nhận hai thứ tiếng app có, còn lại về tiếng Việt.
Locale resolveLocale(String? languageCode) {
  if (languageCode == 'vi' || languageCode == 'en') return Locale(languageCode!);
  final system = PlatformDispatcher.instance.locale.languageCode;
  return Locale(system == 'en' ? 'en' : 'vi');
}
