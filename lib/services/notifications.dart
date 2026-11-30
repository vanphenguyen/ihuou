import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart' show Fmt;
import '../logic/reminder_plan.dart';
import '../models/date_key.dart' show MinuteOfDay;
import '../models/profile.dart';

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

NotificationText reminderText(AppLocalizations l10n, PlannedReminder r) {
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
      return NotificationText(
        l10n.notifTomorrowTitle,
        l10n.notifTomorrowBody(
          r.lessonCount ?? 0,
          _time(l10n, r.startTime),
        ),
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

  /// Nạp dữ liệu múi giờ và khai báo với hệ thống. Gọi một lần lúc mở app.
  Future<void> init() async {
    if (!enabled || _ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        const InitializationSettings(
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
    } catch (_) {
      // Không có nền tảng (web, test): coi như không có nhắc nhở.
    }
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

  /// Xóa mọi lời nhắc đang đặt rồi đặt lại theo hồ sơ hiện tại.
  ///
  /// [languageCode] là ngôn ngữ đã chọn trong Cài đặt (`vi`, `en`, hoặc null
  /// nghĩa là theo máy). Phải truyền vào vì thông báo được xếp sẵn từ trước;
  /// lúc nó nổ thì không còn `BuildContext` nào để đọc ngôn ngữ.
  Future<void> reschedule(
    StudentProfile? profile, {
    String? languageCode,
    DateTime? now,
  }) async {
    if (!enabled) return;
    await init();
    if (!_ready) return;

    try {
      await _plugin.cancelAll();
      if (profile == null) return;
      if (!profile.settings.reminders.anyEnabled) return;

      final l10n = lookupAppLocalizations(resolveLocale(languageCode));
      final plan = const ReminderPlanner().plan(
        profile,
        now: now ?? DateTime.now(),
      );

      for (final r in plan) {
        final text = reminderText(l10n, r);
        await _plugin.zonedSchedule(
          r.id,
          text.title,
          text.body,
          _instant(r.when),
          const NotificationDetails(
            iOS: DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          // absoluteTime: thông báo nổ đúng mốc thời gian đã tính, kể cả khi
          // máy đổi múi giờ sau lúc đặt.
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (_) {
      // Không đặt được lời nhắc thì app vẫn phải chạy bình thường.
    }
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
  /// Dùng [tz.UTC] thay vì tra tên múi giờ của máy: đi kèm
  /// `absoluteTime` ở trên thì cùng một mốc, nên không cần thêm gói chỉ để
  /// đọc tên múi giờ.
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
