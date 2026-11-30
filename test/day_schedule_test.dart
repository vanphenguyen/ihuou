import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/models/subject.dart';

/// 23/11/2026 là thứ Hai, 29/11/2026 là Chủ nhật.
const monday = DateKey(2026, 11, 23);
const tuesday = DateKey(2026, 11, 24);

Subject _subject(String id, String name) =>
    Subject(id: id, name: name, colorValue: 0xFF0088FF);

Lesson _lesson({
  required String id,
  required String subjectId,
  int weekday = 1,
  DayPart part = DayPart.morning,
  int period = 1,
  WeekPattern pattern = WeekPattern.every,
}) => Lesson(
  id: id,
  subjectId: subjectId,
  weekday: weekday,
  dayPart: part,
  periodIndex: period,
  weekPattern: pattern,
);

StudentProfile _profile({
  List<Lesson> lessons = const [],
  List<ScheduleException> exceptions = const [],
  ProfileSettings settings = const ProfileSettings(),
}) => StudentProfile(
  id: 'p1',
  displayName: 'Hương',
  level: EducationLevel.highSchool,
  grade: 10,
  subjects: [
    _subject('s-math', 'Toán'),
    _subject('s-lit', 'Ngữ văn'),
    _subject('s-pe', 'Thể dục'),
  ],
  lessons: lessons,
  exceptions: exceptions,
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
  settings: settings,
);

void main() {
  group('lịch ngày thường', () {
    test('chỉ lấy tiết của đúng thứ', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', subjectId: 's-math', weekday: 1),
          _lesson(id: 'l2', subjectId: 's-lit', weekday: 2),
        ],
      );
      final day = ScheduleEngine(p).resolve(monday);
      expect(day.lessons.length, 1);
      expect(day.lessons.first.subject?.name, 'Toán');
    });

    test('gắn đúng khung giờ của tiết', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math', period: 1)],
      );
      final day = ScheduleEngine(p).resolve(monday);
      // Khung mặc định THPT: tiết 1 buổi sáng bắt đầu 07:00, dài 45 phút.
      expect(day.lessons.first.slot?.start.minutes, 7 * 60);
      expect(day.lessons.first.slot?.end.minutes, 7 * 60 + 45);
    });

    test('sắp tiết theo buổi rồi theo giờ', () {
      final p = _profile(
        lessons: [
          _lesson(
            id: 'l-pm',
            subjectId: 's-pe',
            part: DayPart.afternoon,
            period: 1,
          ),
          _lesson(id: 'l-am2', subjectId: 's-lit', period: 2),
          _lesson(id: 'l-am1', subjectId: 's-math', period: 1),
        ],
      );
      final day = ScheduleEngine(p).resolve(monday);
      expect(
        day.lessons.map((l) => l.lessonId).toList(),
        ['l-am1', 'l-am2', 'l-pm'],
      );
    });

    test('ngày không có tiết thì isEmpty', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math', weekday: 1)],
      );
      // Chủ nhật không có tiết nào.
      expect(ScheduleEngine(p).resolve(const DateKey(2026, 11, 29)).isEmpty, isTrue);
    });

    test('môn đã bị xóa thì tiết vẫn còn chỗ nhưng không có môn', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 'khong-ton-tai')],
      );
      final day = ScheduleEngine(p).resolve(monday);
      expect(day.lessons.length, 1);
      expect(day.lessons.first.subject, isNull);
      expect(day.lessons.first.status, LessonStatus.normal);
    });
  });

  group('ngoại lệ không sửa mẫu lịch gốc (BRD 7.4)', () {
    test('nghỉ cả ngày làm mọi tiết thành nghỉ', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', subjectId: 's-math', period: 1),
          _lesson(id: 'l2', subjectId: 's-lit', period: 2),
        ],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: monday,
            note: 'Nghỉ lễ',
          ),
        ],
      );
      final day = ScheduleEngine(p).resolve(monday);
      expect(day.dayOff, isTrue);
      expect(day.dayOffNote, 'Nghỉ lễ');
      expect(day.lessons.every((l) => l.isCancelled), isTrue);
      expect(day.teachingLessons, isEmpty);
      expect(day.hasChanges, isTrue);
      // Mẫu lịch gốc vẫn còn nguyên hai tiết.
      expect(p.lessons.length, 2);
    });

    test('bỏ ngoại lệ thì lịch trở lại như cũ', () {
      final lessons = [_lesson(id: 'l1', subjectId: 's-math')];
      final withOff = _profile(
        lessons: lessons,
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: monday,
          ),
        ],
      );
      expect(ScheduleEngine(withOff).resolve(monday).dayOff, isTrue);

      final withoutOff = _profile(lessons: lessons);
      final day = ScheduleEngine(withoutOff).resolve(monday);
      expect(day.dayOff, isFalse);
      expect(day.lessons.first.status, LessonStatus.normal);
    });

    test('nghỉ buổi chỉ ảnh hưởng buổi đó', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'am', subjectId: 's-math', part: DayPart.morning),
          _lesson(id: 'pm', subjectId: 's-pe', part: DayPart.afternoon),
        ],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.partOff,
            date: monday,
            dayPart: DayPart.morning,
          ),
        ],
      );
      final day = ScheduleEngine(p).resolve(monday);
      final am = day.lessons.firstWhere((l) => l.lessonId == 'am');
      final pm = day.lessons.firstWhere((l) => l.lessonId == 'pm');
      expect(am.isCancelled, isTrue);
      expect(pm.isCancelled, isFalse);
    });

    test('nghỉ một tiết theo mã tiết', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', subjectId: 's-math', period: 1),
          _lesson(id: 'l2', subjectId: 's-lit', period: 2),
        ],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.lessonOff,
            date: monday,
            lessonId: 'l2',
          ),
        ],
      );
      final day = ScheduleEngine(p).resolve(monday);
      expect(day.lessons.firstWhere((l) => l.lessonId == 'l1').isCancelled, isFalse);
      expect(day.lessons.firstWhere((l) => l.lessonId == 'l2').isCancelled, isTrue);
    });

    test('nghỉ một tiết theo buổi và số tiết khi không có mã', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math', period: 3)],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.lessonOff,
            date: monday,
            dayPart: DayPart.morning,
            periodIndex: 3,
          ),
        ],
      );
      expect(ScheduleEngine(p).resolve(monday).lessons.first.isCancelled, isTrue);
    });

    test('đổi tiết giữ lại môn gốc để so sánh', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math')],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.lessonChanged,
            date: monday,
            lessonId: 'l1',
            subjectId: 's-lit',
            room: 'P.204',
            note: 'Cô Toán đi họp',
          ),
        ],
      );
      final l = ScheduleEngine(p).resolve(monday).lessons.first;
      expect(l.status, LessonStatus.changed);
      expect(l.subject?.name, 'Ngữ văn');
      expect(l.originalSubject?.name, 'Toán');
      expect(l.room, 'P.204');
      expect(l.note, 'Cô Toán đi họp');
    });

    test('học bù thêm tiết mới vào ngày trống', () {
      final p = _profile(
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.makeupLesson,
            date: tuesday,
            dayPart: DayPart.afternoon,
            periodIndex: 1,
            subjectId: 's-math',
          ),
        ],
      );
      final day = ScheduleEngine(p).resolve(tuesday);
      expect(day.lessons.length, 1);
      expect(day.lessons.first.status, LessonStatus.makeup);
      expect(day.lessons.first.subject?.name, 'Toán');
      expect(day.teachingLessons.length, 1);
    });

    test('nghỉ cả ngày thì không thêm tiết học bù', () {
      final p = _profile(
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: tuesday,
          ),
          ScheduleException(
            id: 'e2',
            kind: ScheduleExceptionKind.makeupLesson,
            date: tuesday,
            subjectId: 's-math',
          ),
        ],
      );
      final day = ScheduleEngine(p).resolve(tuesday);
      expect(day.lessons.where((l) => l.status == LessonStatus.makeup), isEmpty);
    });

    test('nghỉ cả ngày thắng đổi tiết', () {
      // Thứ tự ưu tiên: nghỉ cả ngày mạnh hơn đổi tiết.
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math')],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.lessonChanged,
            date: monday,
            lessonId: 'l1',
            subjectId: 's-lit',
          ),
          ScheduleException(
            id: 'e2',
            kind: ScheduleExceptionKind.dayOff,
            date: monday,
          ),
        ],
      );
      expect(ScheduleEngine(p).resolve(monday).lessons.first.isCancelled, isTrue);
    });

    test('ngoại lệ theo khoảng ngày áp dụng cho mọi ngày trong khoảng', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', subjectId: 's-math', weekday: 1),
          _lesson(id: 'l2', subjectId: 's-lit', weekday: 2),
        ],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: monday,
            dateTo: tuesday,
          ),
        ],
      );
      final engine = ScheduleEngine(p);
      expect(engine.resolve(monday).dayOff, isTrue);
      expect(engine.resolve(tuesday).dayOff, isTrue);
      // Ngoài khoảng thì không bị ảnh hưởng.
      expect(engine.resolve(monday.addDays(7)).dayOff, isFalse);
    });

    test('ngoại lệ ngày khác không ảnh hưởng ngày này', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math')],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: monday.addDays(7),
          ),
        ],
      );
      final day = ScheduleEngine(p).resolve(monday);
      expect(day.dayOff, isFalse);
      expect(day.hasChanges, isFalse);
    });
  });

  group('tuần A/B và tuần chẵn lẻ (BR-15)', () {
    test('không bật chu kỳ thì mọi tiết đều áp dụng', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'a', subjectId: 's-math', pattern: WeekPattern.weekA),
          _lesson(id: 'b', subjectId: 's-lit', pattern: WeekPattern.weekB),
        ],
      );
      // Chưa bật chu kỳ: tuần nào cũng là "mọi tuần". Tiết tuần A/B cũ vẫn
      // hiện để người dùng thấy và sửa được, không bị ẩn mà vẫn chiếm chỗ
      // (F-05).
      final day = ScheduleEngine(p).resolve(monday);
      expect(day.weekPattern, WeekPattern.every);
      expect(day.lessons.map((l) => l.lessonId).toSet(), {'a', 'b'});
    });

    test('tuần A/B luân phiên theo mốc đã chọn', () {
      const settings = ProfileSettings(
        weekCycle: WeekCycle(mode: WeekCycleMode.abWeeks, cycleAnchor: monday),
      );
      final p = _profile(
        lessons: [
          _lesson(id: 'a', subjectId: 's-math', pattern: WeekPattern.weekA),
          _lesson(id: 'b', subjectId: 's-lit', pattern: WeekPattern.weekB),
          _lesson(
            id: 'e',
            subjectId: 's-pe',
            period: 2,
            pattern: WeekPattern.every,
          ),
        ],
        settings: settings,
      );
      final engine = ScheduleEngine(p);

      final weekA = engine.resolve(monday);
      expect(weekA.weekPattern, WeekPattern.weekA);
      expect(
        weekA.lessons.map((l) => l.lessonId).toSet(),
        {'a', 'e'},
      );

      final weekB = engine.resolve(monday.addDays(7));
      expect(weekB.weekPattern, WeekPattern.weekB);
      expect(
        weekB.lessons.map((l) => l.lessonId).toSet(),
        {'b', 'e'},
      );

      // Hai tuần sau lại là tuần A.
      expect(engine.resolve(monday.addDays(14)).weekPattern, WeekPattern.weekA);
    });

    test('tuần trước mốc vẫn tính đúng', () {
      const settings = ProfileSettings(
        weekCycle: WeekCycle(mode: WeekCycleMode.abWeeks, cycleAnchor: monday),
      );
      final p = _profile(settings: settings);
      // Tuần ngay trước mốc phải là tuần B.
      expect(
        ScheduleEngine(p).resolve(monday.addDays(-7)).weekPattern,
        WeekPattern.weekB,
      );
      expect(
        ScheduleEngine(p).resolve(monday.addDays(-14)).weekPattern,
        WeekPattern.weekA,
      );
    });

    test('bật tuần A/B mà chưa chọn mốc thì coi như mọi tuần', () {
      // Không được tự đoán mốc: thiếu mốc thì không áp dụng chu kỳ.
      const settings = ProfileSettings(
        weekCycle: WeekCycle(mode: WeekCycleMode.abWeeks),
      );
      final p = _profile(settings: settings);
      expect(
        ScheduleEngine(p).resolve(monday).weekPattern,
        WeekPattern.every,
      );
    });

    test('tuần chẵn lẻ đổi mẫu mỗi tuần', () {
      const settings = ProfileSettings(
        weekCycle: WeekCycle(mode: WeekCycleMode.oddEven),
      );
      final p = _profile(settings: settings);
      final engine = ScheduleEngine(p);
      final thisWeek = engine.resolve(monday).weekPattern;
      final nextWeek = engine.resolve(monday.addDays(7)).weekPattern;
      expect(thisWeek, isNot(nextWeek));
      // Mọi ngày trong cùng tuần cho cùng một mẫu.
      for (var i = 0; i < 7; i++) {
        expect(engine.resolve(monday.addDays(i)).weekPattern, thisWeek);
      }
    });
  });

  group('tiện ích tuần và ngày học tiếp theo', () {
    test('resolveWeek trả về đúng 7 ngày liên tiếp từ đầu tuần', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math', weekday: 1)],
      );
      // Truyền ngày giữa tuần, vẫn phải bắt đầu từ thứ Hai.
      final week = ScheduleEngine(p).resolveWeek(const DateKey(2026, 11, 26));
      expect(week.length, 7);
      expect(week.first.date, monday);
      expect(week.last.date, const DateKey(2026, 11, 29));
    });

    test('nextSchoolDay bỏ qua ngày trống', () {
      final p = _profile(
        // Chỉ học thứ Năm.
        lessons: [_lesson(id: 'l1', subjectId: 's-math', weekday: 4)],
      );
      final next = ScheduleEngine(p).nextSchoolDay(monday);
      expect(next?.date, const DateKey(2026, 11, 26));
    });

    test('nextSchoolDay bỏ qua ngày bị nghỉ cả ngày', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', subjectId: 's-math', weekday: 1)],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: monday,
          ),
        ],
      );
      // Thứ Hai bị nghỉ nên phải nhảy sang thứ Hai tuần sau.
      expect(
        ScheduleEngine(p).nextSchoolDay(monday)?.date,
        monday.addDays(7),
      );
    });

    test('không có tiết nào thì nextSchoolDay trả null', () {
      final p = _profile();
      expect(ScheduleEngine(p).nextSchoolDay(monday), isNull);
    });

    test('firstLesson bỏ qua tiết đã nghỉ', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', subjectId: 's-math', period: 1),
          _lesson(id: 'l2', subjectId: 's-lit', period: 2),
        ],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.lessonOff,
            date: monday,
            lessonId: 'l1',
          ),
        ],
      );
      expect(ScheduleEngine(p).resolve(monday).firstLesson?.lessonId, 'l2');
    });
  });
}
