// Nhắc cho MỌI hồ sơ trên máy (phụ huynh tạo hồ sơ cho nhiều con) và nút
// "Gửi thông báo thử".
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/logic/reminder_plan.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/models/subject.dart';
import 'package:ihuou/models/tasks.dart';
import 'package:ihuou/screens/reminders_screen.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// Thứ Hai 23/11/2026, 6 giờ sáng.
final _now = DateTime(2026, 11, 23, 6);

const _none = ReminderSettings(
  nextLesson: false,
  tomorrowSchedule: false,
  homeworkDue: false,
  exams: false,
  scheduleChanges: false,
);

StudentProfile _kid(
  String id,
  String name, {
  ReminderSettings reminders = const ReminderSettings(),
  List<int> weekdays = const [],
  List<Exam> exams = const [],
}) => StudentProfile(
  id: id,
  displayName: name,
  level: EducationLevel.highSchool,
  grade: 10,
  subjects: const [Subject(id: 's1', name: 'Toán', colorValue: 1)],
  lessons: [
    for (final d in weekdays)
      Lesson(
        id: '$id-$d',
        subjectId: 's1',
        weekday: d,
        dayPart: DayPart.morning,
        periodIndex: 1,
      ),
  ],
  exams: exams,
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
  settings: ProfileSettings(reminders: reminders),
);

/// Ghi lại danh sách hồ sơ mà dịch vụ thông báo được giao đặt lời nhắc.
class _Capturing extends NotificationService {
  _Capturing() : super(enabled: false);

  List<StudentProfile> last = const [];

  @override
  Future<void> reschedule(
    List<StudentProfile> profiles, {
    String? languageCode,
    DateTime? now,
  }) async => last = List.of(profiles);
}

/// Trả kết quả "gửi thử" đặt sẵn.
class _FakeSend extends NotificationService {
  _FakeSend(this.result) : super(enabled: false);

  final TestNotificationResult result;
  int sent = 0;

  @override
  Future<TestNotificationResult> sendTest({String? languageCode}) async {
    sent++;
    return result;
  }
}

void main() {
  setUpAll(initializeDateFormatting);
  final vi = lookupAppLocalizations(const Locale('vi'));
  final en = lookupAppLocalizations(const Locale('en'));

  group('ReminderPlanner.planAll', () {
    test('hai hồ sơ: lời nhắc của cả hai, mỗi lời nhắc mang tên hồ sơ', () {
      final plan = const ReminderPlanner().planAll([
        _kid('a', 'An', weekdays: [2]),
        _kid('b', 'Bình', weekdays: [3]),
      ], now: _now);
      final byName = <String?, int>{};
      for (final r in plan) {
        byName[r.profileName] = (byName[r.profileName] ?? 0) + 1;
      }
      // Hai tuần tới có hai thứ Ba và hai thứ Tư: hai lời nhắc "ngày mai" mỗi em.
      expect(byName, {'An': 2, 'Bình': 2});
      expect(plan.map((r) => r.id).toSet(), hasLength(plan.length),
          reason: 'mã thông báo giữa các hồ sơ không được trùng');
    });

    test('mỗi hồ sơ dùng cài đặt nhắc của chính nó', () {
      final plan = const ReminderPlanner().planAll([
        _kid('a', 'An', weekdays: [2], reminders: _none),
        _kid('b', 'Bình', weekdays: [2]),
      ], now: _now);
      expect(plan, isNotEmpty);
      expect(plan.every((r) => r.profileName == 'Bình'), isTrue,
          reason: 'hồ sơ tắt hết nhắc thì không có lời nhắc nào');
    });

    test('một hồ sơ: không gắn tên (thông báo gọn như trước)', () {
      final plan = const ReminderPlanner().plan(
        _kid('a', 'An', weekdays: [2]),
        now: _now,
      );
      expect(plan, isNotEmpty);
      expect(plan.every((r) => r.profileName == null), isTrue);
    });

    test('giới hạn 60 áp dụng chung cả máy, kiểm tra thắng tiết học', () {
      final exam = Exam.create(
        subjectId: 's1',
        date: const DateKey(2026, 11, 25),
        kind: ExamKind.midterm,
      );
      final lessonsOnly = _none.copyWith(nextLesson: true);
      final examsOnly = _none.copyWith(exams: true);
      final plan = const ReminderPlanner(maxSlots: 3).planAll([
        _kid('a', 'An', weekdays: [1, 2, 3, 4, 5], reminders: lessonsOnly),
        _kid('b', 'Bình', exams: [exam], reminders: examsOnly),
      ], now: _now);
      expect(plan, hasLength(3));
      final exams = plan.where((r) => r.kind == ReminderKind.exam);
      expect(exams.map((r) => r.profileName), ['Bình']);
      expect(
        plan.where((r) => r.kind == ReminderKind.lesson).map((r) => r.profileName),
        everyElement('An'),
      );
    });
  });

  group('chữ trong thông báo khi có nhiều hồ sơ', () {
    PlannedReminder change({String? name}) => PlannedReminder(
      id: 1,
      kind: ReminderKind.change,
      when: _now,
      profileName: name,
    );

    test('tiêu đề có tên hồ sơ, nội dung giữ nguyên', () {
      final base = reminderText(vi, change());
      final named = reminderText(vi, change(name: 'Bình'));
      expect(named.title, 'Bình · ${base.title}');
      expect(named.body, base.body);
      expect(reminderText(en, change(name: 'Bình')).title, startsWith('Bình: '));
    });

    test('không có tên hoặc tên trống thì không thêm gì', () {
      final base = reminderText(vi, change());
      expect(reminderText(vi, change(name: '   ')).title, base.title);
    });
  });

  group('AppController đặt lời nhắc cho mọi hồ sơ', () {
    test('thêm hồ sơ thứ hai (không chuyển sang nó): cả hai đều được nhắc', () async {
      final cap = _Capturing();
      final c = await makeController(notifications: cap);
      final first = c.activeProfile!.id;
      await c.addProfile(_kid('b', 'Bình', weekdays: [2]), makeActive: false);
      expect(cap.last.map((p) => p.id), containsAll([first, 'b']));
      expect(cap.last, hasLength(2));
      expect(c.activeProfile!.id, first);
    });
  });

  group('màn Nhắc nhở', () {
    testWidgets('có từ hai hồ sơ thì hiện ghi chú "nhắc cho tất cả"', (tester) async {
      final c = await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
      );
      final l = l10nOf(tester);
      final name = c.activeProfile!.displayName;
      expect(find.text(l.remindersAllProfilesNote(2, name)), findsNothing);

      final done = c.addProfile(_kid('b', 'Bình'), makeActive: false);
      await tester.pumpAndSettle();
      await done;
      expect(find.text(l.remindersAllProfilesNote(2, name)), findsOneWidget);
    });

    testWidgets('nút gửi thử: báo đã gửi', (tester) async {
      final fake = _FakeSend(TestNotificationResult.sent);
      await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: fake,
      );
      final l = l10nOf(tester);
      await tester.tap(find.text(l.remindersTestButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(fake.sent, 1);
      expect(find.text(l.remindersTestSent), findsOneWidget);
    });

    testWidgets('nút gửi thử: bị từ chối thì báo và hiện khung thông báo đang tắt',
        (tester) async {
      final fake = _FakeSend(TestNotificationResult.denied);
      await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: fake,
      );
      final l = l10nOf(tester);
      await tester.tap(find.text(l.remindersTestButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(l.remindersTestDenied), findsOneWidget);
      expect(find.text(l.remindersPermissionDenied), findsOneWidget);
    });

    testWidgets('nút gửi thử: máy không gửi được thì báo đúng câu', (tester) async {
      final fake = _FakeSend(TestNotificationResult.unavailable);
      await pumpScreen(
        tester,
        (c) => RemindersScreen(controller: c),
        size: const Size(375, 3000),
        notifications: fake,
      );
      final l = l10nOf(tester);
      await tester.tap(find.text(l.remindersTestButton));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text(l.remindersTestUnavailable), findsOneWidget);
      expect(find.text(l.remindersPermissionDenied), findsNothing);
    });
  });
}
