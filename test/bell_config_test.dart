// BR-25: cấu hình khung giờ của hồ sơ: lưu/đọc, tương thích ngược, đổi mùa,
// gán theo thứ, kiểm tra hợp lệ và tính giờ tùy chỉnh.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/bell_templates.dart';
import 'package:ihuou/logic/bell_calc.dart';
import 'package:ihuou/logic/bell_timeline.dart';
import 'package:ihuou/models/bell_config.dart';
import 'package:ihuou/models/bell_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/services/store.dart';

BellSchedule _tpl(String id, String sid) =>
    BellTemplates.byId(id)!.toSchedule(scheduleId: sid, name: sid);

BellSchedule _custom({
  int morningStart = 7 * 60,
  List<BellPeriod>? morning,
  List<BellPeriod>? afternoon,
  int? afternoonStart = 13 * 60,
}) => BellSchedule(
  id: 'c',
  name: 'c',
  sessions: [
    BellSession(
      part: DayPart.morning,
      start: MinuteOfDay(morningStart),
      periods: morning ?? const [BellPeriod(minutes: 45)],
    ),
    if (afternoonStart != null)
      BellSession(
        part: DayPart.afternoon,
        start: MinuteOfDay(afternoonStart),
        periods: afternoon ?? const [BellPeriod(minutes: 45)],
      ),
  ],
);

void main() {
  group('tính giờ tùy chỉnh', () {
    test('đổi giờ bắt đầu dời cả buổi', () {
      final a = BellCalc.timeline(_custom(morningStart: 7 * 60));
      final b = BellCalc.timeline(_custom(morningStart: 8 * 60));
      expect(b.slots.first.startMin - a.slots.first.startMin, 60);
    });

    test('đổi thời lượng tiết dời các tiết sau', () {
      final t = BellCalc.timeline(
        _custom(
          morning: const [
            BellPeriod(minutes: 50, gapAfter: 5),
            BellPeriod(minutes: 40),
          ],
        ),
      );
      expect(t.slots[0].endMin - t.slots[0].startMin, 50);
      expect(t.slots[1].startMin, 7 * 60 + 55);
      expect(t.slots[1].endMin, 7 * 60 + 95);
    });

    test('tiết có thời lượng khác nhau trong cùng buổi', () {
      final t = BellCalc.timeline(
        _custom(
          morning: const [
            BellPeriod(minutes: 30, gapAfter: 5),
            BellPeriod(minutes: 60),
          ],
        ),
      );
      expect(t.isValid, isTrue);
      expect([for (final s in t.slotsOf(DayPart.morning)) s.minutes], [30, 60]);
    });

    test('không có chuyển tiết: tiết sau nối liền tiết trước', () {
      final t = BellCalc.timeline(
        _custom(morning: const [BellPeriod(minutes: 45), BellPeriod(minutes: 45)]),
      );
      expect(t.slots[1].startMin, t.slots[0].endMin);
      // Nghỉ trưa cũng được gắn vào buổi sáng (buổi đứng trước), nên chỉ đếm
      // chuyển tiết và ra chơi.
      expect(
        t.gaps.where(
          (g) =>
              g.part == DayPart.morning &&
              (g.kind == BellGapKind.transition || g.kind == BellGapKind.recess),
        ),
        isEmpty,
      );
    });

    test('nhiều lần ra chơi trong một buổi', () {
      final t = BellCalc.timeline(
        _custom(
          morning: const [
            BellPeriod(minutes: 45, gapAfter: 15, recess: true),
            BellPeriod(minutes: 45, gapAfter: 5),
            BellPeriod(minutes: 45, gapAfter: 25, recess: true),
            BellPeriod(minutes: 45),
          ],
        ),
      );
      final recess = t.gaps.where((g) => g.kind == BellGapKind.recess);
      expect(recess.map((g) => g.minutes), [15, 25]);
    });

    test('một ca (chỉ buổi sáng) hợp lệ, không có nghỉ trưa', () {
      final t = BellCalc.timeline(_custom(afternoonStart: null));
      expect(t.isValid, isTrue);
      expect(t.lunch, isNull);
      expect(t.slotsOf(DayPart.afternoon), isEmpty);
    });

    test('sửa tay giờ bắt đầu một tiết: các tiết sau tính tiếp từ đó', () {
      final t = BellCalc.timeline(
        _custom(
          morning: const [
            BellPeriod(minutes: 45, gapAfter: 5),
            BellPeriod(minutes: 45, gapAfter: 5, startAt: MinuteOfDay(8 * 60 + 30)),
            BellPeriod(minutes: 45),
          ],
        ),
      );
      expect(t.slots[1].startMin, 8 * 60 + 30);
      expect(t.slots[2].startMin, 8 * 60 + 30 + 45 + 5);
      expect(t.isValid, isTrue);
    });
  });

  group('kiểm tra hợp lệ (không tự sửa)', () {
    test('sửa tay làm hai tiết chồng giờ thì báo, vẫn tính giờ', () {
      final t = BellCalc.timeline(
        _custom(
          morning: const [
            BellPeriod(minutes: 45),
            BellPeriod(minutes: 45, startAt: MinuteOfDay(7 * 60 + 30)),
          ],
        ),
      );
      expect(t.isValid, isFalse);
      expect(
        t.issues,
        contains(const BellIssue(BellIssueKind.overlap, part: DayPart.morning, index: 2)),
      );
      expect(t.slots[1].startMin, 7 * 60 + 30, reason: 'không bị tự sửa');
    });

    test('buổi chiều bắt đầu trước khi buổi sáng kết thúc', () {
      final t = BellCalc.timeline(
        _custom(
          morning: const [BellPeriod(minutes: 120)],
          afternoonStart: 8 * 60,
        ),
      );
      expect(t.issues.map((i) => i.kind), contains(BellIssueKind.sessionOverlap));
    });

    test('tiết vượt 23:59 thì báo ngoài ngày', () {
      final t = BellCalc.timeline(
        _custom(
          morningStart: 23 * 60,
          morning: const [BellPeriod(minutes: 90)],
          afternoonStart: null,
        ),
      );
      expect(t.issues.map((i) => i.kind), contains(BellIssueKind.outOfDay));
    });

    test('thời lượng 0 hoặc âm thì báo', () {
      final t = BellCalc.timeline(
        _custom(morning: const [BellPeriod(minutes: 0)]),
      );
      expect(t.issues.map((i) => i.kind), contains(BellIssueKind.invalidLength));
    });

    test('khung giờ không có buổi nào thì báo rỗng', () {
      final t = BellCalc.timeline(
        const BellSchedule(id: 'e', name: 'e', sessions: []),
      );
      expect(t.issues.map((i) => i.kind), [BellIssueKind.empty]);
    });
  });

  group('đổi mùa và gán theo thứ', () {
    final summer = _tpl('north-summer-high', 'hè');
    final winter = _tpl('north-winter-high', 'đông');

    BellConfig config({
      bool auto = false,
      List<SeasonRule> rules = const [],
      Map<int, String> days = const {},
      String? active,
    }) => BellConfig(
      schedules: [summer, winter],
      activeId: active,
      seasonAuto: auto,
      rules: rules,
      weekdays: days,
    );

    const toWinter = SeasonRule(month: 10, day: 15, scheduleId: 'đông');
    const toSummer = SeasonRule(month: 4, day: 15, scheduleId: 'hè');

    test('rỗng thì không có khung giờ (dùng khung giờ cũ)', () {
      expect(BellConfig.empty.resolve(const DateKey(2026, 11, 23)), isNull);
    });

    test('không tự đổi: luôn dùng khung giờ đang chọn', () {
      final c = config(active: 'đông', rules: [toWinter, toSummer]);
      expect(c.resolve(const DateKey(2026, 7, 1))?.id, 'đông');
      expect(c.resolve(const DateKey(2026, 11, 23))?.id, 'đông');
    });

    test('chưa chọn thì dùng khung giờ đầu tiên', () {
      expect(config().resolve(const DateKey(2026, 11, 23))?.id, 'hè');
    });

    test('tự đổi theo mốc: trước, đúng ngày và sau mốc', () {
      final c = config(auto: true, rules: [toWinter, toSummer]);
      expect(c.resolve(const DateKey(2026, 10, 14))?.id, 'hè');
      expect(c.resolve(const DateKey(2026, 10, 15))?.id, 'đông');
      expect(c.resolve(const DateKey(2026, 12, 31))?.id, 'đông');
      // Sang năm mới vẫn đông cho tới 15/4.
      expect(c.resolve(const DateKey(2027, 1, 10))?.id, 'đông');
      expect(c.resolve(const DateKey(2027, 4, 14))?.id, 'đông');
      expect(c.resolve(const DateKey(2027, 4, 15))?.id, 'hè');
    });

    test('mốc không sắp thứ tự vẫn đúng', () {
      final c = config(auto: true, rules: [toSummer, toWinter]);
      expect(c.resolve(const DateKey(2026, 11, 23))?.id, 'đông');
    });

    test('gán riêng cho một thứ thắng đổi mùa', () {
      final c = config(
        auto: true,
        rules: [toWinter, toSummer],
        days: {6: 'hè'},
      );
      // 28/11/2026 là thứ Bảy; 27/11 là thứ Sáu.
      expect(c.resolve(const DateKey(2026, 11, 28))?.id, 'hè');
      expect(c.resolve(const DateKey(2026, 11, 27))?.id, 'đông');
    });

    test('xóa khung giờ gỡ mốc, gán thứ; đang dùng thì về khung giờ đầu', () {
      final c = config(
        active: 'đông',
        auto: true,
        rules: [toWinter, toSummer],
        days: {6: 'đông', 7: 'hè'},
      );
      expect(c.referencesTo('đông'), 2);
      final after = c.without('đông');
      expect(after.schedules.map((s) => s.id), ['hè']);
      expect(after.rules, [toSummer]);
      expect(after.weekdays, {7: 'hè'});
      expect(after.activeId, isNull);
      expect(after.active?.id, 'hè');
    });

    test('xóa khung giờ cuối cùng thì quay về rỗng', () {
      final one = BellConfig(schedules: [summer]);
      expect(one.without('hè').isEmpty, isTrue);
    });
  });

  group('lưu và đọc', () {
    final summer = _tpl('north-summer-high', 'hè');
    final winter = _tpl('north-winter-high', 'đông');
    final full = BellConfig(
      schedules: [summer, winter],
      activeId: 'đông',
      seasonAuto: true,
      rules: const [SeasonRule(month: 10, day: 15, scheduleId: 'đông')],
      weekdays: const {6: 'hè'},
    );

    test('đi một vòng JSON giữ nguyên mọi thứ', () {
      final back = BellConfig.fromJson(jsonDecode(jsonEncode(full.toJson())));
      expect(back, full);
    });

    test('hồ sơ cũ không có khóa bell: rỗng, giờ cũ giữ nguyên', () {
      final raw = jsonEncode({
        'profiles': [
          {'id': 'p', 'name': 'An', 'grade': 10},
        ],
      });
      final p = AppStore.decode(raw).profiles.single;
      expect(p.bell.isEmpty, isTrue);
      expect(p.periods, isNotEmpty);
      expect(p.toJson().containsKey('bell'), isFalse,
          reason: 'hồ sơ cũ không ghi thêm khóa mới');
    });

    test('hồ sơ có cấu hình đi vòng qua file dữ liệu', () {
      final p = StudentProfile.create(
        displayName: 'An',
        level: EducationLevel.highSchool,
        grade: 10,
      ).copyWith(bell: full);
      final raw = AppStore.encode(AppData(profiles: [p]));
      expect(AppStore.decode(raw).profiles.single.bell, full);
    });

    test('khung giờ trùng mã: giữ bản đầu', () {
      final j = full.toJson();
      final list = j['schedules']! as List;
      list.add({...(list.first as Map<String, Object?>), 'name': 'bản sau'});
      expect(BellConfig.fromJson(j).schedules, hasLength(2));
    });

    test('mốc và gán theo thứ trỏ tới khung giờ không có thì bỏ', () {
      final j = full.toJson();
      (j['rules']! as List).add({'m': 5, 'd': 1, 'sched': 'ma'});
      (j['days']! as Map)['3'] = 'ma';
      final back = BellConfig.fromJson(j);
      expect(back.rules, full.rules);
      expect(back.weekdays, full.weekdays);
    });

    test('thứ ngoài 1..7 và ngày không có thật thì bỏ', () {
      final j = full.toJson();
      (j['days']! as Map)['9'] = 'hè';
      (j['days']! as Map)['0'] = 'hè';
      (j['rules']! as List).add({'m': 2, 'd': 30, 'sched': 'hè'});
      (j['rules']! as List).add({'m': 13, 'd': 1, 'sched': 'hè'});
      final back = BellConfig.fromJson(j);
      expect(back.weekdays.keys, [6]);
      expect(back.rules, full.rules);
    });

    test('khung giờ hỏng (tiết sai kiểu) thì bỏ cả khung giờ, không đoán', () {
      final j = full.toJson();
      final first = (j['schedules']! as List).first as Map<String, Object?>;
      final sessions = first['sessions']! as List;
      ((sessions.first as Map<String, Object?>)['periods']! as List)
          .add({'len': 'bốn mươi'});
      final back = BellConfig.fromJson(j);
      expect(back.schedules.map((s) => s.id), ['đông']);
    });

    test('mã đang dùng trỏ tới khung giờ không có thì coi như chưa chọn', () {
      final j = {...full.toJson(), 'active': 'ma'};
      expect(BellConfig.fromJson(j).activeId, isNull);
    });

    test('dữ liệu rác không làm app văng', () {
      expect(BellConfig.fromJson(null).isEmpty, isTrue);
      expect(BellConfig.fromJson('x').isEmpty, isTrue);
      expect(BellConfig.fromJson({'schedules': 5}).isEmpty, isTrue);
    });
  });
}
