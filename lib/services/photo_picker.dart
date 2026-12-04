import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

/// Chọn một ảnh từ thư viện ảnh của máy (BR-21).
///
/// Trên iPhone và iPad, lệnh này mở bộ chọn ảnh của hệ điều hành (PHPicker).
/// Bộ chọn chạy ngoài app: app KHÔNG xin quyền Thư viện ảnh và không đọc được
/// các ảnh khác, chỉ nhận đúng một ảnh người dùng chạm vào. Vì vậy
/// `Info.plist` không có khóa quyền Ảnh hay Camera cho việc này.
///
/// Không dùng gói `image_picker` hay `file_picker`: chúng kéo theo mã Camera và
/// Photos, và Apple từng từ chối app vì thiếu khóa quyền (lỗi ITMS-90683).
abstract class PhotoPicker {
  /// Ảnh người dùng chọn, hoặc null nếu người dùng bấm Hủy.
  ///
  /// Ném lỗi nếu không mở được ảnh.
  Future<Uint8List?> pickImage();
}

/// Cách chọn ảnh thật của app.
class SystemPhotoPicker implements PhotoPicker {
  const SystemPhotoPicker();

  static const MethodChannel _channel = MethodChannel('ihuou/photo_picker');

  /// Ảnh lớn hơn mức này không đọc vào bộ nhớ (bản dùng bộ chọn file).
  static const int _maxFileBytes = 40 * 1024 * 1024;

  @override
  Future<Uint8List?> pickImage() async {
    try {
      return await _channel.invokeMethod<Uint8List>('pickImage');
    } on MissingPluginException {
      // Máy không có bộ chọn ảnh riêng (web, máy tính khi thử): dùng bộ chọn
      // file có sẵn.
      return _pickFromFiles();
    }
  }

  Future<Uint8List?> _pickFromFiles() async {
    const images = XTypeGroup(
      label: 'images',
      extensions: ['jpg', 'jpeg', 'png', 'heic', 'webp'],
      uniformTypeIdentifiers: ['public.image'],
    );
    final file = await openFile(acceptedTypeGroups: [images]);
    if (file == null) return null;
    if (await file.length() > _maxFileBytes) {
      throw const FormatException('image too large');
    }
    return file.readAsBytes();
  }
}
