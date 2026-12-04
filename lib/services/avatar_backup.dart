import 'dart:convert';
import 'dart:typed_data';

import '../models/avatar.dart';

/// Ảnh đại diện trong file sao lưu (BR-21, BR-19).
///
/// File sao lưu có thể kèm ảnh: khóa `avatars` ở cấp ngoài cùng, là bảng
/// `mã hồ sơ -> ảnh PNG mã hóa base64`. Khóa này không có trong mã chia sẻ
/// `IHUOU1`, file chia sẻ, PDF hay ảnh xuất. Bản app cũ đọc file sao lưu cũng
/// bỏ qua khóa này nên không bị lỗi.
const String avatarsKey = 'avatars';

/// Gắn ảnh vào chuỗi JSON sao lưu. Không có ảnh nào thì trả lại chuỗi cũ.
String attachAvatars(String json, Map<String, Uint8List> avatars) {
  if (avatars.isEmpty) return json;
  final decoded = jsonDecode(json);
  if (decoded is! Map) return json;
  final out = Map<String, Object?>.from(decoded.cast<String, Object?>());
  out[avatarsKey] = {
    for (final entry in avatars.entries) entry.key: base64Encode(entry.value),
  };
  return jsonEncode(out);
}

/// Đọc ảnh từ file sao lưu. Chỉ giữ ảnh hợp lệ của hồ sơ có trong
/// [profileIds].
///
/// File sao lưu không đáng tin hoàn toàn, nên mỗi ảnh đều bị kiểm: mã hồ sơ
/// phải an toàn để làm tên file, đúng là hồ sơ có trong file, base64 đọc được,
/// đúng đầu file PNG, không quá lớn. Ảnh nào sai thì bỏ riêng ảnh đó, hồ sơ
/// vẫn khôi phục bình thường và dùng hình mặc định.
Map<String, Uint8List> extractAvatars(String raw, Set<String> profileIds) {
  final Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } catch (_) {
    return const {};
  }
  if (decoded is! Map) return const {};
  final table = decoded[avatarsKey];
  if (table is! Map) return const {};

  // base64 dài hơn dữ liệu gốc khoảng 4/3 lần.
  final maxChars = avatarMaxBytes * 4 ~/ 3 + 16;
  final out = <String, Uint8List>{};
  for (final entry in table.entries) {
    final id = entry.key;
    final value = entry.value;
    if (id is! String || value is! String) continue;
    if (!isSafeAvatarId(id) || !profileIds.contains(id)) continue;
    if (value.length > maxChars) continue;
    final Uint8List bytes;
    try {
      bytes = base64Decode(value);
    } catch (_) {
      continue;
    }
    if (bytes.length > avatarMaxBytes || !looksLikePng(bytes)) continue;
    out[id] = bytes;
  }
  return out;
}
