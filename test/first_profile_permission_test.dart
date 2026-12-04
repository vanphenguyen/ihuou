// Xin quyền thông báo đúng lúc: ngay sau khi tạo hồ sơ đầu tiên (hoặc nạp dữ
// liệu mẫu), không hỏi lúc mở app, không hỏi lại ở hồ sơ sau.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/harness.dart';

AppController emptyController(FakeNotifications fake) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: fake,
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
}

StudentProfile newProfile(String name, {bool remindersOn = true}) {
  final p = StudentProfile.create(
    displayName: name,
    level: StudentProfile.levelForGrade(10),
    grade: 10,
  );
  if (remindersOn) return p;
  return p.copyWith(
    settings: p.settings.copyWith(
      reminders: const ReminderSettings().copyWith(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      ),
    ),
  );
}

void main() {
  test('mở app (load) không hỏi quyền', () async {
    final fake = FakeNotifications(answer: true);
    final c = emptyController(fake);
    await c.load();
    expect(fake.asked, 0);
  });

  test('tạo hồ sơ đầu tiên thì hỏi quyền đúng một lần', () async {
    final fake = FakeNotifications(answer: true);
    final c = emptyController(fake);
    await c.addProfile(newProfile('An'));
    expect(fake.asked, 1);
    expect(c.notificationPermission, isTrue);
  });

  test('hồ sơ thứ hai không hỏi lại', () async {
    final fake = FakeNotifications(answer: true);
    final c = emptyController(fake);
    await c.addProfile(newProfile('An'));
    await c.addProfile(newProfile('Bình'));
    expect(fake.asked, 1);
  });

  test('hồ sơ đầu tiên đã tắt hết nhắc thì không hỏi', () async {
    final fake = FakeNotifications(answer: true);
    final c = emptyController(fake);
    await c.addProfile(newProfile('An', remindersOn: false));
    expect(fake.asked, 0);
  });

  test('bị từ chối thì app vẫn tạo được hồ sơ và ghi nhận từ chối', () async {
    final fake = FakeNotifications(answer: false);
    final c = emptyController(fake);
    await c.addProfile(newProfile('An'));
    expect(c.profiles.length, 1);
    expect(c.notificationPermission, isFalse);
  });

  test('máy không hỏi được (trả null) thì không báo từ chối', () async {
    final fake = FakeNotifications(answer: null);
    final c = emptyController(fake);
    await c.addProfile(newProfile('An'));
    expect(c.notificationPermission, isNull);
    expect(c.profiles.length, 1);
  });

  test('xem thử bằng dữ liệu mẫu cũng hỏi quyền khi chưa có hồ sơ', () async {
    final fake = FakeNotifications(answer: true);
    final c = emptyController(fake);
    await c.loadSample();
    expect(fake.asked, 1);
  });

  test('nạp lại dữ liệu mẫu khi đã có hồ sơ thì không hỏi lại', () async {
    final fake = FakeNotifications(answer: true);
    final c = emptyController(fake);
    await c.addProfile(newProfile('An'));
    await c.loadSample();
    expect(fake.asked, 1);
  });
}
