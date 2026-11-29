import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/logic/share_codec.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/models/subject.dart';

StudentProfile _profile({
  List<Subject>? subjects,
  List<Lesson>? lessons,
  String name = 'Hoàng Thu Hương',
  String? school = 'THPT Triệu Quang Phục',
}) => StudentProfile(
  id: 'p1',
  displayName: name,
  level: EducationLevel.highSchool,
  grade: 10,
  className: '10I',
  schoolName: school,
  subjects: subjects ??
      [
        const Subject(id: 's1', name: 'Toán', colorValue: 0xFF0088FF, shortName: 'Toán'),
        const Subject(id: 's2', name: 'Ngữ văn', colorValue: 0xFFFF383C),
      ],
  lessons: lessons ??
      [
        const Lesson(
          id: 'l1',
          subjectId: 's1',
          weekday: 1,
          dayPart: DayPart.morning,
          periodIndex: 1,
        ),
        const Lesson(
          id: 'l2',
          subjectId: 's2',
          weekday: 2,
          dayPart: DayPart.afternoon,
          periodIndex: 3,
        ),
      ],
  periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
);

void main() {
  group('mã hóa và giải mã', () {
    test('đi một vòng vẫn giữ đủ môn, tiết và khung giờ', () {
      final p = _profile();
      final code = ShareCodec.encode(p);
      final out = ShareCodec.decode(code);

      expect(out, isNotNull);
      expect(out!.subjects.map((s) => s.name).toList(), ['Toán', 'Ngữ văn']);
      expect(out.lessons.length, 2);
      expect(out.periods.length, p.periods.length);

      final first = out.lessons.first;
      expect(first.weekday, 1);
      expect(first.dayPart, DayPart.morning);
      expect(first.periodIndex, 1);
      // Tiết phải trỏ về đúng môn sau khi đổi mã.
      expect(
        out.subjects.firstWhere((s) => s.id == first.subjectId).name,
        'Toán',
      );
    });

    test('giữ tên viết tắt và màu môn', () {
      final out = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final math = out.subjects.firstWhere((s) => s.name == 'Toán');
      expect(math.shortName, 'Toán');
      expect(math.colorValue, 0xFF0088FF);
    });

    test('giữ mẫu tuần A/B', () {
      final p = _profile(
        lessons: [
          const Lesson(
            id: 'l1',
            subjectId: 's1',
            weekday: 1,
            dayPart: DayPart.morning,
            periodIndex: 1,
            weekPattern: WeekPattern.weekB,
          ),
        ],
      );
      final out = ShareCodec.decode(ShareCodec.encode(p))!;
      expect(out.lessons.first.weekPattern, WeekPattern.weekB);
    });

    test('chuỗi bắt đầu bằng tiền tố nhận dạng', () {
      expect(ShareCodec.encode(_profile()), startsWith(ShareCodec.prefix));
    });

    test('tên môn có dấu phân cách vẫn đúng sau khi giải mã', () {
      // Tên môn chứa ~ ; | là trường hợp dễ làm hỏng định dạng gọn.
      final p = _profile(
        subjects: [
          const Subject(
            id: 's1',
            name: 'Toán ~ Hình; Đại | Nâng cao',
            colorValue: 0xFF0088FF,
          ),
        ],
        lessons: [
          const Lesson(
            id: 'l1',
            subjectId: 's1',
            weekday: 1,
            dayPart: DayPart.morning,
            periodIndex: 1,
          ),
        ],
      );
      final out = ShareCodec.decode(ShareCodec.encode(p))!;
      expect(out.subjects.first.name, 'Toán ~ Hình; Đại | Nâng cao');
    });

    test('dấu tiếng Việt không bị mất', () {
      final p = _profile(
        subjects: [
          const Subject(id: 's1', name: 'Giáo dục thể chất', colorValue: 1),
        ],
        lessons: [
          const Lesson(
            id: 'l1',
            subjectId: 's1',
            weekday: 3,
            dayPart: DayPart.morning,
            periodIndex: 2,
          ),
        ],
      );
      final out = ShareCodec.decode(ShareCodec.encode(p))!;
      expect(out.subjects.first.name, 'Giáo dục thể chất');
    });

    test('chỉ mã hóa môn thật sự có trong thời khóa biểu', () {
      final p = _profile(
        subjects: [
          const Subject(id: 's1', name: 'Toán', colorValue: 1),
          const Subject(id: 's2', name: 'Môn không dùng', colorValue: 2),
        ],
        lessons: [
          const Lesson(
            id: 'l1',
            subjectId: 's1',
            weekday: 1,
            dayPart: DayPart.morning,
            periodIndex: 1,
          ),
        ],
      );
      final out = ShareCodec.decode(ShareCodec.encode(p))!;
      expect(out.subjects.length, 1);
      expect(out.subjects.first.name, 'Toán');
    });
  });

  group('riêng tư: không mang dữ liệu cá nhân (BRD 7.7, 7.8)', () {
    test('chuỗi chia sẻ không chứa tên học sinh, lớp hay trường', () {
      final code = ShareCodec.encode(_profile());
      // Giải mã ra cũng không có chỗ nào để chứa các trường này.
      final out = ShareCodec.decode(code)!;
      expect(out.subjects.any((s) => s.name.contains('Hương')), isFalse);

      // Kiểm tra cả phần dữ liệu đã giải base64.
      // Kiểm tra cả phần thân đã giải mã, không chỉ phần đọc ra được.
      final decodedBody = _body(code);
      expect(decodedBody.contains('Hoàng Thu Hương'), isFalse);
      expect(decodedBody.contains('Triệu Quang Phục'), isFalse);
      expect(decodedBody.contains('10I'), isFalse);
    });

    test('ghi chú riêng của tiết không được chia sẻ', () {
      final p = _profile(
        lessons: [
          const Lesson(
            id: 'l1',
            subjectId: 's1',
            weekday: 1,
            dayPart: DayPart.morning,
            periodIndex: 1,
            note: 'Nhớ xin cô cho nghỉ',
            teacher: 'Cô Lan',
          ),
        ],
      );
      final body = _body(ShareCodec.encode(p));
      expect(body.contains('Nhớ xin cô'), isFalse);
      expect(body.contains('Cô Lan'), isFalse);
    });
  });

  group('kiểm tra dữ liệu hỏng (BRD 8.3, BR-11)', () {
    test('chuỗi rác trả null chứ không ném lỗi', () {
      expect(ShareCodec.decode(''), isNull);
      expect(ShareCodec.decode('xin chào'), isNull);
      expect(ShareCodec.decode('IHUOU1:khong-phai-base64!!!'), isNull);
      expect(ShareCodec.decode('{"json":true}'), isNull);
    });

    test('thiếu tiền tố thì không nhận', () {
      final code = ShareCodec.encode(_profile());
      expect(ShareCodec.decode(code.substring(ShareCodec.prefix.length)), isNull);
    });

    test('chuỗi bị cắt mất một đoạn thì tổng kiểm không khớp', () {
      final code = ShareCodec.encode(_profile());
      // Mô phỏng chép thiếu: bỏ vài ký tự giữa chuỗi.
      final broken = code.substring(0, code.length - 12);
      expect(ShareCodec.decode(broken), isNull);
    });

    test('bỏ qua khoảng trắng và xuống dòng khi dán', () {
      // Chuỗi gửi qua tin nhắn hay bị chèn dấu cách hoặc xuống dòng.
      final code = ShareCodec.encode(_profile());
      final mid = code.length ~/ 2;
      final messy = '  ${code.substring(0, mid)}\n ${code.substring(mid)}  \n';
      final out = ShareCodec.decode(messy);
      expect(out, isNotNull);
      expect(out!.lessons.length, 2);
    });

    test('thời khóa biểu rỗng thì không đọc được', () {
      final p = _profile(subjects: const [], lessons: const []);
      expect(ShareCodec.decode(ShareCodec.encode(p)), isNull);
    });
  });

  group('giới hạn mã QR (BR-11: không cắt bớt dữ liệu)', () {
    test('thời khóa biểu thường vừa trong một mã QR', () {
      final code = ShareCodec.encode(SampleData.profile());
      expect(code.length, lessThan(ShareCodec.qrSafeLimit));
    });

    test('thời khóa biểu rất dài thì vượt giới hạn QR', () {
      // 7 ngày x 10 tiết x tên môn dài: phải báo vượt để chuyển sang file.
      final subjects = [
        for (var i = 0; i < 20; i++)
          Subject(
            id: 's$i',
            name: 'Môn học có tên rất dài số $i để thử giới hạn',
            colorValue: 0xFF000000 + i,
          ),
      ];
      final lessons = <Lesson>[];
      for (var d = 1; d <= 7; d++) {
        for (var p = 1; p <= 10; p++) {
          lessons.add(
            Lesson(
              id: 'l$d-$p',
              subjectId: 's${(d * p) % 20}',
              weekday: d,
              dayPart: DayPart.morning,
              periodIndex: p,
            ),
          );
        }
      }
      final code = ShareCodec.encode(
        _profile(subjects: subjects, lessons: lessons),
      );
      expect(code.length, greaterThan(ShareCodec.qrSafeLimit));
      // Dù dài, vẫn phải giải mã lại được đầy đủ: không cắt bớt.
      final out = ShareCodec.decode(code)!;
      expect(out.lessons.length, 70);
    });
  });

  group('nhập vào hồ sơ', () {
    test('cách thêm giữ nguyên tiết đang có', () {
      final target = _profile(
        subjects: [const Subject(id: 'own', name: 'Toán', colorValue: 1)],
        lessons: [
          const Lesson(
            id: 'own-l',
            subjectId: 'own',
            weekday: 1,
            dayPart: DayPart.morning,
            periodIndex: 1,
          ),
        ],
      );
      final shared = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final merged = shared.applyTo(target, ImportMode.merge);

      // Tiết cũ ở thứ Hai tiết 1 vẫn còn.
      expect(merged.lessons.any((l) => l.id == 'own-l'), isTrue);
      // Tiết mới ở chỗ khác được thêm vào.
      expect(merged.lessons.length, greaterThan(1));
    });

    test('cách thêm không tạo môn trùng tên', () {
      final target = _profile(
        subjects: [const Subject(id: 'own', name: 'Toán', colorValue: 1)],
        lessons: const [],
      );
      final shared = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final merged = shared.applyTo(target, ImportMode.merge);
      // "Toán" đã có nên chỉ thêm "Ngữ văn".
      expect(merged.subjects.where((s) => s.name == 'Toán').length, 1);
      expect(merged.subjects.length, 2);
    });

    test('cách thêm không ghi hai môn vào cùng một tiết', () {
      final target = _profile(
        subjects: [const Subject(id: 'own', name: 'Khác', colorValue: 1)],
        lessons: [
          const Lesson(
            id: 'own-l',
            subjectId: 'own',
            weekday: 1,
            dayPart: DayPart.morning,
            periodIndex: 1,
          ),
        ],
      );
      final shared = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final merged = shared.applyTo(target, ImportMode.merge);
      final slot = merged.lessons.where(
        (l) =>
            l.weekday == 1 &&
            l.dayPart == DayPart.morning &&
            l.periodIndex == 1,
      );
      expect(slot.length, 1);
      expect(slot.first.id, 'own-l');
    });

    test('cách thay thế bỏ hết lịch cũ', () {
      final target = _profile(
        lessons: [
          const Lesson(
            id: 'old',
            subjectId: 's1',
            weekday: 5,
            dayPart: DayPart.morning,
            periodIndex: 4,
          ),
        ],
      );
      final shared = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final out = shared.applyTo(target, ImportMode.replace);
      expect(out.lessons.any((l) => l.id == 'old'), isFalse);
      expect(out.lessons.length, 2);
    });

    test('nhập không chạm tới bài tập, kiểm tra, lịch riêng', () {
      final base = SampleData.profile();
      final shared = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final out = shared.applyTo(base, ImportMode.replace);
      expect(out.homework.length, base.homework.length);
      expect(out.exams.length, base.exams.length);
      expect(out.personalEvents.length, base.personalEvents.length);
      expect(out.supplies.length, base.supplies.length);
      // Tên và trường của hồ sơ đích giữ nguyên.
      expect(out.displayName, base.displayName);
      expect(out.schoolName, base.schoolName);
    });

    test('hồ sơ đích chưa có khung giờ thì lấy khung của người gửi', () {
      final target = StudentProfile(
        id: 'p2',
        displayName: 'Bạn',
        level: EducationLevel.highSchool,
        grade: 10,
        periods: const [],
      );
      final shared = ShareCodec.decode(ShareCodec.encode(_profile()))!;
      final out = shared.applyTo(target, ImportMode.merge);
      expect(out.periods, isNotEmpty);
    });
  });
}

/// Giải phần thân của chuỗi chia sẻ, để kiểm tra nó không chứa dữ liệu cá nhân.
String _body(String code) {
  final raw = code.substring(ShareCodec.prefix.length);
  final pad = (4 - raw.length % 4) % 4;
  return utf8.decode(base64Url.decode(raw + '=' * pad));
}
