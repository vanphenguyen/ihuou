import 'package:flutter/foundation.dart';

/// Khung của ảnh đại diện (BR-21).
///
/// JSON sao lưu lưu theo `enum.name`. Thêm giá trị mới ở cuối được, không đổi
/// tên hay bỏ giá trị cũ (xem CLAUDE.md).
enum AvatarShape {
  /// Cắt tròn: ảnh lưu có bốn góc trong suốt.
  circle,

  /// Cắt vuông: ảnh lưu kín, khi hiện được bo góc kiểu iOS.
  square,
}

/// Đọc tên khung từ JSON. Giá trị lạ hoặc thiếu trả null, nghĩa là hồ sơ
/// không có ảnh đại diện (dùng hình linh vật mặc định). Không đoán thành khung
/// khác.
AvatarShape? avatarShapeFromName(Object? value) {
  if (value is! String) return null;
  for (final shape in AvatarShape.values) {
    if (shape.name == value) return shape;
  }
  return null;
}

/// Ảnh đại diện đã cắt xong của một hồ sơ: ảnh PNG và khung đã chọn.
///
/// Ảnh chỉ nằm trong thư mục riêng của app trên máy. Nó không thuộc
/// `StudentProfile`, nên không bao giờ lọt vào mã chia sẻ, PDF hay ảnh xuất.
@immutable
class AvatarImage {
  const AvatarImage({required this.bytes, required this.shape});

  /// Dữ liệu PNG, vuông, [avatarPixels] điểm ảnh mỗi cạnh.
  final Uint8List bytes;
  final AvatarShape shape;
}

/// Số điểm ảnh mỗi cạnh của ảnh đại diện lưu trên máy.
const int avatarPixels = 384;

/// Ảnh đại diện lớn hơn mức này (byte) bị coi là hỏng và bỏ qua. Ảnh 384x384
/// thật chỉ vài trăm KB, nên mức này chặn file sao lưu bị chèn dữ liệu lạ.
const int avatarMaxBytes = 1024 * 1024;

const List<int> _pngSignature = [137, 80, 78, 71, 13, 10, 26, 10];

/// Dữ liệu có mở đầu của một file PNG hay không.
bool looksLikePng(Uint8List bytes) {
  if (bytes.length < _pngSignature.length) return false;
  for (var i = 0; i < _pngSignature.length; i++) {
    if (bytes[i] != _pngSignature[i]) return false;
  }
  return true;
}

final RegExp _safeIdPattern = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

/// Mã hồ sơ dùng làm tên file được không.
///
/// Mã do app sinh luôn hợp lệ. Mã đọc từ file sao lưu thì không tin được: một
/// mã như `../x` sẽ ghi ra ngoài thư mục ảnh. Mã không hợp lệ chỉ đơn giản là
/// không có ảnh đại diện.
bool isSafeAvatarId(String id) => _safeIdPattern.hasMatch(id);
