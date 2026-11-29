import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

/// Đọc và ghi dữ liệu app trên máy.
///
/// Không máy chủ, không tài khoản (BRD DEC-03, DEC-04). Toàn bộ dữ liệu nằm
/// trong một khóa duy nhất của `shared_preferences` dưới dạng JSON.
///
/// GHI DỮ LIỆU PHẢI AN TOÀN: nếu JSON lưu bị hỏng, app phải mở được với dữ liệu
/// rỗng chứ không được văng (BRD 8.3). Mọi lỗi đọc đều bị bắt lại.
class AppStore {
  AppStore({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  /// Khóa lưu dữ liệu. Hậu tố `v1` là phiên bản schema: khi đổi cấu trúc dữ
  /// liệu theo cách không đọc được bằng code cũ thì tăng số này và viết hàm
  /// chuyển đổi, **không** âm thầm bỏ dữ liệu cũ.
  static const String dataKey = 'ihuou.data.v1';

  /// Phiên bản định dạng ghi trong chính file dữ liệu và file sao lưu.
  static const int formatVersion = 1;

  Future<AppData> load() async {
    try {
      final raw = await _prefs.getString(dataKey);
      if (raw == null || raw.isEmpty) return const AppData();
      return decode(raw);
    } catch (_) {
      // Dữ liệu hỏng hoặc không đọc được: mở app với dữ liệu rỗng. Không xóa
      // khóa cũ, để còn cơ hội cứu dữ liệu ở bản sau.
      return const AppData();
    }
  }

  Future<void> save(AppData data) async {
    await _prefs.setString(dataKey, encode(data));
  }

  /// Xóa toàn bộ dữ liệu. Chỉ gọi sau khi người dùng đã xác nhận
  /// (BRD quy tắc 7.11).
  Future<void> clear() async {
    await _prefs.remove(dataKey);
  }

  /// Chuyển dữ liệu thành chuỗi JSON, kèm phiên bản định dạng.
  static String encode(AppData data) => jsonEncode({
    'format': formatVersion,
    ...data.toJson(),
  });

  /// Đọc dữ liệu từ chuỗi JSON.
  ///
  /// Trả về dữ liệu rỗng nếu chuỗi không phải JSON hợp lệ hoặc không phải một
  /// đối tượng.
  static AppData decode(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return const AppData();
      return AppData.fromJson(decoded.cast<String, Object?>());
    } catch (_) {
      // Chuỗi không phải JSON: trả dữ liệu rỗng thay vì ném lỗi, để app vẫn mở
      // được (BRD 8.3).
      return const AppData();
    }
  }
}

/// Kết quả kiểm tra một file sao lưu hoặc một mã chia sẻ trước khi nhập.
///
/// BRD bắt buộc có bước xem trước và xác nhận trước khi ghi dữ liệu
/// (BR-09, BR-19, quy tắc 7.6), nên việc đọc và việc ghi phải tách rời.
class ImportPreview {
  const ImportPreview({
    required this.ok,
    this.data,
    this.error,
    this.formatVersion,
  });

  /// File đọc được và dùng được.
  final bool ok;

  /// Dữ liệu đã đọc, chỉ có khi [ok] là true.
  final AppData? data;

  /// Mã lỗi để giao diện tra ra câu thông báo đã dịch. Không phải câu tiếng
  /// Anh, vì chuỗi hiển thị không được viết trong code (BRD 8.6).
  final ImportError? error;

  final int? formatVersion;

  int get profileCount => data?.profiles.length ?? 0;

  int get lessonCount {
    final profiles = data?.profiles;
    if (profiles == null) return 0;
    var n = 0;
    for (final p in profiles) {
      n += p.lessons.length;
    }
    return n;
  }
}

/// Vì sao không nhập được dữ liệu.
enum ImportError {
  /// Không phải JSON, hoặc không phải một đối tượng JSON.
  notReadable,

  /// Đọc được nhưng không có hồ sơ nào.
  empty,

  /// Phiên bản định dạng mới hơn bản app đang dùng.
  tooNew,
}

/// Đọc và kiểm tra dữ liệu nhập vào, không ghi gì.
///
/// Dùng chung cho file sao lưu (BR-19) và mã chia sẻ ngoại tuyến (BR-11).
ImportPreview inspectImport(String raw) {
  Object? decoded;
  try {
    decoded = jsonDecode(raw);
  } catch (_) {
    return const ImportPreview(ok: false, error: ImportError.notReadable);
  }
  if (decoded is! Map) {
    return const ImportPreview(ok: false, error: ImportError.notReadable);
  }
  final map = decoded.cast<String, Object?>();

  final version = map['format'];
  final formatVersion = version is int ? version : 1;
  // Không đoán nội dung của định dạng chưa biết: báo rõ là file mới hơn app.
  if (formatVersion > AppStore.formatVersion) {
    return ImportPreview(
      ok: false,
      error: ImportError.tooNew,
      formatVersion: formatVersion,
    );
  }

  final data = AppData.fromJson(map);
  if (data.profiles.isEmpty) {
    return ImportPreview(
      ok: false,
      error: ImportError.empty,
      formatVersion: formatVersion,
    );
  }
  return ImportPreview(ok: true, data: data, formatVersion: formatVersion);
}
