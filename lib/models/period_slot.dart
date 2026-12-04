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
    // Thiếu khóa `part` thì mặc định buổi sáng (file cũ). Có khóa mà giá trị
    // không nhận ra thì bỏ bản ghi, không đoán thành buổi sáng.
    final rawPart = json['part'];
    final dayPart = rawPart == null
        ? DayPart.morning
        : enumFromNameOrNull(DayPart.values, rawPart);
    if (dayPart == null) return null;
    return PeriodSlot(
      index: index,
      dayPart: dayPart,
      start: start,
      end: end,
    );
  }

  /// Nghỉ giữa hai tiết liền nhau (phút).
  static const int shortBreakMinutes = 5;

  /// Số phút một tiết theo cấp học: tiểu học 35, THCS và THPT 45 (Chương trình
  /// giáo dục phổ thông 2018, Thông tư 32/2018/TT-BGDĐT, Phần IV).
  static int lengthFor(EducationLevel level) =>
      level == EducationLevel.primary ? 35 : 45;

  /// Khung giờ mặc định cho trường học hai buổi ở Việt Nam.
  ///
  /// Chỉ là điểm bắt đầu để người dùng sửa, KHÔNG phải quy định. Chưa thấy văn
  /// bản nào quy định số phút ra chơi. Mẫu này nằm trong khoảng 15 đến 30 phút
  /// thấy ở các trường công lập đã khảo sát (xem docs/TKB_THUC_TE_DANH_GIA.md).
  /// Sáng 5 tiết, chiều 4 tiết (tiểu học 4 và 3), nghỉ 5 phút giữa các tiết và
  /// nghỉ dài hơn sau tiết thứ hai của mỗi buổi.
  static List<PeriodSlot> defaultsFor(EducationLevel level) {
    // Tiểu học vào học muộn hơn một chút và học ít tiết buổi chiều hơn.
    final primary = level == EducationLevel.primary;
    return layout(
      template: PeriodTemplate.standard,
      lengthMinutes: lengthFor(level),
      morningStart: primary ? 7 * 60 + 30 : 7 * 60,
      morningCount: primary ? 4 : 5,
      afternoonStart: 13 * 60 + 30,
      afternoonCount: primary ? 3 : 4,
    );
  }

  /// Dựng khung giờ hai buổi theo một [template].
  ///
  /// Mỗi buổi bắt đầu từ giờ cho trước, các tiết dài [lengthMinutes] phút, nghỉ
  /// [shortBreakMinutes] phút giữa hai tiết, riêng chỗ ra chơi lớn thì theo mẫu.
  /// Tiết nào kết thúc sau 23:59 thì bỏ, để không tạo giờ không hợp lệ.
  static List<PeriodSlot> layout({
    required PeriodTemplate template,
    required int lengthMinutes,
    required int morningStart,
    required int morningCount,
    required int afternoonStart,
    required int afternoonCount,
  }) {
    final slots = <PeriodSlot>[];
    void fill(DayPart part, int start, int count, int breakAfter, int longBreak) {
      var cursor = start;
      for (var i = 1; i <= count; i++) {
        final end = cursor + lengthMinutes;
        if (cursor < 0 || end > 24 * 60 - 1) break;
        slots.add(
          PeriodSlot(
            index: i,
            dayPart: part,
            start: MinuteOfDay(cursor),
            end: MinuteOfDay(end),
          ),
        );
        cursor = end + (i == breakAfter ? longBreak : shortBreakMinutes);
      }
    }

    fill(
      DayPart.morning,
      morningStart,
      morningCount,
      template.morningAfter,
      template.morningMinutes,
    );
    fill(
      DayPart.afternoon,
      afternoonStart,
      afternoonCount,
      template.afternoonAfter,
      template.afternoonMinutes,
    );
    return slots;
  }

  /// Áp một mẫu giờ học lên khung giờ hiện có (BR-24).
  ///
  /// Giữ giờ bắt đầu và số tiết của mỗi buổi đang có (số tiết là số thứ tự lớn
  /// nhất), nên các tiết học đã xếp vẫn trúng ô cũ: tiết gắn với buổi và số
  /// tiết, không gắn với giờ. Chiều dài tiết theo cấp học. Buổi tối giữ nguyên.
  /// Buổi chưa có tiết nào thì lấy giờ bắt đầu và số tiết của khung mặc định.
  static List<PeriodSlot> applyTemplate(
    List<PeriodSlot> current,
    EducationLevel level,
    PeriodTemplate template,
  ) {
    final defaults = defaultsFor(level);

    int startOf(DayPart part) {
      PeriodSlot? first;
      for (final s in current) {
        if (s.dayPart == part && (first == null || s.index < first.index)) {
          first = s;
        }
      }
      first ??= defaults.firstWhere((s) => s.dayPart == part);
      return first.start.minutes;
    }

    int countOf(DayPart part) {
      var max = 0;
      for (final s in current) {
        if (s.dayPart == part && s.index > max) max = s.index;
      }
      if (max > 0) return max;
      return defaults.where((s) => s.dayPart == part).length;
    }

    final built = layout(
      template: template,
      lengthMinutes: lengthFor(level),
      morningStart: startOf(DayPart.morning),
      morningCount: countOf(DayPart.morning),
      afternoonStart: startOf(DayPart.afternoon),
      afternoonCount: countOf(DayPart.afternoon),
    );
    return [
      ...built,
      for (final s in current)
        if (s.dayPart == DayPart.evening) s,
    ];
  }
}

/// Mẫu giờ học để chọn nhanh (BR-24).
///
/// Các mẫu lấy từ một khảo sát nhỏ ở vài trường (không phải mẫu ngẫu nhiên và
/// không phải quy định của Bộ Giáo dục và Đào tạo). Mẫu chỉ điền sẵn giờ; người
/// dùng vẫn sửa được từng tiết. Không lưu vào dữ liệu, nên đổi tên được.
enum PeriodTemplate {
  /// Mặc định của app: ra chơi 20 phút buổi sáng, 15 phút buổi chiều, sau tiết 2.
  standard(2, 20, 2, 15),

  /// Ra chơi 15 phút sau tiết 2, cả hai buổi.
  recess15After2(2, 15, 2, 15),

  /// Ra chơi 30 phút sau tiết 2, cả hai buổi.
  recess30After2(2, 30, 2, 30),

  /// Ra chơi 15 phút sau tiết 3, cả hai buổi.
  recess15After3(3, 15, 3, 15),

  /// Không có ra chơi lớn, chỉ nghỉ 5 phút giữa các tiết.
  noLongRecess(0, 0, 0, 0);

  const PeriodTemplate(
    this.morningAfter,
    this.morningMinutes,
    this.afternoonAfter,
    this.afternoonMinutes,
  );

  /// Ra chơi lớn buổi sáng sau tiết này (0 là không có) và dài bao nhiêu phút.
  final int morningAfter;
  final int morningMinutes;

  /// Như trên, cho buổi chiều.
  final int afternoonAfter;
  final int afternoonMinutes;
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
    // Năm học kết thúc trước ngày bắt đầu là dữ liệu hỏng: bỏ bản ghi, giống
    // [Term]. Giữ lại thì không ngày nào "nằm trong" năm học, nên số tuần học
    // không bao giờ hiện (F-17).
    if (end.isBefore(start)) return null;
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
