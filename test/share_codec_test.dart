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
import 'package:ihuou/models/tasks.dart';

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

  group('riêng tư: payload không chứa trường cá nhân nào (khóa cứng)', () {
    // Mỗi trường cá nhân mang một dấu hiệu riêng, để tìm thấy là biết rò ở đâu.
    const secrets = <String, String>{
      'tên hồ sơ': 'TEN_HOC_SINH_BI_MAT',
      'lớp': 'LOP_BI_MAT',
      'trường': 'TRUONG_BI_MAT',
      'giáo viên của môn': 'GV_MON_BI_MAT',
      'phòng của môn': 'PHONG_MON_BI_MAT',
      'ghi chú của môn': 'GHI_CHU_MON_BI_MAT',
      'giáo viên của tiết': 'GV_TIET_BI_MAT',
      'phòng của tiết': 'PHONG_TIET_BI_MAT',
      'ghi chú của tiết': 'GHI_CHU_TIET_BI_MAT',
      'tên bài tập': 'BAI_TAP_BI_MAT',
      'chi tiết bài tập': 'CHI_TIET_BT_BI_MAT',
      'phòng thi': 'PHONG_THI_BI_MAT',
      'nội dung ôn': 'NOI_DUNG_ON_BI_MAT',
      'tên lịch riêng': 'LICH_RIENG_BI_MAT',
      'nơi của lịch riêng': 'NOI_RIENG_BI_MAT',
      'ghi chú lịch riêng': 'GHI_CHU_RIENG_BI_MAT',
      'đồ dùng': 'DO_DUNG_BI_MAT',
      'ghi chú đồ dùng': 'GHI_CHU_DO_DUNG_BI_MAT',
      'ghi chú ngoại lệ': 'GHI_CHU_NGOAI_LE_BI_MAT',
      'mã hồ sơ': 'p-secret-id',
      'mã tiết': 'l-secret',
      'mã bài tập': 'h-secret',
      'mã kiểm tra': 'e-secret',
      'mã đồ dùng': 'sup-secret',
      'mã ngoại lệ': 'x-secret',
    };

    StudentProfile rich() => StudentProfile(
      id: 'p-secret-id',
      displayName: 'TEN_HOC_SINH_BI_MAT',
      level: EducationLevel.highSchool,
      grade: 10,
      className: 'LOP_BI_MAT',
      schoolName: 'TRUONG_BI_MAT',
      subjects: [
        const Subject(
          id: 's1',
          name: 'Toán',
          colorValue: 0xFF0088FF,
          shortName: 'T',
          teacher: 'GV_MON_BI_MAT',
          room: 'PHONG_MON_BI_MAT',
          note: 'GHI_CHU_MON_BI_MAT',
        ),
      ],
      lessons: [
        const Lesson(
          id: 'l-secret',
          subjectId: 's1',
          weekday: 1,
          dayPart: DayPart.morning,
          periodIndex: 1,
          teacher: 'GV_TIET_BI_MAT',
          room: 'PHONG_TIET_BI_MAT',
          note: 'GHI_CHU_TIET_BI_MAT',
        ),
      ],
      homework: [
        Homework(
          id: 'h-secret',
          subjectId: 's1',
          title: 'BAI_TAP_BI_MAT',
          due: const DateKey(2026, 12, 1),
          detail: 'CHI_TIET_BT_BI_MAT',
        ),
      ],
      exams: [
        Exam(
          id: 'e-secret',
          subjectId: 's1',
          date: const DateKey(2026, 12, 5),
          kind: ExamKind.quiz,
          room: 'PHONG_THI_BI_MAT',
          scope: 'NOI_DUNG_ON_BI_MAT',
        ),
      ],
      personalEvents: [
        PersonalEvent.weekly(
          title: 'LICH_RIENG_BI_MAT',
          weekday: 3,
          start: MinuteOfDay.of(18, 0),
          end: MinuteOfDay.of(19, 0),
          place: 'NOI_RIENG_BI_MAT',
          note: 'GHI_CHU_RIENG_BI_MAT',
        ),
      ],
      supplies: [
        const SupplyItem(
          id: 'sup-secret',
          name: 'DO_DUNG_BI_MAT',
          note: 'GHI_CHU_DO_DUNG_BI_MAT',
        ),
      ],
      exceptions: [
        ScheduleException(
          id: 'x-secret',
          kind: ScheduleExceptionKind.dayOff,
          date: const DateKey(2026, 12, 2),
          note: 'GHI_CHU_NGOAI_LE_BI_MAT',
        ),
      ],
      periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
    );

    test('không trường cá nhân nào xuất hiện trong thân payload', () {
      final code = ShareCodec.encode(rich());
      final body = _body(code);
      secrets.forEach((what, marker) {
        expect(body.contains(marker), isFalse, reason: 'rò $what: $marker');
        expect(code.contains(marker), isFalse, reason: 'rò $what trong mã');
      });
    });

    test('đọc lại ra không có giáo viên, phòng, ghi chú ở môn và tiết', () {
      final out = ShareCodec.decode(ShareCodec.encode(rich()))!;
      for (final s in out.subjects) {
        expect(s.teacher, isNull);
        expect(s.room, isNull);
        expect(s.note, isNull);
      }
      for (final l in out.lessons) {
        expect(l.teacher, isNull);
        expect(l.room, isNull);
        expect(l.note, isNull);
      }
      // Phần được phép chia sẻ vẫn còn.
      expect(out.subjects.single.name, 'Toán');
      expect(out.subjects.single.shortName, 'T');
    });

    test('chỉ có đúng các khối đã chốt: S, P, L, C và số phiên bản', () {
      // Thêm một khối mới vào payload sẽ làm test này đỏ: phải cân nhắc lại
      // luật riêng tư (CLAUDE.md) trước khi sửa danh sách dưới đây.
      const allowedSections = {'version', 'S', 'P', 'L', 'C'};
      for (final profile in [rich(), _profile()]) {
        final keys = _sections(ShareCodec.encode(profile)).keys.toSet();
        expect(keys, allowedSections);
      }
    });

    test('mỗi bản ghi có đúng số trường đã chốt', () {
      // Môn: tên~viết tắt~màu. Khung giờ: buổi~tiết~đầu~cuối.
      // Tiết: thứ~buổi~tiết~chỉ mục môn~mẫu tuần.
      // Thêm một trường vào bản ghi (ví dụ giáo viên, phòng) làm test đỏ.
      const fieldCount = {'S': 3, 'P': 4, 'L': 5};
      for (final profile in [rich(), _profile(), SampleData.profile()]) {
        final sections = _sections(ShareCodec.encode(profile));
        fieldCount.forEach((key, count) {
          final records = sections[key]!.split(';').where((e) => e.isNotEmpty);
          expect(records, isNotEmpty, reason: 'khối $key trống');
          for (final rec in records) {
            expect(
              rec.split('~').length,
              count,
              reason: 'khối $key, bản ghi "$rec"',
            );
          }
        });
      }
    });

    test('thân payload của một hồ sơ mẫu nhỏ khớp từng ký tự', () {
      // Khóa cứng định dạng: mọi thay đổi payload đều phải làm test này đỏ.
      final sections = _sections(ShareCodec.encode(_profile()));
      expect(sections['version'], '1');
      expect(sections['S'], 'Toán~Toán~ff0088ff;Ngữ văn~~ffff383c');
      expect(
        sections['P'],
        '0~1~420~465;0~2~470~515;0~3~535~580;0~4~585~630;0~5~635~680;'
        '1~1~810~855;1~2~860~905;1~3~920~965;1~4~970~1015',
      );
      expect(sections['L'], '1~0~1~0~0;2~1~3~1~0');
    });

    test('không có khóa nào chứa avatar, photo hay image (ảnh không chia sẻ)',
        () {
      // Hồ sơ sắp có ảnh đại diện: ảnh không bao giờ được vào payload.
      const banned = ['avatar', 'photo', 'image', 'picture', 'portrait'];
      for (final profile in [rich(), _profile(), SampleData.profile()]) {
        final code = ShareCodec.encode(profile);
        for (final key in _sections(code).keys) {
          for (final word in banned) {
            expect(
              key.toLowerCase().contains(word),
              isFalse,
              reason: 'khóa "$key" chứa "$word"',
            );
          }
        }
        // Cả thân payload cũng không nhắc tới các từ này.
        final body = _body(code).toLowerCase();
        for (final word in banned) {
          expect(body.contains(word), isFalse, reason: 'thân chứa "$word"');
        }
      }
    });

    test('mã sinh ra từ hồ sơ mẫu không chứa dữ liệu của hồ sơ', () {
      final p = SampleData.profile();
      final body = _body(ShareCodec.encode(p));
      expect(body.contains(p.displayName), isFalse);
      expect(body.contains(p.schoolName!), isFalse);
      expect(body.contains(p.className!), isFalse);
      for (final h in p.homework) {
        expect(body.contains(h.title), isFalse, reason: 'rò bài tập ${h.title}');
      }
      for (final e in p.personalEvents) {
        expect(body.contains(e.title), isFalse, reason: 'rò lịch ${e.title}');
      }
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
    test('thời khóa biểu ngắn vừa trong một mã QR', () {
      final code = ShareCodec.encode(_profile());
      expect(code.length, lessThan(ShareCodec.qrSafeLimit));
    });

    test('thời khóa biểu thật của lớp 10 vượt mức QR dễ quét nhưng không bị cắt', () {
      // Bản thật có 15 môn và 28 tiết nên dài khoảng 1260 ký tự, hơn mức 1200.
      // Khi bật lại QR, màn Chia sẻ phải đưa người dùng sang mã chữ hoặc file,
      // không được cắt bớt dữ liệu (BRD BR-10, BR-11). QR đang tắt ở bản 1.
      final profile = SampleData.profile();
      final code = ShareCodec.encode(profile);
      expect(code.length, lessThan(2950), reason: 'quá cả mức QR tối đa');
      final out = ShareCodec.decode(code)!;
      expect(out.lessons.length, profile.lessons.length);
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

  group('giải mã: giá trị sai thì bỏ bản ghi, không đổi thành giá trị khác', () {
    // Thân hợp lệ tối thiểu: một môn và một tiết thứ Hai sáng tiết 1.
    const subject = 'S=Toán~~ff0088ff';
    const goodLesson = '1~0~1~0~0';
    const goodSlot = '0~1~420~465';

    SharedTimetable decodeBody(String s, String p, String l) =>
        ShareCodec.decode(_code('1|$s|P=$p|L=$l'))!;

    test('tiết có số tiết 1 và 30 được nhận, 0 và 31 bị bỏ', () {
      final out = decodeBody(
        subject,
        goodSlot,
        '1~0~1~0~0;2~0~30~0~0;3~0~31~0~0;4~0~0~0~0;5~0~-1~0~0',
      );
      expect(out.lessons.map((l) => l.weekday).toList(), [1, 2]);
      expect(out.lessons.map((l) => l.periodIndex).toList(), [1, 30]);
    });

    test('tiết có thứ ngoài 1..7 bị bỏ', () {
      final out = decodeBody(
        subject,
        goodSlot,
        '0~0~1~0~0;8~0~1~0~0;99~0~1~0~0;7~0~2~0~0',
      );
      expect(out.lessons.length, 1);
      expect(out.lessons.single.weekday, 7);
    });

    test('mẫu tuần sai giá trị thì bỏ tiết, không thành "mọi tuần"', () {
      final out = decodeBody(
        subject,
        goodSlot,
        '1~0~1~0~9;1~0~2~0~-1;1~0~3~0~abc;1~0~4~0~;1~0~5~0~2;1~0~6~0~1',
      );
      // Chỉ còn tiết có mẫu 2 (weekB) và 1 (weekA).
      expect(out.lessons.map((l) => l.periodIndex).toList(), [5, 6]);
      expect(out.lessons.map((l) => l.weekPattern).toList(), [
        WeekPattern.weekB,
        WeekPattern.weekA,
      ]);
    });

    test('thiếu hẳn trường mẫu tuần (mã cũ) thì là mọi tuần', () {
      final out = decodeBody(subject, goodSlot, '1~0~1~0');
      expect(out.lessons.single.weekPattern, WeekPattern.every);
    });

    test('buổi của tiết ngoài 0..2 hoặc không phải số thì bỏ tiết', () {
      final out = decodeBody(
        subject,
        goodSlot,
        '1~3~1~0~0;1~-1~2~0~0;1~x~3~0~0;1~2~4~0~0',
      );
      expect(out.lessons.length, 1);
      expect(out.lessons.single.dayPart, DayPart.evening);
      expect(out.lessons.single.periodIndex, 4);
    });

    test('môn tham chiếu không tồn tại thì bỏ tiết', () {
      final out = decodeBody(subject, goodSlot, '1~0~1~1~0;1~0~2~-1~0;1~0~3~0~0');
      expect(out.lessons.map((l) => l.periodIndex).toList(), [3]);
    });

    test('khung giờ: tiết 1..30 được nhận, 0 và 31 bị bỏ', () {
      final out = decodeBody(
        subject,
        '0~1~420~465;0~30~500~545;0~31~600~645;0~0~700~745',
        goodLesson,
      );
      expect(out.periods.map((p) => p.index).toList(), [1, 30]);
    });

    test('khung giờ: giờ ngoài 0..1439 thì bỏ, không kẹp', () {
      final out = decodeBody(
        subject,
        '0~1~0~60;0~2~1380~1439;0~3~-1~60;0~4~60~1440;0~5~1500~1600',
        goodLesson,
      );
      expect(out.periods.map((p) => p.index).toList(), [1, 2]);
      expect(out.periods.first.start.minutes, 0);
      expect(out.periods.last.end.minutes, 1439);
    });

    test('khung giờ: bắt đầu không trước kết thúc thì bỏ', () {
      final out = decodeBody(
        subject,
        '0~1~480~480;0~2~500~490;0~3~480~481',
        goodLesson,
      );
      expect(out.periods.map((p) => p.index).toList(), [3]);
    });

    test('khung giờ: buổi sai hoặc không phải số thì bỏ', () {
      final out = decodeBody(
        subject,
        '3~1~420~465;-1~2~420~465;x~3~420~465;1~4~420~465',
        goodLesson,
      );
      expect(out.periods.length, 1);
      expect(out.periods.single.dayPart, DayPart.afternoon);
      expect(out.periods.single.index, 4);
    });

    test('cùng giới hạn với PeriodSlot.fromJson và Lesson.fromJson', () {
      // Mã chia sẻ không được rộng hơn file sao lưu: mỗi giá trị bị file sao lưu
      // từ chối thì mã chia sẻ cũng từ chối.
      for (final period in [0, 1, 30, 31]) {
        final viaJson = Lesson.fromJson({
          'subject': 's',
          'weekday': 1,
          'part': 'morning',
          'period': period,
        });
        // Thêm một tiết tốt cố định (thứ Ba) để mã luôn đọc được, kể cả khi
        // tiết đang thử bị bỏ. Đếm riêng tiết thứ Hai đang thử.
        final viaCode = decodeBody(
          subject,
          goodSlot,
          '1~0~$period~0~0;2~0~1~0~0',
        );
        expect(
          viaCode.lessons.where((l) => l.weekday == 1).length,
          viaJson == null ? 0 : 1,
          reason: 'tiết số $period',
        );
      }
      for (final (start, end) in [(0, 1), (1438, 1439), (-1, 5), (5, 1440), (9, 9)]) {
        final viaJson = PeriodSlot.fromJson({
          'index': 1,
          'part': 'morning',
          'start': start,
          'end': end,
        });
        final viaCode = decodeBody(subject, '0~1~$start~$end', goodLesson);
        expect(
          viaCode.periods.length,
          viaJson == null ? 0 : 1,
          reason: 'giờ $start-$end',
        );
      }
    });

    test('bản ghi hỏng không làm mất các bản ghi tốt', () {
      final out = decodeBody(
        subject,
        '0~1~420~465;0~99~420~465;0~2~480~525',
        '1~0~1~0~0;1~0~99~0~0;99~0~1~0~0;2~0~2~0~7;3~0~3~0~1',
      );
      expect(out.periods.map((p) => p.index).toList(), [1, 2]);
      expect(out.lessons.map((l) => l.weekday).toList(), [1, 3]);
    });

    test('mọi tiết đều hỏng thì không đọc được', () {
      expect(
        ShareCodec.decode(_code('1|$subject|P=$goodSlot|L=1~0~31~0~0')),
        isNull,
      );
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

/// Dựng một mã chia sẻ từ phần thân tự viết, kèm tổng kiểm FNV-1a đúng như
/// `ShareCodec` tính. Dùng để đưa dữ liệu sai vào `decode`, thứ mà `encode`
/// không bao giờ tạo ra.
String _code(String body) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(body)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  final payload = '$body|C=${hash.toRadixString(36)}';
  return ShareCodec.prefix + base64Url.encode(utf8.encode(payload));
}

/// Tách thân của mã chia sẻ thành các phần `S`, `P`, `L`, `C`. Trả về thêm
/// phiên bản ở khóa `version`.
Map<String, String> _sections(String code) {
  final parts = _body(code).split('|');
  final out = <String, String>{'version': parts.first};
  for (final part in parts.skip(1)) {
    final eq = part.indexOf('=');
    out[part.substring(0, eq)] = part.substring(eq + 1);
  }
  return out;
}

/// Giải phần thân của chuỗi chia sẻ, để kiểm tra nó không chứa dữ liệu cá nhân.
String _body(String code) {
  final raw = code.substring(ShareCodec.prefix.length);
  final pad = (4 - raw.length % 4) % 4;
  return utf8.decode(base64Url.decode(raw + '=' * pad));
}
