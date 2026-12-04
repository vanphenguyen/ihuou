// BR-25: AppController với khung giờ theo trường. Chọn mẫu, lưu, đổi mùa, gán
// theo thứ, xóa, sao lưu/khôi phục, và KHÔNG làm mất tiết học đã xếp.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/bell_defaults.dart';
import 'package:ihuou/data/bell_templates.dart';
import 'package:ihuou/logic/bell_calc.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/bell_config.dart';
import 'package:ihuou/models/bell_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/services/store.dart';

import 'support/harness.dart';

const _mon = DateKey(2026, 11, 23);

/// Hồ sơ rỗng khung giờ BR-25 (đúng như hồ sơ cũ trước bản 1.4).
Future<dynamic> _legacy() async {
  final c = await makeController(today: _mon);
  await useLegacyPeriods(c);
  return c;
}

void main() {
  test('hồ sơ mẫu dùng khung giờ mặc định: tiết 1 lúc 7:15, tiết 5 đến 11:30', () async {
    final c = await makeController(today: _mon);
    final bell = c.activeProfile!.bell;
    expect(bell.schedules, hasLength(1));
    expect(bell.active!.id, BellDefaults.scheduleId);
    final day = ScheduleEngine(c.activeProfile!).resolve(_mon);
    final first = day.lessons.first;
    // Tiết 1 sáng thứ Hai: 07:15 - 08:00 (truy bài 7:00 - 7:15 không phải tiết).
    expect(first.slot!.start.minutes, 7 * 60 + 15);
    expect(first.slot!.end.minutes, 8 * 60);
    // Tiết 5 sáng: 10:45 - 11:30, rồi về.
    final fifth = day.lessons.firstWhere(
      (l) => l.dayPart == DayPart.morning && l.periodIndex == 5,
    );
    expect(fifth.slot!.start.minutes, 10 * 60 + 45);
    expect(fifth.slot!.end.minutes, 11 * 60 + 30);
  });

  test('hồ sơ chưa dùng khung giờ theo trường giữ nguyên giờ cũ', () async {
    final c = await _legacy();
    expect(c.activeProfile!.bell.isEmpty, isTrue);
    final day = ScheduleEngine(c.activeProfile!).resolve(_mon);
    // Khung giờ mặc định cũ: THPT bắt đầu 7:00.
    expect(day.lessons.first.slot!.start.minutes, 7 * 60);
  });

  test('chọn mẫu tạo BẢN SAO và đồng bộ giờ cho các màn hình cũ', () async {
    final c = await _legacy();
    final id = await c.addBellFromTemplate('central-high', name: 'Trung');
    expect(id, isNotNull);
    final p = c.activeProfile!;
    expect(p.bell.schedules.single.templateId, 'central-high');
    expect(p.bell.activeId, id);
    // `periods` theo khung giờ mới: miền Trung vào học 7:00, chiều 13:00.
    expect(p.periodFor(DayPart.morning, 1)!.start.minutes, 7 * 60);
    expect(p.periodFor(DayPart.afternoon, 1)!.start.minutes, 13 * 60);
    // Mẫu gốc không đổi.
    expect(BellTemplates.byId('central-high')!.morningStart.minutes, 7 * 60);
  });

  test('mã mẫu không có thì không làm gì', () async {
    final c = await _legacy();
    expect(await c.addBellFromTemplate('khong-co'), isNull);
    expect(c.activeProfile!.bell.isEmpty, isTrue);
  });

  test('đổi khung giờ không đổi tiết học, ngoại lệ, bài tập, kiểm tra', () async {
    final c = await makeController(today: _mon);
    final before = c.activeProfile!;
    await c.addBellFromTemplate('north-summer-high', name: 'Hè');
    final after = c.activeProfile!;
    expect(after.lessons, before.lessons);
    expect(after.exceptions, before.exceptions);
    expect(after.homework, before.homework);
    expect(after.exams, before.exams);
    expect(after.supplies, before.supplies);
  });

  test('lưu khung giờ chưa hợp lệ thì từ chối, không đổi dữ liệu', () async {
    final c = await _legacy();
    final bad = BellSchedule(
      id: 'bad',
      name: 'bad',
      sessions: const [
        BellSession(
          part: DayPart.morning,
          start: MinuteOfDay(7 * 60),
          periods: [
            BellPeriod(minutes: 45),
            BellPeriod(minutes: 45, startAt: MinuteOfDay(7 * 60 + 10)),
          ],
        ),
      ],
    );
    expect(() => c.saveBellSchedule(bad), throwsStateError);
    expect(c.activeProfile!.bell.isEmpty, isTrue);
  });

  test('đổi mùa thủ công: giờ của lịch đổi theo khung giờ đang dùng', () async {
    final c = await _legacy();
    final summer = await c.addBellFromTemplate('north-summer-high', name: 'hè');
    final winter = await c.addBellFromTemplate('north-winter-high', name: 'đông');
    int start() => ScheduleEngine(c.activeProfile!)
        .resolve(_mon)
        .lessons
        .first
        .slot!
        .start
        .minutes;
    expect(start(), 7 * 60 + 45);
    await c.setActiveBell(summer!);
    expect(start(), 7 * 60 + 15);
    await c.setActiveBell(winter!);
    expect(start(), 7 * 60 + 45);
  });

  test('tự đổi theo ngày và gán theo thứ ảnh hưởng giờ của lịch', () async {
    final c = await _legacy();
    final summer = (await c.addBellFromTemplate('north-summer-high', name: 'hè'))!;
    final winter = (await c.addBellFromTemplate('north-winter-high', name: 'đông'))!;
    await c.setBellRules([
      SeasonRule(month: 10, day: 15, scheduleId: winter),
      SeasonRule(month: 4, day: 15, scheduleId: summer),
    ]);
    await c.setBellSeasonAuto(true);
    int startOn(DateKey d) => ScheduleEngine(c.activeProfile!)
        .resolve(d)
        .lessons
        .first
        .slot!
        .start
        .minutes;
    // 23/11 (thứ Hai) rơi vào mùa đông; 20/7/2026 (thứ Hai) vào mùa hè.
    expect(startOn(_mon), 7 * 60 + 45);
    expect(startOn(const DateKey(2026, 7, 20)), 7 * 60 + 15);
    // Gán riêng thứ Hai dùng giờ hè: thắng đổi mùa.
    await c.setBellForWeekday(1, summer);
    expect(startOn(_mon), 7 * 60 + 15);
    await c.setBellForWeekday(1, null);
    expect(startOn(_mon), 7 * 60 + 45);
  });

  test('xóa khung giờ gỡ mọi mốc và gán trỏ tới nó, báo số chỗ trước', () async {
    final c = await _legacy();
    final summer = (await c.addBellFromTemplate('north-summer-high', name: 'hè'))!;
    final winter = (await c.addBellFromTemplate('north-winter-high', name: 'đông'))!;
    await c.setBellRules([SeasonRule(month: 10, day: 15, scheduleId: winter)]);
    await c.setBellForWeekday(6, winter);
    expect(c.bellReferencesTo(winter), 2);
    expect(c.bellReferencesTo(summer), 0);
    await c.deleteBellSchedule(winter);
    final bell = c.activeProfile!.bell;
    expect(bell.schedules.map((s) => s.id), [summer]);
    expect(bell.rules, isEmpty);
    expect(bell.weekdays, isEmpty);
    expect(c.activeProfile!.periodFor(DayPart.morning, 1)!.start.minutes, 7 * 60 + 15);
  });

  test('xóa khung giờ cuối cùng: về khung giờ cũ, tiết học còn nguyên', () async {
    final c = await _legacy();
    final id = (await c.addBellFromTemplate('north-summer-high', name: 'hè'))!;
    final lessons = c.activeProfile!.lessons;
    await c.deleteBellSchedule(id);
    expect(c.activeProfile!.bell.isEmpty, isTrue);
    expect(c.activeProfile!.lessons, lessons);
    expect(c.activeProfile!.periods, isNotEmpty);
  });

  test('sao lưu rồi khôi phục giữ mọi khung giờ, mốc và gán theo thứ', () async {
    final c = await _legacy();
    final summer = (await c.addBellFromTemplate('north-summer-high', name: 'hè'))!;
    final winter = (await c.addBellFromTemplate('north-winter-high', name: 'đông'))!;
    await c.setBellRules([SeasonRule(month: 10, day: 15, scheduleId: winter)]);
    await c.setBellSeasonAuto(true);
    await c.setBellForWeekday(6, summer);
    final json = c.exportJson();

    final other = await makeController(sample: false);
    final preview = inspectImport(json);
    expect(preview.ok, isTrue);
    await other.restore(preview.data!, askPermission: false);
    expect(other.activeProfile!.bell, c.activeProfile!.bell);
  });

  test('tiết học có giờ ở buổi mà khung giờ không có thì không bị xóa, chỉ không có giờ', () async {
    final c = await _legacy();
    final oneSession = BellSchedule(
      id: 'morning-only',
      name: 'Một ca',
      sessions: const [
        BellSession(
          part: DayPart.morning,
          start: MinuteOfDay(7 * 60),
          periods: [BellPeriod(minutes: 45, gapAfter: 5), BellPeriod(minutes: 45)],
        ),
      ],
    );
    final lessons = c.activeProfile!.lessons;
    await c.saveBellSchedule(oneSession, makeActive: true);
    expect(c.activeProfile!.lessons, lessons);
    final day = ScheduleEngine(c.activeProfile!).resolve(const DateKey(2026, 11, 24));
    final afternoon = day.lessons.where((l) => l.dayPart == DayPart.afternoon);
    expect(afternoon, isNotEmpty, reason: 'tiết chiều vẫn còn');
    expect(afternoon.every((l) => l.slot == null), isTrue, reason: 'chưa có giờ');
    final t = BellCalc.timeline(oneSession);
    expect(t.lunch, isNull);
  });
}
