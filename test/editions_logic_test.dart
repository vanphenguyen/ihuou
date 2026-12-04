// BR-22: đợt thời khóa biểu (áp dụng từ ngày). Phần logic thuần, không cần giao diện.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/logic/timetable_editions.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/subject.dart';

// 09/11/2026 là thứ Hai.
const _nov9 = DateKey(2026, 11, 9);
const _nov11 = DateKey(2026, 11, 11); // thứ Tư

Lesson _lesson(
  String id,
  String subject,
  int weekday,
  int period, {
  DateKey? from,
}) => Lesson(
  id: id,
  subjectId: subject,
  weekday: weekday,
  dayPart: DayPart.morning,
  periodIndex: period,
  effectiveFrom: from,
);

StudentProfile _profile({
  List<Lesson>? lessons,
  List<DateKey> editions = const [],
}) => StudentProfile(
  id: 'p',
  displayName: 'An',
  level: EducationLevel.highSchool,
  grade: 10,
  subjects: const [
    Subject(id: 'math', name: 'Toán', colorValue: 1),
    Subject(id: 'lit', name: 'Ngữ văn', colorValue: 2),
  ],
  lessons: lessons ?? const [],
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
  editions: editions,
);

String? _nameOn(StudentProfile p, DateKey day, int period) {
  final day0 = ScheduleEngine(p).resolve(day);
  for (final l in day0.lessons) {
    if (l.periodIndex == period) return l.subject?.name;
  }
  return null;
}

void main() {
  group('đợt nào có hiệu lực vào ngày nào', () {
    final p = _profile(
      lessons: [
        _lesson('a', 'math', 1, 1),
        _lesson('b', 'lit', 1, 1, from: _nov9),
      ],
    );

    test('trước mọi đợt có ngày thì dùng đợt đầu (null)', () {
      expect(TimetableEditions.activeOn(p, const DateKey(2026, 11, 8)), isNull);
      expect(TimetableEditions.activeOn(p, const DateKey(2026, 1, 1)), isNull);
    });

    test('đúng ngày bắt đầu là đợt mới, sau đó vẫn là đợt mới', () {
      expect(TimetableEditions.activeOn(p, _nov9), _nov9);
      expect(TimetableEditions.activeOn(p, const DateKey(2027, 3, 1)), _nov9);
    });

    test('hồ sơ không có đợt nào thì mọi ngày là đợt đầu', () {
      final plain = _profile(lessons: [_lesson('a', 'math', 1, 1)]);
      expect(TimetableEditions.activeOn(plain, _nov9), isNull);
      expect(TimetableEditions.starts(plain), isEmpty);
      expect(TimetableEditions.all(plain), [null]);
    });

    test('nhiều đợt: lấy đợt có ngày lớn nhất không sau ngày đang xét', () {
      final many = _profile(
        lessons: [
          _lesson('a', 'math', 1, 1),
          _lesson('b', 'lit', 1, 1, from: _nov9),
          _lesson('c', 'math', 1, 1, from: const DateKey(2027, 1, 18)),
        ],
      );
      expect(
        TimetableEditions.activeOn(many, const DateKey(2027, 1, 17)),
        _nov9,
      );
      expect(
        TimetableEditions.activeOn(many, const DateKey(2027, 1, 18)),
        const DateKey(2027, 1, 18),
      );
    });

    test('đợt khai báo mà chưa có tiết vẫn tính là một đợt', () {
      final empty = _profile(
        lessons: [_lesson('a', 'math', 1, 1)],
        editions: [_nov9],
      );
      expect(TimetableEditions.starts(empty), [_nov9]);
      expect(TimetableEditions.lessonsOf(empty, _nov9), isEmpty);
      expect(TimetableEditions.lessonsOn(empty, _nov9), isEmpty);
    });

    test('tiết mang ngày mà danh sách đợt quên khai báo vẫn có đợt', () {
      // Danh sách `editions` bị thiếu: ngày của tiết là nguồn sự thật.
      expect(TimetableEditions.starts(p), [_nov9]);
    });
  });

  group('lịch từng ngày theo đợt', () {
    final p = _profile(
      lessons: [
        _lesson('a', 'math', 1, 1),
        _lesson('b', 'lit', 1, 1, from: _nov9),
        _lesson('c', 'math', 1, 2, from: _nov9),
      ],
    );

    test('tuần trước ngày đổi giữ lịch cũ', () {
      expect(_nameOn(p, const DateKey(2026, 11, 2), 1), 'Toán');
      expect(_nameOn(p, const DateKey(2026, 11, 2), 2), isNull);
    });

    test('từ ngày đổi trở đi dùng lịch mới', () {
      expect(_nameOn(p, _nov9, 1), 'Ngữ văn');
      expect(_nameOn(p, _nov9, 2), 'Toán');
      expect(_nameOn(p, const DateKey(2026, 11, 16), 1), 'Ngữ văn');
    });

    test('đợt đổi giữa tuần: mỗi ngày dùng đúng đợt của nó', () {
      final mid = _profile(
        lessons: [
          _lesson('a', 'math', 1, 1), // thứ Hai, đợt đầu
          _lesson('b', 'math', 3, 1), // thứ Tư, đợt đầu
          _lesson('c', 'lit', 3, 1, from: _nov11), // thứ Tư, đợt mới
        ],
      );
      // Thứ Hai 9/11 vẫn đợt đầu, thứ Tư 11/11 đã sang đợt mới.
      expect(_nameOn(mid, _nov9, 1), 'Toán');
      expect(_nameOn(mid, _nov11, 1), 'Ngữ văn');
      // Thứ Hai tuần sau: đợt mới không có tiết thứ Hai, nên trống.
      expect(_nameOn(mid, const DateKey(2026, 11, 16), 1), isNull);
    });

    test('đợt mới để trống thì các ngày thuộc đợt đó không có tiết', () {
      final blank = _profile(
        lessons: [_lesson('a', 'math', 1, 1)],
        editions: [_nov9],
      );
      expect(_nameOn(blank, const DateKey(2026, 11, 2), 1), 'Toán');
      expect(_nameOn(blank, _nov9, 1), isNull);
    });

    test('ngoại lệ vẫn phủ lên đợt đang dùng', () {
      final withOff = p.copyWith(
        exceptions: [
          ScheduleException(
            id: 'e',
            kind: ScheduleExceptionKind.dayOff,
            date: _nov9,
          ),
        ],
      );
      final day = ScheduleEngine(withOff).resolve(_nov9);
      expect(day.lessons.every((l) => l.isCancelled), isTrue);
      expect(day.lessons, isNotEmpty);
    });
  });

  group('tình trạng của đợt', () {
    final p = _profile(
      lessons: [
        _lesson('a', 'math', 1, 1),
        _lesson('b', 'lit', 1, 1, from: _nov9),
      ],
    );

    test('đang dùng, sắp áp dụng, đã qua', () {
      const today = DateKey(2026, 11, 20);
      expect(
        TimetableEditions.statusOf(p, _nov9, today),
        EditionStatus.inUse,
      );
      expect(TimetableEditions.statusOf(p, null, today), EditionStatus.past);
      expect(
        TimetableEditions.statusOf(p, _nov9, const DateKey(2026, 11, 1)),
        EditionStatus.upcoming,
      );
      expect(
        TimetableEditions.statusOf(p, null, const DateKey(2026, 11, 1)),
        EditionStatus.inUse,
      );
    });
  });

  // JSON: xem editions_json_test.dart.
  test('khóa JSON dùng bộ mã hóa chuẩn (không phụ thuộc thứ tự khóa)', () {
    final json = jsonEncode(
      _lesson('b', 'lit', 1, 1, from: _nov9).toJson(),
    );
    expect(json, contains('"from":"2026-11-09"'));
  });
}
