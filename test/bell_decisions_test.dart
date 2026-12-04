// Quyết định của chủ dự án ngày 04/12/2026 về BR-25: F25-12, F25-13, F25-07,
// và hai việc còn sót F25-06, F25-14.
// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/bell_defaults.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/logic/share_codec.dart';
import 'package:ihuou/models/bell_config.dart';
import 'package:ihuou/models/bell_schedule.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/screens/bell_edit_screen.dart';
import 'package:ihuou/screens/periods_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/harness.dart';

const _mon = DateKey(2026, 11, 23);
const _sat = DateKey(2026, 11, 28);

/// Một khung giờ chỉ có buổi sáng, bắt đầu lúc [start] (phút trong ngày).
BellSchedule _morningOnly(String id, int start, {int count = 4, int len = 45}) =>
    BellSchedule(
      id: id,
      name: id,
      sessions: [
        BellSession(
          part: DayPart.morning,
          start: MinuteOfDay(start),
          periods: [
            for (var i = 1; i <= count; i++)
              BellPeriod(minutes: len, gapAfter: i == count ? 0 : 5),
          ],
        ),
      ],
    );

/// Giờ bắt đầu tiết 1 buổi sáng trong mã chia sẻ.
int _firstStartInCode(String code) {
  final shared = ShareCodec.decode(code)!;
  final first = shared.periods.firstWhere(
    (p) => p.dayPart == DayPart.morning && p.index == 1,
  );
  return first.start.minutes;
}

/// Các phần của thân mã chia sẻ (`version`, `S`, `P`, `L`, `C`...).
Set<String> _sectionKeys(String code) {
  final raw = code.substring(ShareCodec.prefix.length);
  final pad = (4 - raw.length % 4) % 4;
  final body = utf8.decode(base64Url.decode(raw + '=' * pad));
  final parts = body.split('|');
  return {
    'version',
    for (final part in parts.skip(1)) part.substring(0, part.indexOf('=')),
  };
}

/// Chạy một lần ghi dữ liệu trong testWidgets: phải pump cho tới khi xong.
Future<void> _settle(WidgetTester tester, Future<void> work) async {
  var finished = false;
  final done = work.whenComplete(() => finished = true);
  for (var i = 0; i < 200 && !finished; i++) {
    await tester.pump(const Duration(milliseconds: 10));
  }
  await done;
  await tester.pumpAndSettle();
}

AppController _plainController() {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return AppController(
    store: AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
}

/// Chuỗi dữ liệu đã lưu của hồ sơ mẫu, thêm khung giờ "bad" có truy bài 150
/// phút (sai) và một mốc đổi mùa trỏ tới nó.
String _rawWithBrokenBell() {
  final p = SampleData.profile(today: _mon);
  final bad = _morningOnly('bad', 8 * 60);
  final withBad = p.copyWith(
    bell: p.bell.copyWith(
      schedules: [...p.bell.schedules, bad],
      seasonAuto: true,
      rules: const [SeasonRule(month: 9, day: 1, scheduleId: 'bad')],
    ),
  );
  final map =
      jsonDecode(AppStore.encode(AppData(profiles: [withBad])))
          as Map<String, Object?>;
  final profile = (map['profiles']! as List).first as Map<String, Object?>;
  final bell = profile['bell']! as Map<String, Object?>;
  for (final s in bell['schedules']! as List) {
    final sm = s as Map<String, Object?>;
    if (sm['id'] == 'bad') {
      ((sm['sessions']! as List).first as Map<String, Object?>)['prep'] = 150;
    }
  }
  return jsonEncode(map);
}

void main() {
  group('F25-13: mã chia sẻ dùng khung giờ chung', () {
    test('thứ Bảy có khung riêng "rút gọn": mã mang giờ của khung chung', () {
      final p = SampleData.profile(today: _mon);
      final shortSat = _morningOnly('short', 7 * 60, count: 3, len: 35);
      final withSat = p.copyWith(
        bell: p.bell.copyWith(
          schedules: [...p.bell.schedules, shortSat],
          weekdays: const {6: 'short'},
        ),
      );
      final code = ShareCodec.encode(withSat, today: _sat);
      // Khung chung (mặc định): tiết 1 lúc 7:15, không phải 7:00 của thứ Bảy.
      expect(_firstStartInCode(code), 7 * 60 + 15);
    });

    test('sau mốc đổi mùa: mã mang giờ của khung theo mốc', () {
      final p = SampleData.profile(today: _mon);
      final winter = _morningOnly('winter', 8 * 60);
      final withSeason = p.copyWith(
        bell: p.bell.copyWith(
          schedules: [...p.bell.schedules, winter],
          seasonAuto: true,
          rules: const [SeasonRule(month: 11, day: 1, scheduleId: 'winter')],
        ),
      );
      expect(_firstStartInCode(ShareCodec.encode(withSeason, today: _mon)), 8 * 60);
    });

    test('tập khóa của payload không đổi', () {
      final p = SampleData.profile(today: _mon);
      final code = ShareCodec.encode(p, today: _sat);
      expect(_sectionKeys(code), {'version', 'S', 'P', 'L', 'C'});
    });
  });

  group('F25-07: khung giờ hỏng bị bỏ và có báo', () {
    test('mở app: bỏ khung hỏng và mốc trỏ tới nó, các khung khác còn', () async {
      final c = _plainController();
      await SharedPreferencesAsync().setString(
        AppStore.dataKey,
        _rawWithBrokenBell(),
      );
      await c.load();
      final bell = c.activeProfile!.bell;
      expect(bell.scheduleById('bad'), isNull);
      expect(bell.rules, isEmpty);
      expect(bell.scheduleById(BellDefaults.scheduleId), isNotNull);
      expect(c.notice, AppNotice.bellDropped);
    });

    test('khôi phục sao lưu có khung hỏng: cũng báo', () async {
      final c = _plainController();
      final preview = inspectImport(_rawWithBrokenBell());
      expect(preview.ok, isTrue);
      await c.restore(preview.data!, askPermission: false);
      expect(c.activeProfile!.bell.scheduleById('bad'), isNull);
      expect(c.notice, AppNotice.bellDropped);
    });

    test('dữ liệu lành: không báo', () async {
      final c = _plainController();
      await SharedPreferencesAsync().setString(
        AppStore.dataKey,
        AppStore.encode(SampleData.appData(today: _mon)),
      );
      await c.load();
      expect(c.notice, isNull);
    });
  });

  group('F25-06: tối đa 30 tiết mỗi buổi', () {
    test('lưu 30 tiết rồi đọc lại: khung giờ còn nguyên', () async {
      final c = await makeController(today: _mon);
      await c.saveBellSchedule(
        _morningOnly('thirty', 7 * 60, count: 30, len: 20),
      );
      final back = AppStore.decode(AppStore.encode(c.data));
      final s = back.activeProfile!.bell.scheduleById('thirty');
      expect(s, isNotNull);
      expect(s!.session(DayPart.morning)!.periods, hasLength(30));
    });

    test('31 tiết: từ chối lưu', () async {
      final c = await makeController(today: _mon);
      expect(
        () => c.saveBellSchedule(_morningOnly('x', 7 * 60, count: 31, len: 20)),
        throwsStateError,
      );
    });

    testWidgetsOnSchoolDay('thêm tới 30 tiết thì nút tắt, có lý do bằng chữ', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        (c) => BellEditScreen(controller: c, scheduleId: BellDefaults.scheduleId),
        size: const Size(375, 9000),
      );
      final l = l10nOf(tester);
      // Buổi sáng có 5 tiết: thêm 25 tiết nữa.
      for (var i = 0; i < 25; i++) {
        await tester.tap(find.text(l.bellAddPeriod).first);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text(l.bellMaxPeriods(30)), findsOneWidget);
      expect(find.text(l.periodLabel(30)), findsOneWidget);
      // Chạm vào dòng đã tắt: không thêm tiết 31.
      await tester.tap(find.text(l.bellMaxPeriods(30)));
      await tester.pumpAndSettle();
      expect(find.text(l.periodLabel(31)), findsNothing);
    });
  });

  group('F25-14: setPeriods không ghi khi hồ sơ có khung giờ theo trường', () {
    test('có khung giờ BR-25: trả false, giờ không đổi', () async {
      final c = await makeController(today: _mon);
      final before = [for (final s in c.activeProfile!.periods) s.toJson()];
      final wrote = await c.setPeriods(
        PeriodSlot.defaultsFor(EducationLevel.highSchool),
      );
      expect(wrote, isFalse);
      expect([for (final s in c.activeProfile!.periods) s.toJson()], before);
    });

    test('chưa có khung giờ BR-25: ghi bình thường', () async {
      final c = await makeController(today: _mon);
      await useLegacyPeriods(c);
      final wrote = await c.setPeriods(
        PeriodSlot.defaultsFor(EducationLevel.highSchool).take(3).toList(),
      );
      expect(wrote, isTrue);
      expect(c.activeProfile!.periods, hasLength(3));
    });
  });

  group('F25-12: Kiểu ra chơi và Khung giờ theo trường', () {
    testWidgetsOnSchoolDay('hồ sơ THPT mới: ẩn Kiểu ra chơi, có dòng giải thích', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        (c) => PeriodsScreen(controller: c),
        size: const Size(375, 2400),
      );
      final l = l10nOf(tester);
      expect(find.text(l.bellOldPeriodsNote), findsOneWidget);
      expect(find.text(l.periodTemplatesTitle), findsNothing);
    });

    testWidgetsOnSchoolDay('hồ sơ tiểu học (chưa có BR-25): thấy Kiểu ra chơi', (
      tester,
    ) async {
      final c = await pumpScreen(
        tester,
        (c) => PeriodsScreen(controller: c),
        size: const Size(375, 2400),
      );
      await _settle(
        tester,
        c.addProfile(
          StudentProfile.create(
            displayName: 'An',
            level: EducationLevel.primary,
            grade: 3,
          ),
        ),
      );
      final l = l10nOf(tester);
      expect(c.activeProfile!.bell.isEmpty, isTrue);
      expect(find.text(l.periodTemplatesTitle), findsOneWidget);
      expect(find.text(l.bellOldPeriodsNote), findsNothing);
    });
  });
}
