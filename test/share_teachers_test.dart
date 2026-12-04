// BR-23: chia sẻ có thể kèm tên giáo viên (mặc định tắt). BR-22: mã chỉ mang đợt
// thời khóa biểu đang có hiệu lực, và nhập mã chỉ đụng tới đợt đó.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/logic/share_codec.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/subject.dart';

const _today = DateKey(2026, 11, 23);
const _nov9 = DateKey(2026, 11, 9);

/// Nội dung đã giải mã base64 của mã chia sẻ, để xem bên trong có gì.
String _plain(String code) {
  final text = code.substring(ShareCodec.prefix.length);
  final pad = (4 - text.length % 4) % 4;
  return utf8.decode(base64Url.decode(text + '=' * pad));
}

/// Bản sao của tổng kiểm trong ShareCodec, để dựng mã bị sửa tay cho test.
String _checksum(String body) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(body)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(36);
}

String _rebuild(String body) =>
    ShareCodec.prefix +
    base64Url.encode(utf8.encode('$body|C=${_checksum(body)}'));

/// Sửa trường thứ 6 của tiết đầu tiên rồi dựng lại mã với tổng kiểm đúng.
String _withSixthField(String code, String value) {
  final parts = _plain(code).split('|')..removeWhere((p) => p.startsWith('C='));
  final i = parts.indexWhere((p) => p.startsWith('L='));
  final records = parts[i].substring(2).split(';');
  final fields = records.first.split('~');
  fields[5] = value;
  records[0] = fields.join('~');
  parts[i] = 'L=${records.join(';')}';
  return _rebuild(parts.join('|'));
}

Lesson _l(
  String id,
  String subject,
  int weekday,
  int period, {
  String? teacher,
  DateKey? from,
}) => Lesson(
  id: id,
  subjectId: subject,
  weekday: weekday,
  dayPart: DayPart.morning,
  periodIndex: period,
  teacher: teacher,
  effectiveFrom: from,
);

StudentProfile _p(List<Lesson> lessons, {List<Subject>? subjects}) =>
    StudentProfile(
      id: 'p',
      displayName: 'Em',
      level: EducationLevel.highSchool,
      grade: 10,
      subjects:
          subjects ??
          const [
            Subject(id: 'math', name: 'Toán', colorValue: 1),
            Subject(id: 'lit', name: 'Ngữ văn', colorValue: 2),
          ],
      lessons: lessons,
      periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
    );

Lesson _find(SharedTimetable t, int weekday, int period) => t.lessons
    .firstWhere((l) => l.weekday == weekday && l.periodIndex == period);

String _subjectOf(SharedTimetable t, Lesson l) =>
    t.subjects.firstWhere((s) => s.id == l.subjectId).name;

void main() {
  final sample = SampleData.profile(today: _today);

  group('kèm tên giáo viên (BR-23)', () {
    test('mặc định không kèm: mã không chứa tên giáo viên nào', () {
      final plain = _plain(ShareCodec.encode(sample, today: _today));
      for (final name in ['P.Anh', 'N.Dung', 'K.Anh', 'T.Hương', 'D.Hiếu']) {
        expect(plain.contains(name), isFalse, reason: 'lộ "$name"');
      }
      expect(plain.contains('|T='), isFalse);
      final out = ShareCodec.decode(ShareCodec.encode(sample, today: _today))!;
      expect(out.lessons.every((l) => l.teacher == null), isTrue);
      expect(out.hasTeachers, isFalse);
    });

    test('bật kèm: mỗi tiết nhận lại đúng giáo viên của tiết đó', () {
      final out = ShareCodec.decode(
        ShareCodec.encode(sample, includeTeachers: true, today: _today),
      )!;
      expect(out.hasTeachers, isTrue);
      // Thứ Hai tiết 4 là Toán của P.Anh, thứ Tư tiết 4 là Toán của Điền:
      // cùng một môn nhưng hai giáo viên khác nhau.
      final mon4 = _find(out, 1, 4);
      final wed4 = _find(out, 3, 4);
      expect(_subjectOf(out, mon4), 'Toán');
      expect(mon4.teacher, 'P.Anh');
      expect(_subjectOf(out, wed4), 'Toán');
      expect(wed4.teacher, 'Điền');
    });

    test('bật nhưng chẳng tiết nào có giáo viên: mã giống hệt mã tắt', () {
      final bare = _p([_l('a', 'math', 1, 1), _l('b', 'lit', 2, 1)]);
      expect(
        ShareCodec.encode(bare, includeTeachers: true, today: _today),
        ShareCodec.encode(bare, today: _today),
      );
    });

    test('năm cột đầu của mỗi tiết giữ nguyên, bản cũ vẫn đọc được', () {
      List<List<String>> columns(String code) {
        final l = _plain(code).split('|').firstWhere((p) => p.startsWith('L='));
        return [
          for (final rec in l.substring(2).split(';'))
            rec.split('~').take(5).toList(),
        ];
      }

      final off = ShareCodec.encode(sample, today: _today);
      final on = ShareCodec.encode(sample, includeTeachers: true, today: _today);
      expect(columns(on), columns(off));
      String section(String code, String key) =>
          _plain(code).split('|').firstWhere((p) => p.startsWith('$key='));
      expect(section(on, 'S'), section(off, 'S'));
      expect(section(on, 'P'), section(off, 'P'));
    });

    test('tiết không ghi giáo viên thì lấy giáo viên mặc định của môn', () {
      final p = _p(
        [_l('a', 'math', 1, 1)],
        subjects: const [
          Subject(id: 'math', name: 'Toán', colorValue: 1, teacher: 'Cô Lan'),
        ],
      );
      final out = ShareCodec.decode(
        ShareCodec.encode(p, includeTeachers: true, today: _today),
      )!;
      expect(_find(out, 1, 1).teacher, 'Cô Lan');
    });

    test('tên có dấu phân cách vẫn đọc lại đúng', () {
      const odd = r'A~B;C|D\E';
      final p = _p([_l('a', 'math', 1, 1, teacher: odd)]);
      final out = ShareCodec.decode(
        ShareCodec.encode(p, includeTeachers: true, today: _today),
      )!;
      expect(_find(out, 1, 1).teacher, odd);
    });

    test('chỉ số giáo viên hỏng thì giữ tiết, chỉ bỏ tên', () {
      final code = ShareCodec.encode(sample, includeTeachers: true, today: _today);
      final good = ShareCodec.decode(code)!;
      for (final bad in ['99', '-1', 'x']) {
        final out = ShareCodec.decode(_withSixthField(code, bad))!;
        expect(out.lessons.length, good.lessons.length, reason: 'bad=$bad');
        expect(out.lessons.first.teacher, isNull, reason: 'bad=$bad');
        expect(
          out.lessons.skip(1).where((l) => l.teacher != null).length,
          good.lessons.skip(1).where((l) => l.teacher != null).length,
          reason: 'các tiết khác phải còn giáo viên (bad=$bad)',
        );
      }
    });
  });

  group('mã chỉ mang đợt đang có hiệu lực (BR-22)', () {
    final p = _p([
      _l('a', 'math', 1, 1),
      _l('b', 'lit', 1, 1, from: _nov9),
    ]);

    test('trước ngày đổi mã mang đợt cũ, từ ngày đổi mang đợt mới', () {
      final before = ShareCodec.decode(
        ShareCodec.encode(p, today: const DateKey(2026, 11, 8)),
      )!;
      final after = ShareCodec.decode(ShareCodec.encode(p, today: _nov9))!;
      expect(before.lessons, hasLength(1));
      expect(_subjectOf(before, before.lessons.single), 'Toán');
      expect(after.lessons, hasLength(1));
      expect(_subjectOf(after, after.lessons.single), 'Ngữ văn');
    });
  });
}
