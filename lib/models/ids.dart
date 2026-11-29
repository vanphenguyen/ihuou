import 'dart:math';

/// Sinh mã định danh cho bản ghi mới.
///
/// Tự viết thay vì dùng gói uuid để app không phụ thuộc thêm thư viện cho một
/// việc nhỏ. Mã gồm thời điểm tạo (đổi sang hệ 36) và 6 ký tự ngẫu nhiên, nên
/// vừa khó trùng vừa sắp xếp được theo thứ tự tạo.
class IdGen {
  IdGen._();

  static final Random _rnd = Random();
  static const String _alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';

  /// Mã mới, ví dụ `m3k7p2-x8f1aq`.
  static String next() {
    final stamp = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    final tail = List.generate(
      6,
      (_) => _alphabet[_rnd.nextInt(_alphabet.length)],
    ).join();
    return '$stamp-$tail';
  }
}

/// Đọc chuỗi từ JSON. Trả về chuỗi rỗng nếu giá trị không phải chuỗi, để dữ
/// liệu hỏng không làm app văng (BRD 8.3).
String asString(Object? value, {String fallback = ''}) =>
    value is String ? value : fallback;

/// Đọc chuỗi không bắt buộc. Chuỗi rỗng coi như không có.
String? asStringOrNull(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

/// Đọc số nguyên từ JSON, kẹp trong khoảng cho phép.
int asInt(Object? value, {int fallback = 0, int? min, int? max}) {
  var out = fallback;
  if (value is int) {
    out = value;
  } else if (value is num) {
    out = value.round();
  } else if (value is String) {
    out = int.tryParse(value) ?? fallback;
  }
  if (min != null && out < min) out = min;
  if (max != null && out > max) out = max;
  return out;
}

/// Đọc giá trị đúng/sai từ JSON.
bool asBool(Object? value, {bool fallback = false}) =>
    value is bool ? value : fallback;

/// Đọc một danh sách map từ JSON. Bỏ qua phần tử không phải map.
List<Map<String, Object?>> asMapList(Object? value) {
  if (value is! List) return const [];
  return value.whereType<Map>().map((e) => e.cast<String, Object?>()).toList();
}
