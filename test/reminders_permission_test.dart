// A-01: bật nhắc phải xin quyền thông báo; khung "đã tắt" chỉ hiện khi bị từ chối.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/screens/reminders_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<void> turnAllOff(WidgetTester tester, dynamic c) async {
  // Controller do harness dựng trong vùng của test, nên gọi thẳng, không qua
  // `tester.runAsync` (xem ghi chú ở `pumpScreen`).
  final done = c.setReminders(
    const ReminderSettings().copyWith(
      nextLesson: false,
      tomorrowSchedule: false,
      homeworkDue: false,
      exams: false,
      scheduleChanges: false,
    ),
  );
  await tester.pumpAndSettle();
  await done;
}

void main() {
  testWidgets('không hỏi quyền khi mở màn hình, hỏi khi bật một loại nhắc', (
    tester,
  ) async {
    final fake = FakeNotifications(answer: true);
    final c = await pumpScreen(
      tester,
      (c) => RemindersScreen(controller: c),
      size: const Size(375, 3000),
      notifications: fake,
    );
    expect(fake.asked, 0, reason: 'không được xin quyền khi chưa bật gì');
    await turnAllOff(tester, c);
    final l = l10nOf(tester);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(fake.asked, 1);
    expect(c.notificationPermission, isTrue);
    expect(find.text(l.remindersPermissionDenied), findsNothing);
  });

  testWidgets('bị từ chối thì hiện khung cảnh báo và nút Mở Cài đặt bấm được',
      (tester) async {
    final fake = FakeNotifications(answer: false);
    final c = await pumpScreen(
      tester,
      (c) => RemindersScreen(controller: c),
      size: const Size(375, 3000),
      notifications: fake,
    );
    await turnAllOff(tester, c);
    final l = l10nOf(tester);

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text(l.remindersPermissionDenied), findsOneWidget);
    final button = find.ancestor(
      of: find.text(l.remindersOpenSettings),
      matching: find.byWidgetPredicate(
        (w) => w is ButtonStyleButton && w.onPressed != null,
      ),
    );
    expect(button, findsOneWidget);
  });

  testWidgets('chưa hỏi được quyền (máy không hỏi được) thì không báo đã tắt',
      (tester) async {
    final fake = FakeNotifications(answer: null);
    final c = await pumpScreen(
      tester,
      (c) => RemindersScreen(controller: c),
      size: const Size(375, 3000),
      notifications: fake,
    );
    expect(c.activeProfile!.settings.reminders.anyEnabled, isTrue);
    expect(find.text(l10nOf(tester).remindersPermissionDenied), findsNothing);
  });
}
