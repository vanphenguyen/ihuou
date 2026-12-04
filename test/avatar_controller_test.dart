// BR-21: ảnh đại diện qua AppController, sao lưu/khôi phục, và không lọt vào chia sẻ.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/share_codec.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/services/avatar_backup.dart';
import 'package:ihuou/services/store.dart';

import 'avatar_test.dart' show fakePng, makeWithAvatars;

void main() {
  test('đặt ảnh: hồ sơ ghi khung, file được lưu, ảnh đọc lại được', () async {
    final (c, storage) = await makeWithAvatars();
    final id = c.activeProfile!.id;
    expect(c.avatarBytes(id), isNull);

    final ok = await c.setAvatar(id, fakePng(), AvatarShape.square);
    expect(ok, isTrue);
    expect(c.avatarBytes(id), isNotNull);
    expect(c.avatarShapeOf(id), AvatarShape.square);
    expect(storage.files.containsKey(id), isTrue);
  });

  test('ghi ảnh thất bại thì giữ nguyên ảnh cũ và không đổi hồ sơ', () async {
    final (c, storage) = await makeWithAvatars();
    final id = c.activeProfile!.id;
    await c.setAvatar(id, fakePng(4), AvatarShape.circle);

    storage.failWrites = true;
    final ok = await c.setAvatar(id, fakePng(20), AvatarShape.square);
    expect(ok, isFalse);
    expect(c.avatarShapeOf(id), AvatarShape.circle);
    expect(c.avatarBytes(id)!.length, fakePng(4).length);
  });

  test('xóa ảnh: về hình mặc định và xóa file', () async {
    final (c, storage) = await makeWithAvatars();
    final id = c.activeProfile!.id;
    await c.setAvatar(id, fakePng(), AvatarShape.circle);
    await c.removeAvatar(id);
    expect(c.avatarBytes(id), isNull);
    expect(c.activeProfile!.avatarShape, isNull);
    expect(storage.files, isEmpty);
  });

  test('xóa hồ sơ thì xóa luôn ảnh của hồ sơ đó, hồ sơ khác giữ nguyên', () async {
    final (c, storage) = await makeWithAvatars();
    final first = c.activeProfile!.id;
    await c.addProfile(
      StudentProfile.create(
        displayName: 'Em',
        level: StudentProfile.levelForGrade(6),
        grade: 6,
      ),
    );
    final second = c.activeProfile!.id;
    await c.setAvatar(first, fakePng(), AvatarShape.circle);
    await c.setAvatar(second, fakePng(), AvatarShape.square);
    expect(storage.files.length, 2);

    await c.deleteProfile(first);
    expect(storage.files.keys, [second]);
    expect(c.avatarBytes(second), isNotNull);
  });

  test('mỗi hồ sơ có ảnh độc lập', () async {
    final (c, _) = await makeWithAvatars();
    final first = c.activeProfile!.id;
    await c.addProfile(
      StudentProfile.create(
        displayName: 'Em',
        level: StudentProfile.levelForGrade(6),
        grade: 6,
      ),
    );
    final second = c.activeProfile!.id;
    await c.setAvatar(first, fakePng(3), AvatarShape.circle);
    expect(c.avatarBytes(first), isNotNull);
    expect(c.avatarBytes(second), isNull);
  });

  test('xóa toàn bộ dữ liệu xóa mọi ảnh', () async {
    final (c, storage) = await makeWithAvatars();
    await c.setAvatar(c.activeProfile!.id, fakePng(), AvatarShape.circle);
    await c.clearAll();
    expect(storage.files, isEmpty);
    expect(c.profiles, isEmpty);
  });

  test('file ảnh mất thì hồ sơ vẫn mở được và dùng hình mặc định', () async {
    final (c, storage) = await makeWithAvatars();
    final id = c.activeProfile!.id;
    await c.setAvatar(id, fakePng(), AvatarShape.circle);
    storage.files.clear();
    await c.load();
    expect(c.avatarBytes(id), isNull);
    expect(c.activeProfile, isNotNull);
  });

  group('sao lưu và khôi phục', () {
    test('sao lưu kèm ảnh thì khôi phục lại đúng ảnh của đúng hồ sơ', () async {
      final (a, _) = await makeWithAvatars();
      final id = a.activeProfile!.id;
      await a.setAvatar(id, fakePng(30), AvatarShape.square);
      final json = a.exportJson(includeAvatars: true);

      final (b, storageB) = await makeWithAvatars();
      final preview = inspectImport(json);
      expect(preview.ok, isTrue);
      final avatars = extractAvatars(
        json,
        preview.data!.profiles.map((p) => p.id).toSet(),
      );
      await b.restore(preview.data!, avatars: avatars);
      expect(b.avatarBytes(id), fakePng(30));
      expect(b.avatarShapeOf(id), AvatarShape.square);
      expect(storageB.files.keys, [id]);
    });

    test('sao lưu không kèm ảnh thì không có khóa avatars', () async {
      final (a, _) = await makeWithAvatars();
      await a.setAvatar(a.activeProfile!.id, fakePng(), AvatarShape.circle);
      final json = a.exportJson();
      expect((jsonDecode(json) as Map).containsKey(avatarsKey), isFalse);
    });

    test('khôi phục file không kèm ảnh thì hồ sơ về hình mặc định', () async {
      final (a, _) = await makeWithAvatars();
      final id = a.activeProfile!.id;
      await a.setAvatar(id, fakePng(), AvatarShape.circle);
      final json = a.exportJson(); // có khung trong hồ sơ, không có ảnh

      final (b, storageB) = await makeWithAvatars();
      final preview = inspectImport(json);
      await b.restore(preview.data!);
      expect(b.data.profileById(id)!.avatarShape, isNull);
      expect(storageB.files, isEmpty);
    });

    test('ảnh sai trong file sao lưu bị bỏ, hồ sơ vẫn khôi phục', () async {
      final (a, _) = await makeWithAvatars();
      final id = a.activeProfile!.id;
      final map = jsonDecode(a.exportJson()) as Map<String, Object?>;
      map[avatarsKey] = {
        id: base64Encode([1, 2, 3, 4, 5, 6, 7, 8, 9]), // không phải PNG
        '../evil': base64Encode(fakePng()), // mã không an toàn
        'khong-co-ho-so': base64Encode(fakePng()), // hồ sơ không có trong file
        'x': 12345, // sai kiểu
      };
      final raw = jsonEncode(map);
      expect(extractAvatars(raw, {id}), isEmpty);
      expect(inspectImport(raw).ok, isTrue);
    });

    test('ảnh quá lớn trong file sao lưu bị bỏ', () async {
      final (a, _) = await makeWithAvatars();
      final id = a.activeProfile!.id;
      final map = jsonDecode(a.exportJson()) as Map<String, Object?>;
      map[avatarsKey] = {id: base64Encode(fakePng(avatarMaxBytes))};
      expect(extractAvatars(jsonEncode(map), {id}), isEmpty);
    });

    test('file sao lưu hỏng hoặc không có ảnh trả bảng rỗng', () {
      expect(extractAvatars('không phải json', {'a'}), isEmpty);
      expect(extractAvatars('[]', {'a'}), isEmpty);
      expect(extractAvatars('{"avatars": 5}', {'a'}), isEmpty);
    });
  });

  group('ảnh không bao giờ đi vào chia sẻ', () {
    test('mã chia sẻ IHUOU1 không chứa ảnh hay khóa avatar', () async {
      final (c, _) = await makeWithAvatars();
      final p = c.activeProfile!;
      await c.setAvatar(p.id, fakePng(64), AvatarShape.circle);
      final code = ShareCodec.encode(c.activeProfile!);
      final lower = code.toLowerCase();
      expect(lower.contains('avatar'), isFalse);
      expect(lower.contains('png'), isFalse);
      expect(code.contains(base64Encode(fakePng(64))), isFalse);
      // Mã có ảnh và mã không có ảnh phải giống hệt nhau.
      final (d, _) = await makeWithAvatars();
      final same = ShareCodec.encode(d.activeProfile!);
      expect(code.length, same.length);
    });
  });
}
