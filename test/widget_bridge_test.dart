import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/subject.dart';
import 'package:ihuou/services/widget_bridge.dart';

/// Thứ Hai 23/11/2026.
const monday = DateKey(2026, 11, 23);

StudentProfile _profile({
  List<Lesson> lessons = const [],
  List<ScheduleException> exceptions = const [],
}) => StudentProfile(
  id: 'p1',
  displayName: 'Hương',
  level: EducationLevel.highSchool,
  grade: 10,
  subjects: const [
    Subject(id: 's1', name: 'Toán', colorValue: 1),
    Subject(id: 's2', name: 'Ngữ văn', colorValue: 2),
  ],
  lessons: lessons,
  exceptions: exceptions,
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
);

Lesson _lesson({
  required String id,
  String subjectId = 's1',
  int weekday = 1,
  int period = 1,
  String? room,
}) => Lesson(
  id: id,
  subjectId: subjectId,
  weekday: weekday,
  dayPart: DayPart.morning,
  periodIndex: period,
  room: room,
);

void main() {
  group('dữ liệu cho widget (BR-08)', () {
    test('liệt kê các tiết trong ngày kèm giờ và phòng', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', period: 1, room: 'P.204'),
          _lesson(id: 'l2', subjectId: 's2', period: 2),
        ],
      );
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 6),
      );
      expect(out.dateLabel, '2026-11-23');
      expect(out.lessons.length, 2);
      // Dạng: tiết|giờ|môn|phòng
      expect(out.lessons.first, '1|07:00-07:45|Toán|P.204');
      expect(out.lessons.last, '2|07:50-08:35|Ngữ văn|');
      expect(out.dayOff, isFalse);
    });

    test('tiết tiếp theo là tiết chưa bắt đầu', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', period: 1),
          _lesson(id: 'l2', subjectId: 's2', period: 4),
        ],
      );
      // 8 giờ: tiết 1 (07:00) đã qua, tiết 4 thì chưa.
      // Tiết 4 bắt đầu 09:45 vì khung mặc định nghỉ dài 20 phút sau tiết 2.
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 8),
      );
      expect(out.nextLessonTitle, 'Ngữ văn');
      expect(out.nextLessonTime, '09:45');
    });

    test('hết tiết trong ngày thì không còn tiết tiếp theo', () {
      final p = _profile(lessons: [_lesson(id: 'l1', period: 1)]);
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 20),
      );
      expect(out.nextLessonTitle, isEmpty);
      expect(out.nextLessonTime, isEmpty);
    });

    test('nghỉ cả ngày thì báo nghỉ và không liệt kê tiết nào', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', period: 1)],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.dayOff,
            date: monday,
          ),
        ],
      );
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 6),
      );
      expect(out.dayOff, isTrue);
      expect(out.lessons, isEmpty);
      expect(out.nextLessonTitle, isEmpty);
    });

    test('tiết bị nghỉ riêng không hiện trên widget', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', period: 1),
          _lesson(id: 'l2', subjectId: 's2', period: 2),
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
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 6),
      );
      expect(out.lessons.length, 1);
      expect(out.lessons.first, contains('Ngữ văn'));
    });

    test('tiết đã đổi môn hiện môn mới', () {
      final p = _profile(
        lessons: [_lesson(id: 'l1', period: 1)],
        exceptions: [
          ScheduleException(
            id: 'e1',
            kind: ScheduleExceptionKind.lessonChanged,
            date: monday,
            lessonId: 'l1',
            subjectId: 's2',
          ),
        ],
      );
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 6),
      );
      expect(out.lessons.first, contains('Ngữ văn'));
    });

    test('lịch ngày mai gồm số tiết và tiết đầu', () {
      final p = _profile(
        lessons: [
          _lesson(id: 'l1', weekday: 2, period: 1),
          _lesson(id: 'l2', weekday: 2, subjectId: 's2', period: 2),
        ],
      );
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 6),
      );
      // Dạng: số tiết|giờ bắt đầu|môn đầu
      expect(out.tomorrowSummary, '2|07:00|Toán');
    });

    test('ngày mai không học thì để trống', () {
      final p = _profile(lessons: [_lesson(id: 'l1', weekday: 1)]);
      final out = WidgetBridge.buildPayload(
        p,
        now: DateTime(2026, 11, 23, 6),
      );
      expect(out.tomorrowSummary, isEmpty);
    });

    test('hồ sơ mẫu tạo được dữ liệu widget hợp lệ', () {
      final out = WidgetBridge.buildPayload(
        SampleData.profile(today: monday),
        now: DateTime(2026, 11, 23, 6),
      );
      expect(out.lessons, isNotEmpty);
      // Mỗi dòng phải đủ 4 phần, để phía Swift tách không bị lỗi.
      for (final line in out.lessons) {
        expect(line.split('|').length, 4);
      }
    });

    test('chuyển sang JSON đủ mọi khóa widget cần', () {
      final json = WidgetBridge.buildPayload(
        SampleData.profile(today: monday),
        now: DateTime(2026, 11, 23, 6),
      ).toJson();
      expect(json.keys, containsAll(<String>[
        'date',
        'lessons',
        'nextTitle',
        'nextTime',
        'tomorrow',
        'dayOff',
      ]));
    });
  });

  group('không làm app lỗi khi không có widget', () {
    test('tắt bridge thì push không ném lỗi', () async {
      const bridge = WidgetBridge(enabled: false);
      await bridge.init();
      await bridge.push(SampleData.profile());
      await bridge.push(null);
    });
  });
}
