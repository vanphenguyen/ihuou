// BR-24: mẫu giờ học và khung tiết mặc định theo cấp học.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/period_slot.dart';

/// "bắt đầu-kết thúc" của các tiết một buổi, theo số phút từ 00:00.
List<String> _times(List<PeriodSlot> slots, DayPart part) => [
  for (final s in slots)
    if (s.dayPart == part) '${s.start.minutes}-${s.end.minutes}',
];

void main() {
  group('khung giờ mặc định', () {
    test('THPT: tiết 45 phút, sáng 5 tiết, chiều 4 tiết', () {
      final s = PeriodSlot.defaultsFor(EducationLevel.highSchool);
      expect(_times(s, DayPart.morning), [
        '420-465', // 07:00-07:45
        '470-515', // nghỉ 5 phút
        '535-580', // ra chơi 20 phút sau tiết 2
        '585-630',
        '635-680',
      ]);
      expect(_times(s, DayPart.afternoon), [
        '810-855', // 13:30
        '860-905',
        '920-965', // ra chơi 15 phút sau tiết 2
        '970-1015',
      ]);
    });

    test('THCS dùng cùng khung với THPT', () {
      expect(
        _times(PeriodSlot.defaultsFor(EducationLevel.secondary), DayPart.morning),
        _times(PeriodSlot.defaultsFor(EducationLevel.highSchool), DayPart.morning),
      );
    });

    test('tiểu học: tiết 35 phút, vào học 07:30, sáng 4 tiết, chiều 3 tiết', () {
      final s = PeriodSlot.defaultsFor(EducationLevel.primary);
      expect(_times(s, DayPart.morning), [
        '450-485', // 07:30-08:05
        '490-525',
        '545-580', // ra chơi 20 phút
        '585-620',
      ]);
      expect(_times(s, DayPart.afternoon), ['810-845', '850-885', '900-935']);
      expect(PeriodSlot.lengthFor(EducationLevel.primary), 35);
      expect(PeriodSlot.lengthFor(EducationLevel.highSchool), 45);
    });

    test('mọi tiết có giờ hợp lệ và không chồng nhau', () {
      for (final level in EducationLevel.values) {
        final s = PeriodSlot.defaultsFor(level);
        for (final part in [DayPart.morning, DayPart.afternoon]) {
          final inPart = s.where((x) => x.dayPart == part).toList();
          for (var i = 0; i < inPart.length; i++) {
            expect(inPart[i].index, i + 1);
            expect(inPart[i].end.minutes, greaterThan(inPart[i].start.minutes));
            if (i > 0) {
              expect(
                inPart[i].start.minutes,
                greaterThanOrEqualTo(inPart[i - 1].end.minutes),
              );
            }
          }
        }
      }
    });
  });

  group('mẫu giờ học', () {
    List<PeriodSlot> highSchool(PeriodTemplate t) => PeriodSlot.applyTemplate(
      PeriodSlot.defaultsFor(EducationLevel.highSchool),
      EducationLevel.highSchool,
      t,
    );

    test('mẫu mặc định trùng đúng khung mặc định', () {
      expect(
        highSchool(PeriodTemplate.standard).map((s) => s.toJson()).toList(),
        PeriodSlot.defaultsFor(EducationLevel.highSchool)
            .map((s) => s.toJson())
            .toList(),
      );
    });

    test('ra chơi 15 phút sau tiết 2', () {
      final m = _times(highSchool(PeriodTemplate.recess15After2), DayPart.morning);
      expect(m[1], '470-515');
      expect(m[2], '530-575'); // 515 + 15
    });

    test('ra chơi 30 phút sau tiết 2', () {
      final m = _times(highSchool(PeriodTemplate.recess30After2), DayPart.morning);
      expect(m[2], '545-590'); // 515 + 30
    });

    test('ra chơi 15 phút sau tiết 3: nghỉ 5 phút sau tiết 2', () {
      final m = _times(highSchool(PeriodTemplate.recess15After3), DayPart.morning);
      expect(m[2], '520-565'); // tiết 3 sau nghỉ 5 phút
      expect(m[3], '580-625'); // 565 + 15
    });

    test('không ra chơi lớn: nghỉ 5 phút giữa mọi tiết', () {
      final s = highSchool(PeriodTemplate.noLongRecess);
      for (final part in [DayPart.morning, DayPart.afternoon]) {
        final inPart = s.where((x) => x.dayPart == part).toList();
        for (var i = 1; i < inPart.length; i++) {
          expect(
            inPart[i].start.minutes - inPart[i - 1].end.minutes,
            PeriodSlot.shortBreakMinutes,
          );
        }
      }
    });

    test('giữ giờ bắt đầu và số tiết đang có của từng buổi', () {
      // Trường vào học 07:30 và chỉ có 3 tiết sáng, 2 tiết chiều lúc 13:00.
      final custom = [
        for (var i = 1; i <= 3; i++)
          PeriodSlot(
            index: i,
            dayPart: DayPart.morning,
            start: PeriodSlot.defaultsFor(EducationLevel.highSchool)
                .first
                .start
                .addMinutes(30 + (i - 1) * 50),
            end: PeriodSlot.defaultsFor(EducationLevel.highSchool)
                .first
                .end
                .addMinutes(30 + (i - 1) * 50),
          ),
      ];
      final out = PeriodSlot.applyTemplate(
        custom,
        EducationLevel.highSchool,
        PeriodTemplate.recess30After2,
      );
      final morning = out.where((s) => s.dayPart == DayPart.morning).toList();
      expect(morning, hasLength(3));
      expect(morning.first.start.minutes, 450); // vẫn 07:30
      // Buổi chiều chưa có tiết nào: lấy khung mặc định (13:30, 4 tiết).
      final afternoon = out.where((s) => s.dayPart == DayPart.afternoon).toList();
      expect(afternoon, hasLength(4));
      expect(afternoon.first.start.minutes, 810);
    });

    test('tiết học đã xếp không bị ảnh hưởng: số tiết của khung giữ nguyên', () {
      final before = PeriodSlot.defaultsFor(EducationLevel.highSchool);
      for (final t in PeriodTemplate.values) {
        final after = PeriodSlot.applyTemplate(
          before,
          EducationLevel.highSchool,
          t,
        );
        expect(after.map((s) => s.key).toList(), before.map((s) => s.key).toList());
      }
    });

    test('buổi tối được giữ nguyên', () {
      const evening = PeriodSlot(
        index: 1,
        dayPart: DayPart.evening,
        start: MinuteOfDay(1080),
        end: MinuteOfDay(1125),
      );
      final out = PeriodSlot.applyTemplate(
        [...PeriodSlot.defaultsFor(EducationLevel.highSchool), evening],
        EducationLevel.highSchool,
        PeriodTemplate.recess30After2,
      );
      expect(out.where((s) => s.dayPart == DayPart.evening), [evening]);
    });

    test('cấp tiểu học áp mẫu vẫn dùng tiết 35 phút', () {
      final out = PeriodSlot.applyTemplate(
        PeriodSlot.defaultsFor(EducationLevel.primary),
        EducationLevel.primary,
        PeriodTemplate.recess30After2,
      );
      for (final s in out) {
        expect(s.end.minutes - s.start.minutes, 35);
      }
    });

    test('khung quá dài không tạo giờ sau nửa đêm', () {
      final out = PeriodSlot.layout(
        template: PeriodTemplate.standard,
        lengthMinutes: 45,
        morningStart: 22 * 60,
        morningCount: 10,
        afternoonStart: 13 * 60,
        afternoonCount: 0,
      );
      for (final s in out) {
        expect(s.end.minutes, lessThan(24 * 60));
      }
      expect(out.length, lessThan(10));
    });
  });
}
