import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/reminder_plan.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/models/subject.dart';
import 'package:ihuou/models/tasks.dart';

/// Thứ Hai 23/11/2026, 6 giờ sáng.
final now = DateTime(2026, 11, 23, 6);

StudentProfile _profile({
  ReminderSettings reminders = const ReminderSettings(),
  List<Lesson> lessons = const [],
  List<Homework> homework = const [],
  List<Exam> exams = const [],
  List<ScheduleException> exceptions = const [],
}) => StudentProfile(
  id: 'p1',
  displayName: 'Hương',
  level: EducationLevel.highSchool,
  grade: 10,
  subjects: const [Subject(id: 's1', name: 'Toán', colorValue: 1)],
  lessons: lessons,
  homework: homework,
  exams: exams,
  exceptions: exceptions,
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
  settings: ProfileSettings(reminders: reminders),
);

Lesson _lesson({int weekday = 1, int period = 1}) => Lesson(
  id: 'l$weekday-$period',
  subjectId: 's1',
  weekday: weekday,
  dayPart: DayPart.morning,
  periodIndex: period,
);

void main() {
  group('bật tắt từng nhóm nhắc (BR-07)', () {
    test('tắt hết thì không xếp lời nhắc nào', () {
      const off = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      );
      expect(off.anyEnabled, isFalse);
      final plan = const ReminderPlanner().plan(
        _profile(reminders: off, lessons: [_lesson()]),
        now: now,
      );
      expect(plan, isEmpty);
    });

    test('chỉ bật nhắc tiết học thì chỉ có lời nhắc tiết học', () {
      const only = ReminderSettings(
        nextLesson: true,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner().plan(
        _profile(reminders: only, lessons: [_lesson()]),
        now: now,
      );
      expect(plan, isNotEmpty);
      expect(plan.every((r) => r.kind == ReminderKind.lesson), isTrue);
    });

    test('nhắc tiết học trừ đúng số phút đặt trước', () {
      const s = ReminderSettings(
        nextLesson: true,
        nextLessonMinutesBefore: 20,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner().plan(
        _profile(reminders: s, lessons: [_lesson()]),
        now: now,
      );
      // Tiết 1 buổi sáng bắt đầu 07:00, nhắc trước 20 phút là 06:40.
      expect(plan.first.when, DateTime(2026, 11, 23, 6, 40));
    });

    test('nhắc bài tập đúng số ngày trước hạn, vào giờ đã đặt', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: true,
        homeworkDaysBefore: 2,
        homeworkAt: MinuteOfDay(19 * 60 + 30),
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner().plan(
        _profile(
          reminders: s,
          homework: [
            Homework(
              id: 'h1',
              subjectId: 's1',
              title: 'Làm bài 5',
              due: const DateKey(2026, 11, 27),
            ),
          ],
        ),
        now: now,
      );
      expect(plan.length, 1);
      expect(plan.first.kind, ReminderKind.homework);
      // Hạn 27/11, nhắc trước 2 ngày là 25/11 lúc 19:30.
      expect(plan.first.when, DateTime(2026, 11, 25, 19, 30));
      expect(plan.first.title, 'Làm bài 5');
    });

    test('bài tập đã làm xong thì không nhắc', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: true,
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner().plan(
        _profile(
          reminders: s,
          homework: [
            Homework(
              id: 'h1',
              subjectId: 's1',
              title: 'Xong rồi',
              due: const DateKey(2026, 11, 27),
              state: HomeworkState.done,
            ),
          ],
        ),
        now: now,
      );
      expect(plan, isEmpty);
    });

    test('kiểm tra dùng số ngày riêng nếu bài đó có đặt', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: true,
        examDaysBefore: 2,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner().plan(
        _profile(
          reminders: s,
          exams: [
            Exam(
              id: 'e1',
              subjectId: 's1',
              date: const DateKey(2026, 11, 30),
              kind: ExamKind.midterm,
              remindDaysBefore: 5,
            ),
          ],
        ),
        now: now,
      );
      // Đặt riêng 5 ngày nên nhắc ngày 25/11, không phải 28/11.
      expect(plan.first.when.day, 25);
    });

    test('lịch thay đổi được nhắc từ tối hôm trước', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: true,
        tomorrowAt: MinuteOfDay(20 * 60),
      );
      final plan = const ReminderPlanner().plan(
        _profile(
          reminders: s,
          lessons: [_lesson(weekday: 3)],
          exceptions: [
            ScheduleException(
              id: 'e1',
              kind: ScheduleExceptionKind.dayOff,
              date: const DateKey(2026, 11, 25),
            ),
          ],
        ),
        now: now,
      );
      expect(plan.any((r) => r.kind == ReminderKind.change), isTrue);
      final change = plan.firstWhere((r) => r.kind == ReminderKind.change);
      // Nghỉ ngày 25, nhắc tối 24 lúc 20:00.
      expect(change.when, DateTime(2026, 11, 24, 20));
    });

    test('ngày không có tiết thì không nhắc lịch ngày mai', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: true,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      );
      // Chỉ học thứ Hai. Lời nhắc cho thứ Hai 23/11 đáng ra phát tối 22/11,
      // tức là đã qua, nên bị bỏ. Phải nhìn xa 8 ngày mới tới thứ Hai 30/11
      // và nhắc vào tối 29/11.
      final plan = const ReminderPlanner(horizonDays: 8).plan(
        _profile(reminders: s, lessons: [_lesson(weekday: 1)]),
        now: now,
      );
      expect(plan.length, 1);
      expect(plan.first.kind, ReminderKind.tomorrow);
      expect(plan.first.when, DateTime(2026, 11, 29, 20));
    });
  });

  group('không nhắc việc đã qua', () {
    test('bỏ qua thời điểm trước lúc tính', () {
      const s = ReminderSettings(
        nextLesson: true,
        nextLessonMinutesBefore: 15,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      );
      // Lúc tính là 8 giờ sáng: tiết 1 (nhắc 6:45) đã qua, tiết 4 thì chưa.
      final plan = const ReminderPlanner(horizonDays: 1).plan(
        _profile(
          reminders: s,
          lessons: [_lesson(period: 1), _lesson(period: 4)],
        ),
        now: DateTime(2026, 11, 23, 8),
      );
      expect(plan.length, 1);
      expect(plan.first.periodIndex, 4);
    });

    test('bài tập quá hạn không còn lời nhắc trong tương lai', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: true,
        homeworkDaysBefore: 1,
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner().plan(
        _profile(
          reminders: s,
          homework: [
            Homework(
              id: 'h1',
              subjectId: 's1',
              title: 'Quá hạn',
              due: const DateKey(2026, 11, 1),
            ),
          ],
        ),
        now: now,
      );
      expect(plan, isEmpty);
    });

    test('việc quá xa cũng không xếp trước', () {
      const s = ReminderSettings(
        nextLesson: false,
        tomorrowSchedule: false,
        homeworkDue: true,
        homeworkDaysBefore: 0,
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner(horizonDays: 14).plan(
        _profile(
          reminders: s,
          homework: [
            Homework(
              id: 'h1',
              subjectId: 's1',
              title: 'Còn lâu',
              due: const DateKey(2027, 3, 1),
            ),
          ],
        ),
        now: now,
      );
      expect(plan, isEmpty);
    });
  });

  group('giới hạn 64 thông báo của iPhone', () {
    test('không bao giờ xếp quá số chỗ cho phép', () {
      const s = ReminderSettings(
        nextLesson: true,
        nextLessonMinutesBefore: 10,
        tomorrowSchedule: true,
        homeworkDue: true,
        exams: true,
        scheduleChanges: true,
      );
      // 7 ngày x 9 tiết x 2 tuần: nhiều hơn 60 rất nhiều.
      final lessons = <Lesson>[];
      for (var d = 1; d <= 7; d++) {
        for (var p = 1; p <= 9; p++) {
          lessons.add(_lesson(weekday: d, period: p));
        }
      }
      final plan = const ReminderPlanner(maxSlots: 60).plan(
        _profile(reminders: s, lessons: lessons),
        now: now,
      );
      expect(plan.length, lessThanOrEqualTo(60));
    });

    test('việc quan trọng được giữ chỗ trước tiết học thường', () {
      const s = ReminderSettings(
        nextLesson: true,
        nextLessonMinutesBefore: 10,
        tomorrowSchedule: false,
        homeworkDue: true,
        homeworkDaysBefore: 1,
        exams: true,
        examDaysBefore: 1,
        scheduleChanges: false,
      );
      final lessons = <Lesson>[];
      for (var d = 1; d <= 7; d++) {
        for (var p = 1; p <= 9; p++) {
          lessons.add(_lesson(weekday: d, period: p));
        }
      }
      // Chỉ cho 5 chỗ: kiểm tra và bài tập phải được ưu tiên.
      final plan = const ReminderPlanner(maxSlots: 5).plan(
        _profile(
          reminders: s,
          lessons: lessons,
          homework: [
            Homework(
              id: 'h1',
              subjectId: 's1',
              title: 'Bài gấp',
              due: const DateKey(2026, 11, 26),
            ),
          ],
          exams: [
            Exam(
              id: 'e1',
              subjectId: 's1',
              date: const DateKey(2026, 11, 27),
              kind: ExamKind.midterm,
            ),
          ],
        ),
        now: now,
      );
      expect(plan.length, 5);
      expect(plan.any((r) => r.kind == ReminderKind.exam), isTrue);
      expect(plan.any((r) => r.kind == ReminderKind.homework), isTrue);
    });

    test('mỗi lời nhắc có mã số riêng', () {
      const s = ReminderSettings(nextLesson: true);
      final lessons = [
        for (var p = 1; p <= 5; p++) _lesson(period: p),
      ];
      final plan = const ReminderPlanner().plan(
        _profile(reminders: s, lessons: lessons),
        now: now,
      );
      final ids = plan.map((r) => r.id).toSet();
      expect(ids.length, plan.length);
    });

    test('kết quả sắp theo thời gian tăng dần', () {
      const s = ReminderSettings(
        nextLesson: true,
        tomorrowSchedule: true,
        homeworkDue: true,
        exams: true,
      );
      final plan = const ReminderPlanner().plan(
        _profile(
          reminders: s,
          lessons: [_lesson(period: 1), _lesson(weekday: 3, period: 2)],
          homework: [
            Homework(
              id: 'h1',
              subjectId: 's1',
              title: 'X',
              due: const DateKey(2026, 11, 26),
            ),
          ],
          exams: [
            Exam(
              id: 'e1',
              subjectId: 's1',
              date: const DateKey(2026, 11, 30),
              kind: ExamKind.quiz,
            ),
          ],
        ),
        now: now,
      );
      for (var i = 1; i < plan.length; i++) {
        expect(
          plan[i].when.isBefore(plan[i - 1].when),
          isFalse,
          reason: 'lời nhắc không được xếp lùi thời gian',
        );
      }
    });
  });

  group('ReminderPlanner mặc định (không truyền maxSlots)', () {
    const all = ReminderSettings(
      nextLesson: true,
      nextLessonMinutesBefore: 10,
      tomorrowSchedule: true,
      homeworkDue: true,
      homeworkDaysBefore: 1,
      exams: true,
      examDaysBefore: 2,
      scheduleChanges: true,
    );

    /// Thứ tự ưu tiên ghi trong CLAUDE.md và reminder_plan.dart.
    const priority = [
      ReminderKind.change,
      ReminderKind.exam,
      ReminderKind.homework,
      ReminderKind.tomorrow,
      ReminderKind.lesson,
    ];

    // Thứ Hai đến Chủ nhật, mỗi ngày 5 tiết sáng có khung giờ.
    List<Lesson> weekLessons() => [
      for (var d = 1; d <= 7; d++)
        for (var p = 1; p <= 5; p++) _lesson(weekday: d, period: p),
    ];

    ScheduleException dayOff(String id, DateKey date) => ScheduleException(
      id: id,
      kind: ScheduleExceptionKind.dayOff,
      date: date,
    );

    Set<int> idsOf(List<PlannedReminder> list, ReminderKind kind) => {
      for (final r in list)
        if (r.kind == kind) r.id,
    };

    test('giá trị mặc định là 60 chỗ và nhìn trước 14 ngày', () {
      const planner = ReminderPlanner();
      expect(planner.maxSlots, 60);
      expect(planner.horizonDays, 14);
      // iPhone giữ tối đa 64: mặc định phải thấp hơn.
      expect(planner.maxSlots, lessThan(64));
    });

    test('cả 5 nhóm bật: tối đa 60, nhóm cao lấy chỗ trước nhóm thấp', () {
      final profile = _profile(
        reminders: all,
        lessons: weekLessons(),
        homework: [
          for (var i = 0; i < 4; i++)
            Homework(
              id: 'h$i',
              subjectId: 's1',
              title: 'Bài $i',
              due: DateKey(2026, 11, 26 + i),
            ),
        ],
        exams: [
          Exam(
            id: 'e1',
            subjectId: 's1',
            date: const DateKey(2026, 11, 30),
            kind: ExamKind.midterm,
          ),
          Exam(
            id: 'e2',
            subjectId: 's1',
            date: const DateKey(2026, 12, 2),
            kind: ExamKind.quiz,
          ),
        ],
        exceptions: [
          dayOff('x1', const DateKey(2026, 11, 25)),
          dayOff('x2', const DateKey(2026, 12, 1)),
        ],
      );

      final plan = const ReminderPlanner().plan(profile, now: now);
      // Bản không giới hạn: mã số lời nhắc không đổi theo maxSlots nên dùng
      // để biết lời nhắc nào đã bị cắt.
      final full = const ReminderPlanner(maxSlots: 1000).plan(profile, now: now);

      // Dữ liệu phải đủ để việc cắt có nghĩa: cả 5 nhóm có mặt, tổng vượt 60.
      for (final kind in ReminderKind.values) {
        expect(idsOf(full, kind), isNotEmpty, reason: 'thiếu nhóm $kind');
      }
      expect(full.length, greaterThan(60));

      expect(plan.length, 60);
      expect(plan.map((r) => r.id).toSet().length, 60, reason: 'mã trùng');
      for (final r in plan) {
        expect(idsOf(full, r.kind), contains(r.id));
      }

      // Đếm từng nhóm. Bốn nhóm cao đủ chỗ (2 + 2 + 4 + 11 = 19), phần còn
      // lại (41) dành cho các tiết học.
      int count(ReminderKind k) => idsOf(plan, k).length;
      expect(count(ReminderKind.change), 2);
      expect(count(ReminderKind.exam), 2);
      expect(count(ReminderKind.homework), 4);
      expect(count(ReminderKind.tomorrow), 11);
      expect(count(ReminderKind.lesson), 41);

      // Quy tắc tổng quát: khi một nhóm bị cắt thì mọi nhóm thấp hơn trống,
      // còn mọi nhóm cao hơn còn nguyên.
      var cut = false;
      for (final kind in priority) {
        final inFull = idsOf(full, kind);
        final inPlan = idsOf(plan, kind);
        if (cut) {
          expect(inPlan, isEmpty, reason: '$kind không được có chỗ');
        } else if (inPlan.length < inFull.length) {
          cut = true;
          // Trong nhóm bị cắt, giữ những lời nhắc sớm nhất.
          final kept = plan.where((r) => r.kind == kind).map((r) => r.when);
          final dropped = full
              .where((r) => r.kind == kind && !inPlan.contains(r.id))
              .map((r) => r.when);
          final lastKept = kept.reduce((a, b) => a.isAfter(b) ? a : b);
          for (final when in dropped) {
            expect(when.isBefore(lastKept), isFalse, reason: 'cắt nhầm $when');
          }
        } else {
          expect(inPlan, inFull, reason: '$kind phải còn đủ');
        }
      }
      expect(cut, isTrue, reason: 'việc cắt phải rơi vào một nhóm');

      // Kết quả cuối cùng sắp theo thời gian.
      for (var i = 1; i < plan.length; i++) {
        expect(plan[i].when.isBefore(plan[i - 1].when), isFalse);
      }
    });

    test('nhóm cao chiếm hết chỗ thì nhóm thấp không được xếp nữa', () {
      // 1 lịch đổi + 1 kiểm tra + 70 bài tập: bài tập cắt ở 58, ngày mai và
      // tiết học không còn chỗ dù cả hai đều bật.
      final profile = _profile(
        reminders: all,
        lessons: weekLessons(),
        homework: [
          for (var i = 0; i < 70; i++)
            Homework(
              id: 'h$i',
              subjectId: 's1',
              title: 'Bài $i',
              due: const DateKey(2026, 11, 30),
            ),
        ],
        exams: [
          Exam(
            id: 'e1',
            subjectId: 's1',
            date: const DateKey(2026, 11, 30),
            kind: ExamKind.midterm,
          ),
        ],
        exceptions: [dayOff('x1', const DateKey(2026, 11, 25))],
      );
      final plan = const ReminderPlanner().plan(profile, now: now);
      expect(plan.length, 60);
      int count(ReminderKind k) => plan.where((r) => r.kind == k).length;
      expect(count(ReminderKind.change), 1);
      expect(count(ReminderKind.exam), 1);
      expect(count(ReminderKind.homework), 58);
      expect(count(ReminderKind.tomorrow), 0);
      expect(count(ReminderKind.lesson), 0);
    });

    test('bật đủ 5 nhóm mà ít việc thì không bị cắt', () {
      final profile = _profile(
        reminders: all,
        lessons: [_lesson(period: 1)],
        homework: [
          Homework(
            id: 'h1',
            subjectId: 's1',
            title: 'Bài',
            due: const DateKey(2026, 11, 27),
          ),
        ],
      );
      final plan = const ReminderPlanner().plan(profile, now: now);
      final full = const ReminderPlanner(maxSlots: 1000).plan(profile, now: now);
      expect(plan.length, lessThan(60));
      expect(plan.map((r) => r.id).toList(), full.map((r) => r.id).toList());
    });
  });

  group('tiết đã nghỉ thì không nhắc', () {
    test('không nhắc tiết bị nghỉ', () {
      const s = ReminderSettings(
        nextLesson: true,
        tomorrowSchedule: false,
        homeworkDue: false,
        exams: false,
        scheduleChanges: false,
      );
      final plan = const ReminderPlanner(horizonDays: 1).plan(
        _profile(
          reminders: s,
          lessons: [_lesson(period: 1)],
          exceptions: [
            ScheduleException(
              id: 'e1',
              kind: ScheduleExceptionKind.lessonOff,
              date: const DateKey(2026, 11, 23),
              lessonId: 'l1-1',
            ),
          ],
        ),
        now: now,
      );
      expect(plan.where((r) => r.kind == ReminderKind.lesson), isEmpty);
    });
  });
}
