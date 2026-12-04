import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';

/// Một ngày trên lịch, không có giờ và không có múi giờ.
///
/// Dùng kiểu riêng thay cho [DateTime] vì lịch học chỉ quan tâm tới ngày. Dùng
/// [DateTime] cho việc này dễ sinh lỗi lệch một ngày khi máy đổi múi giờ hoặc
/// khi giờ mùa hè thay đổi.
///
/// Ghi vào JSON dưới dạng `YYYY-MM-DD`.
@immutable
class DateKey implements Comparable<DateKey> {
  const DateKey(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  /// Ngày hôm nay theo giờ máy.
  ///
  /// Đọc qua `clock` thay vì `DateTime.now()` để test và công cụ chụp ảnh cố
  /// định được ngày (`withClock`). Khi chạy thật, `clock.now()` chính là giờ máy.
  factory DateKey.today() => DateKey.fromDateTime(clock.now());

  factory DateKey.fromDateTime(DateTime d) => DateKey(d.year, d.month, d.day);

  /// Đọc chuỗi `YYYY-MM-DD`. Trả về null nếu chuỗi không hợp lệ, để chỗ gọi
  /// quyết định xử lý thế nào (BRD 8.3: dữ liệu hỏng không được làm app văng).
  static DateKey? tryParse(Object? value) {
    if (value is! String) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    if (m < 1 || m > 12 || d < 1 || d > 31) return null;
    // Chặn ngày không tồn tại, ví dụ 31/02: DateTime tự dồn sang tháng sau.
    final probe = DateTime(y, m, d);
    if (probe.year != y || probe.month != m || probe.day != d) return null;
    return DateKey(y, m, d);
  }

  String get iso =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  DateTime toDateTime() => DateTime(year, month, day);

  /// Thứ trong tuần theo quy ước của Dart: 1 = thứ Hai ... 7 = Chủ nhật.
  int get weekday => toDateTime().weekday;

  /// Cộng [days] ngày (âm cũng được). Tính trên lịch UTC: cộng `Duration` vào
  /// giờ máy sẽ sai một ngày ở múi giờ có giờ mùa hè (ngày dài 23 hoặc 25 giờ).
  DateKey addDays(int days) {
    final d = DateTime.utc(year, month, day + days);
    return DateKey(d.year, d.month, d.day);
  }

  /// Số ngày từ [other] tới ngày này. Tính trên giờ UTC để không bị ảnh hưởng
  /// bởi giờ mùa hè.
  int daysSince(DateKey other) {
    final a = DateTime.utc(year, month, day);
    final b = DateTime.utc(other.year, other.month, other.day);
    return a.difference(b).inDays;
  }

  /// Ngày thứ Hai của tuần chứa ngày này.
  DateKey startOfWeek({int firstWeekday = DateTime.monday}) {
    final shift = (weekday - firstWeekday + 7) % 7;
    return addDays(-shift);
  }

  bool isBefore(DateKey other) => compareTo(other) < 0;
  bool isAfter(DateKey other) => compareTo(other) > 0;

  /// Ngày này có nằm trong khoảng [from]..[to] (tính cả hai đầu) hay không.
  /// [to] để null nghĩa là khoảng chỉ có một ngày [from].
  bool isWithin(DateKey from, DateKey? to) {
    if (isBefore(from)) return false;
    final end = to ?? from;
    return !isAfter(end);
  }

  @override
  int compareTo(DateKey other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) =>
      other is DateKey &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => iso;
}

/// Giờ trong ngày, tính bằng số phút kể từ 00:00.
///
/// Lưu bằng số nguyên để file sao lưu không phụ thuộc định dạng giờ của máy.
@immutable
class MinuteOfDay implements Comparable<MinuteOfDay> {
  const MinuteOfDay(this.minutes);

  factory MinuteOfDay.of(int hour, int minute) =>
      MinuteOfDay(hour * 60 + minute);

  /// Đọc số phút từ JSON. Ngoài khoảng 0..1439 hoặc không phải số nguyên thì
  /// trả null (không kẹp), để chỗ gọi bỏ bản ghi.
  static MinuteOfDay? tryParse(Object? value) {
    if (value is! int) return null;
    if (value < 0 || value > 24 * 60 - 1) return null;
    return MinuteOfDay(value);
  }

  final int minutes;

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  MinuteOfDay addMinutes(int delta) =>
      MinuteOfDay((minutes + delta).clamp(0, 24 * 60 - 1));

  @override
  int compareTo(MinuteOfDay other) => minutes.compareTo(other.minutes);

  @override
  bool operator ==(Object other) =>
      other is MinuteOfDay && other.minutes == minutes;

  @override
  int get hashCode => minutes.hashCode;

  @override
  String toString() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}
