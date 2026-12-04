// Khóa tên và thứ tự các enum đã lưu vào dữ liệu người dùng.
//
// JSON ghi `enum.name` (CLAUDE.md: "Enum đã phát hành không được đổi tên").
// Mã chia sẻ (ShareCodec) ghi `DayPart` và `WeekPattern` bằng `.index`, nên với
// hai enum đó cả THỨ TỰ cũng bị khóa.
//
// Test đỏ ở đây nghĩa là người dùng cũ sẽ mất dữ liệu hoặc mã chia sẻ cũ đọc
// sai. Thêm giá trị mới thì thêm vào CUỐI enum rồi thêm vào CUỐI danh sách
// dưới đây. Không sửa hay xóa dòng đã có.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/share_codec.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/subject.dart';

List<String> _names(List<Enum> values) => [for (final v in values) v.name];

void main() {
  group('tên enum lưu trong JSON (đúng thứ tự hiện tại)', () {
    test('EducationLevel', () {
      expect(_names(EducationLevel.values), [
        'primary',
        'secondary',
        'highSchool',
      ]);
    });

    test('DayPart', () {
      expect(_names(DayPart.values), ['morning', 'afternoon', 'evening']);
    });

    test('WeekCycleMode', () {
      expect(_names(WeekCycleMode.values), ['none', 'abWeeks', 'oddEven']);
    });

    test('WeekPattern', () {
      expect(_names(WeekPattern.values), ['every', 'weekA', 'weekB']);
    });

    test('ScheduleExceptionKind', () {
      expect(_names(ScheduleExceptionKind.values), [
        'dayOff',
        'partOff',
        'lessonOff',
        'lessonChanged',
        'makeupLesson',
      ]);
    });

    test('HomeworkState', () {
      expect(_names(HomeworkState.values), ['todo', 'done']);
    });

    test('ExamKind', () {
      expect(_names(ExamKind.values), [
        'quiz',
        'periodic',
        'midterm',
        'finalTerm',
        'other',
      ]);
    });

    test('RecurrenceMode', () {
      expect(_names(RecurrenceMode.values), ['once', 'weekly']);
    });
  });

  group('enum mà ShareCodec lưu bằng .index: khóa cả thứ tự', () {
    test('DayPart: morning=0, afternoon=1, evening=2', () {
      expect(DayPart.morning.index, 0);
      expect(DayPart.afternoon.index, 1);
      expect(DayPart.evening.index, 2);
      expect(DayPart.values.length, 3);
    });

    test('WeekPattern: every=0, weekA=1, weekB=2', () {
      expect(WeekPattern.every.index, 0);
      expect(WeekPattern.weekA.index, 1);
      expect(WeekPattern.weekB.index, 2);
      expect(WeekPattern.values.length, 3);
    });

    test('mã chia sẻ ghi đúng chỉ mục đã khóa', () {
      // Một tiết chiều tuần B phải ra "1" (buổi) và "2" (mẫu tuần) trong mã.
      final profile = StudentProfile(
        id: 'p1',
        displayName: 'X',
        level: EducationLevel.highSchool,
        grade: 10,
        subjects: const [Subject(id: 's1', name: 'Toán', colorValue: 1)],
        lessons: const [
          Lesson(
            id: 'l1',
            subjectId: 's1',
            weekday: 3,
            dayPart: DayPart.afternoon,
            periodIndex: 2,
            weekPattern: WeekPattern.weekB,
          ),
        ],
        periods: [
          PeriodSlot(
            index: 2,
            dayPart: DayPart.evening,
            start: const MinuteOfDay(1080),
            end: const MinuteOfDay(1125),
          ),
        ],
      );
      final code = ShareCodec.encode(profile);
      final body = _decodeBody(code);
      // Tiết: thứ~buổi~tiết~môn~mẫu. Khung giờ: buổi~tiết~đầu~cuối.
      expect(body, contains('|L=3~1~2~0~2|'));
      expect(body, contains('|P=2~2~1080~1125|'));
    });

    test('mã được tạo từ chỉ mục cũ vẫn đọc ra đúng giá trị', () {
      // Khóa chéo chiều đọc: chỉ mục 1 của buổi là chiều, 2 của mẫu là tuần B.
      final out = ShareCodec.decode(_build('1|S=Toán~~ff0088ff|P=|L=3~1~2~0~2'))!;
      expect(out.lessons.single.dayPart, DayPart.afternoon);
      expect(out.lessons.single.weekPattern, WeekPattern.weekB);
    });
  });

  group('hàm đọc enum theo tên', () {
    test('mọi tên đã lưu đọc ngược về đúng giá trị', () {
      void roundTrip<T extends Enum>(List<T> values) {
        for (final v in values) {
          expect(enumFromName(values, v.name, values.first), v);
          expect(enumFromNameOrNull(values, v.name), v);
        }
      }

      roundTrip(EducationLevel.values);
      roundTrip(DayPart.values);
      roundTrip(WeekCycleMode.values);
      roundTrip(WeekPattern.values);
      roundTrip(ScheduleExceptionKind.values);
      roundTrip(HomeworkState.values);
      roundTrip(ExamKind.values);
      roundTrip(RecurrenceMode.values);
    });

    test('tên không có thì enumFromNameOrNull trả null', () {
      expect(enumFromNameOrNull(DayPart.values, 'night'), isNull);
      expect(enumFromNameOrNull(DayPart.values, 1), isNull);
      expect(enumFromNameOrNull(DayPart.values, null), isNull);
      // Phân biệt hoa thường: "Morning" không phải "morning".
      expect(enumFromNameOrNull(DayPart.values, 'Morning'), isNull);
    });
  });
}

/// Giải phần thân của mã chia sẻ.
String _decodeBody(String code) {
  final raw = code.substring(ShareCodec.prefix.length);
  final pad = (4 - raw.length % 4) % 4;
  return utf8.decode(base64Url.decode(raw + '=' * pad));
}

/// Dựng mã chia sẻ từ thân tự viết, kèm tổng kiểm FNV-1a như ShareCodec.
String _build(String body) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(body)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final payload = '$body|C=${hash.toRadixString(36)}';
  return ShareCodec.prefix + base64Url.encode(utf8.encode(payload));
}
