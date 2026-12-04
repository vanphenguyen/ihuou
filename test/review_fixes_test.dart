// Các lỗi do một bản đánh giá độc lập (02/12) chỉ ra. Mỗi test dưới đây tái
// hiện một lỗi và khóa bản sửa.
import 'dart:convert';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/logic/reminder_plan.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/models/subject.dart';
import 'package:ihuou/models/tasks.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/harness.dart';

const _mon = DateKey(2026, 11, 23);

/// Đếm số lần đặt lại lời nhắc.
class CountingNotifications extends NotificationService {
  CountingNotifications() : super(enabled: false);

  int reschedules = 0;

  @override
  Future<void> reschedule(
    List<StudentProfile> profiles, {
    String? languageCode,
    DateTime? now,
  }) async {
    reschedules++;
  }
}

/// Kho dữ liệu giả lập ổ đĩa đầy.
class FlakyStore extends AppStore {
  FlakyStore() : super(prefs: SharedPreferencesAsync());

  bool failSave = false;

  @override
  Future<void> save(AppData data) async {
    if (failSave) throw StateError('disk full');
    return super.save(data);
  }
}

AppController _controller(AppStore store, {NotificationService? n}) =>
    AppController(
      store: store,
      notifications: n ?? NotificationService(enabled: false),
      widgets: const WidgetBridge(enabled: false),
      avatarStorage: MemoryAvatarStorage(),
    );

void _freshPrefs() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
}

StudentProfile _examProfile(Exam exam) => StudentProfile(
  id: 'p',
  displayName: 'Em',
  level: EducationLevel.highSchool,
  grade: 10,
  subjects: const [Subject(id: 's1', name: 'Toán', colorValue: 1)],
  exams: [exam],
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
  settings: const ProfileSettings(
    reminders: ReminderSettings(
      nextLesson: false,
      tomorrowSchedule: false,
      homeworkDue: false,
      exams: true,
      scheduleChanges: false,
    ),
  ),
);

void main() {
  group('F-01: mã tiết không bao giờ trùng', () {
    test('chép ngày nhiều lần, sửa tiết giữa chừng, vẫn không trùng mã', () async {
      final c = await makeController(today: _mon);
      await c.copyDay(fromWeekday: 1, toWeekday: 2);
      final moved = c.activeProfile!.lessons.firstWhere((l) => l.weekday == 2);
      // Chuyển tiết đã chép sang thứ Tư rồi chép lại thứ Hai sang thứ Ba. Mã
      // ghép kiểu cũ ("<mã>-copy-2") sẽ trùng đúng mã của tiết vừa chuyển.
      await c.updateLesson(moved.copyWith(weekday: 3));
      await c.copyDay(fromWeekday: 1, toWeekday: 2);

      final ids = c.activeProfile!.lessons.map((l) => l.id).toList();
      expect(ids.toSet().length, ids.length, reason: 'có mã tiết trùng');

      final before = c.activeProfile!.lessons.length;
      await c.deleteLesson(moved.id);
      expect(c.activeProfile!.lessons.length, before - 1,
          reason: 'xóa một tiết kéo theo tiết khác');
    });

    test('dữ liệu cũ đã có mã trùng được vá khi nạp, không mất tiết', () {
      Map<String, Object?> lesson(int weekday) => {
        'id': 'trung',
        'subject': 's',
        'weekday': weekday,
        'part': 'morning',
        'period': 1,
      };
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p',
            'name': 'X',
            'grade': 10,
            'lessons': [lesson(1), lesson(2), lesson(3)],
          },
        ],
      });
      final lessons = AppStore.decode(raw).profiles.first.lessons;
      expect(lessons, hasLength(3));
      expect(lessons.map((l) => l.id).toSet(), hasLength(3));
      expect(lessons.first.id, 'trung', reason: 'tiết đầu giữ mã cũ');
      expect(lessons.map((l) => l.weekday), [1, 2, 3]);
    });
  });

  group('nhắc kiểm tra không đến sau giờ thi', () {
    final planner = const ReminderPlanner();
    final morning = DateTime(2026, 11, 23, 6);

    Exam exam({MinuteOfDay? start, int days = 0, DateKey? date}) => Exam.create(
      subjectId: 's1',
      date: date ?? _mon,
      kind: ExamKind.midterm,
      start: start,
      remindDaysBefore: days,
    );

    test('nhắc ngay hôm thi, thi 9:00: nhắc 8:00, không phải 19:00', () {
      final plan = planner.plan(
        _examProfile(exam(start: const MinuteOfDay(9 * 60))),
        now: morning,
      );
      expect(plan, hasLength(1));
      expect(plan.single.when, DateTime(2026, 11, 23, 8));
    });

    test('nhắc ngay hôm thi, chưa biết giờ thi: nhắc 6:30', () {
      final plan = planner.plan(_examProfile(exam()), now: morning);
      expect(plan.single.when, DateTime(2026, 11, 23, 6, 30));
    });

    test('thi buổi tối sau 19:00 thì vẫn nhắc 19:00', () {
      final plan = planner.plan(
        _examProfile(exam(start: const MinuteOfDay(20 * 60 + 30))),
        now: morning,
      );
      expect(plan.single.when, DateTime(2026, 11, 23, 19));
    });

    test('nhắc trước một ngày thì giữ giờ nhắc mặc định 19:00 hôm trước', () {
      final plan = planner.plan(
        _examProfile(
          exam(
            days: 1,
            date: const DateKey(2026, 11, 24),
            start: const MinuteOfDay(7 * 60 + 30),
          ),
        ),
        now: morning,
      );
      expect(plan.single.when, DateTime(2026, 11, 23, 19));
    });

    test('giờ nhắc đã qua thì bỏ, không đặt vào quá khứ', () {
      final plan = planner.plan(
        _examProfile(exam(start: const MinuteOfDay(6 * 60 + 30))),
        now: morning,
      );
      expect(plan, isEmpty);
    });
  });

  group('"xóa toàn bộ dữ liệu" xóa cả bản dự phòng', () {
    test('AppStore.clear xóa khóa chính lẫn khóa dự phòng', () async {
      _freshPrefs();
      final prefs = SharedPreferencesAsync();
      final store = AppStore(prefs: prefs);
      await prefs.setString(AppStore.dataKey, 'x');
      await prefs.setString(AppStore.backupKey, 'ban-sao-co-ten-hoc-sinh');
      await store.clear();
      expect(await prefs.getString(AppStore.dataKey), isNull);
      expect(await prefs.getString(AppStore.backupKey), isNull);
    });

    test('clearAll của controller cũng xóa bản dự phòng', () async {
      _freshPrefs();
      final prefs = SharedPreferencesAsync();
      await prefs.setString(AppStore.backupKey, 'du-lieu-cu');
      final c = _controller(AppStore(prefs: prefs));
      await c.restore(SampleData.appData(today: _mon));
      await c.clearAll();
      expect(await prefs.getString(AppStore.backupKey), isNull);
      expect(c.profiles, isEmpty);
    });
  });

  group('lưu lỗi thì báo người dùng', () {
    test('ghi thất bại: thay đổi vẫn ở bộ nhớ, có báo lỗi, lần sau lưu lại được',
        () async {
      _freshPrefs();
      final store = FlakyStore();
      final c = _controller(store);
      await c.restore(SampleData.appData(today: _mon));
      expect(c.notice, isNull);

      store.failSave = true;
      await expectLater(c.setTheme('bloom'), throwsA(isA<StateError>()));
      expect(c.notice, AppNotice.saveFailed);
      expect(c.activeProfile!.settings.themeId, 'bloom');

      // Một lần lỗi không được chặn các lần sau.
      c.clearNotice();
      store.failSave = false;
      await c.setTheme('explorer');
      expect(c.notice, isNull);
      expect(c.activeProfile!.settings.themeId, 'explorer');
    });

    test('dữ liệu cũ không đọc được: mở app có cờ báo và bản gốc còn', () async {
      _freshPrefs();
      final prefs = SharedPreferencesAsync();
      await prefs.setString(AppStore.dataKey, 'hong {{{');
      final c = _controller(AppStore(prefs: prefs));
      await c.load();
      expect(c.profiles, isEmpty);
      expect(c.notice, AppNotice.dataRecovered);
      expect(await prefs.getString(AppStore.backupKey), 'hong {{{');
    });
  });

  group('F-02: làm mới lời nhắc và ngày khi qua đêm hoặc mở lại từ nền', () {
    test('refreshClock đặt lại lời nhắc và cập nhật "hôm nay"', () async {
      _freshPrefs();
      final fake = CountingNotifications();
      late AppController c;
      await withClock(Clock.fixed(DateTime(2026, 11, 23, 9)), () async {
        c = _controller(AppStore(prefs: SharedPreferencesAsync()), n: fake);
        await c.restore(SampleData.appData(today: _mon));
        await c.load();
      });
      final afterLoad = fake.reschedules;
      expect(c.today, _mon);

      await withClock(Clock.fixed(DateTime(2026, 11, 26, 7)), () async {
        await c.refreshClock();
      });
      expect(fake.reschedules, greaterThan(afterLoad));
      expect(c.today, const DateKey(2026, 11, 26));
    });

    test('chưa nạp dữ liệu thì refreshClock không làm gì', () async {
      _freshPrefs();
      final fake = CountingNotifications();
      final c = _controller(AppStore(prefs: SharedPreferencesAsync()), n: fake);
      await c.refreshClock();
      expect(fake.reschedules, 0);
    });
  });

  group('đồ cần mang theo lịch thật của ngày', () {
    final sunday = _mon.addDays(6);

    Future<AppController> withSupply(SupplyItem item) async {
      final c = await makeController(today: _mon);
      await c.addSupply(item);
      return c;
    }

    bool shown(AppController c, SupplyItem item, DateKey day) =>
        c.suppliesFor(day).any((s) => s.id == item.id);

    test('ngày nghỉ cả ngày thì đồ theo thứ không hiện', () async {
      final item = SupplyItem.create(name: 'Máy tính', weekday: 1);
      final c = await withSupply(item);
      expect(shown(c, item, _mon), isTrue);
      await c.addException(
        ScheduleException.create(
          kind: ScheduleExceptionKind.dayOff,
          date: _mon,
        ),
      );
      expect(shown(c, item, _mon), isFalse);
    });

    test('đồ gắn môn chỉ hiện khi môn đó có tiết ngày đó', () async {
      final math = SupplyItem.create(
        name: 'Thước',
        subjectId: 'sub-math',
        weekday: 1,
      );
      final c = await withSupply(math);
      expect(shown(c, math, _mon), isTrue);
      // Nghỉ đúng tiết Toán (tiết 4 và 5 buổi sáng thứ Hai): không phải mang.
      for (final period in [4, 5]) {
        await c.addException(
          ScheduleException.create(
            kind: ScheduleExceptionKind.lessonOff,
            date: _mon,
            dayPart: DayPart.morning,
            periodIndex: period,
          ),
        );
      }
      expect(shown(c, math, _mon), isFalse);
    });

    test('đồ hằng ngày chỉ hiện ngày có tiết, không hiện Chủ nhật', () async {
      final item = SupplyItem.create(name: 'Thẻ học sinh');
      final c = await withSupply(item);
      expect(shown(c, item, _mon), isTrue);
      expect(shown(c, item, sunday), isFalse);
    });

    test('đồ ghi đúng một ngày cụ thể luôn hiện, kể cả ngày không có tiết', () async {
      final item = SupplyItem.create(name: 'Đi dã ngoại', date: sunday);
      final c = await withSupply(item);
      expect(shown(c, item, sunday), isTrue);
      expect(shown(c, item, _mon), isFalse);
    });

    test('đồ người dùng tự gắn môn với thứ mà thời khóa biểu không có thì giữ', () async {
      // Toán không học thứ Bảy; người dùng vẫn chủ động ghi đồ cho thứ Bảy.
      final item = SupplyItem.create(
        name: 'Sách bài tập',
        subjectId: 'sub-math',
        weekday: 6,
      );
      final c = await withSupply(item);
      expect(shown(c, item, _mon.addDays(5)), isTrue);
    });
  });
}
