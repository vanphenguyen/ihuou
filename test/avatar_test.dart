// BR-21: ảnh đại diện hồ sơ. Lưu cục bộ, kèm sao lưu, không bao giờ đi vào chia sẻ.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Dữ liệu có đúng đầu file PNG; đủ để qua kiểm tra, không cần ảnh thật.
Uint8List fakePng([int extra = 8]) => Uint8List.fromList([
  137, 80, 78, 71, 13, 10, 26, 10, //
  for (var i = 0; i < extra; i++) i,
]);

Future<(AppController, MemoryAvatarStorage)> makeWithAvatars() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final storage = MemoryAvatarStorage();
  final c = AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: storage,
  );
  await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
  return (c, storage);
}

void main() {
  group('AvatarShape và hồ sơ', () {
    test('tên khung được khóa (JSON lưu enum.name)', () {
      expect(AvatarShape.values.map((e) => e.name), ['circle', 'square']);
    });

    test('khung lạ hoặc sai kiểu thì coi như không có ảnh', () {
      expect(avatarShapeFromName('hexagon'), isNull);
      expect(avatarShapeFromName(3), isNull);
      expect(avatarShapeFromName(null), isNull);
      expect(avatarShapeFromName('circle'), AvatarShape.circle);
    });

    test('hồ sơ đi vòng JSON giữ nguyên khung ảnh', () {
      final p = SampleData.profile(today: const DateKey(2026, 11, 23))
          .copyWith(avatarShape: AvatarShape.square);
      final back = StudentProfile.fromJson(
        jsonDecode(jsonEncode(p.toJson())) as Map<String, Object?>,
      )!;
      expect(back.avatarShape, AvatarShape.square);
    });

    test('hồ sơ không có ảnh không ghi khóa avatar', () {
      final p = SampleData.profile(today: const DateKey(2026, 11, 23));
      expect(p.toJson().containsKey('avatar'), isFalse);
    });

    test('khung lạ trong JSON không làm mất hồ sơ', () {
      final json = SampleData.profile(today: const DateKey(2026, 11, 23))
          .toJson();
      json['avatar'] = 'hexagon';
      final back = StudentProfile.fromJson(json)!;
      expect(back.avatarShape, isNull);
      expect(back.lessons, isNotEmpty);
    });
  });

  group('kiểm tra ảnh và mã hồ sơ', () {
    test('chỉ nhận dữ liệu bắt đầu như PNG', () {
      expect(looksLikePng(fakePng()), isTrue);
      expect(looksLikePng(Uint8List.fromList([1, 2, 3])), isFalse);
      expect(looksLikePng(Uint8List(0)), isFalse);
      // JPEG không được coi là PNG.
      expect(looksLikePng(Uint8List.fromList([255, 216, 255, 224, 0, 0, 0, 0])), isFalse);
    });

    test('mã hồ sơ có dấu gạch đường dẫn bị từ chối', () {
      for (final bad in ['', '../x', 'a/b', r'a\b', 'a b', '.', '..', 'x.png', 'é']) {
        expect(isSafeAvatarId(bad), isFalse, reason: 'mã "$bad" không an toàn');
      }
      expect(isSafeAvatarId('m3k7p2-x8f1aq'), isTrue);
      expect(isSafeAvatarId('a' * 65), isFalse);
    });
  });

  group('kho ảnh trong bộ nhớ', () {
    test('ghi, đọc, xóa', () async {
      final s = MemoryAvatarStorage();
      expect(await s.write('p1', fakePng()), isTrue);
      expect(await s.read('p1'), isNotNull);
      await s.delete('p1');
      expect(await s.read('p1'), isNull);
    });

    test('từ chối mã lạ, dữ liệu không phải PNG, ảnh quá lớn', () async {
      final s = MemoryAvatarStorage();
      expect(await s.write('../x', fakePng()), isFalse);
      expect(await s.write('p1', Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8, 9])), isFalse);
      expect(await s.write('p1', fakePng(avatarMaxBytes)), isFalse);
      expect(s.files, isEmpty);
    });

    test('keepOnly xóa ảnh của hồ sơ không còn', () async {
      final s = MemoryAvatarStorage();
      await s.write('a', fakePng());
      await s.write('b', fakePng());
      await s.keepOnly({'a'});
      expect(s.files.keys, ['a']);
    });
  });
}
