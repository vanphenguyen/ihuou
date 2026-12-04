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
    this.effectiveFrom,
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
    DateKey? effectiveFrom,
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
    effectiveFrom: effectiveFrom,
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

  /// Ngày bắt đầu áp dụng của thời khóa biểu mà tiết này thuộc về (BR-22).
  ///
  /// Trường thường đổi thời khóa biểu vài lần mỗi năm ("áp dụng từ ngày ...").
  /// Các tiết cùng một [effectiveFrom] là một đợt áp dụng. Null là đợt đầu tiên,
  /// áp dụng từ đầu: dữ liệu cũ chưa có trường này nên tất cả đều thuộc đợt đó.
  /// Xem `TimetableEditions` để biết đợt nào đang dùng vào một ngày cụ thể.
  final DateKey? effectiveFrom;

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
    String? id,
    String? subjectId,
    int? weekday,
    DayPart? dayPart,
    int? periodIndex,
    WeekPattern? weekPattern,
    String? teacher,
    String? room,
    String? note,
    DateKey? effectiveFrom,
    bool clearTeacher = false,
    bool clearRoom = false,
    bool clearNote = false,
    bool clearEffectiveFrom = false,
  }) => Lesson(
    id: id ?? this.id,
    subjectId: subjectId ?? this.subjectId,
    weekday: weekday ?? this.weekday,
    dayPart: dayPart ?? this.dayPart,
    periodIndex: periodIndex ?? this.periodIndex,
    weekPattern: weekPattern ?? this.weekPattern,
    teacher: clearTeacher ? null : (teacher ?? this.teacher),
    room: clearRoom ? null : (room ?? this.room),
    note: clearNote ? null : (note ?? this.note),
    effectiveFrom: clearEffectiveFrom
        ? null
        : (effectiveFrom ?? this.effectiveFrom),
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
    if (effectiveFrom != null) 'from': effectiveFrom!.iso,
  };

  static Lesson? fromJson(Map<String, Object?> json) {
    final subjectId = asString(json['subject']);
    if (subjectId.isEmpty) return null;
    // Ngày áp dụng có khóa mà không đọc được thì bỏ bản ghi: đổi thành "áp
    // dụng từ đầu" sẽ làm tiết của đợt mới lẫn vào đợt cũ. Thiếu khóa là dữ
    // liệu cũ, thuộc đợt đầu tiên.
    final rawFrom = json['from'];
    final effectiveFrom = DateKey.tryParse(rawFrom);
    if (rawFrom != null && effectiveFrom == null) return null;
    // Không kẹp giá trị về khoảng hợp lệ: thứ 99 mà kẹp thành 7 thì tiết học
    // nhảy sang Chủ nhật, tức là tự bịa dữ liệu. Sai khoảng thì bỏ bản ghi.
    final weekday = asInt(json['weekday'], fallback: 0);
    if (weekday < 1 || weekday > 7) return null;
    final period = asInt(json['period'], fallback: 0);
    if (period < 1 || period > 30) return null;
    // Thiếu khóa `part` thì mặc định buổi sáng (file cũ). Có khóa mà giá trị
    // không nhận ra thì bỏ bản ghi, không đoán thành buổi sáng.
    final rawPart = json['part'];
    final dayPart = rawPart == null
        ? DayPart.morning
        : enumFromNameOrNull(DayPart.values, rawPart);
    if (dayPart == null) return null;
    // Kiểu tuần (mọi tuần / tuần A / tuần B): có khóa mà giá trị lạ thì bỏ tiết.
    // Đổi thành "mọi tuần" sẽ làm tiết chỉ học tuần A hiện cả tuần B, tức là tự
    // bịa dữ liệu. Thiếu khóa là dữ liệu cũ nên coi là mọi tuần.
    final rawPattern = json['pattern'];
    final weekPattern = rawPattern == null
        ? WeekPattern.every
        : enumFromNameOrNull(WeekPattern.values, rawPattern);
    if (weekPattern == null) return null;
    final id = asString(json['id']);
    return Lesson(
      id: id.isEmpty ? IdGen.next() : id,
      subjectId: subjectId,
      weekday: weekday,
      dayPart: dayPart,
      periodIndex: period,
      weekPattern: weekPattern,
      teacher: asStringOrNull(json['teacher']),
      room: asStringOrNull(json['room']),
      note: asStringOrNull(json['note']),
      effectiveFrom: effectiveFrom,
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
    // Ngày cuối có khóa mà hỏng, hoặc đứng trước ngày đầu, thì bỏ bản ghi. Đổi
    // thành "chỉ một ngày" làm kỳ nghỉ dài co lại còn một ngày, rồi các ngày
    // còn lại vẫn nhắc tiết như thường. Thiếu khóa: ngoại lệ một ngày.
    final rawTo = json['dateTo'];
    final to = DateKey.tryParse(rawTo);
    if (rawTo != null && (to == null || to.isBefore(date))) return null;
    final id = asString(json['id']);
    // Loại lạ thì bỏ bản ghi. Đổi thành "nghỉ cả ngày" là bịa ra một ngày nghỉ.
    final kind = enumFromNameOrNull(ScheduleExceptionKind.values, json['kind']);
    if (kind == null) return null;
    // Buổi có khóa mà giá trị lạ thì bỏ bản ghi, không đoán thành buổi sáng.
    // Thiếu hẳn khóa thì coi như không khai báo buổi.
    final rawPart = json['part'];
    final dayPart = enumFromNameOrNull(DayPart.values, rawPart);
    if (rawPart != null && dayPart == null) return null;
    // Số tiết sai khoảng coi như không khai báo, không kẹp về 30.
    final periodValue = asInt(json['period'], fallback: 0);
    final period = (periodValue < 1 || periodValue > 30) ? 0 : periodValue;
    // Học bù bắt buộc có số tiết hợp lệ: nếu để null thì engine tự hiểu là
    // tiết 1, tức là tự bịa dữ liệu. Các loại khác không cần số tiết.
    if (kind == ScheduleExceptionKind.makeupLesson && period < 1) return null;
    return ScheduleException(
      id: id.isEmpty ? IdGen.next() : id,
      kind: kind,
      date: date,
      dateTo: to,
      dayPart: dayPart,
      periodIndex: period < 1 ? null : period,
      lessonId: asStringOrNull(json['lesson']),
      subjectId: asStringOrNull(json['subject']),
      teacher: asStringOrNull(json['teacher']),
      room: asStringOrNull(json['room']),
      note: asStringOrNull(json['note']),
    );
  }
}
