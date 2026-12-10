import 'package:flutter/foundation.dart';

import 'date_key.dart';
import 'enums.dart';
import 'ids.dart';

/// Cài đặt nhắc nhở của một hồ sơ (BR-07).
///
/// Bật/tắt được từng nhóm nhắc và đổi được thời gian nhắc trước.
@immutable
class ReminderSettings {
  const ReminderSettings({
    this.nextLesson = false,
    this.nextLessonMinutesBefore = 15,
    this.tomorrowSchedule = true,
    this.tomorrowAt = const MinuteOfDay(20 * 60),
    this.homeworkDue = true,
    this.homeworkDaysBefore = 1,
    this.homeworkAt = const MinuteOfDay(19 * 60),
    this.exams = true,
    this.examDaysBefore = 2,
    this.scheduleChanges = true,
  });

  /// Nhắc trước mỗi tiết học. Mặc định tắt vì rất nhiều thông báo.
  final bool nextLesson;
  final int nextLessonMinutesBefore;

  /// Nhắc lịch học của ngày hôm sau, vào buổi tối.
  final bool tomorrowSchedule;
  final MinuteOfDay tomorrowAt;

  /// Nhắc bài tập sắp đến hạn.
  final bool homeworkDue;
  final int homeworkDaysBefore;
  final MinuteOfDay homeworkAt;

  /// Nhắc lịch kiểm tra, thi.
  final bool exams;
  final int examDaysBefore;

  /// Nhắc khi có đổi tiết, nghỉ học hoặc học bù.
  final bool scheduleChanges;

  /// Không bật nhóm nhắc nào: app không cần xin quyền thông báo.
  bool get anyEnabled =>
      nextLesson ||
      tomorrowSchedule ||
      homeworkDue ||
      exams ||
      scheduleChanges;

  ReminderSettings copyWith({
    bool? nextLesson,
    int? nextLessonMinutesBefore,
    bool? tomorrowSchedule,
    MinuteOfDay? tomorrowAt,
    bool? homeworkDue,
    int? homeworkDaysBefore,
    MinuteOfDay? homeworkAt,
    bool? exams,
    int? examDaysBefore,
    bool? scheduleChanges,
  }) => ReminderSettings(
    nextLesson: nextLesson ?? this.nextLesson,
    nextLessonMinutesBefore:
        nextLessonMinutesBefore ?? this.nextLessonMinutesBefore,
    tomorrowSchedule: tomorrowSchedule ?? this.tomorrowSchedule,
    tomorrowAt: tomorrowAt ?? this.tomorrowAt,
    homeworkDue: homeworkDue ?? this.homeworkDue,
    homeworkDaysBefore: homeworkDaysBefore ?? this.homeworkDaysBefore,
    homeworkAt: homeworkAt ?? this.homeworkAt,
    exams: exams ?? this.exams,
    examDaysBefore: examDaysBefore ?? this.examDaysBefore,
    scheduleChanges: scheduleChanges ?? this.scheduleChanges,
  );

  Map<String, Object?> toJson() => {
    'nextLesson': nextLesson,
    'nextLessonBefore': nextLessonMinutesBefore,
    'tomorrow': tomorrowSchedule,
    'tomorrowAt': tomorrowAt.minutes,
    'homework': homeworkDue,
    'homeworkDays': homeworkDaysBefore,
    'homeworkAt': homeworkAt.minutes,
    'exams': exams,
    'examDays': examDaysBefore,
    'changes': scheduleChanges,
  };

  static ReminderSettings fromJson(Map<String, Object?> json) {
    const d = ReminderSettings();
    return ReminderSettings(
      nextLesson: asBool(json['nextLesson'], fallback: d.nextLesson),
      nextLessonMinutesBefore: asInt(
        json['nextLessonBefore'],
        fallback: d.nextLessonMinutesBefore,
        min: 0,
        max: 120,
      ),
      tomorrowSchedule: asBool(
        json['tomorrow'],
        fallback: d.tomorrowSchedule,
      ),
      tomorrowAt: MinuteOfDay.tryParse(json['tomorrowAt']) ?? d.tomorrowAt,
      homeworkDue: asBool(json['homework'], fallback: d.homeworkDue),
      homeworkDaysBefore: asInt(
        json['homeworkDays'],
        fallback: d.homeworkDaysBefore,
        min: 0,
        max: 14,
      ),
      homeworkAt: MinuteOfDay.tryParse(json['homeworkAt']) ?? d.homeworkAt,
      exams: asBool(json['exams'], fallback: d.exams),
      examDaysBefore: asInt(
        json['examDays'],
        fallback: d.examDaysBefore,
        min: 0,
        max: 30,
      ),
      scheduleChanges: asBool(json['changes'], fallback: d.scheduleChanges),
    );
  }
}

/// Cấu hình chu kỳ tuần của một hồ sơ (BR-15).
///
/// Mốc [cycleAnchor] là thứ Hai của một tuần được coi là tuần A. Mọi tuần khác
/// tính theo số tuần cách mốc đó, nên quy tắc luôn nhất quán (BRD 7.5).
@immutable
class WeekCycle {
  const WeekCycle({
    this.mode = WeekCycleMode.none,
    this.cycleAnchor,
  });

  final WeekCycleMode mode;
  final DateKey? cycleAnchor;

  /// Mốc của chế độ chẵn/lẻ: thứ Hai 29/12/2025, đầu tuần ISO 1 của năm 2026,
  /// là tuần A (tuần lẻ). Đổi mốc này sẽ đổi tuần A/B của mọi người dùng.
  static const DateKey _oddEvenAnchor = DateKey(2025, 12, 29);

  /// Tuần chứa [day] đang áp dụng mẫu lịch nào.
  WeekPattern patternOn(DateKey day, {int firstWeekday = DateTime.monday}) {
    switch (mode) {
      case WeekCycleMode.none:
        return WeekPattern.every;
      case WeekCycleMode.abWeeks:
        final anchor = cycleAnchor;
        if (anchor == null) return WeekPattern.every;
        final anchorWeek = anchor.startOfWeek(firstWeekday: firstWeekday);
        final thisWeek = day.startOfWeek(firstWeekday: firstWeekday);
        final weeks = thisWeek.daysSince(anchorWeek) ~/ 7;
        // Dùng phép lấy dư luôn cho ra số không âm, để tuần trước mốc cũng
        // tính đúng.
        final parity = ((weeks % 2) + 2) % 2;
        return parity == 0 ? WeekPattern.weekA : WeekPattern.weekB;
      case WeekCycleMode.oddEven:
        // Luân phiên liên tục từ mốc cố định, cùng cách tính với abWeeks. Không
        // dùng số tuần ISO: năm có tuần 53 sẽ ra hai tuần A liên tiếp.
        final anchorWeek = _oddEvenAnchor.startOfWeek(
          firstWeekday: firstWeekday,
        );
        final thisWeek = day.startOfWeek(firstWeekday: firstWeekday);
        final weeks = thisWeek.daysSince(anchorWeek) ~/ 7;
        final parity = ((weeks % 2) + 2) % 2;
        return parity == 0 ? WeekPattern.weekA : WeekPattern.weekB;
    }
  }

  WeekCycle copyWith({
    WeekCycleMode? mode,
    DateKey? cycleAnchor,
    bool clearAnchor = false,
  }) => WeekCycle(
    mode: mode ?? this.mode,
    cycleAnchor: clearAnchor ? null : (cycleAnchor ?? this.cycleAnchor),
  );

  Map<String, Object?> toJson() => {
    'mode': mode.name,
    if (cycleAnchor != null) 'anchor': cycleAnchor!.iso,
  };

  static WeekCycle fromJson(Map<String, Object?> json) => WeekCycle(
    mode: enumFromName(WeekCycleMode.values, json['mode'], WeekCycleMode.none),
    cycleAnchor: DateKey.tryParse(json['anchor']),
  );
}

/// Số thứ tự tuần theo ISO 8601: tuần bắt đầu từ thứ Hai, và tuần số 1 là tuần
/// chứa ngày thứ Năm đầu tiên của năm.
///
/// Tự tính thay vì dùng thư viện để kết quả không đổi theo locale của máy.
int isoWeekNumber(DateKey day) {
  final date = DateTime.utc(day.year, day.month, day.day);
  // Thứ Năm của tuần chứa ngày này quyết định tuần đó thuộc năm nào.
  final thursday = date.add(Duration(days: 4 - date.weekday));
  final firstJan = DateTime.utc(thursday.year, 1, 1);
  final days = thursday.difference(firstJan).inDays;
  return days ~/ 7 + 1;
}

/// Cài đặt riêng của một hồ sơ (BR-13).
@immutable
class ProfileSettings {
  const ProfileSettings({
    this.firstWeekday = DateTime.monday,
    this.showEveningPart = false,
    this.themeId = 'default',
    this.reminders = const ReminderSettings(),
    this.weekCycle = const WeekCycle(),
  });

  /// Ngày đầu tuần: 1 = thứ Hai, 7 = Chủ nhật.
  final int firstWeekday;

  /// Có hiện buổi tối trên lịch hay không. Phần lớn trường không học buổi tối.
  final bool showEveningPart;

  /// Theme đang dùng của hồ sơ này (BR-20: lưu theo từng hồ sơ).
  final String themeId;

  final ReminderSettings reminders;
  final WeekCycle weekCycle;

  ProfileSettings copyWith({
    int? firstWeekday,
    bool? showEveningPart,
    String? themeId,
    ReminderSettings? reminders,
    WeekCycle? weekCycle,
  }) => ProfileSettings(
    firstWeekday: firstWeekday ?? this.firstWeekday,
    showEveningPart: showEveningPart ?? this.showEveningPart,
    themeId: themeId ?? this.themeId,
    reminders: reminders ?? this.reminders,
    weekCycle: weekCycle ?? this.weekCycle,
  );

  Map<String, Object?> toJson() => {
    'firstWeekday': firstWeekday,
    'evening': showEveningPart,
    'theme': themeId,
    'reminders': reminders.toJson(),
    'weekCycle': weekCycle.toJson(),
  };

  /// Ngày đầu tuần ngoài 1..7 thì dùng mặc định thứ Hai. Không kẹp: 99 mà kẹp
  /// thành 7 thì tuần bắt đầu từ Chủ nhật, tức là tự bịa dữ liệu.
  static int _firstWeekdayFrom(Object? value) {
    final v = asInt(value, fallback: DateTime.monday);
    return (v < DateTime.monday || v > DateTime.sunday) ? DateTime.monday : v;
  }

  static ProfileSettings fromJson(Map<String, Object?> json) {
    final remindersRaw = json['reminders'];
    final cycleRaw = json['weekCycle'];
    return ProfileSettings(
      firstWeekday: _firstWeekdayFrom(json['firstWeekday']),
      showEveningPart: asBool(json['evening']),
      themeId: asString(json['theme'], fallback: 'default'),
      reminders: remindersRaw is Map
          ? ReminderSettings.fromJson(remindersRaw.cast<String, Object?>())
          : const ReminderSettings(),
      weekCycle: cycleRaw is Map
          ? WeekCycle.fromJson(cycleRaw.cast<String, Object?>())
          : const WeekCycle(),
    );
  }
}

/// Cài đặt của cả ứng dụng, không thuộc hồ sơ nào (BR-13).
@immutable
class AppSettings {
  const AppSettings({
    this.languageCode,
    this.activeProfileId,
    this.seenWelcome = false,
    this.customReminderSound = true,
  });

  /// Mã ngôn ngữ đang chọn: `vi`, `en`, hoặc null nghĩa là theo ngôn ngữ máy.
  final String? languageCode;

  /// Hồ sơ đang mở.
  final String? activeProfileId;

  /// Đã qua màn hình chào mừng chưa.
  final bool seenWelcome;

  /// Lời nhắc kêu âm vui nhộn của iHuou (true) hay âm mặc định của iPhone
  /// (false). Cài đặt của cả máy vì 60 chỗ nhắc dùng chung mọi hồ sơ. Dữ liệu
  /// cũ không có khóa này thì là true.
  final bool customReminderSound;

  AppSettings copyWith({
    String? languageCode,
    String? activeProfileId,
    bool? seenWelcome,
    bool? customReminderSound,
    bool clearLanguage = false,
    bool clearActiveProfile = false,
  }) => AppSettings(
    languageCode: clearLanguage ? null : (languageCode ?? this.languageCode),
    activeProfileId: clearActiveProfile
        ? null
        : (activeProfileId ?? this.activeProfileId),
    seenWelcome: seenWelcome ?? this.seenWelcome,
    customReminderSound: customReminderSound ?? this.customReminderSound,
  );

  Map<String, Object?> toJson() => {
    if (languageCode != null) 'lang': languageCode,
    if (activeProfileId != null) 'active': activeProfileId,
    'seenWelcome': seenWelcome,
    // Chỉ ghi khi người dùng tắt, để dữ liệu của người chưa đụng tới không đổi.
    if (!customReminderSound) 'customSound': false,
  };

  static AppSettings fromJson(Map<String, Object?> json) {
    final lang = asStringOrNull(json['lang']);
    return AppSettings(
      // Chỉ nhận ngôn ngữ app thật sự hỗ trợ, tránh kẹt ở ngôn ngữ lạ.
      languageCode: (lang == 'vi' || lang == 'en') ? lang : null,
      activeProfileId: asStringOrNull(json['active']),
      seenWelcome: asBool(json['seenWelcome']),
      customReminderSound: asBool(json['customSound'], fallback: true),
    );
  }
}
