// ignore_for_file: depend_on_referenced_packages
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/models/subject.dart';
import 'package:ihuou/models/tasks.dart';
import 'package:ihuou/services/store.dart';

void main() {
  group('ghi và đọc lại dữ liệu', () {
    test('hồ sơ mẫu đi một vòng vẫn đủ dữ liệu', () {
      final before = SampleData.appData(today: const DateKey(2026, 11, 29));
      final after = AppStore.decode(AppStore.encode(before));

      expect(after.profiles.length, 1);
      final a = after.profiles.first;
      final b = before.profiles.first;
      expect(a.displayName, b.displayName);
      expect(a.className, b.className);
      expect(a.schoolName, b.schoolName);
      expect(a.subjects.length, b.subjects.length);
      expect(a.lessons.length, b.lessons.length);
      expect(a.homework.length, b.homework.length);
      expect(a.exams.length, b.exams.length);
      expect(a.personalEvents.length, b.personalEvents.length);
      expect(a.supplies.length, b.supplies.length);
      expect(a.exceptions.length, b.exceptions.length);
      expect(a.periods.length, b.periods.length);
      expect(a.years.length, b.years.length);
      expect(after.settings.activeProfileId, before.settings.activeProfileId);
    });

    test('giữ nguyên chi tiết của bài tập và kiểm tra', () {
      final before = SampleData.appData(today: const DateKey(2026, 11, 29));
      final after = AppStore.decode(AppStore.encode(before));
      final hwBefore = before.profiles.first.homework.first;
      final hwAfter = after.profiles.first.homework.firstWhere(
        (h) => h.id == hwBefore.id,
      );
      expect(hwAfter.title, hwBefore.title);
      expect(hwAfter.due, hwBefore.due);
      expect(hwAfter.state, hwBefore.state);

      final examBefore = before.profiles.first.exams.first;
      final examAfter = after.profiles.first.exams.firstWhere(
        (e) => e.id == examBefore.id,
      );
      expect(examAfter.kind, examBefore.kind);
      expect(examAfter.start?.minutes, examBefore.start?.minutes);
      expect(examAfter.room, examBefore.room);
      expect(examAfter.scope, examBefore.scope);
    });

    test('giữ cài đặt nhắc nhở và chu kỳ tuần', () {
      final p = SampleData.profile().copyWith(
        settings: const ProfileSettings(
          firstWeekday: DateTime.sunday,
          showEveningPart: true,
          themeId: 'ink',
          reminders: ReminderSettings(
            nextLesson: true,
            nextLessonMinutesBefore: 30,
            homeworkDaysBefore: 3,
            exams: false,
          ),
          weekCycle: WeekCycle(
            mode: WeekCycleMode.abWeeks,
            cycleAnchor: DateKey(2026, 9, 7),
          ),
        ),
      );
      final data = AppData(profiles: [p]);
      final out = AppStore.decode(AppStore.encode(data)).profiles.first;

      expect(out.settings.firstWeekday, DateTime.sunday);
      expect(out.settings.showEveningPart, isTrue);
      expect(out.settings.themeId, 'ink');
      expect(out.settings.reminders.nextLesson, isTrue);
      expect(out.settings.reminders.nextLessonMinutesBefore, 30);
      expect(out.settings.reminders.homeworkDaysBefore, 3);
      expect(out.settings.reminders.exams, isFalse);
      expect(out.settings.weekCycle.mode, WeekCycleMode.abWeeks);
      expect(out.settings.weekCycle.cycleAnchor, const DateKey(2026, 9, 7));
    });

    test('nhiều hồ sơ được lưu tách biệt', () {
      final a = StudentProfile.create(
        displayName: 'An',
        level: EducationLevel.primary,
        grade: 3,
      );
      final b = StudentProfile.create(
        displayName: 'Bình',
        level: EducationLevel.highSchool,
        grade: 11,
      );
      final out = AppStore.decode(
        AppStore.encode(AppData(profiles: [a, b])),
      );
      expect(out.profiles.map((p) => p.displayName).toList(), ['An', 'Bình']);
      expect(out.profiles.first.grade, 3);
      expect(out.profiles.last.grade, 11);
    });

    test('chuỗi lưu có ghi phiên bản định dạng', () {
      final raw = AppStore.encode(const AppData());
      final map = jsonDecode(raw) as Map<String, Object?>;
      expect(map['format'], AppStore.formatVersion);
    });
  });

  group('dữ liệu hỏng không làm app văng (BRD 8.3)', () {
    test('chuỗi không phải JSON trả về dữ liệu rỗng', () {
      expect(AppStore.decode('khong phai json').profiles, isEmpty);
      expect(AppStore.decode('[]').profiles, isEmpty);
      expect(AppStore.decode('"chuoi"').profiles, isEmpty);
    });

    test('bỏ qua bản ghi hỏng nhưng giữ phần còn lại', () {
      // Một tiết thiếu môn, một bài tập thiếu hạn: bỏ hai bản ghi đó, giữ hồ sơ.
      final raw = jsonEncode({
        'format': 1,
        'profiles': [
          {
            'id': 'p1',
            'name': 'Hương',
            'grade': 10,
            'level': 'highSchool',
            'subjects': [
              {'id': 's1', 'name': 'Toán', 'color': 1},
              {'id': 's2', 'color': 2}, // thiếu tên, phải bỏ
            ],
            'lessons': [
              {
                'id': 'l1',
                'subject': 's1',
                'weekday': 1,
                'part': 'morning',
                'period': 1,
              },
              {'id': 'l2', 'weekday': 1, 'period': 2}, // thiếu môn, phải bỏ
              {
                'id': 'l3',
                'subject': 's1',
                'weekday': 99, // thứ không hợp lệ, phải bỏ
                'part': 'morning',
                'period': 1,
              },
            ],
            'homework': [
              {'id': 'h1', 'subject': 's1', 'title': 'Bài 1', 'due': '2026-12-01'},
              {'id': 'h2', 'subject': 's1', 'title': 'Thiếu hạn'}, // bỏ
              {'id': 'h3', 'subject': 's1', 'due': '2026-12-01'}, // thiếu tên, bỏ
            ],
          },
        ],
      });

      final out = AppStore.decode(raw);
      expect(out.profiles.length, 1);
      final p = out.profiles.first;
      expect(p.displayName, 'Hương');
      expect(p.subjects.length, 1);
      expect(p.lessons.length, 1);
      expect(p.homework.length, 1);
      expect(p.homework.first.title, 'Bài 1');
    });

    test('hồ sơ thiếu mã thì bị bỏ', () {
      final raw = jsonEncode({
        'profiles': [
          {'name': 'Khong co id', 'grade': 10},
          {'id': 'p2', 'name': 'Co id', 'grade': 10},
        ],
      });
      final out = AppStore.decode(raw);
      expect(out.profiles.length, 1);
      expect(out.profiles.first.displayName, 'Co id');
    });

    test('enum lạ ở cấp học và mẫu tuần vẫn dùng giá trị mặc định', () {
      // Đã đổi hai lần theo luật "dữ liệu sai không biến thành dữ liệu khác":
      // `part` lạ và `pattern` lạ nay bỏ bản ghi (xem các test bên dưới). Test
      // này chỉ còn giữ hai điều vẫn đúng: cấp học lạ suy được từ khối lớp, và
      // mẫu tuần THIẾU khóa (dữ liệu cũ) là "mọi tuần".
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'level': 'khong-ton-tai',
            'subjects': [
              {'id': 's1', 'name': 'Toán', 'color': 1},
            ],
            'lessons': [
              {
                'id': 'l1',
                'subject': 's1',
                'weekday': 1,
                'part': 'morning',
                'period': 1,
              },
            ],
          },
        ],
      });
      final p = AppStore.decode(raw).profiles.first;
      // Cấp học suy từ khối lớp 10.
      expect(p.level, EducationLevel.highSchool);
      expect(p.lessons.first.dayPart, DayPart.morning);
      expect(p.lessons.first.weekPattern, WeekPattern.every);
    });

    test('tiết có `pattern` lạ bị bỏ, không đổi thành "mọi tuần"', () {
      Map<String, Object?> lesson(String id, Object? pattern) => {
        'id': id,
        'subject': 's1',
        'weekday': 1,
        'part': 'morning',
        'period': 1,
        'pattern': ?pattern,
      };
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'lessons': [
              lesson('lạ', 'khong-ton-tai'),
              lesson('sai-kiểu', 7),
              lesson('thiếu', null), // dữ liệu cũ không có khóa: mọi tuần
              lesson('tuan-a', 'weekA'),
            ],
          },
        ],
      });
      final lessons = AppStore.decode(raw).profiles.first.lessons;
      expect(lessons.map((l) => l.id), ['thiếu', 'tuan-a']);
      expect(lessons.first.weekPattern, WeekPattern.every);
      expect(lessons.last.weekPattern, WeekPattern.weekA);
    });

    test('tiết có `part` lạ bị bỏ, tiết tốt khác còn nguyên', () {
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'subjects': [
              {'id': 's1', 'name': 'Toán', 'color': 1},
            ],
            'lessons': [
              {'id': 'bad', 'subject': 's1', 'weekday': 1, 'part': 'khong-ton-tai', 'period': 1},
              {'id': 'bad2', 'subject': 's1', 'weekday': 1, 'part': 5, 'period': 2},
              {'id': 'ok', 'subject': 's1', 'weekday': 1, 'part': 'afternoon', 'period': 1},
              // Thiếu hẳn khóa `part`: file cũ, giữ hành vi mặc định buổi sáng.
              {'id': 'old', 'subject': 's1', 'weekday': 2, 'period': 1},
            ],
          },
        ],
      });
      final p = AppStore.decode(raw).profiles.first;
      expect(p.lessons.map((l) => l.id).toList(), ['ok', 'old']);
      expect(p.lessons.first.dayPart, DayPart.afternoon);
      expect(p.lessons.last.dayPart, DayPart.morning);
    });

    test('khung giờ có `part` lạ bị bỏ, khung tốt khác còn nguyên', () {
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'periods': [
              {'index': 1, 'part': 'khong-ton-tai', 'start': 420, 'end': 465},
              {'index': 2, 'part': 'morning', 'start': 470, 'end': 515},
              {'index': 3, 'start': 520, 'end': 565}, // thiếu `part`: mặc định sáng
            ],
          },
        ],
      });
      final p = AppStore.decode(raw).profiles.first;
      expect(p.periods.map((s) => s.index).toList(), [2, 3]);
      expect(p.periods.every((s) => s.dayPart == DayPart.morning), isTrue);
    });

    test('ngoại lệ có `kind` lạ bị bỏ, không thành nghỉ cả ngày', () {
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'exceptions': [
              {'id': 'bad', 'kind': 'khong-ton-tai', 'date': '2026-11-25'},
              {'id': 'bad2', 'date': '2026-11-25'}, // thiếu hẳn `kind`
              {'id': 'bad3', 'kind': 3, 'date': '2026-11-25'},
              {'id': 'ok', 'kind': 'dayOff', 'date': '2026-11-26'},
            ],
          },
        ],
      });
      final ex = AppStore.decode(raw).profiles.first.exceptions;
      expect(ex.map((e) => e.id).toList(), ['ok']);
      expect(ex.single.kind, ScheduleExceptionKind.dayOff);
    });

    test('học bù có `period` ngoài 1..30 hoặc thiếu thì bị bỏ', () {
      Map<String, Object?> makeup(String id, Object? period) => {
        'id': id,
        'kind': 'makeupLesson',
        'date': '2026-11-25',
        'part': 'afternoon',
        'subject': 's1',
        'period': ?period,
      };
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'exceptions': [
              makeup('zero', 0),
              makeup('big', 31),
              makeup('neg', -2),
              makeup('missing', null),
              makeup('str', 'abc'),
              makeup('ok1', 1),
              makeup('ok30', 30),
              // Loại khác không cần số tiết: nghỉ cả ngày và nghỉ buổi giữ nguyên.
              {'id': 'off', 'kind': 'dayOff', 'date': '2026-11-26'},
              {
                'id': 'part',
                'kind': 'partOff',
                'date': '2026-11-27',
                'part': 'morning',
              },
              // Nghỉ một tiết có số tiết sai: vẫn là bản ghi hợp lệ nhưng không
              // trỏ tới tiết nào (giữ hành vi cũ, không phải học bù).
              {
                'id': 'off-bad-period',
                'kind': 'lessonOff',
                'date': '2026-11-28',
                'lesson': 'l1',
                'period': 99,
              },
            ],
          },
        ],
      });
      final ex = AppStore.decode(raw).profiles.first.exceptions;
      expect(
        ex.map((e) => e.id).toList(),
        ['ok1', 'ok30', 'off', 'part', 'off-bad-period'],
      );
      expect(ex.firstWhere((e) => e.id == 'ok1').periodIndex, 1);
      expect(ex.firstWhere((e) => e.id == 'ok30').periodIndex, 30);
      expect(ex.firstWhere((e) => e.id == 'off').periodIndex, isNull);
      expect(ex.firstWhere((e) => e.id == 'off-bad-period').periodIndex, isNull);
    });

    test('ngoại lệ có `part` lạ bị bỏ, thiếu `part` thì giữ', () {
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'exceptions': [
              {'id': 'bad', 'kind': 'partOff', 'date': '2026-11-25', 'part': 'khong-ton-tai'},
              {'id': 'bad2', 'kind': 'lessonOff', 'date': '2026-11-25', 'lesson': 'l1', 'part': 7},
              {'id': 'ok', 'kind': 'partOff', 'date': '2026-11-26', 'part': 'evening'},
              {'id': 'nopart', 'kind': 'lessonOff', 'date': '2026-11-27', 'lesson': 'l1'},
            ],
          },
        ],
      });
      final ex = AppStore.decode(raw).profiles.first.exceptions;
      expect(ex.map((e) => e.id).toList(), ['ok', 'nopart']);
      expect(ex.first.dayPart, DayPart.evening);
      expect(ex.last.dayPart, isNull);
    });

    test('`firstWeekday` ngoài 1..7 dùng thứ Hai, không kẹp', () {
      ProfileSettings read(Object? value) {
        final raw = jsonEncode({
          'profiles': [
            {
              'id': 'p1',
              'name': 'X',
              'grade': 10,
              'settings': {'firstWeekday': ?value},
            },
          ],
        });
        return AppStore.decode(raw).profiles.first.settings;
      }

      // 99 trước đây bị kẹp thành 7 (Chủ nhật); -3 bị kẹp thành 1.
      expect(read(99).firstWeekday, DateTime.monday);
      expect(read(8).firstWeekday, DateTime.monday);
      expect(read(0).firstWeekday, DateTime.monday);
      expect(read(-3).firstWeekday, DateTime.monday);
      expect(read('abc').firstWeekday, DateTime.monday);
      expect(read(null).firstWeekday, DateTime.monday);
      // Giá trị hợp lệ giữ nguyên.
      expect(read(1).firstWeekday, DateTime.monday);
      expect(read(6).firstWeekday, DateTime.saturday);
      expect(read(7).firstWeekday, DateTime.sunday);
    });

    test('AppData.fromJson bỏ bản ghi hỏng mà giữ phần còn lại của hồ sơ', () {
      final data = AppData.fromJson({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'subjects': [
              {'id': 's1', 'name': 'Toán', 'color': 1},
            ],
            'lessons': [
              {'id': 'l1', 'subject': 's1', 'weekday': 1, 'part': 'khong-ton-tai', 'period': 1},
              {'id': 'l2', 'subject': 's1', 'weekday': 1, 'part': 'morning', 'period': 2},
            ],
            'exceptions': [
              {'id': 'e1', 'kind': 'khong-ton-tai', 'date': '2026-11-25'},
              {'id': 'e2', 'kind': 'dayOff', 'date': '2026-11-25'},
            ],
            'homework': [
              {'id': 'h1', 'subject': 's1', 'title': 'Bài 1', 'due': '2026-12-01'},
            ],
          },
        ],
      });
      final p = data.profiles.single;
      expect(p.lessons.map((l) => l.id).toList(), ['l2']);
      expect(p.exceptions.map((e) => e.id).toList(), ['e2']);
      expect(p.homework.length, 1);
      expect(p.subjects.length, 1);
    });

    test('khối lớp ngoài khoảng bị kẹp về 1..12', () {
      final raw = jsonEncode({
        'profiles': [
          {'id': 'a', 'name': 'A', 'grade': 99},
          {'id': 'b', 'name': 'B', 'grade': -5},
        ],
      });
      final out = AppStore.decode(raw);
      expect(out.profiles.first.grade, 12);
      expect(out.profiles.last.grade, 1);
    });

    test('hồ sơ không có khung giờ thì nhận khung mặc định', () {
      final raw = jsonEncode({
        'profiles': [
          {'id': 'p1', 'name': 'X', 'grade': 3, 'level': 'primary'},
        ],
      });
      final p = AppStore.decode(raw).profiles.first;
      expect(p.periods, isNotEmpty);
      // Tiểu học vào học 7:30.
      expect(p.periodsOf(DayPart.morning).first.start.minutes, 7 * 60 + 30);
    });

    test('ngôn ngữ lạ trong cài đặt bị bỏ, quay về theo máy', () {
      final raw = jsonEncode({
        'settings': {'lang': 'fr'},
      });
      expect(AppStore.decode(raw).settings.languageCode, isNull);
    });

    test('ngoại lệ có ngày cuối hỏng hoặc ngược thì bị bỏ, không co thành một ngày', () {
      Map<String, Object?> exc(String id, Object? dateTo) => {
        'id': id,
        'kind': 'dayOff',
        'date': '2026-11-25',
        'dateTo': ?dateTo,
      };
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'exceptions': [
              exc('nguoc', '2026-11-20'), // trước ngày đầu
              exc('hong', 'khong-phai-ngay'),
              exc('sai-kieu', 12345),
              exc('mot-ngay', null), // thiếu khóa: ngoại lệ một ngày
              exc('khoang', '2026-11-28'),
            ],
          },
        ],
      });
      final list = AppStore.decode(raw).profiles.first.exceptions;
      expect(list.map((e) => e.id), ['mot-ngay', 'khoang']);
      expect(list.first.dateTo, isNull);
      expect(list.last.dateTo, const DateKey(2026, 11, 28));
    });

    test('bài tập, kiểm tra, hoạt động có enum lạ thì bị bỏ; thiếu khóa thì mặc định', () {
      final raw = jsonEncode({
        'profiles': [
          {
            'id': 'p1',
            'name': 'X',
            'grade': 10,
            'homework': [
              {'id': 'h1', 'title': 'A', 'due': '2026-11-25', 'state': 'xong-roi'},
              {'id': 'h2', 'title': 'B', 'due': '2026-11-25'},
              {'id': 'h3', 'title': 'C', 'due': '2026-11-25', 'state': 'done'},
            ],
            'exams': [
              {'id': 'x1', 'subject': 's', 'date': '2026-11-25', 'kind': 'la-hoac'},
              {'id': 'x2', 'subject': 's', 'date': '2026-11-25'},
              {'id': 'x3', 'subject': 's', 'date': '2026-11-25', 'kind': 'midterm'},
            ],
            'events': [
              {
                'id': 'e1', 'title': 'A', 'start': 600, 'end': 660,
                'mode': 'moi-thang', 'weekday': 2,
              },
              {
                'id': 'e2', 'title': 'B', 'start': 600, 'end': 660,
                'mode': 'weekly', 'weekday': 2,
              },
            ],
          },
        ],
      });
      final p = AppStore.decode(raw).profiles.first;
      expect(p.homework.map((h) => h.id), ['h2', 'h3']);
      expect(p.homework.first.isDone, isFalse, reason: 'thiếu khóa: chưa làm');
      expect(p.homework.last.isDone, isTrue);
      expect(p.exams.map((e) => e.id), ['x2', 'x3']);
      expect(p.exams.first.kind, ExamKind.other, reason: 'thiếu khóa: khác');
      expect(p.personalEvents.map((e) => e.id), ['e2']);
    });
  });

  group('AppStore.load không làm mất dữ liệu hỏng', () {
    late SharedPreferencesAsync prefs;
    late AppStore store;

    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = SharedPreferencesAsync();
      store = AppStore(prefs: prefs);
    });

    test('chưa có dữ liệu: trả rỗng, không tạo bản dự phòng', () async {
      final data = await store.load();
      expect(data.profiles, isEmpty);
      expect(store.lastLoadRecovered, isFalse);
      expect(await prefs.getString(AppStore.backupKey), isNull);
    });

    test('dữ liệu tốt: đọc bình thường, không tạo bản dự phòng', () async {
      await store.save(SampleData.appData(today: const DateKey(2026, 11, 29)));
      final data = await store.load();
      expect(data.profiles, isNotEmpty);
      expect(store.lastLoadRecovered, isFalse);
      expect(await prefs.getString(AppStore.backupKey), isNull);
    });

    test('chuỗi không phải JSON: chép sang khóa dự phòng rồi trả rỗng', () async {
      await prefs.setString(AppStore.dataKey, 'khong phai json {');
      final data = await store.load();
      expect(data.profiles, isEmpty);
      expect(store.lastLoadRecovered, isTrue);
      expect(await prefs.getString(AppStore.backupKey), 'khong phai json {');
      // Không xóa khóa chính: còn cơ hội cứu ở bản sau.
      expect(await prefs.getString(AppStore.dataKey), 'khong phai json {');
    });

    test('JSON nhưng không phải đối tượng: cũng chép dự phòng', () async {
      await prefs.setString(AppStore.dataKey, '[1,2,3]');
      final data = await store.load();
      expect(data.profiles, isEmpty);
      expect(store.lastLoadRecovered, isTrue);
      expect(await prefs.getString(AppStore.backupKey), '[1,2,3]');
    });

    test('format lớn hơn bản app biết: chép dự phòng, không đoán nội dung',
        () async {
      final raw = jsonEncode({
        'format': AppStore.formatVersion + 1,
        'profiles': [
          {'id': 'p1', 'name': 'Từ bản mới', 'grade': 10},
        ],
      });
      await prefs.setString(AppStore.dataKey, raw);
      final data = await store.load();
      expect(data.profiles, isEmpty);
      expect(store.lastLoadRecovered, isTrue);
      expect(await prefs.getString(AppStore.backupKey), raw);
    });

    test('lưu sau khi phục hồi ghi đè khóa chính nhưng bản dự phòng còn', () async {
      await prefs.setString(AppStore.dataKey, 'hong');
      await store.load();
      await store.save(const AppData());
      expect(await prefs.getString(AppStore.dataKey), isNot('hong'));
      expect(await prefs.getString(AppStore.backupKey), 'hong');
    });

    test('đã có bản dự phòng cũ thì bị ghi đè bằng bản hỏng mới hơn', () async {
      await prefs.setString(AppStore.backupKey, 'ban-cu');
      await prefs.setString(AppStore.dataKey, 'ban-hong-moi');
      await store.load();
      expect(await prefs.getString(AppStore.backupKey), 'ban-hong-moi');
    });

    test('lần đọc tốt sau đó đặt lại cờ và không đụng bản dự phòng', () async {
      await prefs.setString(AppStore.dataKey, 'hong');
      await store.load();
      expect(store.lastLoadRecovered, isTrue);
      await store.save(const AppData());
      await store.load();
      expect(store.lastLoadRecovered, isFalse);
      expect(await prefs.getString(AppStore.backupKey), 'hong');
    });

    test('decode: format lớn hơn trả rỗng, thiếu format coi là bản 1', () {
      final tooNew = jsonEncode({
        'format': AppStore.formatVersion + 1,
        'profiles': [
          {'id': 'p1', 'name': 'X', 'grade': 10},
        ],
      });
      expect(AppStore.decode(tooNew).profiles, isEmpty);

      Map<String, Object?> body(Object? format, {required bool withKey}) => {
        if (withKey) 'format': format,
        'profiles': [
          {'id': 'p1', 'name': 'X', 'grade': 10},
        ],
      };

      // Thiếu hẳn khóa: file của bản app đầu tiên, coi là bản 1.
      expect(
        AppStore.decode(jsonEncode(body(null, withKey: false))).profiles.length,
        1,
      );
      expect(
        AppStore.decode(jsonEncode(body(1, withKey: true))).profiles.length,
        1,
      );

      // Có khóa mà không phải số nguyên dương: dữ liệu sai thì bỏ, không đoán
      // thành bản 1 (F-13, CLAUDE.md "dữ liệu sai không biến thành dữ liệu khác").
      for (final bad in <Object?>['abc', '99', 0, -1, 2.5, null, true]) {
        expect(
          AppStore.decode(jsonEncode(body(bad, withKey: true))).profiles,
          isEmpty,
          reason: 'format=$bad',
        );
      }
    });

    test('inspectImport: format sai kiểu báo không đọc được, không đoán bản 1', () {
      Map<String, Object?> body(Object? format, {required bool withKey}) => {
        if (withKey) 'format': format,
        'profiles': [
          {'id': 'p1', 'name': 'X', 'grade': 10},
        ],
      };

      expect(inspectImport(jsonEncode(body(null, withKey: false))).ok, isTrue);
      expect(inspectImport(jsonEncode(body(1, withKey: true))).ok, isTrue);
      for (final bad in <Object?>['abc', '99', 0, -1, 2.5, null, true]) {
        final preview = inspectImport(jsonEncode(body(bad, withKey: true)));
        expect(preview.ok, isFalse, reason: 'format=$bad');
        expect(preview.error, ImportError.notReadable, reason: 'format=$bad');
      }
      // Số nguyên lớn hơn bản app biết vẫn là "cần cập nhật app", không phải lỗi.
      expect(
        inspectImport(jsonEncode(body(AppStore.formatVersion + 1, withKey: true)))
            .error,
        ImportError.tooNew,
      );
    });

    test('load: format sai kiểu được chép dự phòng như dữ liệu hỏng', () async {
      final raw = jsonEncode({
        'format': 'abc',
        'profiles': [
          {'id': 'p1', 'name': 'X', 'grade': 10},
        ],
      });
      await prefs.setString(AppStore.dataKey, raw);
      final data = await store.load();
      expect(data.profiles, isEmpty);
      expect(store.lastLoadRecovered, isTrue);
      expect(await prefs.getString(AppStore.backupKey), raw);
    });

    test('khóa dự phòng khác khóa dữ liệu chính', () {
      expect(AppStore.backupKey, 'ihuou.data.v1.bak');
      expect(AppStore.backupKey, isNot(AppStore.dataKey));
    });
  });

  group('kiểm tra trước khi nhập (BR-19)', () {
    test('file hợp lệ cho xem trước số hồ sơ và số tiết', () {
      final raw = AppStore.encode(SampleData.appData());
      final preview = inspectImport(raw);
      expect(preview.ok, isTrue);
      expect(preview.profileCount, 1);
      expect(preview.lessonCount, greaterThan(0));
      expect(preview.error, isNull);
      expect(preview.formatVersion, 1);
    });

    test('file không đọc được báo lỗi đúng loại', () {
      expect(inspectImport('rac').error, ImportError.notReadable);
      expect(inspectImport('[1,2,3]').error, ImportError.notReadable);
      expect(inspectImport('').error, ImportError.notReadable);
    });

    test('file không có hồ sơ nào báo rỗng', () {
      final raw = AppStore.encode(const AppData());
      expect(inspectImport(raw).error, ImportError.empty);
    });

    test('file của bản app mới hơn thì từ chối, không đoán nội dung', () {
      final raw = jsonEncode({
        'format': AppStore.formatVersion + 1,
        'profiles': [
          {'id': 'p1', 'name': 'X', 'grade': 10},
        ],
      });
      final preview = inspectImport(raw);
      expect(preview.ok, isFalse);
      expect(preview.error, ImportError.tooNew);
      expect(preview.data, isNull);
    });

    test('xem trước không ghi gì: dữ liệu chỉ nằm trong kết quả', () {
      final preview = inspectImport(AppStore.encode(SampleData.appData()));
      // Người dùng phải xác nhận mới ghi; hàm này chỉ đọc.
      expect(preview.data, isNotNull);
      expect(preview.data!.profiles.first.displayName, 'Hoàng Thu Hương');
    });
  });

  group('dữ liệu mẫu', () {
    test('đúng hồ sơ BRD đã chốt', () {
      final p = SampleData.profile();
      expect(p.displayName, 'Hoàng Thu Hương');
      expect(p.className, '10I');
      expect(p.schoolName, 'THPT Triệu Quang Phục');
      expect(p.grade, 10);
      expect(p.level, EducationLevel.highSchool);
    });

    test('có đủ dữ liệu cho mọi màn hình cần chụp ảnh', () {
      final p = SampleData.profile();
      expect(p.subjects.length, greaterThanOrEqualTo(10));
      expect(p.lessons.length, greaterThanOrEqualTo(25));
      expect(p.homework, isNotEmpty);
      expect(p.exams, isNotEmpty);
      expect(p.personalEvents, isNotEmpty);
      expect(p.supplies, isNotEmpty);
      expect(p.exceptions, isNotEmpty);
      expect(p.years, isNotEmpty);
      expect(p.activeYear, isNotNull);
    });

    test('mọi tiết trỏ tới môn có thật', () {
      final p = SampleData.profile();
      for (final l in p.lessons) {
        expect(
          p.subjectById(l.subjectId),
          isNotNull,
          reason: 'tiết ${l.id} trỏ tới môn không tồn tại',
        );
      }
    });

    test('không có hai môn trùng một tiết', () {
      final p = SampleData.profile();
      final seen = <String>{};
      for (final l in p.lessons) {
        final key = '${l.weekday}#${l.dayPart.name}#${l.periodIndex}';
        expect(seen.add(key), isTrue, reason: 'trùng chỗ ở $key');
      }
    });

    test('gợi ý sách vở lấy từ thời khóa biểu', () {
      final p = SampleData.profile();
      final items = SampleData.suggestFromTimetable(p);
      expect(items, isNotEmpty);
      for (final item in items) {
        expect(p.subjectById(item.subjectId), isNotNull);
        expect(item.weekday, inInclusiveRange(1, 7));
      }
    });
  });

  group('thao tác trên model', () {
    test('đánh dấu xong rồi bỏ dấu', () {
      final hw = Homework.create(
        subjectId: 's1',
        title: 'Bài 1',
        due: const DateKey(2026, 12, 1),
      );
      expect(hw.isDone, isFalse);
      expect(hw.toggled().isDone, isTrue);
      expect(hw.toggled().toggled().isDone, isFalse);
    });

    test('bài tập quá hạn chỉ tính khi chưa làm', () {
      final hw = Homework.create(
        subjectId: 's1',
        title: 'X',
        due: const DateKey(2026, 11, 20),
      );
      expect(hw.isOverdue(const DateKey(2026, 11, 25)), isTrue);
      expect(hw.isOverdue(const DateKey(2026, 11, 20)), isFalse);
      expect(hw.toggled().isOverdue(const DateKey(2026, 11, 25)), isFalse);
    });

    test('đồ dùng đánh dấu theo từng ngày', () {
      final item = SupplyItem.create(name: 'Thước');
      const today = DateKey(2026, 11, 29);
      expect(item.isPackedOn(today), isFalse);
      final packed = item.copyWith(packedOn: today);
      expect(packed.isPackedOn(today), isTrue);
      // Sang ngày khác thì dấu không còn đúng.
      expect(packed.isPackedOn(today.addDays(1)), isFalse);
    });

    test('đồ dùng không gắn ngày thì cần hằng ngày', () {
      final any = SupplyItem.create(name: 'Thẻ học sinh');
      expect(any.neededOn(const DateKey(2026, 11, 29)), isTrue);

      final monOnly = SupplyItem.create(name: 'Đồ thể dục', weekday: 1);
      expect(monOnly.neededOn(const DateKey(2026, 11, 23)), isTrue);
      expect(monOnly.neededOn(const DateKey(2026, 11, 24)), isFalse);
    });

    test('hoạt động hằng tuần rơi vào đúng thứ', () {
      final ev = PersonalEvent.weekly(
        title: 'Học thêm',
        weekday: 3,
        start: MinuteOfDay.of(18, 0),
        end: MinuteOfDay.of(19, 30),
      );
      // 25/11/2026 là thứ Tư.
      expect(ev.occursOn(const DateKey(2026, 11, 25)), isTrue);
      expect(ev.occursOn(const DateKey(2026, 11, 26)), isFalse);
    });

    test('cấp học suy từ khối lớp', () {
      expect(StudentProfile.levelForGrade(1), EducationLevel.primary);
      expect(StudentProfile.levelForGrade(5), EducationLevel.primary);
      expect(StudentProfile.levelForGrade(6), EducationLevel.secondary);
      expect(StudentProfile.levelForGrade(9), EducationLevel.secondary);
      expect(StudentProfile.levelForGrade(10), EducationLevel.highSchool);
      expect(StudentProfile.levelForGrade(12), EducationLevel.highSchool);
    });

    test('nhãn lớp ưu tiên tên lớp người dùng nhập', () {
      final p = StudentProfile.create(
        displayName: 'X',
        level: EducationLevel.highSchool,
        grade: 10,
        className: '10I',
      );
      expect(p.classLabel, '10I');
      final noName = p.copyWith(clearClassName: true);
      expect(noName.classLabel, '10');
    });

    test('hồ sơ đang mở quay về hồ sơ đầu khi mã đã lưu không còn', () {
      final a = StudentProfile.create(
        displayName: 'A',
        level: EducationLevel.primary,
        grade: 1,
      );
      final data = AppData(
        profiles: [a],
        settings: const AppSettings(activeProfileId: 'khong-ton-tai'),
      );
      expect(data.activeProfile?.displayName, 'A');
    });

    test('withProfile chỉ thay đúng hồ sơ cần sửa', () {
      final a = StudentProfile.create(
        displayName: 'A',
        level: EducationLevel.primary,
        grade: 1,
      );
      final b = StudentProfile.create(
        displayName: 'B',
        level: EducationLevel.primary,
        grade: 2,
      );
      final data = AppData(profiles: [a, b]);
      final out = data.withProfile(b.copyWith(displayName: 'B2'));
      expect(out.profiles.first.displayName, 'A');
      expect(out.profiles.last.displayName, 'B2');
    });

    test('tiết chỉ áp dụng cho mẫu tuần tương ứng', () {
      const every = Lesson(
        id: 'e',
        subjectId: 's',
        weekday: 1,
        dayPart: DayPart.morning,
        periodIndex: 1,
      );
      const onlyA = Lesson(
        id: 'a',
        subjectId: 's',
        weekday: 1,
        dayPart: DayPart.morning,
        periodIndex: 1,
        weekPattern: WeekPattern.weekA,
      );
      expect(every.appliesTo(WeekPattern.weekA), isTrue);
      expect(every.appliesTo(WeekPattern.weekB), isTrue);
      expect(onlyA.appliesTo(WeekPattern.weekA), isTrue);
      expect(onlyA.appliesTo(WeekPattern.weekB), isFalse);
    });

    test('môn học dùng tên viết tắt cho ô lịch hẹp', () {
      const withShort = Subject(
        id: 's',
        name: 'Ngữ văn',
        colorValue: 1,
        shortName: 'Văn',
      );
      const withoutShort = Subject(id: 's', name: 'Ngữ văn', colorValue: 1);
      expect(withShort.compactLabel, 'Văn');
      expect(withoutShort.compactLabel, 'Ngữ văn');
    });
  });
}
