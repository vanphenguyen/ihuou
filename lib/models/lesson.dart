import 'package:flutter/foundation.dart';

import 'date_key.dart';
import 'enums.dart';
import 'ids.dart';

/// Một tiết học trong mẫu lịch tuần (BR-02).
///
/// Đây là mẫu lịch lặp lại, không phải một buổi học cụ thể. Ngày nghỉ, đổi tiết
/// và học bù nằm ở [ScheduleException] để mẫu lịch gốc không bị sửa (BRD 7.4).
@immutable
class Lesson {
  const Lesson({
    required this.id,
    required this.subjectId,
    required this.weekday,
    required this.dayPart,
    required this.periodIndex,
    this.weekPattern = WeekPattern.every,
    this.teacher,
    this.room,
    this.note,
  });

  factory Lesson.create({
    required String subjectId,
    required int weekday,
    required DayPart dayPart,
    required int periodIndex,
    WeekPattern weekPattern = WeekPattern.every,
    String? teacher,
    String? room,
    String? note,
  }) => Lesson(
    id: IdGen.next(),
    subjectId: subjectId,
    weekday: weekday,
    dayPart: dayPart,
    periodIndex: periodIndex,
    weekPattern: weekPattern,
    teacher: teacher,
    room: room,
    note: note,
  );

  final String id;
  final String subjectId;

  /// 1 = thứ Hai ... 7 = Chủ nhật, theo quy ước của Dart.
  final int weekday;
  final DayPart dayPart;
  final int periodIndex;

  /// Tiết này áp dụng cho mọi tuần, chỉ tuần A, hay chỉ tuần B (BR-15).
  final WeekPattern weekPattern;

  /// Giáo viên và phòng riêng của tiết này. Để null thì lấy theo môn học.
  final String? teacher;
  final String? room;
  final String? note;

  /// Khóa so khớp với khung giờ của trường.
  String get slotKey => '${dayPart.name}#$periodIndex';

  /// Tiết này có áp dụng cho tuần đã cho hay không.
  ///
  /// Tuần "mọi tuần" (chu kỳ đang tắt) thì tiết tuần A/B cũ vẫn hiện, để người
  /// dùng thấy và sửa được, thay vì bị ẩn mà vẫn chiếm chỗ (F-05).
  bool appliesTo(WeekPattern patternOfWeek) {
    if (weekPattern == WeekPattern.every) return true;
    if (patternOfWeek == WeekPattern.every) return true;
    return weekPattern == patternOfWeek;
  }

  Lesson copyWith({
    String? subjectId,
    int? weekday,
    DayPart? dayPart,
    int? periodIndex,
    WeekPattern? weekPattern,
    String? teacher,
    String? room,
    String? note,
    bool clearTeacher = false,
    bool clearRoom = false,
    bool clearNote = false,
  }) => Lesson(
    id: id,
    subjectId: subjectId ?? this.subjectId,
    weekday: weekday ?? this.weekday,
    dayPart: dayPart ?? this.dayPart,
    periodIndex: periodIndex ?? this.periodIndex,
    weekPattern: weekPattern ?? this.weekPattern,
    teacher: clearTeacher ? null : (teacher ?? this.teacher),
    room: clearRoom ? null : (room ?? this.room),
    note: clearNote ? null : (note ?? this.note),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'subject': subjectId,
    'weekday': weekday,
    'part': dayPart.name,
    'period': periodIndex,
    'pattern': weekPattern.name,
    if (teacher != null) 'teacher': teacher,
    if (room != null) 'room': room,
    if (note != null) 'note': note,
  };

  static Lesson? fromJson(Map<String, Object?> json) {
    final subjectId = asString(json['subject']);
    if (subjectId.isEmpty) return null;
    // Không kẹp giá trị về khoảng hợp lệ: thứ 99 mà kẹp thành 7 thì tiết học
    // nhảy sang Chủ nhật, tức là tự bịa dữ liệu. Sai khoảng thì bỏ bản ghi.
    final weekday = asInt(json['weekday'], fallback: 0);
    if (weekday < 1 || weekday > 7) return null;
    final period = asInt(json['period'], fallback: 0);
    if (period < 1 || period > 30) return null;
    final id = asString(json['id']);
    return Lesson(
      id: id.isEmpty ? IdGen.next() : id,
      subjectId: subjectId,
      weekday: weekday,
      dayPart: enumFromName(DayPart.values, json['part'], DayPart.morning),
      periodIndex: period,
      weekPattern: enumFromName(
        WeekPattern.values,
        json['pattern'],
        WeekPattern.every,
      ),
      teacher: asStringOrNull(json['teacher']),
      room: asStringOrNull(json['room']),
      note: asStringOrNull(json['note']),
    );
  }
}

/// Một thay đổi so với mẫu lịch tuần (BR-04, BR-16).
///
/// Phạm vi áp dụng luôn rõ ràng: một ngày [date], hoặc khoảng [date]..[dateTo].
/// Ngoại lệ không bao giờ sửa [Lesson] gốc, nên bỏ ngoại lệ là lịch trở về như
/// cũ.
@immutable
class ScheduleException {
  const ScheduleException({
    required this.id,
    required this.kind,
    required this.date,
    this.dateTo,
    this.dayPart,
    this.periodIndex,
    this.lessonId,
    this.subjectId,
    this.teacher,
    this.room,
    this.note,
  });

  factory ScheduleException.create({
    required ScheduleExceptionKind kind,
    required DateKey date,
    DateKey? dateTo,
    DayPart? dayPart,
    int? periodIndex,
    String? lessonId,
    String? subjectId,
    String? teacher,
    String? room,
    String? note,
  }) => ScheduleException(
    id: IdGen.next(),
    kind: kind,
    date: date,
    dateTo: dateTo,
    dayPart: dayPart,
    periodIndex: periodIndex,
    lessonId: lessonId,
    subjectId: subjectId,
    teacher: teacher,
    room: room,
    note: note,
  );

  final String id;
  final ScheduleExceptionKind kind;

  /// Ngày áp dụng, hoặc ngày đầu của khoảng áp dụng.
  final DateKey date;

  /// Ngày cuối của khoảng áp dụng. Null nghĩa là chỉ áp dụng cho [date].
  final DateKey? dateTo;

  /// Buổi bị ảnh hưởng, dùng cho [ScheduleExceptionKind.partOff].
  final DayPart? dayPart;

  /// Tiết bị ảnh hưởng, dùng cho các loại tác động tới một tiết.
  final int? periodIndex;

  /// Tiết gốc bị đổi hoặc bị nghỉ, nếu xác định được.
  final String? lessonId;

  /// Môn mới, dùng cho đổi môn và học bù.
  final String? subjectId;

  final String? teacher;
  final String? room;
  final String? note;

  bool appliesOn(DateKey day) => day.isWithin(date, dateTo);

  Map<String, Object?> toJson() => {
    'id': id,
    'kind': kind.name,
    'date': date.iso,
    if (dateTo != null) 'dateTo': dateTo!.iso,
    if (dayPart != null) 'part': dayPart!.name,
    if (periodIndex != null) 'period': periodIndex,
    if (lessonId != null) 'lesson': lessonId,
    if (subjectId != null) 'subject': subjectId,
    if (teacher != null) 'teacher': teacher,
    if (room != null) 'room': room,
    if (note != null) 'note': note,
  };

  static ScheduleException? fromJson(Map<String, Object?> json) {
    final date = DateKey.tryParse(json['date']);
    if (date == null) return null;
    final to = DateKey.tryParse(json['dateTo']);
    final id = asString(json['id']);
    // Số tiết sai khoảng coi như không khai báo, không kẹp về 30.
    final periodValue = asInt(json['period'], fallback: 0);
    final period = (periodValue < 1 || periodValue > 30) ? 0 : periodValue;
    return ScheduleException(
      id: id.isEmpty ? IdGen.next() : id,
      kind: enumFromName(
        ScheduleExceptionKind.values,
        json['kind'],
        ScheduleExceptionKind.dayOff,
      ),
      date: date,
      // Khoảng ngược (ngày cuối trước ngày đầu) coi như không có ngày cuối.
      dateTo: (to != null && !to.isBefore(date)) ? to : null,
      dayPart: enumFromNameOrNull(DayPart.values, json['part']),
      periodIndex: period < 1 ? null : period,
      lessonId: asStringOrNull(json['lesson']),
      subjectId: asStringOrNull(json['subject']),
      teacher: asStringOrNull(json['teacher']),
      room: asStringOrNull(json['room']),
      note: asStringOrNull(json['note']),
    );
  }
}
