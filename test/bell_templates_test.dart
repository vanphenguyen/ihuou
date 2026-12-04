// BR-25: 12 mẫu khung giờ. Giờ dưới đây GÕ TAY từ bảng của yêu cầu (mục 25.9),
// không tính lại bằng chính code đang kiểm: nếu code và bảng lệch nhau thì
// test phải đỏ. Mỗi dòng là "bắt đầu-kết thúc" của một tiết hoặc một khoảng nghỉ.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/bell_templates.dart';
import 'package:ihuou/logic/bell_calc.dart';
import 'package:ihuou/logic/bell_timeline.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';

/// "07:30" thành số phút.
int _m(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

/// Khoảng "07:30-08:05" thành (bắt đầu, kết thúc) tính bằng phút.
(int, int) _r(String range) {
  final p = range.split('-');
  return (_m(p[0]), _m(p[1]));
}

class _Expect {
  const _Expect({
    required this.morning,
    required this.morningBreaks,
    required this.lunch,
    required this.afternoon,
    required this.afternoonBreaks,
    required this.dayEnd,
  });

  /// 4 tiết sáng.
  final List<String> morning;

  /// Khoảng nghỉ sáng: chuyển tiết 1-2, ra chơi, chuyển tiết 3-4.
  final List<String> morningBreaks;
  final String lunch;

  /// 3 tiết chiều.
  final List<String> afternoon;

  /// Chuyển tiết 1-2, ra chơi.
  final List<String> afternoonBreaks;
  final String dayEnd;
}

// --- Bảng giờ theo yêu cầu (25.9) ---

const _northSummerPrimary = _Expect(
  morning: ['07:30-08:05', '08:10-08:45', '09:05-09:40', '09:45-10:20'],
  morningBreaks: ['08:05-08:10', '08:45-09:05', '09:40-09:45'],
  lunch: '10:20-13:30',
  afternoon: ['13:30-14:05', '14:10-14:45', '15:05-15:40'],
  afternoonBreaks: ['14:05-14:10', '14:45-15:05'],
  dayEnd: '15:40',
);

const _northSummerBig = _Expect(
  morning: ['07:15-08:00', '08:05-08:50', '09:10-09:55', '10:00-10:45'],
  morningBreaks: ['08:00-08:05', '08:50-09:10', '09:55-10:00'],
  lunch: '10:45-13:30',
  afternoon: ['13:30-14:15', '14:20-15:05', '15:25-16:10'],
  afternoonBreaks: ['14:15-14:20', '15:05-15:25'],
  dayEnd: '16:10',
);

// Mùa đông: buổi sáng dời 30 phút, buổi chiều giữ nguyên giờ của mùa hè.
const _northWinterPrimary = _Expect(
  morning: ['08:00-08:35', '08:40-09:15', '09:35-10:10', '10:15-10:50'],
  morningBreaks: ['08:35-08:40', '09:15-09:35', '10:10-10:15'],
  lunch: '10:50-13:30',
  afternoon: ['13:30-14:05', '14:10-14:45', '15:05-15:40'],
  afternoonBreaks: ['14:05-14:10', '14:45-15:05'],
  dayEnd: '15:40',
);

const _northWinterBig = _Expect(
  morning: ['07:45-08:30', '08:35-09:20', '09:40-10:25', '10:30-11:15'],
  morningBreaks: ['08:30-08:35', '09:20-09:40', '10:25-10:30'],
  lunch: '11:15-13:30',
  afternoon: ['13:30-14:15', '14:20-15:05', '15:25-16:10'],
  afternoonBreaks: ['14:15-14:20', '15:05-15:25'],
  dayEnd: '16:10',
);

const _centralPrimary = _Expect(
  morning: ['07:00-07:35', '07:40-08:15', '08:35-09:10', '09:15-09:50'],
  morningBreaks: ['07:35-07:40', '08:15-08:35', '09:10-09:15'],
  lunch: '09:50-13:00',
  afternoon: ['13:00-13:35', '13:40-14:15', '14:35-15:10'],
  afternoonBreaks: ['13:35-13:40', '14:15-14:35'],
  dayEnd: '15:10',
);

const _centralBig = _Expect(
  morning: ['07:00-07:45', '07:50-08:35', '08:55-09:40', '09:45-10:30'],
  morningBreaks: ['07:45-07:50', '08:35-08:55', '09:40-09:45'],
  lunch: '10:30-13:00',
  afternoon: ['13:00-13:45', '13:50-14:35', '14:55-15:40'],
  afternoonBreaks: ['13:45-13:50', '14:35-14:55'],
  dayEnd: '15:40',
);

const Map<String, _Expect> _table = {
  'north-summer-primary': _northSummerPrimary,
  'north-summer-secondary': _northSummerBig,
  'north-summer-high': _northSummerBig,
  'north-winter-primary': _northWinterPrimary,
  'north-winter-secondary': _northWinterBig,
  'north-winter-high': _northWinterBig,
  'central-primary': _centralPrimary,
  'central-secondary': _centralBig,
  'central-high': _centralBig,
  // Miền Nam dùng bảng của miền Bắc mùa hè.
  'south-primary': _northSummerPrimary,
  'south-secondary': _northSummerBig,
  'south-high': _northSummerBig,
};

void main() {
  test('có đúng 12 mẫu, mã không trùng, đủ 3 cấp x 4 khu vực/mùa', () {
    expect(BellTemplates.all, hasLength(12));
    expect(BellTemplates.all.map((t) => t.id).toSet(), hasLength(12));
    expect(BellTemplates.all.map((t) => t.id).toSet(), _table.keys.toSet());

    for (final level in EducationLevel.values) {
      expect(BellTemplates.filter(level: level), hasLength(4), reason: '$level');
    }
    expect(
      BellTemplates.filter(region: BellRegion.north, season: BellSeason.summer),
      hasLength(3),
    );
    expect(
      BellTemplates.filter(region: BellRegion.north, season: BellSeason.winter),
      hasLength(3),
    );
    expect(BellTemplates.filter(region: BellRegion.central), hasLength(3));
    expect(BellTemplates.filter(region: BellRegion.south), hasLength(3));
  });

  test('bỏ qua miền và mùa: liệt kê mọi mẫu của cấp đã chọn', () {
    final all = BellTemplates.filter(level: EducationLevel.highSchool);
    expect(all.map((t) => t.id).toSet(), {
      'north-summer-high',
      'north-winter-high',
      'central-high',
      'south-high',
    });
  });

  for (final template in BellTemplates.all) {
    group('mẫu ${template.id}', () {
      final expected = _table[template.id]!;
      final timeline = BellCalc.timeline(
        template.toSchedule(scheduleId: 'x', name: template.id),
      );

      test('hợp lệ, 4 tiết sáng, 3 tiết chiều', () {
        expect(timeline.isValid, isTrue, reason: '${timeline.issues}');
        expect(timeline.slotsOf(DayPart.morning), hasLength(4));
        expect(timeline.slotsOf(DayPart.afternoon), hasLength(3));
        expect(timeline.slotsOf(DayPart.evening), isEmpty);
      });

      test('giờ từng tiết buổi sáng đúng bảng', () {
        final got = [
          for (final s in timeline.slotsOf(DayPart.morning))
            (s.startMin, s.endMin),
        ];
        expect(got, [for (final r in expected.morning) _r(r)]);
      });

      test('giờ từng tiết buổi chiều đúng bảng', () {
        final got = [
          for (final s in timeline.slotsOf(DayPart.afternoon))
            (s.startMin, s.endMin),
        ];
        expect(got, [for (final r in expected.afternoon) _r(r)]);
      });

      test('chuyển tiết và ra chơi đúng bảng, ra chơi 20 phút', () {
        List<(int, int)> gapsOf(DayPart part, BellGapKind kind) => [
          for (final g in timeline.gaps)
            if (g.part == part && g.kind == kind) (g.startMin, g.endMin),
        ];
        final morning = [for (final r in expected.morningBreaks) _r(r)];
        // Ra chơi là khoảng thứ hai trong danh sách; còn lại là chuyển tiết.
        expect(
          gapsOf(DayPart.morning, BellGapKind.recess),
          [morning[1]],
        );
        expect(
          gapsOf(DayPart.morning, BellGapKind.transition),
          [morning[0], morning[2]],
        );
        final afternoon = [for (final r in expected.afternoonBreaks) _r(r)];
        expect(
          gapsOf(DayPart.afternoon, BellGapKind.recess),
          [afternoon[1]],
        );
        expect(
          gapsOf(DayPart.afternoon, BellGapKind.transition),
          [afternoon[0]],
        );
        for (final g in timeline.gaps) {
          if (g.kind == BellGapKind.recess) expect(g.minutes, 20);
          if (g.kind == BellGapKind.transition) expect(g.minutes, 5);
        }
      });

      test('nghỉ trưa và giờ tan học đúng bảng', () {
        final lunch = _r(expected.lunch);
        expect(timeline.lunch, isNotNull);
        expect((timeline.lunch!.startMin, timeline.lunch!.endMin), lunch);
        expect(timeline.dayEnd!.minutes, _m(expected.dayEnd));
        expect(timeline.endOf(DayPart.morning)!.minutes, lunch.$1);
      });

      test('thời lượng mỗi tiết đúng cấp học (35 hoặc 45 phút)', () {
        final want = template.level == EducationLevel.primary ? 35 : 45;
        for (final s in timeline.slots) {
          expect(s.minutes, want);
        }
      });
    });
  }

  test('mùa đông muộn hơn mùa hè đúng 30 phút buổi sáng, chiều giữ nguyên', () {
    for (final level in ['primary', 'secondary', 'high']) {
      final summer = BellCalc.timeline(
        BellTemplates.byId('north-summer-$level')!
            .toSchedule(scheduleId: 'a', name: 'a'),
      );
      final winter = BellCalc.timeline(
        BellTemplates.byId('north-winter-$level')!
            .toSchedule(scheduleId: 'b', name: 'b'),
      );
      final s = summer.slotsOf(DayPart.morning);
      final w = winter.slotsOf(DayPart.morning);
      for (var i = 0; i < s.length; i++) {
        expect(w[i].startMin - s[i].startMin, 30, reason: '$level tiết ${i + 1}');
        expect(w[i].endMin - s[i].endMin, 30, reason: '$level tiết ${i + 1}');
      }
      final sa = summer.slotsOf(DayPart.afternoon);
      final wa = winter.slotsOf(DayPart.afternoon);
      for (var i = 0; i < sa.length; i++) {
        expect(wa[i].startMin, sa[i].startMin);
        expect(wa[i].endMin, sa[i].endMin);
      }
    }
  });

  test('miền Nam trùng giờ miền Bắc mùa hè', () {
    for (final level in ['primary', 'secondary', 'high']) {
      final a = BellCalc.timeline(
        BellTemplates.byId('south-$level')!.toSchedule(scheduleId: 'a', name: 'a'),
      ).toPeriodSlots();
      final b = BellCalc.timeline(
        BellTemplates.byId('north-summer-$level')!
            .toSchedule(scheduleId: 'b', name: 'b'),
      ).toPeriodSlots();
      expect(a.map((e) => e.toJson()), b.map((e) => e.toJson()));
    }
  });

  test('toPeriodSlots đổi đúng sang khung giờ cũ của app (buổi + số tiết)', () {
    final t = BellTemplates.byId('north-winter-high')!
        .toSchedule(scheduleId: 'a', name: 'a');
    final slots = BellCalc.timeline(t).toPeriodSlots();
    expect(slots, hasLength(7));
    final firstAfternoon = slots.firstWhere(
      (s) => s.dayPart == DayPart.afternoon && s.index == 1,
    );
    expect(firstAfternoon.start, const MinuteOfDay(13 * 60 + 30));
    expect(firstAfternoon.end, const MinuteOfDay(14 * 60 + 15));
  });

  test('mẫu bất biến: dựng hai lần cho kết quả giống hệt nhau', () {
    final t = BellTemplates.byId('central-high')!;
    final a = t.toSchedule(scheduleId: 'a', name: 'n');
    final b = t.toSchedule(scheduleId: 'a', name: 'n');
    expect(a, b);
  });
}
