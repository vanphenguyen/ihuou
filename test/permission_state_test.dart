// A1: khôi phục sao lưu xin quyền thông báo. A2: mở app chỉ ĐỌC quyền, không hỏi,
// và màn Nhắc nhở cảnh báo khi đang bật nhắc mà iPhone chưa cho phép.
// A3: lỗi đặt nhắc không bị nuốt im lặng.
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show NotificationsEnabledOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/logic/reminder_plan.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/profile.dart' show AppData;
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/screens/reminders_screen.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:material_ui/material_ui.dart';

import 'first_profile_permission_test.dart' show emptyController;
import 'support/harness.dart';

NotificationsEnabledOptions _options({
  bool enabled = false,
  bool provisional = false,
}) => NotificationsEnabledOptions(
  isEnabled: enabled,
  isSoundEnabled: enabled,
  isAlertEnabled: enabled,
  isBadgeEnabled: enabled,
  isProvisionalEnabled: provisional,
  isCriticalEnabled: false,
  isProvidesAppNotificationSettingsEnabled: false,
);

/// Dữ liệu mẫu nhưng mọi hồ sơ đã tắt hết nhắc.
AppData _sampleRemindersOff() {
  final data = SampleData.appData(today: const DateKey(2026, 11, 23));
  const off = ReminderSettings(
    nextLesson: false,
    tomorrowSchedule: false,
    homeworkDue: false,
    exams: false,
    scheduleChanges: false,
  );
  return data.copyWith(
    profiles: [
      for (final p in data.profiles)
        p.copyWith(settings: p.settings.copyWith(reminders: off)),
    ],
  );
}

void main() {
  group('A1: khôi phục sao lưu xin quyền thông báo', () {
    test('dữ liệu có nhắc đang bật: hỏi quyền đúng một lần', () async {
      final fake = FakeNotifications(answer: true);
      final c = emptyController(fake);
      await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
      expect(fake.asked, 1);
      expect(c.notificationPermission, isTrue);
    });

    test('mọi hồ sơ đã tắt hết nhắc: không hỏi', () async {
      final fake = FakeNotifications(answer: true);
      final c = emptyController(fake);
      await c.restore(_sampleRemindersOff());
      expect(fake.asked, 0);
    });

    test('dữ liệu dựng cho test (askPermission: false): không hỏi', () async {
      final fake = FakeNotifications(answer: true);
      final c = emptyController(fake);
      await c.restore(
        SampleData.appData(today: const DateKey(2026, 11, 23)),
        askPermission: false,
      );
      expect(fake.asked, 0);
    });

    test('bị từ chối thì vẫn khôi phục được dữ liệu', () async {
      final fake = FakeNotifications(answer: false);
      final c = emptyController(fake);
      await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
      expect(c.profiles, isNotEmpty);
      expect(c.notificationPermission, isFalse);
    });
  });

  group('A2: mở app chỉ đọc quyền, không hiện hộp xin quyền', () {
    test('đã cho phép', () async {
      final fake = FakeNotifications(checkAnswer: true);
      final c = emptyController(fake);
      await c.load();
      expect(c.notificationPermission, isTrue);
      expect(fake.asked, 0, reason: 'mở app không được xin quyền');
    });

    test('chưa được phép (từ chối hoặc chưa hỏi)', () async {
      final fake = FakeNotifications(checkAnswer: false);
      final c = emptyController(fake);
      await c.load();
      expect(c.notificationPermission, isFalse);
      expect(fake.asked, 0);
    });

    test('máy không đọc được: giữ null, không báo nhầm là đã tắt', () async {
      final fake = FakeNotifications(checkAnswer: null);
      final c = emptyController(fake);
      await c.load();
      expect(c.notificationPermission, isNull);
    });

    test('người dùng bật lại trong Cài đặt rồi mở lại app: cảnh báo biến mất', () async {
      final fake = FakeNotifications(checkAnswer: false);
      final c = emptyController(fake);
      await c.load();
      expect(c.notificationPermission, isFalse);
      fake.checkAnswer = true;
      await c.refreshNotificationPermission();
      expect(c.notificationPermission, isTrue);
      expect(fake.asked, 0);
    });

    test('đọc được null sau đó thì không xóa giá trị đang có', () async {
      final fake = FakeNotifications(checkAnswer: false);
      final c = emptyController(fake);
      await c.load();
      fake.checkAnswer = null;
      await c.refreshNotificationPermission();
      expect(c.notificationPermission, isFalse);
    });

    test('đổi kết quả iOS thành true / false / null', () {
      expect(NotificationService.permissionFromOptions(null), isNull);
      expect(
        NotificationService.permissionFromOptions(_options(enabled: true)),
        isTrue,
      );
      expect(
        NotificationService.permissionFromOptions(_options()),
        isFalse,
        reason: 'chưa hỏi hoặc đã từ chối đều là chưa được phép',
      );
      expect(
        NotificationService.permissionFromOptions(_options(provisional: true)),
        isTrue,
        reason: 'cho phép tạm thời vẫn nhận được thông báo',
      );
    });
  });

  group('A2: khung cảnh báo ở màn Nhắc nhở', () {
    Future<void> pumpWith(
      WidgetTester tester,
      FakeNotifications fake,
    ) async {
      final c = await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: fake,
      );
      await c.refreshNotificationPermission();
      await tester.pumpAndSettle();
    }

    testWidgets('chưa được phép + đang bật nhắc: hiện khung và nút Mở Cài đặt', (
      tester,
    ) async {
      await pumpWith(tester, FakeNotifications(checkAnswer: false));
      final l = l10nOf(tester);
      expect(find.text(l.remindersPermissionDenied), findsOneWidget);
      expect(find.text(l.remindersOpenSettings), findsOneWidget);
    });

    testWidgets('đã cho phép: không có khung cảnh báo', (tester) async {
      await pumpWith(tester, FakeNotifications(checkAnswer: true));
      expect(
        find.text(l10nOf(tester).remindersPermissionDenied),
        findsNothing,
      );
    });

    testWidgets('máy không đọc được quyền: không có khung cảnh báo', (tester) async {
      await pumpWith(tester, FakeNotifications(checkAnswer: null));
      expect(
        find.text(l10nOf(tester).remindersPermissionDenied),
        findsNothing,
      );
    });
  });

  group('A3: lỗi đặt nhắc không bị nuốt im lặng', () {
    PlannedReminder r(int id) => PlannedReminder(
      id: id,
      kind: ReminderKind.change,
      when: DateTime(2026, 11, 23, 20),
    );

    test('scheduleEach đưa lỗi cho chỗ gọi, vẫn đặt tiếp các lời nhắc sau', () async {
      final errors = <Object>[];
      final placed = <int>[];
      final failed = await NotificationService.scheduleEach(
        [r(1), r(2), r(3)],
        (x) async {
          if (x.id == 2) throw StateError('iOS từ chối: id 2');
          placed.add(x.id);
        },
        onError: errors.add,
      );
      expect(failed, 1);
      expect(placed, [1, 3]);
      expect(errors.single.toString(), contains('id 2'));
    });

    test('thông điệp lỗi dài được cắt ngắn, xuống dòng được gộp', () {
      final long = 'lỗi\n' * 200;
      final text = ReminderIssue.shorten(long);
      expect(text.length, lessThanOrEqualTo(160));
      expect(text, isNot(contains('\n')));
      expect(text, endsWith('...'));
      expect(ReminderIssue.shorten('ngắn'), 'ngắn');
    });

    testWidgets('có lỗi đặt nhắc thì màn Nhắc nhở hiện một dòng nhỏ', (tester) async {
      final fake = FakeNotifications()
        ..issue = const ReminderIssue(
          failed: 2,
          total: 5,
          message: 'UNErrorDomain 1',
        );
      await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: fake,
      );
      final l = l10nOf(tester);
      expect(
        find.text(l.remindersIssueSome(2, 5, 'UNErrorDomain 1')),
        findsOneWidget,
      );
    });

    testWidgets('lỗi trước khi đặt được lời nhắc nào: câu riêng', (tester) async {
      final fake = FakeNotifications()
        ..issue = const ReminderIssue(failed: 0, total: 0, message: 'boom');
      await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: fake,
      );
      expect(
        find.text(l10nOf(tester).remindersIssueSetup('boom')),
        findsOneWidget,
      );
    });

    testWidgets('không có lỗi thì không có dòng nào', (tester) async {
      await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: FakeNotifications(),
      );
      expect(find.byIcon(Icons.error_outline), findsNothing);
    });
  });
}
