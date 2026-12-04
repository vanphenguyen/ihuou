// BR-25, mục 25.11: khung giờ mặc định của hồ sơ THCS, THPT mới, theo giờ học
// chủ dự án đưa ngày 03/12/2026, có truy bài đầu mỗi buổi.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/bell_defaults.dart';
import 'package:ihuou/logic/bell_calc.dart';
import 'package:ihuou/logic/bell_timeline.dart';
import 'package:ihuou/models/bell_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';

String _hm(int m) =>
    '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';

List<String> _slots(BellTimeline t, DayPart part) => [
  for (final s in t.slotsOf(part)) '${_hm(s.startMin)}-${_hm(s.endMin)}',
];

List<String> _gaps(BellTimeline t, DayPart part, BellGapKind kind) => [
  for (final g in t.gaps)
    if (g.part == part && g.kind == kind) '${_hm(g.startMin)}-${_hm(g.endMin)}',
];

void main() {
  final t = BellCalc.timeline(BellDefaults.schedule);

  test('khung giờ mặc định hợp lệ', () {
    expect(t.isValid, isTrue, reason: '${t.issues}');
  });

  test('buổi sáng đúng giờ chủ dự án đưa', () {
    expect(_gaps(t, DayPart.morning, BellGapKind.prep), ['07:00-07:15']);
    expect(_slots(t, DayPart.morning), [
      '07:15-08:00',
      '08:05-08:50',
      '09:05-09:50',
      '09:55-10:40',
      '10:45-11:30',
    ]);
    expect(_gaps(t, DayPart.morning, BellGapKind.recess), [
      '08:00-08:05',
      '08:50-09:05',
      '09:50-09:55',
      '10:40-10:45',
    ]);
    expect(t.endOf(DayPart.morning), const MinuteOfDay(11 * 60 + 30));
  });

  test('buổi chiều đúng giờ chủ dự án đưa', () {
    expect(_gaps(t, DayPart.afternoon, BellGapKind.prep), ['14:00-14:15']);
    expect(_slots(t, DayPart.afternoon), [
      '14:15-15:00',
      '15:05-15:50',
      '16:00-16:45',
    ]);
    expect(_gaps(t, DayPart.afternoon, BellGapKind.recess), [
      '15:00-15:05',
      '15:50-16:00',
    ]);
    expect(t.dayEnd, const MinuteOfDay(16 * 60 + 45));
  });

  test('nghỉ trưa từ hết tiết 5 sáng tới đầu truy bài chiều', () {
    expect(t.lunch, isNotNull);
    expect(_hm(t.lunch!.startMin), '11:30');
    expect(_hm(t.lunch!.endMin), '14:00');
  });

  test('truy bài không phải tiết học: không có trong danh sách tiết', () {
    final slots = t.toPeriodSlots();
    expect(slots.where((s) => s.dayPart == DayPart.morning), hasLength(5));
    expect(slots.where((s) => s.dayPart == DayPart.afternoon), hasLength(3));
    expect(slots.first.start, const MinuteOfDay(7 * 60 + 15));
  });

  group('hồ sơ mới', () {
    StudentProfile make(EducationLevel level, int grade) =>
        StudentProfile.create(displayName: 'An', level: level, grade: grade);

    test('THCS và THPT dùng khung giờ mặc định có truy bài', () {
      for (final (level, grade) in [
        (EducationLevel.secondary, 7),
        (EducationLevel.highSchool, 10),
      ]) {
        final p = make(level, grade);
        expect(p.bell.active?.id, BellDefaults.scheduleId);
        expect(p.periodFor(DayPart.morning, 1)!.start,
            const MinuteOfDay(7 * 60 + 15));
        expect(p.periodFor(DayPart.afternoon, 3)!.end,
            const MinuteOfDay(16 * 60 + 45));
      }
    });

    test('tiểu học giữ khung cũ, tiết 35 phút', () {
      final p = make(EducationLevel.primary, 3);
      expect(p.bell.isEmpty, isTrue);
      // PeriodSlot không có toán tử ==, nên so qua JSON.
      expect(
        p.periods.map((s) => s.toJson()).toList(),
        PeriodSlot.defaultsFor(EducationLevel.primary)
            .map((s) => s.toJson())
            .toList(),
      );
      expect(p.periods.first.length, const Duration(minutes: 35));
    });
  });

  group('truy bài trong dữ liệu', () {
    const base = BellSession(
      part: DayPart.morning,
      start: MinuteOfDay(7 * 60 + 15),
      prepMinutes: 15,
      periods: [BellPeriod(minutes: 45)],
    );

    Map<String, Object?> roundTrip(BellSession s) =>
        jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>;

    test('ghi rồi đọc lại giữ nguyên truy bài', () {
      expect(BellSession.fromJson(roundTrip(base)), base);
    });

    test('dữ liệu cũ không có khóa truy bài: không có truy bài', () {
      final j = roundTrip(base)..remove('prep');
      expect(BellSession.fromJson(j)!.prepMinutes, 0);
    });

    test('không có truy bài thì không ghi khóa mới', () {
      expect(base.copyWith(prepMinutes: 0).toJson().containsKey('prep'), isFalse);
    });

    test('truy bài sai thì bỏ cả buổi, không kẹp', () {
      for (final bad in [-1, 121, 'mười lăm', 1.5]) {
        final j = roundTrip(base)..['prep'] = bad;
        expect(BellSession.fromJson(j), isNull, reason: 'prep = $bad');
      }
    });

    test('thêm hay bỏ truy bài không dịch giờ của tiết nào', () {
      BellTimeline of(int prep) => BellCalc.timeline(
        BellDefaults.schedule.copyWith(
          sessions: [
            for (final s in BellDefaults.schedule.sessions)
              s.copyWith(prepMinutes: prep),
          ],
        ),
      );
      List<Object?> json(BellTimeline t) =>
          t.toPeriodSlots().map((s) => s.toJson()).toList();
      expect(json(of(0)), json(of(30)));
    });

    test('truy bài bắt đầu trước 00:00 thì báo lỗi, không tự sửa', () {
      final early = BellCalc.timeline(
        const BellSchedule(
          id: 'x',
          name: 'x',
          sessions: [
            BellSession(
              part: DayPart.morning,
              start: MinuteOfDay(10),
              prepMinutes: 20,
              periods: [BellPeriod(minutes: 45)],
            ),
          ],
        ),
      );
      expect(early.issues.map((i) => i.kind), contains(BellIssueKind.prepOutOfDay));
    });
  });
}
