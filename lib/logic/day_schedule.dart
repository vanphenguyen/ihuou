import 'package:flutter/foundation.dart';

import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import 'bell_calc.dart';
import 'timetable_editions.dart';

/// Vì sao một tiết trên lịch khác với mẫu lịch gốc (BR-04).
///
/// Giao diện dùng giá trị này để người dùng phân biệt được lịch gốc và lịch sau
/// điều chỉnh, như BRD BR-04 yêu cầu.
enum LessonStatus {
  /// Đúng theo mẫu lịch tuần.
  normal,

  /// Bị nghỉ: nghỉ cả ngày, nghỉ buổi, hoặc nghỉ riêng tiết này.
  cancelled,

  /// Đổi môn, đổi giáo viên hoặc đổi phòng.
  changed,

  /// Tiết học bù, không có trong mẫu lịch tuần.
  makeup,
}

/// Một tiết học đã tính xong cho một ngày cụ thể.
///
/// Đây là kết quả của mẫu lịch tuần sau khi áp dụng các ngoại lệ. Mẫu lịch gốc
/// không bị sửa, nên bỏ ngoại lệ là lịch trở lại như cũ (BRD 7.4).
@immutable
class ResolvedLesson {
  const ResolvedLesson({
    required this.periodIndex,
    required this.dayPart,
    required this.status,
    this.slot,
    this.subject,
    this.originalSubject,
    this.lessonId,
    this.teacher,
    this.room,
    this.note,
  });

  final int periodIndex;
  final DayPart dayPart;
  final LessonStatus status;

  /// Khung giờ của tiết. Null nếu khung giờ của hồ sơ không có tiết này.
  final PeriodSlot? slot;

  /// Môn học sẽ học. Null khi tiết bị nghỉ hoặc môn đã bị xóa.
  final Subject? subject;

  /// Môn học theo lịch gốc, chỉ khác [subject] khi tiết bị đổi môn.
  final Subject? originalSubject;

  final String? lessonId;
  final String? teacher;
  final String? room;

  /// Ghi chú của ngoại lệ, ví dụ lý do nghỉ. Do người dùng nhập.
  final String? note;

  bool get isCancelled => status == LessonStatus.cancelled;

  /// Giờ bắt đầu, để sắp xếp và để tính lời nhắc.
  MinuteOfDay? get start => slot?.start;
}

/// Lịch của một ngày sau khi đã áp dụng mọi ngoại lệ.
@immutable
class ResolvedDay {
  const ResolvedDay({
    required this.date,
    required this.weekPattern,
    required this.lessons,
    required this.dayOff,
    this.dayOffNote,
  });

  final DateKey date;

  /// Tuần này đang áp dụng mẫu lịch nào (BR-15).
  final WeekPattern weekPattern;

  /// Các tiết trong ngày, đã sắp theo buổi rồi theo giờ bắt đầu.
  final List<ResolvedLesson> lessons;

  /// Nghỉ cả ngày.
  final bool dayOff;

  /// Lý do nghỉ, do người dùng nhập.
  final String? dayOffNote;

  /// Các tiết thật sự có học, bỏ tiết nghỉ.
  List<ResolvedLesson> get teachingLessons =>
      lessons.where((l) => !l.isCancelled).toList();

  bool get isEmpty => teachingLessons.isEmpty;

  /// Tiết đầu tiên còn học trong ngày.
  ResolvedLesson? get firstLesson {
    for (final l in lessons) {
      if (!l.isCancelled) return l;
    }
    return null;
  }

  /// Có tiết nào lệch so với lịch gốc hay không (để hiện dấu hiệu "lịch đã
  /// thay đổi").
  bool get hasChanges =>
      dayOff || lessons.any((l) => l.status != LessonStatus.normal);
}

/// Tính lịch của một ngày từ mẫu lịch tuần và các ngoại lệ.
///
/// Thứ tự ưu tiên của ngoại lệ, từ mạnh tới yếu:
///  1. Nghỉ cả ngày: mọi tiết trong ngày bị nghỉ.
///  2. Nghỉ buổi: mọi tiết của buổi đó bị nghỉ.
///  3. Nghỉ một tiết.
///  4. Đổi tiết (đổi môn, giáo viên, phòng).
///  5. Học bù: thêm tiết mới.
///
/// Thứ tự này là cố định để cùng một dữ liệu luôn cho ra cùng một lịch
/// (BRD mục 11, "Lịch ngoại lệ").
class ScheduleEngine {
  const ScheduleEngine(this.profile);

  final StudentProfile profile;

  /// Tuần chứa [day] đang áp dụng mẫu lịch nào.
  WeekPattern patternOn(DateKey day) => profile.settings.weekCycle.patternOn(
    day,
    firstWeekday: profile.settings.firstWeekday,
  );

  /// Khung giờ của tiết [index] buổi [part] vào ngày [day] (BR-25).
  ///
  /// Hồ sơ đã có khung giờ BR-25: lấy khung giờ có hiệu lực vào ngày đó (gán
  /// theo thứ, rồi đổi mùa, rồi khung giờ đang dùng). Hồ sơ chưa có thì dùng
  /// `profile.periods` đúng như trước (tương thích ngược). Tiết học gắn theo
  /// buổi và số tiết nên không đổi khi đổi khung giờ; tiết nào không có trong
  /// khung giờ mới thì không có giờ (null), không bị xóa.
  PeriodSlot? slotFor(DateKey day, DayPart part, int index) {
    final schedule = profile.bell.resolve(day);
    if (schedule == null) return profile.periodFor(part, index);
    for (final s in BellCalc.timeline(schedule).toPeriodSlots()) {
      if (s.dayPart == part && s.index == index) return s;
    }
    return null;
  }

  ResolvedDay resolve(DateKey day) {
    final pattern = patternOn(day);
    final active = profile.exceptions.where((e) => e.appliesOn(day)).toList();

    // 1. Nghỉ cả ngày.
    final dayOff = active.firstWhereOrNull(
      (e) => e.kind == ScheduleExceptionKind.dayOff,
    );

    // 2. Những buổi bị nghỉ.
    final partsOff = active
        .where(
          (e) => e.kind == ScheduleExceptionKind.partOff && e.dayPart != null,
        )
        .map((e) => e.dayPart!)
        .toSet();

    final out = <ResolvedLesson>[];

    // Chỉ lấy các tiết của đợt thời khóa biểu có hiệu lực vào ngày này (BR-22).
    for (final lesson in TimetableEditions.lessonsOn(profile, day)) {
      if (lesson.weekday != day.weekday) continue;
      if (!lesson.appliesTo(pattern)) continue;

      final slot = slotFor(day, lesson.dayPart, lesson.periodIndex);
      final subject = profile.subjectById(lesson.subjectId);

      // 3. Nghỉ riêng tiết này.
      final lessonOff = active.firstWhereOrNull(
        (e) =>
            e.kind == ScheduleExceptionKind.lessonOff &&
            _matchesLesson(e, lesson),
      );
      // 4. Đổi tiết.
      final changed = active.firstWhereOrNull(
        (e) =>
            e.kind == ScheduleExceptionKind.lessonChanged &&
            _matchesLesson(e, lesson),
      );

      final isOff =
          dayOff != null || partsOff.contains(lesson.dayPart) || lessonOff != null;

      if (isOff) {
        out.add(
          ResolvedLesson(
            periodIndex: lesson.periodIndex,
            dayPart: lesson.dayPart,
            status: LessonStatus.cancelled,
            slot: slot,
            originalSubject: subject,
            lessonId: lesson.id,
            note: lessonOff?.note ?? dayOff?.note,
          ),
        );
        continue;
      }

      if (changed != null) {
        final newSubject =
            profile.subjectById(changed.subjectId) ?? subject;
        out.add(
          ResolvedLesson(
            periodIndex: lesson.periodIndex,
            dayPart: lesson.dayPart,
            status: LessonStatus.changed,
            slot: slot,
            subject: newSubject,
            originalSubject: subject,
            lessonId: lesson.id,
            teacher: changed.teacher ?? lesson.teacher ?? subject?.teacher,
            room: changed.room ?? lesson.room ?? subject?.room,
            note: changed.note,
          ),
        );
        continue;
      }

      out.add(
        ResolvedLesson(
          periodIndex: lesson.periodIndex,
          dayPart: lesson.dayPart,
          status: LessonStatus.normal,
          slot: slot,
          subject: subject,
          originalSubject: subject,
          lessonId: lesson.id,
          teacher: lesson.teacher ?? subject?.teacher,
          room: lesson.room ?? subject?.room,
          note: lesson.note,
        ),
      );
    }

    // 5. Học bù. Nghỉ cả ngày thì không thêm tiết học bù vào ngày đó.
    if (dayOff == null) {
      for (final e in active) {
        if (e.kind != ScheduleExceptionKind.makeupLesson) continue;
        final part = e.dayPart ?? DayPart.morning;
        if (partsOff.contains(part)) continue;
        final index = e.periodIndex ?? 1;
        out.add(
          ResolvedLesson(
            periodIndex: index,
            dayPart: part,
            status: LessonStatus.makeup,
            slot: slotFor(day, part, index),
            subject: profile.subjectById(e.subjectId),
            lessonId: e.lessonId,
            teacher: e.teacher,
            room: e.room,
            note: e.note,
          ),
        );
      }
    }

    out.sort(_byTime);

    return ResolvedDay(
      date: day,
      weekPattern: pattern,
      lessons: out,
      dayOff: dayOff != null,
      dayOffNote: dayOff?.note,
    );
  }

  /// Lịch của cả một tuần, bắt đầu từ ngày đầu tuần của hồ sơ.
  List<ResolvedDay> resolveWeek(DateKey anyDayInWeek) {
    final start = anyDayInWeek.startOfWeek(
      firstWeekday: profile.settings.firstWeekday,
    );
    return List.generate(7, (i) => resolve(start.addDays(i)));
  }

  /// Ngày học tiếp theo còn tiết, kể từ [from] (tính cả [from]).
  ///
  /// Dừng sau [maxDays] ngày để không quét vô hạn khi hồ sơ chưa có tiết nào.
  ResolvedDay? nextSchoolDay(DateKey from, {int maxDays = 14}) {
    for (var i = 0; i < maxDays; i++) {
      final day = resolve(from.addDays(i));
      if (!day.isEmpty) return day;
    }
    return null;
  }

  /// Một ngoại lệ có trỏ tới đúng tiết này hay không.
  ///
  /// Khớp theo mã tiết nếu ngoại lệ có mã; nếu không thì khớp theo buổi và số
  /// tiết, để ngoại lệ nhập tay cũng dùng được.
  bool _matchesLesson(ScheduleException e, Lesson lesson) {
    if (e.lessonId != null) return e.lessonId == lesson.id;
    if (e.periodIndex == null) return false;
    if (e.periodIndex != lesson.periodIndex) return false;
    // Ngoại lệ không ghi buổi thì áp cho tiết cùng số ở mọi buổi.
    return e.dayPart == null || e.dayPart == lesson.dayPart;
  }

  /// Sắp tiết theo buổi rồi theo giờ bắt đầu. Tiết không có khung giờ xếp
  /// xuống cuối buổi, theo số tiết.
  static int _byTime(ResolvedLesson a, ResolvedLesson b) {
    final partCmp = a.dayPart.index.compareTo(b.dayPart.index);
    if (partCmp != 0) return partCmp;
    final sa = a.start;
    final sb = b.start;
    if (sa != null && sb != null) {
      final timeCmp = sa.minutes.compareTo(sb.minutes);
      if (timeCmp != 0) return timeCmp;
    } else if (sa == null && sb != null) {
      return 1;
    } else if (sa != null && sb == null) {
      return -1;
    }
    return a.periodIndex.compareTo(b.periodIndex);
  }
}

extension _FirstWhereOrNull<E> on Iterable<E> {
  E? firstWhereOrNull(bool Function(E) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
