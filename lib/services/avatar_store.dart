import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../models/avatar.dart';

/// Nơi giữ ảnh đại diện đã cắt xong, mỗi hồ sơ một ảnh (BR-21).
///
/// Ảnh chỉ nằm trên máy này. Không có đường nào đưa ảnh lên mạng.
///
/// Mọi hàm đều chịu lỗi: máy không có chỗ lưu (web, bản thử) hay file hỏng thì
/// hồ sơ chỉ đơn giản là không có ảnh và app dùng hình linh vật mặc định.
abstract class AvatarStorage {
  /// Ảnh PNG của hồ sơ, hoặc null nếu không có hay ảnh hỏng.
  Future<Uint8List?> read(String profileId);

  /// Ghi ảnh. Trả false nếu không ghi được (mã hồ sơ lạ, ảnh sai, hết chỗ).
  Future<bool> write(String profileId, Uint8List png);

  Future<void> delete(String profileId);

  /// Xóa mọi ảnh của hồ sơ không nằm trong [profileIds].
  Future<void> keepOnly(Set<String> profileIds);

  // --- Ghi hai bước (F-14) ---
  //
  // Khôi phục sao lưu ghi ảnh của nhiều hồ sơ TRƯỚC khi lưu dữ liệu. Nếu lưu dữ
  // liệu lỗi mà ảnh đã đè lên ảnh cũ thì máy giữ dữ liệu cũ nhưng mang ảnh mới.
  // Nên: [stage] ghi vào chỗ tạm (chưa đụng ảnh đang dùng), rồi chỉ khi dữ liệu
  // đã lưu xong mới [promoteStaged] để đổi tên thành ảnh thật. Lưu lỗi thì
  // [discardStaged] bỏ hết, ảnh cũ còn nguyên.

  /// Ghi ảnh vào chỗ tạm. Trả false nếu không ghi được (giống [write]).
  Future<bool> stage(String profileId, Uint8List png);

  /// Biến mọi ảnh đang ở chỗ tạm thành ảnh thật của hồ sơ.
  Future<void> promoteStaged();

  /// Bỏ mọi ảnh đang ở chỗ tạm, không đụng ảnh thật.
  Future<void> discardStaged();
}

/// Lưu ảnh thành file `avatars/<mã hồ sơ>.png` trong thư mục riêng của app.
///
/// Dùng thư mục Application Support: người dùng không thấy trong app Tệp, và
/// xóa app thì xóa luôn ảnh.
class FileAvatarStorage implements AvatarStorage {
  FileAvatarStorage({Future<Directory> Function()? rootProvider})
    : _rootProvider = rootProvider ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _rootProvider;

  Future<Directory?> _folder({bool create = false}) async {
    try {
      final root = await _rootProvider();
      final dir = Directory('${root.path}${Platform.pathSeparator}avatars');
      if (create && !dir.existsSync()) dir.createSync(recursive: true);
      return dir;
    } catch (_) {
      return null;
    }
  }

  File _file(Directory dir, String id) =>
      File('${dir.path}${Platform.pathSeparator}$id.png');

  @override
  Future<Uint8List?> read(String profileId) async {
    if (!isSafeAvatarId(profileId)) return null;
    try {
      final dir = await _folder();
      if (dir == null) return null;
      final file = _file(dir, profileId);
      if (!file.existsSync()) return null;
      // Chặn file quá lớn trước khi đọc vào bộ nhớ.
      if (file.lengthSync() > avatarMaxBytes) return null;
      final bytes = await file.readAsBytes();
      return looksLikePng(bytes) ? bytes : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> write(String profileId, Uint8List png) async {
    if (!isSafeAvatarId(profileId)) return false;
    if (png.length > avatarMaxBytes || !looksLikePng(png)) return false;
    try {
      final dir = await _folder(create: true);
      if (dir == null) return false;
      final target = _file(dir, profileId);
      // Ghi ra file tạm rồi đổi tên: mất điện giữa chừng không để lại ảnh
      // dở dang đè lên ảnh cũ.
      final temp = File('${target.path}.tmp');
      await temp.writeAsBytes(png, flush: true);
      await temp.rename(target.path);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> delete(String profileId) async {
    if (!isSafeAvatarId(profileId)) return;
    try {
      final dir = await _folder();
      if (dir == null) return;
      final file = _file(dir, profileId);
      if (file.existsSync()) file.deleteSync();
    } catch (_) {
      // Không xóa được thì thôi: ảnh mồ côi không hiện ở đâu.
    }
  }

  /// Đuôi của file ảnh đang ở chỗ tạm: `<mã hồ sơ>.png.stage`. Đuôi này không
  /// phải `.png` nên [read] và [keepOnly] không coi nó là ảnh thật; [keepOnly]
  /// còn dọn luôn file tạm bị bỏ sót.
  static const String _stageSuffix = '.stage';

  @override
  Future<bool> stage(String profileId, Uint8List png) async {
    if (!isSafeAvatarId(profileId)) return false;
    if (png.length > avatarMaxBytes || !looksLikePng(png)) return false;
    try {
      final dir = await _folder(create: true);
      if (dir == null) return false;
      final staged = File('${_file(dir, profileId).path}$_stageSuffix');
      await staged.writeAsBytes(png, flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> promoteStaged() async {
    try {
      final dir = await _folder();
      if (dir == null || !dir.existsSync()) return;
      for (final entity in dir.listSync()) {
        if (entity is! File || !entity.path.endsWith(_stageSuffix)) continue;
        final target = entity.path.substring(
          0,
          entity.path.length - _stageSuffix.length,
        );
        await entity.rename(target);
      }
    } catch (_) {
      // Đổi tên lỗi thì ảnh cũ (nếu có) còn nguyên; hồ sơ hiện hình mặc định.
    }
  }

  @override
  Future<void> discardStaged() async {
    try {
      final dir = await _folder();
      if (dir == null || !dir.existsSync()) return;
      for (final entity in dir.listSync()) {
        if (entity is File && entity.path.endsWith(_stageSuffix)) {
          entity.deleteSync();
        }
      }
    } catch (_) {
      // Dọn không xong cũng không sao: keepOnly sẽ dọn ở lần sau.
    }
  }

  @override
  Future<void> keepOnly(Set<String> profileIds) async {
    try {
      final dir = await _folder();
      if (dir == null || !dir.existsSync()) return;
      for (final entity in dir.listSync()) {
        if (entity is! File) continue;
        final name = entity.uri.pathSegments.last;
        final id = name.endsWith('.png')
            ? name.substring(0, name.length - 4)
            : null;
        if (id == null || !profileIds.contains(id)) entity.deleteSync();
      }
    } catch (_) {
      // Dọn không xong cũng không sao.
    }
  }
}

/// Kho ảnh trong bộ nhớ, dùng cho test.
class MemoryAvatarStorage implements AvatarStorage {
  final Map<String, Uint8List> files = {};

  /// Đặt true để giả lập ổ đĩa đầy: mọi lần ghi đều thất bại.
  bool failWrites = false;

  @override
  Future<Uint8List?> read(String profileId) async => files[profileId];

  @override
  Future<bool> write(String profileId, Uint8List png) async {
    if (failWrites || !isSafeAvatarId(profileId)) return false;
    if (png.length > avatarMaxBytes || !looksLikePng(png)) return false;
    files[profileId] = png;
    return true;
  }

  @override
  Future<void> delete(String profileId) async => files.remove(profileId);

  @override
  Future<void> keepOnly(Set<String> profileIds) async =>
      files.removeWhere((id, _) => !profileIds.contains(id));

  /// Ảnh đang ở chỗ tạm, chưa thành ảnh thật.
  final Map<String, Uint8List> staged = {};

  @override
  Future<bool> stage(String profileId, Uint8List png) async {
    if (failWrites || !isSafeAvatarId(profileId)) return false;
    if (png.length > avatarMaxBytes || !looksLikePng(png)) return false;
    staged[profileId] = png;
    return true;
  }

  @override
  Future<void> promoteStaged() async {
    files.addAll(staged);
    staged.clear();
  }

  @override
  Future<void> discardStaged() async => staged.clear();
}
