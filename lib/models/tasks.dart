import 'package:flutter/foundation.dart';

import 'date_key.dart';
import 'enums.dart';
import 'ids.dart';

/// Bài tập hoặc nhiệm vụ học tập (BR-05).
@immutable
class Homework {
  const Homework({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.due,
    this.state = HomeworkState.todo,
    this.assigned,
    this.detail,
  });

  factory Homework.create({
    required String subjectId,
    required String title,
    required DateKey due,
    DateKey? assigned,
    String? detail,
  }) => Homework(
    id: IdGen.next(),
    subjectId: subjectId,
    title: title,
    due: due,
    assigned: assigned,
    detail: detail,
  );

  final String id;

  /// Môn học của bài tập. Có thể rỗng nếu người dùng chưa chọn môn.
  final String subjectId;

  /// Nội dung ngắn do người dùng nhập. Không bao giờ tự dịch (BRD 2.3).
  final String title;

  /// Hạn hoàn thành.
  final DateKey due;

  final HomeworkState state;

  /// Ngày được giao, không bắt buộc.
  final DateKey? assigned;

  /// Mô tả dài, không bắt buộc.
  final String? detail;

  bool get isDone => state == HomeworkState.done;

  /// Bài tập đã quá hạn mà chưa làm xong.
  bool isOverdue(DateKey today) => !isDone && due.isBefore(today);

  Homework copyWith({
    String? subjectId,
    String? title,
    DateKey? due,
    HomeworkState? state,
    DateKey? assigned,
    String? detail,
    bool clearAssigned = false,
    bool clearDetail = false,
  }) => Homework(
    id: id,
    subjectId: subjectId ?? this.subjectId,
    title: title ?? this.title,
    due: due ?? this.due,
    state: state ?? this.state,
    assigned: clearAssigned ? null : (assigned ?? this.assigned),
    detail: clearDetail ? null : (detail ?? this.detail),
  );

  Homework toggled() => copyWith(
    state: isDone ? HomeworkState.todo : HomeworkState.done,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'subject': subjectId,
    'title': title,
    'due': due.iso,
    'state': state.name,
    if (assigned != null) 'assigned': assigned!.iso,
    if (detail != null) 'detail': detail,
  };

  static Homework? fromJson(Map<String, Object?> json) {
    final title = asString(json['title']).trim();
    final due = DateKey.tryParse(json['due']);
    // Bài tập không có nội dung hoặc không có hạn thì không dùng được.
    if (title.isEmpty || due == null) return null;
    // Trạng thái có khóa mà giá trị lạ thì bỏ bản ghi: đổi thành "chưa làm" sẽ
    // làm bài đã xong hiện lại như chưa làm. Thiếu khóa là dữ liệu cũ: chưa làm.
    final rawState = json['state'];
    final state = rawState == null
        ? HomeworkState.todo
        : enumFromNameOrNull(HomeworkState.values, rawState);
    if (state == null) return null;
    final id = asString(json['id']);
    return Homework(
      id: id.isEmpty ? IdGen.next() : id,
      subjectId: asString(json['subject']),
      title: title,
      due: due,
      state: state,
      assigned: DateKey.tryParse(json['assigned']),
      detail: asStringOrNull(json['detail']),
    );
  }
}

/// Bài kiểm tra hoặc kỳ thi (BR-06).
@immutable
class Exam {
  const Exam({
    required this.id,
    required this.subjectId,
    required this.date,
    required this.kind,
    this.start,
    this.room,
    this.scope,
    this.remindDaysBefore,
  });

  factory Exam.create({
    required String subjectId,
    required DateKey date,
    required ExamKind kind,
    MinuteOfDay? start,
    String? room,
    String? scope,
    int? remindDaysBefore,
  }) => Exam(
    id: IdGen.next(),
    subjectId: subjectId,
    date: date,
    kind: kind,
    start: start,
    room: room,
    scope: scope,
    remindDaysBefore: remindDaysBefore,
  );

  final String id;
  final String subjectId;
  final DateKey date;
  final ExamKind kind;

  /// Giờ bắt đầu, không bắt buộc.
  final MinuteOfDay? start;

  /// Phòng thi, không bắt buộc.
  final String? room;

  /// Nội dung cần ôn, do người dùng nhập.
  final String? scope;

  /// Nhắc trước bao nhiêu ngày. Null nghĩa là theo cài đặt chung.
  final int? remindDaysBefore;

  Exam copyWith({
    String? subjectId,
    DateKey? date,
    ExamKind? kind,
    MinuteOfDay? start,
    String? room,
    String? scope,
    int? remindDaysBefore,
    bool clearStart = false,
    bool clearRoom = false,
    bool clearScope = false,
    bool clearRemind = false,
  }) => Exam(
    id: id,
    subjectId: subjectId ?? this.subjectId,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    start: clearStart ? null : (start ?? this.start),
    room: clearRoom ? null : (room ?? this.room),
    scope: clearScope ? null : (scope ?? this.scope),
    remindDaysBefore: clearRemind
        ? null
        : (remindDaysBefore ?? this.remindDaysBefore),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'subject': subjectId,
    'date': date.iso,
    'kind': kind.name,
    if (start != null) 'start': start!.minutes,
    if (room != null) 'room': room,
    if (scope != null) 'scope': scope,
    if (remindDaysBefore != null) 'remind': remindDaysBefore,
  };

  static Exam? fromJson(Map<String, Object?> json) {
    final date = DateKey.tryParse(json['date']);
    if (date == null) return null;
    final id = asString(json['id']);
    final remind = json['remind'];
    // Loại bài kiểm tra có khóa mà giá trị lạ thì bỏ bản ghi, không đổi thành
    // "khác". Thiếu khóa là dữ liệu cũ: "khác".
    final rawKind = json['kind'];
    final kind = rawKind == null
        ? ExamKind.other
        : enumFromNameOrNull(ExamKind.values, rawKind);
    if (kind == null) return null;
    return Exam(
      id: id.isEmpty ? IdGen.next() : id,
      subjectId: asString(json['subject']),
      date: date,
      kind: kind,
      start: MinuteOfDay.tryParse(json['start']),
      room: asStringOrNull(json['room']),
      scope: asStringOrNull(json['scope']),
      remindDaysBefore: remind == null
          ? null
          : asInt(remind, fallback: 1, min: 0, max: 30),
    );
  }
}

/// Hoạt động cá nhân ngoài thời khóa biểu chính (BR-17).
///
/// Hiện cùng lịch học nhưng phải phân biệt được bằng mắt, và sửa hoạt động
/// không được làm thay đổi thời khóa biểu (BRD BR-17).
@immutable
class PersonalEvent {
  const PersonalEvent({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.mode,
    this.date,
    this.weekday,
    this.place,
    this.note,
    this.colorValue = 0xFF7A5AF8,
  });

  factory PersonalEvent.once({
    required String title,
    required DateKey date,
    required MinuteOfDay start,
    required MinuteOfDay end,
    String? place,
    String? note,
  }) => PersonalEvent(
    id: IdGen.next(),
    title: title,
    start: start,
    end: end,
    mode: RecurrenceMode.once,
    date: date,
    place: place,
    note: note,
  );

  factory PersonalEvent.weekly({
    required String title,
    required int weekday,
    required MinuteOfDay start,
    required MinuteOfDay end,
    String? place,
    String? note,
  }) => PersonalEvent(
    id: IdGen.next(),
    title: title,
    start: start,
    end: end,
    mode: RecurrenceMode.weekly,
    weekday: weekday,
    place: place,
    note: note,
  );

  final String id;
  final String title;
  final MinuteOfDay start;
  final MinuteOfDay end;
  final RecurrenceMode mode;

  /// Ngày diễn ra, dùng khi [mode] là [RecurrenceMode.once].
  final DateKey? date;

  /// Thứ trong tuần, dùng khi [mode] là [RecurrenceMode.weekly].
  final int? weekday;

  final String? place;
  final String? note;
  final int colorValue;

  bool occursOn(DateKey day) => switch (mode) {
    RecurrenceMode.once => date == day,
    RecurrenceMode.weekly => weekday == day.weekday,
  };

  PersonalEvent copyWith({
    String? title,
    MinuteOfDay? start,
    MinuteOfDay? end,
    RecurrenceMode? mode,
    DateKey? date,
    int? weekday,
    String? place,
    String? note,
    int? colorValue,
    bool clearPlace = false,
    bool clearNote = false,
  }) => PersonalEvent(
    id: id,
    title: title ?? this.title,
    start: start ?? this.start,
    end: end ?? this.end,
    mode: mode ?? this.mode,
    date: date ?? this.date,
    weekday: weekday ?? this.weekday,
    place: clearPlace ? null : (place ?? this.place),
    note: clearNote ? null : (note ?? this.note),
    colorValue: colorValue ?? this.colorValue,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'start': start.minutes,
    'end': end.minutes,
    'mode': mode.name,
    if (date != null) 'date': date!.iso,
    if (weekday != null) 'weekday': weekday,
    if (place != null) 'place': place,
    if (note != null) 'note': note,
    'color': colorValue,
  };

  static PersonalEvent? fromJson(Map<String, Object?> json) {
    final title = asString(json['title']).trim();
    final start = MinuteOfDay.tryParse(json['start']);
    final end = MinuteOfDay.tryParse(json['end']);
    if (title.isEmpty || start == null || end == null) return null;
    // Kiểu lặp có khóa mà giá trị lạ thì bỏ bản ghi: đổi thành "một lần" sẽ biến
    // hoạt động hằng tuần thành hoạt động một ngày. Thiếu khóa: một lần.
    final rawMode = json['mode'];
    final mode = rawMode == null
        ? RecurrenceMode.once
        : enumFromNameOrNull(RecurrenceMode.values, rawMode);
    if (mode == null) return null;
    final date = DateKey.tryParse(json['date']);
    // Thứ sai khoảng coi như không khai báo, không kẹp về 7.
    final weekdayValue = asInt(json['weekday'], fallback: 0);
    final weekdayRaw =
        (weekdayValue < 1 || weekdayValue > 7) ? 0 : weekdayValue;
    final weekday = weekdayRaw < 1 ? null : weekdayRaw;
    // Hoạt động một lần phải có ngày; hoạt động hằng tuần phải có thứ.
    if (mode == RecurrenceMode.once && date == null) return null;
    if (mode == RecurrenceMode.weekly && weekday == null) return null;
    final id = asString(json['id']);
    return PersonalEvent(
      id: id.isEmpty ? IdGen.next() : id,
      title: title,
      start: start,
      end: end,
      mode: mode,
      date: date,
      weekday: weekday,
      place: asStringOrNull(json['place']),
      note: asStringOrNull(json['note']),
      colorValue: asInt(json['color'], fallback: 0xFF7A5AF8),
    );
  }
}

/// Sách vở, đồ dùng cần chuẩn bị (BR-18).
@immutable
class SupplyItem {
  const SupplyItem({
    required this.id,
    required this.name,
    this.subjectId,
    this.weekday,
    this.date,
    this.quantity,
    this.note,
    this.packedOn,
  });

  factory SupplyItem.create({
    required String name,
    String? subjectId,
    int? weekday,
    DateKey? date,
    String? quantity,
    String? note,
  }) => SupplyItem(
    id: IdGen.next(),
    name: name,
    subjectId: subjectId,
    weekday: weekday,
    date: date,
    quantity: quantity,
    note: note,
  );

  final String id;
  final String name;

  /// Gắn với môn học, nếu có.
  final String? subjectId;

  /// Gắn với một thứ trong tuần, nếu có.
  final int? weekday;

  /// Gắn với một ngày cụ thể, nếu có.
  final DateKey? date;

  final String? quantity;
  final String? note;

  /// Ngày đã đánh dấu là đã chuẩn bị. Lưu theo ngày để sang ngày mới thì dấu
  /// tự bỏ, vì "đã chuẩn bị" chỉ đúng cho hôm đó.
  final DateKey? packedOn;

  bool isPackedOn(DateKey day) => packedOn == day;

  /// Đồ dùng này có cần cho ngày đã cho hay không.
  ///
  /// Không gắn với ngày hay thứ nào thì coi là cần hằng ngày.
  bool neededOn(DateKey day) {
    if (date != null) return date == day;
    if (weekday != null) return weekday == day.weekday;
    return true;
  }

  SupplyItem copyWith({
    String? name,
    String? subjectId,
    int? weekday,
    DateKey? date,
    String? quantity,
    String? note,
    DateKey? packedOn,
    bool clearPackedOn = false,
    bool clearSubject = false,
    bool clearWeekday = false,
    bool clearDate = false,
  }) => SupplyItem(
    id: id,
    name: name ?? this.name,
    subjectId: clearSubject ? null : (subjectId ?? this.subjectId),
    weekday: clearWeekday ? null : (weekday ?? this.weekday),
    date: clearDate ? null : (date ?? this.date),
    quantity: quantity ?? this.quantity,
    note: note ?? this.note,
    packedOn: clearPackedOn ? null : (packedOn ?? this.packedOn),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (subjectId != null) 'subject': subjectId,
    if (weekday != null) 'weekday': weekday,
    if (date != null) 'date': date!.iso,
    if (quantity != null) 'qty': quantity,
    if (note != null) 'note': note,
    if (packedOn != null) 'packed': packedOn!.iso,
  };

  static SupplyItem? fromJson(Map<String, Object?> json) {
    final name = asString(json['name']).trim();
    if (name.isEmpty) return null;
    final id = asString(json['id']);
    // Thứ sai khoảng coi như không khai báo, không kẹp về 7.
    final weekdayValue = asInt(json['weekday'], fallback: 0);
    final weekdayRaw =
        (weekdayValue < 1 || weekdayValue > 7) ? 0 : weekdayValue;
    return SupplyItem(
      id: id.isEmpty ? IdGen.next() : id,
      name: name,
      subjectId: asStringOrNull(json['subject']),
      weekday: weekdayRaw < 1 ? null : weekdayRaw,
      date: DateKey.tryParse(json['date']),
      quantity: asStringOrNull(json['qty']),
      note: asStringOrNull(json['note']),
      packedOn: DateKey.tryParse(json['packed']),
    );
  }
}
