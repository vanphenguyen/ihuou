import 'package:flutter/foundation.dart';

import 'bell_schedule.dart';
import 'date_key.dart';
import 'ids.dart';

/// Một mốc đổi mùa (BR-25): từ ngày [day] tháng [month] trở đi dùng khung giờ
/// [scheduleId]. Lặp lại hằng năm, nên không có năm.
@immutable
class SeasonRule {
  const SeasonRule({
    required this.month,
    required this.day,
    required this.scheduleId,
  });

  final int month;
  final int day;
  final String scheduleId;

  /// Vị trí trong năm để so sánh hai mốc (tháng trước, rồi ngày).
  int get order => month * 100 + day;

  Map<String, Object?> toJson() => {
    'm': month,
    'd': day,
    'sched': scheduleId,
  };

  /// Ngày không có thật (30/2, 31/4, tháng 13) thì bỏ mốc.
  static SeasonRule? fromJson(Map<String, Object?> json) {
    final m = json['m'];
    final d = json['d'];
    final id = asString(json['sched']);
    if (m is! int || d is! int || id.isEmpty) return null;
    if (m < 1 || m > 12 || d < 1) return null;
    // Năm 2024 nhuận, nên 29/2 hợp lệ; DateTime bắt ngày không có thật.
    final probe = DateTime(2024, m, d);
    if (probe.month != m || probe.day != d) return null;
    return SeasonRule(month: m, day: d, scheduleId: id);
  }

  @override
  bool operator ==(Object other) =>
      other is SeasonRule &&
      other.month == month &&
      other.day == day &&
      other.scheduleId == scheduleId;

  @override
  int get hashCode => Object.hash(month, day, scheduleId);
}

/// Cấu hình khung giờ học của một hồ sơ (BR-25).
///
/// Rỗng ([schedules] trống) nghĩa là hồ sơ chưa dùng tính năng này và vẫn dùng
/// khung giờ cũ `StudentProfile.periods` đúng như trước (tương thích ngược:
/// không có bước chuyển dữ liệu).
@immutable
class BellConfig {
  const BellConfig({
    this.schedules = const [],
    this.activeId,
    this.seasonAuto = false,
    this.rules = const [],
    this.weekdays = const {},
    this.droppedOnRead = 0,
  });

  /// Số khung giờ hỏng đã bị bỏ ở lần đọc dữ liệu vừa rồi (F25-07). Chỉ để
  /// báo người dùng: không ghi xuống máy, không tính khi so sánh, và về 0 ở
  /// lần sửa kế tiếp.
  final int droppedOnRead;

  static const BellConfig empty = BellConfig();

  /// Mọi khung giờ của hồ sơ (bản sao từ mẫu hoặc do người dùng tạo).
  final List<BellSchedule> schedules;

  /// Khung giờ đang dùng. Null thì dùng khung giờ đầu tiên.
  final String? activeId;

  /// Tự đổi khung giờ theo các mốc [rules]. Mặc định tắt: không bao giờ tự đổi
  /// giờ học nếu người dùng chưa bật và tự đặt mốc (không dùng GPS).
  final bool seasonAuto;
  final List<SeasonRule> rules;

  /// Khung giờ riêng cho từng thứ (1 = thứ Hai ... 7 = Chủ nhật). Thứ không có
  /// ở đây thì theo cấu hình chung.
  final Map<int, String> weekdays;

  bool get isEmpty => schedules.isEmpty;

  BellSchedule? scheduleById(String? id) {
    if (id == null) return null;
    for (final s in schedules) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Khung giờ đang dùng, hoặc null nếu hồ sơ chưa có khung giờ nào.
  BellSchedule? get active {
    if (schedules.isEmpty) return null;
    return scheduleById(activeId) ?? schedules.first;
  }

  /// Khung giờ có hiệu lực vào ngày [day]. Thứ tự ưu tiên:
  ///  1. khung giờ gán riêng cho thứ của ngày đó;
  ///  2. khung giờ của mốc đổi mùa gần nhất đã qua (nếu bật tự đổi);
  ///  3. khung giờ đang dùng.
  /// Null nếu hồ sơ chưa có khung giờ nào (dùng khung giờ cũ).
  BellSchedule? resolve(DateKey day) {
    if (schedules.isEmpty) return null;
    final perDay = scheduleById(weekdays[day.weekday]);
    if (perDay != null) return perDay;
    return resolveGeneral(day);
  }

  /// Khung giờ CHUNG có hiệu lực vào ngày [day]: bỏ qua phép gán theo thứ.
  ///  1. khung giờ của mốc đổi mùa gần nhất đã qua (nếu bật tự đổi);
  ///  2. khung giờ đang dùng.
  /// Mã chia sẻ dùng hàm này (F25-13): một ngày có khung giờ riêng (ví dụ thứ
  /// Bảy rút gọn) không được thành giờ của cả tuần ở máy người nhận.
  /// Null nếu hồ sơ chưa có khung giờ nào.
  BellSchedule? resolveGeneral(DateKey day) {
    if (schedules.isEmpty) return null;
    if (seasonAuto && rules.isNotEmpty) {
      final sorted = [...rules]..sort((a, b) => a.order.compareTo(b.order));
      final today = day.month * 100 + day.day;
      SeasonRule? chosen;
      for (final r in sorted) {
        if (r.order <= today) chosen = r;
      }
      // Trước mốc đầu tiên của năm: vẫn đang dùng mốc cuối của năm trước.
      chosen ??= sorted.last;
      final bySeason = scheduleById(chosen.scheduleId);
      if (bySeason != null) return bySeason;
    }
    return active;
  }

  /// Số chỗ đang tham chiếu tới khung giờ [id]: các mốc đổi mùa và các thứ được
  /// gán riêng. Dùng để báo người dùng trước khi xóa.
  int referencesTo(String id) =>
      rules.where((r) => r.scheduleId == id).length +
      weekdays.values.where((v) => v == id).length;

  /// Bỏ khung giờ [id] và mọi chỗ tham chiếu tới nó (mốc đổi mùa, gán theo
  /// thứ). Khung giờ đang dùng bị xóa thì chuyển về khung giờ đầu tiên còn lại.
  /// Hết khung giờ thì quay về trạng thái rỗng (dùng khung giờ cũ).
  BellConfig without(String id) {
    final left = [
      for (final s in schedules)
        if (s.id != id) s,
    ];
    if (left.isEmpty) return empty;
    return BellConfig(
      schedules: left,
      activeId: activeId == id ? null : activeId,
      seasonAuto: seasonAuto,
      rules: [
        for (final r in rules)
          if (r.scheduleId != id) r,
      ],
      weekdays: {
        for (final e in weekdays.entries)
          if (e.value != id) e.key: e.value,
      },
    );
  }

  BellConfig copyWith({
    List<BellSchedule>? schedules,
    String? activeId,
    bool? seasonAuto,
    List<SeasonRule>? rules,
    Map<int, String>? weekdays,
    bool clearActive = false,
  }) => BellConfig(
    schedules: schedules ?? this.schedules,
    activeId: clearActive ? null : (activeId ?? this.activeId),
    seasonAuto: seasonAuto ?? this.seasonAuto,
    rules: rules ?? this.rules,
    weekdays: weekdays ?? this.weekdays,
  );

  Map<String, Object?> toJson() => {
    'schedules': schedules.map((s) => s.toJson()).toList(),
    if (activeId != null) 'active': activeId,
    if (seasonAuto) 'auto': true,
    if (rules.isNotEmpty) 'rules': rules.map((r) => r.toJson()).toList(),
    if (weekdays.isNotEmpty)
      'days': {for (final e in weekdays.entries) '${e.key}': e.value},
  };

  /// Đọc cấu hình. Dữ liệu sai thì bỏ (không đổi thành dữ liệu khác):
  ///  - khung giờ hỏng hoặc trùng mã: bỏ, giữ bản đầu;
  ///  - mốc đổi mùa hoặc phép gán theo thứ trỏ tới khung giờ không còn: bỏ;
  ///  - thứ ngoài 1..7: bỏ;
  ///  - mã đang dùng trỏ tới khung giờ không còn: coi như chưa chọn.
  static BellConfig fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final json = raw.cast<String, Object?>();

    final seen = <String>{};
    final schedules = <BellSchedule>[];
    var dropped = 0;
    for (final item in asMapList(json['schedules'])) {
      final s = BellSchedule.fromJson(item);
      if (s == null) {
        // Khung giờ hỏng (ví dụ truy bài sai): bỏ cả khung, và đếm để báo.
        dropped++;
      } else if (seen.add(s.id)) {
        schedules.add(s);
      }
    }
    if (schedules.isEmpty) {
      return dropped == 0 ? empty : BellConfig(droppedOnRead: dropped);
    }

    final active = asStringOrNull(json['active']);
    final rules = <SeasonRule>[
      for (final item in asMapList(json['rules']))
        if (SeasonRule.fromJson(item) case final r? when seen.contains(r.scheduleId))
          r,
    ];

    final weekdays = <int, String>{};
    final days = json['days'];
    if (days is Map) {
      for (final e in days.entries) {
        final day = int.tryParse('${e.key}');
        final id = e.value;
        if (day == null || day < 1 || day > 7) continue;
        if (id is String && seen.contains(id)) weekdays[day] = id;
      }
    }

    return BellConfig(
      schedules: schedules,
      activeId: active != null && seen.contains(active) ? active : null,
      seasonAuto: json['auto'] == true,
      rules: rules,
      weekdays: weekdays,
      droppedOnRead: dropped,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BellConfig &&
      listEquals(other.schedules, schedules) &&
      other.activeId == activeId &&
      other.seasonAuto == seasonAuto &&
      listEquals(other.rules, rules) &&
      mapEquals(other.weekdays, weekdays);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(schedules),
    activeId,
    seasonAuto,
    Object.hashAll(rules),
    Object.hashAll(weekdays.entries.map((e) => Object.hash(e.key, e.value))),
  );
}
