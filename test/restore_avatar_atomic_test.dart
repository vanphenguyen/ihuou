// F-14: khôi phục sao lưu ghi ảnh đại diện vào chỗ tạm, chỉ đổi thành ảnh thật
// SAU KHI dữ liệu đã lưu xong. Lưu lỗi thì máy giữ dữ liệu cũ VÀ ảnh cũ, không
// rơi vào trạng thái dữ liệu cũ mang ảnh mới.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/profile.dart' show AppData;
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'avatar_test.dart' show fakePng;

const _day = DateKey(2026, 11, 23);

/// Kho dữ liệu giả lập ổ đĩa đầy.
class _FlakyStore extends AppStore {
  _FlakyStore() : super(prefs: SharedPreferencesAsync());

  bool failSave = false;

  @override
  Future<void> save(AppData data) async {
    if (failSave) throw StateError('disk full');
    return super.save(data);
  }
}

Future<(AppController, _FlakyStore, MemoryAvatarStorage)> _make() async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  final store = _FlakyStore();
  final storage = MemoryAvatarStorage();
  final c = AppController(
    store: store,
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: storage,
  );
  await c.restore(SampleData.appData(today: _day), askPermission: false);
  return (c, store, storage);
}

/// Dữ liệu sắp khôi phục: cùng hồ sơ đang mở, nhưng có khung ảnh.
AppData _incoming(AppController c) =>
    c.data.withProfile(c.activeProfile!.copyWith(avatarShape: AvatarShape.square));

void main() {
  group('AppController.restore', () {
    test('lưu thành công: ảnh mới thành ảnh thật, chỗ tạm trống', () async {
      final (c, _, storage) = await _make();
      final id = c.activeProfile!.id;
      await c.setAvatar(id, fakePng(4), AvatarShape.circle);

      await c.restore(
        _incoming(c),
        avatars: {id: fakePng(30)},
        askPermission: false,
      );

      expect(storage.files[id], fakePng(30));
      expect(storage.staged, isEmpty);
      expect(c.avatarBytes(id), fakePng(30));
    });

    test('lưu lỗi: ảnh cũ trên máy còn nguyên, ảnh tạm bị bỏ', () async {
      final (c, store, storage) = await _make();
      final id = c.activeProfile!.id;
      await c.setAvatar(id, fakePng(4), AvatarShape.circle);

      store.failSave = true;
      await expectLater(
        c.restore(
          _incoming(c),
          avatars: {id: fakePng(30)},
          askPermission: false,
        ),
        throwsStateError,
      );

      expect(storage.files[id], fakePng(4), reason: 'ảnh cũ phải còn');
      expect(storage.staged, isEmpty, reason: 'ảnh tạm phải bị bỏ');
    });

    test('lưu lỗi khi hồ sơ chưa có ảnh: không để lại ảnh nào trên máy', () async {
      final (c, store, storage) = await _make();
      final id = c.activeProfile!.id;

      store.failSave = true;
      await expectLater(
        c.restore(
          _incoming(c),
          avatars: {id: fakePng(30)},
          askPermission: false,
        ),
        throwsStateError,
      );

      expect(storage.files, isEmpty);
      expect(storage.staged, isEmpty);
    });

    test('sau một lần lỗi, khôi phục lại lần nữa vẫn chạy bình thường', () async {
      final (c, store, storage) = await _make();
      final id = c.activeProfile!.id;

      store.failSave = true;
      await expectLater(
        c.restore(
          _incoming(c),
          avatars: {id: fakePng(30)},
          askPermission: false,
        ),
        throwsStateError,
      );
      store.failSave = false;
      c.clearNotice();
      await c.restore(
        _incoming(c),
        avatars: {id: fakePng(30)},
        askPermission: false,
      );

      expect(storage.files[id], fakePng(30));
      expect(storage.staged, isEmpty);
    });
  });

  group('FileAvatarStorage hai bước', () {
    late Directory root;
    late FileAvatarStorage s;

    setUp(() {
      root = Directory.systemTemp.createTempSync('ihuou_avatar_');
      s = FileAvatarStorage(rootProvider: () async => root);
    });

    tearDown(() async {
      // Windows đôi khi báo "thư mục chưa rỗng" khi xóa ngay sau khi file vừa
      // được đổi tên (trình diệt virus hoặc chỉ mục còn giữ file một lát). Thử
      // lại vài lần; vẫn lỗi thì bỏ qua, vì đây chỉ là thư mục tạm của test và
      // phần kiểm tra đã chạy xong.
      for (var i = 0; i < 5; i++) {
        try {
          if (root.existsSync()) root.deleteSync(recursive: true);
          return;
        } on FileSystemException {
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
      }
    });

    List<String> names() {
      final dir = Directory('${root.path}${Platform.pathSeparator}avatars');
      if (!dir.existsSync()) return const [];
      return dir.listSync().map((e) => e.uri.pathSegments.last).toList()..sort();
    }

    test('stage chưa đụng ảnh đang dùng, promote mới đổi', () async {
      expect(await s.write('p1', fakePng(4)), isTrue);
      expect(await s.stage('p1', fakePng(30)), isTrue);
      expect(await s.read('p1'), fakePng(4), reason: 'chưa promote');

      await s.promoteStaged();
      expect(await s.read('p1'), fakePng(30));
      expect(names(), ['p1.png'], reason: 'không còn file tạm');
    });

    test('discard giữ ảnh cũ và xóa file tạm', () async {
      await s.write('p1', fakePng(4));
      await s.stage('p1', fakePng(30));
      await s.discardStaged();

      expect(await s.read('p1'), fakePng(4));
      expect(names(), ['p1.png']);
    });

    test('hồ sơ chưa có ảnh: promote tạo ảnh, discard không để lại gì', () async {
      await s.stage('p1', fakePng(30));
      await s.discardStaged();
      expect(await s.read('p1'), isNull);

      await s.stage('p1', fakePng(30));
      await s.promoteStaged();
      expect(await s.read('p1'), fakePng(30));
    });

    test('keepOnly dọn file tạm bị bỏ sót (app bị tắt giữa chừng)', () async {
      await s.write('p1', fakePng(4));
      await s.stage('p1', fakePng(30));
      await s.keepOnly({'p1'});

      expect(names(), ['p1.png']);
      expect(await s.read('p1'), fakePng(4));
    });

    test('stage từ chối ảnh sai và mã hồ sơ lạ', () async {
      expect(await s.stage('p1', fakePng(4).sublist(0, 4)), isFalse);
      expect(await s.stage('../x', fakePng(4)), isFalse);
      expect(names(), isEmpty);
    });
  });
}
