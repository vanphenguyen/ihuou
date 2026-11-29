import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../logic/day_schedule.dart';
import '../models/date_key.dart';
import '../models/profile.dart';

/// Dữ liệu gọn cho widget ngoài màn hình chính (BR-08).
///
/// Widget chỉ cần vài dòng chữ, nên app ghi sẵn phần đã tính thay vì để widget
/// tự đọc toàn bộ dữ liệu. Nhờ vậy widget vẽ rất nhanh và không cần biết luật
/// tính lịch.
@immutable
class WidgetPayload {
  const WidgetPayload({
    required this.dateLabel,
    required this.lessons,
    required this.nextLessonTitle,
    required this.nextLessonTime,
    required this.tomorrowSummary,
    required this.dayOff,
  });

  /// Ngày đang hiện, dạng `YYYY-MM-DD` để phía Swift tự định dạng.
  final String dateLabel;

  /// Các tiết trong ngày: `tiết|giờ|môn|phòng`.
  final List<String> lessons;

  final String nextLessonTitle;
  final String nextLessonTime;

  /// Mô tả ngắn lịch ngày mai.
  final String tomorrowSummary;

  final bool dayOff;

  Map<String, Object?> toJson() => {
    'date': dateLabel,
    'lessons': lessons,
    'nextTitle': nextLessonTitle,
    'nextTime': nextLessonTime,
    'tomorrow': tomorrowSummary,
    'dayOff': dayOff,
  };
}

/// Gửi dữ liệu lịch sang widget của iOS.
///
/// CẦN CẤU HÌNH TRONG XCODE: widget và app phải dùng chung một App Group
/// (`group.com.phenv.ihuou`), nếu không widget không đọc được gì. Các bước ghi
/// ở `docs/IOS_WIDGET.md`.
///
/// Trên web và trong test, gói `home_widget` không có nền tảng để gọi, nên mọi
/// lỗi đều được bỏ qua: widget không chạy được thì app vẫn phải chạy bình
/// thường.
class WidgetBridge {
  const WidgetBridge({this.enabled = true});

  /// Tắt khi chạy test hoặc trên web.
  final bool enabled;

  /// Tên App Group, phải khớp với cấu hình trong Xcode.
  static const String appGroupId = 'group.com.phenv.ihuou';

  /// Tên widget khai báo ở phía Swift.
  static const String iosWidgetName = 'IHuouWidget';

  /// Khóa duy nhất mà widget đọc.
  static const String dataKey = 'ihuou_widget_payload';

  /// Tính dữ liệu widget từ hồ sơ đang mở.
  ///
  /// Hàm thuần, không gọi hệ thống, nên test được đầy đủ.
  static WidgetPayload buildPayload(
    StudentProfile profile, {
    required DateTime now,
  }) {
    final engine = ScheduleEngine(profile);
    final today = DateKey.fromDateTime(now);
    final day = engine.resolve(today);
    final minutesNow = now.hour * 60 + now.minute;

    final lessons = <String>[];
    for (final l in day.teachingLessons) {
      final slot = l.slot;
      lessons.add(
        [
          l.periodIndex.toString(),
          slot == null ? '' : '${slot.start}-${slot.end}',
          l.subject?.name ?? '',
          l.room ?? '',
        ].join('|'),
      );
    }

    // Tiết tiếp theo: tiết còn học đầu tiên chưa bắt đầu.
    var nextTitle = '';
    var nextTime = '';
    for (final l in day.teachingLessons) {
      final start = l.slot?.start;
      if (start == null) continue;
      if (start.minutes >= minutesNow) {
        nextTitle = l.subject?.name ?? '';
        nextTime = start.toString();
        break;
      }
    }

    // Ngày mai: chỉ cần số tiết và tiết đầu, đủ để xem nhanh.
    final tomorrow = engine.resolve(today.addDays(1));
    final firstTomorrow = tomorrow.firstLesson;
    final tomorrowSummary = tomorrow.isEmpty
        ? ''
        : [
            tomorrow.teachingLessons.length.toString(),
            firstTomorrow?.slot?.start.toString() ?? '',
            firstTomorrow?.subject?.name ?? '',
          ].join('|');

    return WidgetPayload(
      dateLabel: today.iso,
      lessons: lessons,
      nextLessonTitle: nextTitle,
      nextLessonTime: nextTime,
      tomorrowSummary: tomorrowSummary,
      dayOff: day.dayOff,
    );
  }

  /// Ghi dữ liệu rồi yêu cầu iOS vẽ lại widget.
  ///
  /// Gọi sau mỗi lần dữ liệu lịch đổi, và mỗi lần mở app.
  Future<void> push(StudentProfile? profile, {DateTime? now}) async {
    if (!enabled) return;
    try {
      if (profile == null) {
        await HomeWidget.saveWidgetData<String>(dataKey, null);
      } else {
        final payload = buildPayload(profile, now: now ?? DateTime.now());
        await HomeWidget.saveWidgetData<String>(
          dataKey,
          jsonEncode(payload.toJson()),
        );
      }
      await HomeWidget.updateWidget(iOSName: iosWidgetName);
    } catch (_) {
      // Không có widget, chưa cấu hình App Group, hoặc đang chạy trên web:
      // bỏ qua. Widget là tiện ích thêm, không được làm app lỗi.
    }
  }

  /// Khai báo App Group. Gọi một lần lúc mở app, trước [push].
  Future<void> init() async {
    if (!enabled) return;
    try {
      await HomeWidget.setAppGroupId(appGroupId);
    } catch (_) {
      // Bỏ qua: xem ghi chú ở [push].
    }
  }
}
