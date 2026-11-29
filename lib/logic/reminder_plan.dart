import '../models/date_key.dart';
import '../models/profile.dart';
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

  List<PlannedReminder> plan(
    StudentProfile profile, {
    required DateTime now,
  }) {
    final r = profile.settings.reminders;
    if (!r.anyEnabled) return const [];

    final engine = ScheduleEngine(profile);
    final today = DateKey.fromDateTime(now);

    // Gom theo từng nhóm ưu tiên rồi mới cắt theo chỗ còn lại.
    final changes = <PlannedReminder>[];
    final exams = <PlannedReminder>[];
    final homework = <PlannedReminder>[];
    final tomorrow = <PlannedReminder>[];
    final lessons = <PlannedReminder>[];

    var seq = 0;
    int nextId() => ++seq;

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
        final at = _at(remindDay, r.homeworkAt);
        if (!at.isAfter(now)) continue;
        exams.add(
          PlannedReminder(
            id: nextId(),
            kind: ReminderKind.exam,
            when: at,
            subjectName: profile.subjectById(exam.subjectId)?.name,
            title: exam.scope,
          ),
        );
      }
    }

    // Sắp mỗi nhóm theo thời gian, rồi lấy lần lượt theo thứ tự ưu tiên.
    for (final group in [changes, exams, homework, tomorrow, lessons]) {
      group.sort((a, b) => a.when.compareTo(b.when));
    }

    final out = <PlannedReminder>[];
    for (final group in [changes, exams, homework, tomorrow, lessons]) {
      for (final item in group) {
        if (out.length >= maxSlots) break;
        out.add(item);
      }
    }
    out.sort((a, b) => a.when.compareTo(b.when));
    return out;
  }

  /// Ghép một ngày với một giờ trong ngày thành thời điểm cụ thể.
  static DateTime _at(DateKey day, MinuteOfDay time) =>
      DateTime(day.year, day.month, day.day, time.hour, time.minute);
}
