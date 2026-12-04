// F-15: không đọc được dữ liệu (lỗi nền tảng) thì app mở với dữ liệu rỗng giả.
// Lần ghi đầu tiên sau đó KHÔNG được đè lên dữ liệu thật mà app chưa từng thấy.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/services/store.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Nền tảng lưu giả: bật [failReads] thì mọi lần đọc chuỗi đều ném lỗi.
base class _FlakyPrefs extends InMemorySharedPreferencesAsync {
  _FlakyPrefs.withData(super.data) : super.withData();

  bool failReads = false;

  @override
  Future<String?> getString(String key, SharedPreferencesOptions options) {
    if (failReads) throw StateError('đọc lỗi giả lập');
    return super.getString(key, options);
  }
}

String _realData() => jsonEncode({
  'format': AppStore.formatVersion,
  'profiles': [
    {'id': 'p1', 'name': 'Dữ liệu thật', 'grade': 10},
  ],
});

void main() {
  late _FlakyPrefs platform;
  late AppStore store;

  setUp(() {
    platform = _FlakyPrefs.withData({AppStore.dataKey: _realData()});
    SharedPreferencesAsyncPlatform.instance = platform;
    store = AppStore(prefs: SharedPreferencesAsync());
  });

  test('đọc lỗi: app vẫn mở được với dữ liệu rỗng, không ném lỗi', () async {
    platform.failReads = true;
    final data = await store.load();
    expect(data.profiles, isEmpty);
  });

  test('đọc lỗi rồi ghi mà đọc vẫn lỗi: từ chối ghi, dữ liệu thật còn nguyên', () async {
    platform.failReads = true;
    await store.load();
    await expectLater(store.save(const AppData()), throwsStateError);

    platform.failReads = false;
    expect(await SharedPreferencesAsync().getString(AppStore.dataKey), _realData());
  });

  test('đọc lỗi, sau đó đọc được: chép dữ liệu thật sang bản dự phòng rồi mới ghi', () async {
    platform.failReads = true;
    await store.load();
    platform.failReads = false;

    await store.save(const AppData());
    final prefs = SharedPreferencesAsync();
    expect(await prefs.getString(AppStore.backupKey), _realData());
    expect(await prefs.getString(AppStore.dataKey), isNot(_realData()));
    expect(store.lastLoadRecovered, isTrue);
  });

  test('đọc lỗi, sau đó đọc được mà máy thật sự trống: ghi bình thường, không có bản dự phòng', () async {
    final empty = _FlakyPrefs.withData({});
    SharedPreferencesAsyncPlatform.instance = empty;
    final fresh = AppStore(prefs: SharedPreferencesAsync());
    empty.failReads = true;
    await fresh.load();
    empty.failReads = false;

    await fresh.save(const AppData());
    final prefs = SharedPreferencesAsync();
    expect(await prefs.getString(AppStore.dataKey), isNotNull);
    expect(await prefs.getString(AppStore.backupKey), isNull);
    expect(fresh.lastLoadRecovered, isFalse);
  });

  test('chỉ chặn lần ghi đầu sau lỗi đọc: lần ghi thứ hai chạy thẳng', () async {
    platform.failReads = true;
    await store.load();
    platform.failReads = false;
    await store.save(const AppData());

    // Từ đây đọc lỗi thế nào cũng không còn liên quan: dữ liệu đã được bảo vệ.
    platform.failReads = true;
    await store.save(const AppData());
  });

  test('đọc bình thường: không có chặn ghi nào', () async {
    await store.load();
    await store.save(const AppData());
    expect(store.lastLoadRecovered, isFalse);
    expect(await SharedPreferencesAsync().getString(AppStore.backupKey), isNull);
  });
}
