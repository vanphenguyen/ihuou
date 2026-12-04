import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

/// Đọc và ghi dữ liệu app trên máy.
///
/// Không máy chủ, không tài khoản (BRD DEC-03, DEC-04). Toàn bộ dữ liệu nằm
/// trong một khóa duy nhất của `shared_preferences` dưới dạng JSON.
///
/// GHI DỮ LIỆU PHẢI AN TOÀN: nếu JSON lưu bị hỏng, app phải mở được với dữ liệu
/// rỗng chứ không được văng (BRD 8.3). Mọi lỗi đọc đều bị bắt lại. Vì lần lưu
/// sau sẽ ghi đè khóa chính, chuỗi hỏng được chép sang [AppStore.backupKey]
/// trước khi trả dữ liệu rỗng.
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

  /// Kích thước tối đa của file sao lưu được nhận (byte). Một bản sao lưu thật
  /// chỉ vài trăm KB, kể cả kèm ảnh đại diện của vài hồ sơ. File lớn hơn nhiều
  /// là chọn nhầm, và đọc cả file vào bộ nhớ có thể làm app treo hoặc bị tắt.
  static const int maxBackupBytes = 25 * 1024 * 1024;

  /// Kích thước tối đa của mã hoặc file chia sẻ thời khóa biểu (byte). Mã thật
  /// chỉ vài KB.
  static const int maxShareBytes = 1024 * 1024;

  /// Khóa dự phòng. Khi dữ liệu lưu không dùng được (không phải JSON, không
  /// phải đối tượng, hoặc do bản app mới hơn ghi), [load] chép chuỗi gốc sang
  /// đây trước khi trả dữ liệu rỗng, vì lần [save] kế tiếp sẽ ghi đè [dataKey].
  ///
  /// Lựa chọn: nếu khóa này đã có bản cũ thì ghi đè bằng bản mới hơn. Giữ bản
  /// mới nhất là bản người dùng có nhiều khả năng cần cứu nhất, và chỉ có một
  /// khóa dự phòng để không phình bộ nhớ.
  static const String backupKey = 'ihuou.data.v1.bak';

  /// True khi lần [load] gần nhất thấy dữ liệu đã lưu nhưng không dùng được và
  /// đã trả dữ liệu rỗng thay thế. Giao diện có thể dùng để báo người dùng.
  bool lastLoadRecovered = false;

  Future<AppData> load() async {
    lastLoadRecovered = false;
    final String? raw;
    _readFailed = false;
    try {
      raw = await _prefs.getString(dataKey);
    } catch (_) {
      // Không đọc được khóa (lỗi nền tảng): không có chuỗi gốc để chép dự
      // phòng, nên chỉ mở app với dữ liệu rỗng và không đụng tới khóa cũ.
      // Nhớ lại là đã đọc lỗi: lần ghi đầu tiên sau đó phải kiểm tra lại trước
      // khi ghi, nếu không dữ liệu rỗng này sẽ đè lên dữ liệu thật (F-15).
      _readFailed = true;
      return const AppData();
    }
    if (raw == null || raw.isEmpty) return const AppData();

    final map = _readMap(raw);
    final format = map == null ? null : _formatOf(map);
    if (map != null && format != null && format <= formatVersion) {
      try {
        return _fromMap(map);
      } catch (_) {
        // Rơi xuống nhánh cứu dữ liệu bên dưới.
      }
    }

    // Có dữ liệu nhưng không dùng được. Chép chuỗi gốc sang khóa dự phòng
    // trước, vì lần save sau sẽ ghi đè khóa chính.
    lastLoadRecovered = true;
    try {
      await _prefs.setString(backupKey, raw);
    } catch (_) {
      // Không chép được thì vẫn phải mở app; chỉ mất cơ hội cứu dữ liệu.
    }
    return const AppData();
  }

  Future<void> save(AppData data) async {
    if (_readFailed) await _guardAfterFailedRead();
    await _prefs.setString(dataKey, encode(data));
  }

  /// True khi lần [load] gần nhất không đọc được khóa dữ liệu (lỗi nền tảng).
  /// Dữ liệu trong bộ nhớ khi đó là dữ liệu rỗng giả, không phải dữ liệu thật.
  bool _readFailed = false;

  /// Chạy trước lần ghi đầu tiên sau một lần đọc lỗi (F-15).
  ///
  /// Đọc lại khóa dữ liệu:
  ///  - vẫn đọc lỗi: ném lỗi, KHÔNG ghi. Ghi lúc này có thể đè dữ liệu thật mà
  ///    app chưa từng thấy. Chỗ gọi báo "chưa lưu được" như mọi lỗi lưu khác;
  ///  - đọc được và có dữ liệu: chép chuỗi đó sang [backupKey] trước, rồi mới
  ///    cho ghi. Dữ liệu thật vẫn còn trong bản dự phòng, không mất;
  ///  - đọc được và trống: máy thật sự chưa có dữ liệu, ghi bình thường.
  Future<void> _guardAfterFailedRead() async {
    final String? existing;
    try {
      existing = await _prefs.getString(dataKey);
    } catch (_) {
      throw StateError('Không đọc được dữ liệu đã lưu, không ghi đè lên nó');
    }
    if (existing != null && existing.isNotEmpty) {
      await _prefs.setString(backupKey, existing);
      lastLoadRecovered = true;
    }
    _readFailed = false;
  }

  /// Xóa toàn bộ dữ liệu. Chỉ gọi sau khi người dùng đã xác nhận
  /// (BRD quy tắc 7.11).
  ///
  /// Xóa cả bản dự phòng: bản đó là chính dữ liệu cá nhân cũ (có thể gồm tên
  /// học sinh, trường, bài tập). Để sót lại thì "xóa toàn bộ" không xóa thật.
  Future<void> clear() async {
    await _prefs.remove(dataKey);
    await _prefs.remove(backupKey);
  }

  /// Chuyển dữ liệu thành chuỗi JSON, kèm phiên bản định dạng.
  static String encode(AppData data) => jsonEncode({
    'format': formatVersion,
    ...data.toJson(),
  });

  /// Đọc dữ liệu từ chuỗi JSON.
  ///
  /// Trả về dữ liệu rỗng nếu chuỗi không phải JSON hợp lệ, không phải một đối
  /// tượng, hoặc có `format` lớn hơn [formatVersion] (do bản app mới hơn ghi:
  /// không đoán nội dung).
  static AppData decode(String raw) {
    try {
      final map = _readMap(raw);
      if (map == null) return const AppData();
      return _fromMap(map);
    } catch (_) {
      // Chuỗi hỏng: trả dữ liệu rỗng thay vì ném lỗi, để app vẫn mở được
      // (BRD 8.3).
      return const AppData();
    }
  }

  /// Chuỗi JSON thành đối tượng, hoặc null nếu không phải JSON/không phải
  /// đối tượng.
  static Map<String, Object?>? _readMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? decoded.cast<String, Object?>() : null;
    } catch (_) {
      return null;
    }
  }

  /// Phiên bản định dạng của một đối tượng đã lưu.
  ///
  /// Thiếu hẳn khóa `format` thì coi là bản 1 (file của bản app đầu tiên). Có
  /// khóa mà không phải số nguyên dương (`"99"`, `2.5`, `0`, `-1`) thì trả null:
  /// dữ liệu sai không được biến thành dữ liệu khác (F-13), nên không đoán là
  /// bản 1 mà coi là không đọc được.
  static int? _formatOf(Map<String, Object?> map) {
    if (!map.containsKey('format')) return 1;
    final v = map['format'];
    return v is int && v >= 1 ? v : null;
  }

  static AppData _fromMap(Map<String, Object?> map) {
    final from = _formatOf(map);
    if (from == null || from > formatVersion) return const AppData();
    final upgraded = from < formatVersion ? _migrate(map, from) : map;
    return AppData.fromJson(upgraded);
  }

  /// Khung hàm chuyển dữ liệu từ định dạng [from] lên [formatVersion].
  ///
  /// HIỆN CHƯA LÀM GÌ: mới có định dạng 1 nên chưa bản cũ nào cần chuyển. Khi
  /// tăng [formatVersion], thêm ở đây từng bước `from -> from + 1`, và không
  /// được âm thầm bỏ dữ liệu cũ.
  static Map<String, Object?> _migrate(Map<String, Object?> map, int from) =>
      map;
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

  // Thiếu khóa `format` là file của bản app đầu tiên (bản 1). Có khóa mà không
  // phải số nguyên dương thì không phải file sao lưu iHuou hợp lệ (F-13).
  final version = map.containsKey('format') ? map['format'] : 1;
  if (version is! int || version < 1) {
    return const ImportPreview(ok: false, error: ImportError.notReadable);
  }
  final formatVersion = version;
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
