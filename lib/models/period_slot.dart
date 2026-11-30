import 'package:flutter/foundation.dart';

import 'date_key.dart';
import 'enums.dart';
import 'ids.dart';

/// Một tiết trong khung giờ của trường (BR-02, BR-13).
///
/// BRD nói rõ: không giả định mọi trường có cùng số tiết hoặc cùng khung giờ,
/// nên khung tiết là dữ liệu của từng hồ sơ, không viết cứng trong code.
@immutable
class PeriodSlot {
  const PeriodSlot({
    required this.index,
    required this.dayPart,
    required this.start,
    required this.end,
  });

  /// Số thứ tự tiết trong buổi, bắt đầu từ 1.
  final int index;
  final DayPart dayPart;
  final MinuteOfDay start;
  final MinuteOfDay end;

  /// Khóa dùng để so khớp một tiết học với khung giờ: buổi + số tiết.
  String get key => '${dayPart.name}#$index';

  Duration get length => Duration(minutes: end.minutes - start.minutes);

  PeriodSlot copyWith({
    int? index,
    DayPart? dayPart,
    MinuteOfDay? start,
    MinuteOfDay? end,
  }) => PeriodSlot(
    index: index ?? this.index,
    dayPart: dayPart ?? this.dayPart,
    start: start ?? this.start,
    end: end ?? this.end,
  );

  Map<String, Object?> toJson() => {
    'index': index,
    'part': dayPart.name,
    'start': start.minutes,
    'end': end.minutes,
  };

  static PeriodSlot? fromJson(Map<String, Object?> json) {
    final index = asInt(json['index'], fallback: 0);
    if (index < 1 || index > 30) return null;
    final start = MinuteOfDay.tryParse(json['start']);
    final end = MinuteOfDay.tryParse(json['end']);
    if (start == null || end == null) return null;
    // Tiết kết thúc trước lúc bắt đầu là dữ liệu hỏng: bỏ qua bản ghi.
    if (end.minutes <= start.minutes) return null;
    return PeriodSlot(
      index: index,
      dayPart: enumFromName(DayPart.values, json['part'], DayPart.morning),
      start: start,
      end: end,
    );
  }

  /// Khung giờ mặc định cho trường học hai buổi ở Việt Nam.
  ///
  /// Chỉ là điểm bắt đầu để người dùng sửa, không phải khung chuẩn của mọi
  /// trường. Sáng 5 tiết, chiều 4 tiết, mỗi tiết 45 phút, nghỉ 5 phút giữa các
  /// tiết và nghỉ dài hơn sau tiết thứ hai của mỗi buổi.
  static List<PeriodSlot> defaultsFor(EducationLevel level) {
    // Tiểu học vào học muộn hơn một chút và học ít tiết buổi chiều hơn.
    final morningStart = level == EducationLevel.primary ? 7 * 60 + 30 : 7 * 60;
    final morningCount = level == EducationLevel.primary ? 4 : 5;
    final afternoonCount = level == EducationLevel.primary ? 3 : 4;

    final slots = <PeriodSlot>[];
    var cursor = morningStart;
    for (var i = 1; i <= morningCount; i++) {
      slots.add(
        PeriodSlot(
          index: i,
          dayPart: DayPart.morning,
          start: MinuteOfDay(cursor),
          end: MinuteOfDay(cursor + 45),
        ),
      );
      cursor += 45 + (i == 2 ? 20 : 5);
    }
    cursor = 13 * 60 + 30;
    for (var i = 1; i <= afternoonCount; i++) {
      slots.add(
        PeriodSlot(
          index: i,
          dayPart: DayPart.afternoon,
          start: MinuteOfDay(cursor),
          end: MinuteOfDay(cursor + 45),
        ),
      );
      cursor += 45 + (i == 2 ? 15 : 5);
    }
    return slots;
  }
}

/// Học kỳ trong một năm học (BR-14).
@immutable
class Term {
  const Term({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
  });

  final String id;
  final String name;
  final DateKey start;
  final DateKey end;

  bool contains(DateKey day) => day.isWithin(start, end);

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'start': start.iso,
    'end': end.iso,
  };

  static Term? fromJson(Map<String, Object?> json) {
    final start = DateKey.tryParse(json['start']);
    final end = DateKey.tryParse(json['end']);
    if (start == null || end == null) return null;
    if (end.isBefore(start)) return null;
    final id = asString(json['id']);
    return Term(
      id: id.isEmpty ? IdGen.next() : id,
      name: asString(json['name']),
      start: start,
      end: end,
    );
  }
}

/// Năm học (BR-14).
///
/// Tạo năm học mới không được xóa dữ liệu năm cũ (BRD quy tắc 7.3), nên mỗi
/// năm học là một bản ghi riêng và dữ liệu trỏ tới nó qua [id].
@immutable
class SchoolYear {
  const SchoolYear({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    this.terms = const [],
  });

  final String id;

  /// Tên năm học do người dùng nhập, ví dụ "2026-2027". Không tự dịch.
  final String name;
  final DateKey start;
  final DateKey end;
  final List<Term> terms;

  bool contains(DateKey day) => day.isWithin(start, end);

  /// Tuần học thứ mấy của năm học: tuần chứa ngày khai giảng [start] là tuần 1.
  /// Trả null khi [day] nằm ngoài năm học.
  int? weekNumberOn(DateKey day, {int firstWeekday = DateTime.monday}) {
    if (!contains(day)) return null;
    final first = start.startOfWeek(firstWeekday: firstWeekday);
    final current = day.startOfWeek(firstWeekday: firstWeekday);
    return current.daysSince(first) ~/ 7 + 1;
  }

  /// Học kỳ chứa ngày đã cho, hoặc null nếu ngày nằm ngoài mọi học kỳ.
  Term? termOn(DateKey day) {
    for (final t in terms) {
      if (t.contains(day)) return t;
    }
    return null;
  }

  SchoolYear copyWith({
    String? name,
    DateKey? start,
    DateKey? end,
    List<Term>? terms,
  }) => SchoolYear(
    id: id,
    name: name ?? this.name,
    start: start ?? this.start,
    end: end ?? this.end,
    terms: terms ?? this.terms,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'start': start.iso,
    'end': end.iso,
    'terms': terms.map((t) => t.toJson()).toList(),
  };

  static SchoolYear? fromJson(Map<String, Object?> json) {
    final start = DateKey.tryParse(json['start']);
    final end = DateKey.tryParse(json['end']);
    if (start == null || end == null) return null;
    final id = asString(json['id']);
    return SchoolYear(
      id: id.isEmpty ? IdGen.next() : id,
      name: asString(json['name']),
      start: start,
      end: end,
      terms: asMapList(json['terms'])
          .map(Term.fromJson)
          .whereType<Term>()
          .toList(),
    );
  }
}
