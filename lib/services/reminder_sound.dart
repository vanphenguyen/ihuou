import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

/// Âm vui nhộn của lời nhắc (BR-07).
///
/// iOS chỉ phát âm thông báo riêng nếu file nằm trong gói app hoặc trong thư
/// mục `Library/Sounds` của app. File trong assets của Flutter không nằm ở hai
/// chỗ đó, nên lúc mở app ta chép file sang `Library/Sounds`. Làm bằng Dart
/// như vậy khỏi phải sửa `project.pbxproj` từ máy Windows.
///
/// Nếu chép không được (web, test, lỗi ghi file), [install] trả về false và
/// thông báo dùng âm mặc định của iPhone. Không bao giờ để lỗi âm làm mất lời
/// nhắc.
class ReminderSound {
  const ReminderSound._();

  /// Tên file âm, đúng như trong `assets/sounds/`. iOS nhận WAV 16-bit.
  static const String fileName = 'ihuou_reminder.wav';

  /// Đường dẫn trong assets của Flutter.
  static const String assetPath = 'assets/sounds/$fileName';

  /// Chép âm sang `Library/Sounds` nếu chưa có hoặc đã khác bản trong app.
  ///
  /// [libraryDir] và [loadBytes] chỉ để test thay thế; chạy thật để trống.
  /// Trả về true khi file đã sẵn sàng ở đúng chỗ.
  static Future<bool> install({
    Directory? libraryDir,
    Future<List<int>> Function()? loadBytes,
  }) async {
    try {
      Directory? lib = libraryDir;
      if (lib == null) {
        if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return false;
        lib = await getLibraryDirectory();
      }
      final bytes =
          await (loadBytes ?? _loadAsset)();
      if (bytes.isEmpty) return false;

      final sounds = Directory('${lib.path}${Platform.pathSeparator}Sounds');
      await sounds.create(recursive: true);
      final file = File('${sounds.path}${Platform.pathSeparator}$fileName');
      // Đã có file cùng kích thước thì thôi, đỡ ghi lại mỗi lần mở app.
      if (await file.exists() && await file.length() == bytes.length) {
        return true;
      }
      await file.writeAsBytes(bytes, flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<List<int>> _loadAsset() async {
    final data = await rootBundle.load(assetPath);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }
}
