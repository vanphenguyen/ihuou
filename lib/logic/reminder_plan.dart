import '../models/date_key.dart';
import '../models/profile.dart';
import '../models/tasks.dart';
import 'day_schedule.dart';

/// Loại lời nhắc, để chỗ gọi chọn câu chữ đã dịch.
enum ReminderKind {
  /// Sắp tới một tiết học.
  lesson,

  /// Lịch học của ngày hôm sau.
  tomorrow,

  /// Bài tập sắp đến hạn.
  homework,

  /// Bài kiểm tra sắp tới.
  exam,

  /// Lịch có thay đổi: nghỉ, đổi tiết, học bù.
  change,
}

/// Một lời nhắc đã được xếp giờ.
///
/// Phần này **không** viết chữ hiển thị: chỗ gọi lấy câu đã dịch theo [kind] và
/// các trường dữ liệu kèm theo (BRD 8.6 yêu cầu nội dung nhắc cũng phải dịch).
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.when,
    this.subjectName,
    this.title,
    this.periodIndex,
    this.startTime,
    this.lessonCount,
    this.profileName,
  });

  /// Mã số của thông báo trên iOS. Phải khác nhau giữa các lời nhắc.
  final int id;

  final ReminderKind kind;

  /// Thời điểm hiện thông báo, theo giờ máy.
  final DateTime when;

  /// Tên môn, nếu lời nhắc gắn với một môn.
  final String? subjectName;

  /// Nội dung do người dùng nhập (tên bài tập, nội dung ôn). Không dịch.
  final String? title;

  final int? periodIndex;

  /// Giờ bắt đầu của tiết, hoặc giờ vào học của ngày mai.
  ///
  /// Không suy ra được từ [when]: [when] đã bị trừ đi số phút nhắc trước.
  final MinuteOfDay? startTime;

  /// Số tiết của ngày mai, dùng cho lời nhắc [ReminderKind.tomorrow].
  final int? lessonCount;

  /// Tên hồ sơ, chỉ có khi máy có từ hai hồ sơ trở lên (phụ huynh nhiều con),
  /// để thông báo nói rõ là của em nào. Do người dùng nhập nên không dịch.
  final String? profileName;
}

/// Lên danh sách lời nhắc cho những ngày tới (BR-07).
///
/// VÌ SAO CÓ GIỚI HẠN: iPhone chỉ giữ 64 thông báo đã xếp giờ cho mỗi app. Quá
/// số đó thì iOS **bỏ bớt** mà không báo, nên phải tự chọn cái nào quan trọng.
/// Kế hoạch giữ ở [maxSlots] và ưu tiên theo thứ tự: lịch thay đổi, kiểm tra,
/// bài tập, lịch ngày mai, rồi mới tới từng tiết học.
///
/// Hàm này thuần tính toán, không gọi hệ thống, nên test được trọn vẹn.
class ReminderPlanner {
  const ReminderPlanner({this.maxSlots = 60, this.horizonDays = 14});

  /// Số thông báo nhiều nhất được xếp. Để dưới 64 cho chắc.
  final int maxSlots;

  /// Chỉ xếp lời nhắc trong bao nhiêu ngày tới.
  final int horizonDays;

  /// Lời nhắc của MỘT hồ sơ. Giống [planAll] với danh sách một hồ sơ.
  List<PlannedReminder> plan(
    StudentProfile profile, {
    required DateTime now,
  }) => planAll([profile], now: now);

  /// Lời nhắc của MỌI hồ sơ trên máy (BR-07).
  ///
  /// Phụ huynh hay tạo hồ sơ cho nhiều con trên cùng một máy, nên lời nhắc phải
  /// gửi cho tất cả, không chỉ hồ sơ đang mở. Mỗi hồ sơ dùng cài đặt nhắc của
  /// chính nó (hồ sơ tắt hết nhắc thì không có lời nhắc nào). Giới hạn
  /// [maxSlots] và thứ tự ưu tiên áp dụng chung cho cả máy, vì iPhone chỉ giữ 64
  /// thông báo cho cả app. Khi có từ hai hồ sơ, mỗi lời nhắc mang tên hồ sơ
  /// ([PlannedReminder.profileName]) để biết là của em nào.
  List<PlannedReminder> planAll(
    List<StudentProfile> profiles, {
    required DateTime now,
  }) {
    var seq = 0;
    int nextId() => ++seq;
    final several = profiles.length > 1;

    final buckets = _Buckets();
    for (final profile in profiles) {
      _collect(
        profile,
        now,
        nextId,
        several ? profile.displayName : null,
        buckets,
      );
    }

    // Sắp mỗi nhóm theo thời gian, rồi lấy lần lượt theo thứ tự ưu tiên.
    for (final group in buckets.byPriority) {
      group.sort((a, b) => a.when.compareTo(b.when));
    }
    final out = <PlannedReminder>[];
    for (final group in buckets.byPriority) {
      for (final item in group) {
        if (out.length >= maxSlots) break;
        out.add(item);
      }
    }
    out.sort((a, b) => a.when.compareTo(b.when));
    return out;
  }

  /// Gom lời nhắc của một hồ sơ vào các nhóm ưu tiên.
  void _collect(
    StudentProfile profile,
    DateTime now,
    int Function() nextId,
    String? profileName,
    _Buckets buckets,
  ) {
    final r = profile.settings.reminders;
    if (!r.anyEnabled) return;

    final engine = ScheduleEngine(profile);
    final today = DateKey.fromDateTime(now);

    // Gom theo từng nhóm ưu tiên rồi mới cắt theo chỗ còn lại.
    final changes = buckets.changes;
    final exams = buckets.exams;
    final homework = buckets.homework;
    final tomorrow = buckets.tomorrow;
    final lessons = buckets.lessons;

    for (var i = 0; i < horizonDays; i++) {
      final day = today.addDays(i);
      final resolved = engine.resolve(day);

      // Lịch thay đổi: nhắc vào tối hôm trước, vì biết sớm mới sắp xếp được.
      if (r.scheduleChanges && resolved.hasChanges) {
        final at = _at(day.addDays(-1), r.tomorrowAt);
        if (at.isAfter(now)) {
          changes.add(
            PlannedReminder(
              id: nextId(),
              kind: ReminderKind.change,
              profileName: profileName,
              when: at,
            ),
          );
        }
      }

      // Lịch ngày mai: nhắc tối hôm trước, chỉ khi ngày đó có tiết.
      if (r.tomorrowSchedule && !resolved.isEmpty) {
        final at = _at(day.addDays(-1), r.tomorrowAt);
        if (at.isAfter(now)) {
          final first = resolved.firstLesson;
          tomorrow.add(
            PlannedReminder(
              id: nextId(),
              kind: ReminderKind.tomorrow,
              profileName: profileName,
              when: at,
              lessonCount: resolved.teachingLessons.length,
              startTime: first?.start,
            ),
          );
        }
      }

      // Từng tiết học: chỉ những tiết còn học.
      if (r.nextLesson) {
        for (final lesson in resolved.teachingLessons) {
          final start = lesson.start;
          if (start == null) continue;
          final at = _at(
            day,
            MinuteOfDay(start.minutes),
          ).subtract(Duration(minutes: r.nextLessonMinutesBefore));
          if (!at.isAfter(now)) continue;
          lessons.add(
            PlannedReminder(
              id: nextId(),
              kind: ReminderKind.lesson,
              profileName: profileName,
              when: at,
              subjectName: lesson.subject?.name,
              periodIndex: lesson.periodIndex,
              startTime: start,
            ),
          );
        }
      }
    }

    // Bài tập chưa làm, nhắc trước hạn mấy ngày.
    if (r.homeworkDue) {
      for (final hw in profile.homework) {
        if (hw.isDone) continue;
        final remindDay = hw.due.addDays(-r.homeworkDaysBefore);
        if (remindDay.daysSince(today) > horizonDays) continue;
        final at = _at(remindDay, r.homeworkAt);
        if (!at.isAfter(now)) continue;
        homework.add(
          PlannedReminder(
            id: nextId(),
            kind: ReminderKind.homework,
            profileName: profileName,
            when: at,
            title: hw.title,
            subjectName: profile.subjectById(hw.subjectId)?.name,
          ),
        );
      }
    }

    // Kiểm tra, thi.
    if (r.exams) {
      for (final exam in profile.exams) {
        final days = exam.remindDaysBefore ?? r.examDaysBefore;
        final remindDay = exam.date.addDays(-days);
        if (remindDay.daysSince(today) > horizonDays) continue;
        final at = examReminderAt(exam, remindDay, r.homeworkAt);
        if (!at.isAfter(now)) continue;
        exams.add(
          PlannedReminder(
            id: nextId(),
            kind: ReminderKind.exam,
            profileName: profileName,
            when: at,
            subjectName: profile.subjectById(exam.subjectId)?.name,
            title: exam.scope,
          ),
        );
      }
    }

  }

  /// Giờ nhắc một bài kiểm tra vào ngày [remindDay].
  ///
  /// Bình thường nhắc vào giờ nhắc bài tập [defaultAt] (mặc định 19:00). Nhưng
  /// chọn "nhắc trước 0 ngày" thì ngày nhắc chính là ngày thi, và 19:00 có thể
  /// đã sau giờ thi: lời nhắc đến khi bài thi đã xong. Khi đó nhắc trước giờ
  /// thi [sameDayLeadMinutes] phút, hoặc lúc [unknownStartAt] nếu chưa biết
  /// giờ thi (buổi sáng sớm, trước mọi giờ học thường gặp).
  static DateTime examReminderAt(
    Exam exam,
    DateKey remindDay,
    MinuteOfDay defaultAt,
  ) {
    if (remindDay == exam.date) {
      final start = exam.start;
      if (start == null) return _at(remindDay, unknownStartAt);
      if (defaultAt.minutes >= start.minutes) {
        // Giờ thi sớm hơn giờ nhắc mặc định: nhắc trước giờ thi, không sớm hơn
        // 00:00 của chính ngày thi.
        final before = (start.minutes - sameDayLeadMinutes).clamp(0, 24 * 60 - 1);
        return _at(remindDay, MinuteOfDay(before));
      }
    }
    return _at(remindDay, defaultAt);
  }

  /// Nhắc trước giờ thi bao nhiêu phút khi nhắc ngay trong ngày thi.
  static const int sameDayLeadMinutes = 60;

  /// Giờ nhắc trong ngày thi khi chưa biết giờ thi: 06:30.
  static const MinuteOfDay unknownStartAt = MinuteOfDay(6 * 60 + 30);

  /// Ghép một ngày với một giờ trong ngày thành thời điểm cụ thể.
  static DateTime _at(DateKey day, MinuteOfDay time) =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);
}

/// Các nhóm lời nhắc theo thứ tự ưu tiên, gom từ mọi hồ sơ trước khi cắt theo
/// giới hạn chung của cả máy.
class _Buckets {
  final List<PlannedReminder> changes = [];
  final List<PlannedReminder> exams = [];
  final List<PlannedReminder> homework = [];
  final List<PlannedReminder> tomorrow = [];
  final List<PlannedReminder> lessons = [];

  /// Từ quan trọng nhất tới ít quan trọng nhất: đổi lịch, kiểm tra, bài tập,
  /// lịch ngày mai, từng tiết.
  List<List<PlannedReminder>> get byPriority => [
    changes,
    exams,
    homework,
    tomorrow,
    lessons,
  ];
}
