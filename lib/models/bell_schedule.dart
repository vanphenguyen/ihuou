import 'package:flutter/foundation.dart';

import 'date_key.dart';
import 'enums.dart';
import 'ids.dart';

/// Khung giờ học của trường (BR-25).
///
/// Ba thứ khác nhau, không được trộn:
///  - khung giờ (file này): các buổi, số tiết, thời lượng, giờ nghỉ;
///  - tiết học trong thời khóa biểu (`Lesson`): môn nào học ở buổi nào, tiết
///    thứ mấy, KHÔNG đổi khi đổi khung giờ;
///  - giờ thực tế: giờ của một tiết vào một ngày cụ thể, tính khi hiển thị.
///
/// Mọi lớp ở đây bất biến. Mẫu có sẵn (`BellTemplates`) cũng chỉ là các đối
/// tượng này; sửa mẫu là sửa BẢN SAO nằm trong hồ sơ.

/// Một tiết học: dài bao lâu, nghỉ bao lâu sau nó, và nghỉ đó là gì.
@immutable
class BellPeriod {
  const BellPeriod({
    required this.minutes,
    this.gapAfter = 0,
    this.recess = false,
    this.startAt,
  });

  /// Số phút nhiều nhất của một tiết hay một khoảng nghỉ. Dùng chung cho lúc
  /// lưu (màn sửa khung giờ) và lúc đọc ([fromJson]) (F25-06).
  static const int maxMinutes = 600;

  /// Thời lượng tiết (phút), lớn hơn 0.
  final int minutes;

  /// Nghỉ sau tiết này (phút), 0 nếu không nghỉ. Tiết cuối buổi không dùng.
  final int gapAfter;

  /// Khoảng nghỉ sau tiết là "ra chơi" (true) hay "chuyển tiết" (false).
  final bool recess;

  /// Giờ bắt đầu do người dùng sửa tay. Null thì tiết bắt đầu ngay sau khoảng
  /// nghỉ của tiết trước (hoặc đúng giờ vào buổi nếu là tiết đầu).
  final MinuteOfDay? startAt;

  BellPeriod copyWith({
    int? minutes,
    int? gapAfter,
    bool? recess,
    MinuteOfDay? startAt,
    bool clearStartAt = false,
  }) => BellPeriod(
    minutes: minutes ?? this.minutes,
    gapAfter: gapAfter ?? this.gapAfter,
    recess: recess ?? this.recess,
    startAt: clearStartAt ? null : (startAt ?? this.startAt),
  );

  Map<String, Object?> toJson() => {
    'len': minutes,
    if (gapAfter != 0) 'gap': gapAfter,
    if (recess) 'recess': true,
    if (startAt != null) 'at': startAt!.minutes,
  };

  /// Giá trị có khóa mà sai thì bỏ cả tiết (người đọc sẽ bỏ cả khung giờ),
  /// không kẹp về giá trị gần đúng.
  static BellPeriod? fromJson(Map<String, Object?> json) {
    final len = json['len'];
    if (len is! int || len < 1 || len > maxMinutes) return null;
    final gap = json.containsKey('gap') ? json['gap'] : 0;
    if (gap is! int || gap < 0 || gap > maxMinutes) return null;
    final recessRaw = json['recess'];
    if (recessRaw != null && recessRaw is! bool) return null;
    MinuteOfDay? at;
    if (json['at'] != null) {
      at = MinuteOfDay.tryParse(json['at']);
      if (at == null) return null;
    }
    return BellPeriod(
      minutes: len,
      gapAfter: gap,
      recess: recessRaw == true,
      startAt: at,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BellPeriod &&
      other.minutes == minutes &&
      other.gapAfter == gapAfter &&
      other.recess == recess &&
      other.startAt == startAt;

  @override
  int get hashCode => Object.hash(minutes, gapAfter, recess, startAt);
}

/// Một buổi học: sáng, chiều hoặc tối.
@immutable
class BellSession {
  const BellSession({
    required this.part,
    required this.start,
    required this.periods,
    this.prepMinutes = 0,
  });

  /// Truy bài dài nhất (phút) đọc được từ dữ liệu.
  static const int maxPrepMinutes = 120;

  /// Số tiết nhiều nhất của một buổi. Dùng chung cho lúc LƯU (nút "Thêm tiết",
  /// `AppController.saveBellSchedule`) và lúc ĐỌC ([fromJson]), để không lưu
  /// được thứ mà lần mở app sau sẽ bỏ (F25-06).
  static const int maxPeriods = 30;

  final DayPart part;

  /// Giờ vào học của tiết đầu tiên.
  final MinuteOfDay start;
  final List<BellPeriod> periods;

  /// Truy bài (phút) ngay trước tiết đầu, 0 nếu không có. Truy bài KHÔNG phải
  /// tiết học: không xếp môn, không có lời nhắc tiết. Giờ của tiết 1 vẫn là
  /// [start], nên thêm hay bỏ truy bài không làm dịch giờ của tiết nào.
  final int prepMinutes;

  /// Giờ bắt đầu truy bài (bằng [start] nếu không có truy bài).
  int get prepStartMin => start.minutes - prepMinutes;

  BellSession copyWith({
    MinuteOfDay? start,
    List<BellPeriod>? periods,
    int? prepMinutes,
  }) => BellSession(
    part: part,
    start: start ?? this.start,
    periods: periods ?? this.periods,
    prepMinutes: prepMinutes ?? this.prepMinutes,
  );

  Map<String, Object?> toJson() => {
    'part': part.name,
    'start': start.minutes,
    if (prepMinutes != 0) 'prep': prepMinutes,
    'periods': periods.map((p) => p.toJson()).toList(),
  };

  /// Buổi không có tiết nào, hoặc có tiết hỏng, thì bỏ cả buổi. Truy bài có
  /// khóa mà sai (không phải số nguyên 0..120) cũng bỏ cả buổi, không kẹp.
  /// Thiếu khóa (dữ liệu cũ) là không có truy bài.
  static BellSession? fromJson(Map<String, Object?> json) {
    final part = enumFromNameOrNull(DayPart.values, json['part']);
    final start = MinuteOfDay.tryParse(json['start']);
    if (part == null || start == null) return null;
    final prep = json.containsKey('prep') ? json['prep'] : 0;
    if (prep is! int || prep < 0 || prep > maxPrepMinutes) return null;
    final raw = asMapList(json['periods']);
    if (raw.isEmpty || raw.length > maxPeriods) return null;
    final periods = <BellPeriod>[];
    for (final item in raw) {
      final p = BellPeriod.fromJson(item);
      if (p == null) return null;
      periods.add(p);
    }
    return BellSession(
      part: part,
      start: start,
      periods: periods,
      prepMinutes: prep,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BellSession &&
      other.part == part &&
      other.start == start &&
      other.prepMinutes == prepMinutes &&
      listEquals(other.periods, periods);

  @override
  int get hashCode =>
      Object.hash(part, start, prepMinutes, Object.hashAll(periods));
}

/// Một khung giờ học hoàn chỉnh của trường: tên và các buổi.
@immutable
class BellSchedule {
  const BellSchedule({
    required this.id,
    required this.name,
    required this.sessions,
    this.templateId,
  });

  final String id;

  /// Tên do người dùng đặt (hoặc tên mẫu lúc tạo). Không dịch.
  final String name;

  /// Mã mẫu gốc nếu khung giờ này được tạo từ mẫu; chỉ để ghi nhớ nguồn.
  final String? templateId;

  /// Tối đa một buổi mỗi loại, sắp theo thứ tự sáng, chiều, tối.
  final List<BellSession> sessions;

  BellSession? session(DayPart part) {
    for (final s in sessions) {
      if (s.part == part) return s;
    }
    return null;
  }

  BellSchedule copyWith({
    String? name,
    List<BellSession>? sessions,
    String? templateId,
    bool clearTemplate = false,
  }) => BellSchedule(
    id: id,
    name: name ?? this.name,
    sessions: sessions ?? this.sessions,
    templateId: clearTemplate ? null : (templateId ?? this.templateId),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (templateId != null) 'tpl': templateId,
    'sessions': sessions.map((s) => s.toJson()).toList(),
  };

  /// Khung giờ không đọc được (có buổi hỏng, trùng loại buổi, rỗng) thì bỏ cả
  /// khung giờ: bỏ riêng một buổi sẽ âm thầm đổi giờ học của người dùng.
  static BellSchedule? fromJson(Map<String, Object?> json) {
    final id = asString(json['id']);
    if (id.isEmpty) return null;
    final raw = asMapList(json['sessions']);
    if (raw.isEmpty || raw.length > DayPart.values.length) return null;
    final sessions = <BellSession>[];
    for (final item in raw) {
      final s = BellSession.fromJson(item);
      if (s == null || sessions.any((x) => x.part == s.part)) return null;
      sessions.add(s);
    }
    sessions.sort((a, b) => a.part.index.compareTo(b.part.index));
    return BellSchedule(
      id: id,
      name: asString(json['name']),
      templateId: asStringOrNull(json['tpl']),
      sessions: sessions,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BellSchedule &&
      other.id == id &&
      other.name == name &&
      other.templateId == templateId &&
      listEquals(other.sessions, sessions);

  @override
  int get hashCode =>
      Object.hash(id, name, templateId, Object.hashAll(sessions));
}
