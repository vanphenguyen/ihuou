// F-28, F-29, F-30: mã chia sẻ bị sửa tay vẫn có tổng kiểm đúng (FNV ai cũng tự
// tính được), nên ShareCodec không được tin kích thước hay giá trị nào trong mã.
//   F-28: hai tiết cùng ô thì chỉ giữ tiết đầu (nhập "Thay thế" không ghi đôi).
//   F-29: mã của bản iHuou mới hơn thì báo "cần cập nhật app", không báo chép thiếu.
//   F-30: giới hạn độ dài tên, số bản ghi, độ dài mã; màu phải nằm trong 32 bit.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/share_codec.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/profile.dart';

/// Tổng kiểm giống hệt `ShareCodec._checksum` (FNV-1a 32 bit, hệ 36).
String _checksum(String body) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(body)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(36);
}

/// Dựng một mã có tổng kiểm ĐÚNG từ phần thân tự viết, như người sửa tay mã.
String _code(String body, {String prefix = 'IHUOU1:'}) {
  final payload = '$body|C=${_checksum(body)}';
  return prefix + base64Url.encode(utf8.encode(payload));
}

const _okSubjects = 'S=Toán~Toán~ff0088ff;Văn~~ffff383c';

String _body({String s = _okSubjects, String p = '', String l = '1~0~1~0~0'}) =>
    '1|$s|P=$p|L=$l';

void main() {
  group('mã hợp lệ vẫn đọc được', () {
    test('thân tự dựng đọc được, màu giữ nguyên 32 bit', () {
      final out = ShareCodec.decode(_code(_body()));
      expect(out, isNotNull);
      expect(out!.subjects.map((s) => s.name), ['Toán', 'Văn']);
      expect(out.subjects.first.colorValue, 0xFF0088FF);
    });

    test('thiếu trường màu thì dùng màu mặc định, không bỏ mã', () {
      final out = ShareCodec.decode(_code(_body(s: 'S=Toán~Toán')));
      expect(out, isNotNull);
      expect(out!.subjects.single.colorValue, 0xFF00C3D0);
    });
  });

  group('F-28: tiết trùng ô', () {
    const dup = '1~0~1~0~0;1~0~1~1~0;2~0~1~0~0';

    test('chỉ giữ tiết đầu của ô trùng', () {
      final out = ShareCodec.decode(_code(_body(l: dup)))!;
      expect(out.lessons, hasLength(2));
      final monday = out.lessons.firstWhere((l) => l.weekday == 1);
      final subject = out.subjects.firstWhere((s) => s.id == monday.subjectId);
      expect(subject.name, 'Toán', reason: 'tiết đầu tiên được giữ');
    });

    test('tuần A và tuần B cùng ô vẫn là hai tiết khác nhau', () {
      final out = ShareCodec.decode(_code(_body(l: '1~0~1~0~1;1~0~1~1~2')))!;
      expect(out.lessons, hasLength(2));
    });

    test('nhập kiểu "Thay thế" không ghi hai tiết vào một ô', () {
      final shared = ShareCodec.decode(_code(_body(l: dup)))!;
      final target = StudentProfile.create(
        displayName: 'An',
        level: EducationLevel.highSchool,
        grade: 10,
      );
      final out = shared.applyTo(target, ImportMode.replace);
      final slots = out.lessons
          .map((l) => '${l.weekday}#${l.dayPart.index}#${l.periodIndex}')
          .toList();
      expect(slots.toSet().length, slots.length, reason: 'có hai tiết cùng ô');
    });
  });

  group('F-29: mã của bản mới hơn', () {
    test('nhận ra IHUOU2 và các bản sau', () {
      expect(ShareCodec.isFromNewerVersion('IHUOU2:abc'), isTrue);
      expect(ShareCodec.isFromNewerVersion('  IHUOU9:abc\n'), isTrue);
      expect(ShareCodec.isFromNewerVersion('IHUOU12:abc'), isTrue);
    });

    test('mã bản hiện tại, mã lạ và chuỗi rỗng không phải bản mới hơn', () {
      expect(ShareCodec.isFromNewerVersion('IHUOU1:abc'), isFalse);
      expect(ShareCodec.isFromNewerVersion('IHUOU0:abc'), isFalse);
      expect(ShareCodec.isFromNewerVersion('hello'), isFalse);
      expect(ShareCodec.isFromNewerVersion(''), isFalse);
      expect(ShareCodec.isFromNewerVersion('IHUOU:abc'), isFalse);
      expect(ShareCodec.isFromNewerVersion('XIHUOU2:abc'), isFalse);
    });

    test('decode vẫn trả null cho mã bản mới hơn, không đoán nội dung', () {
      expect(ShareCodec.decode(_code(_body(), prefix: 'IHUOU2:')), isNull);
    });
  });

  group('F-30: giới hạn khi đọc mã', () {
    test('tên môn quá dài thì bỏ cả mã, không cắt tên', () {
      final long = 'A' * (ShareCodec.maxNameLength + 1);
      expect(ShareCodec.decode(_code(_body(s: 'S=$long~~ff0088ff'))), isNull);
      final edge = 'A' * ShareCodec.maxNameLength;
      expect(ShareCodec.decode(_code(_body(s: 'S=$edge~~ff0088ff'))), isNotNull);
    });

    test('tên viết tắt quá dài thì bỏ cả mã', () {
      final long = 'B' * (ShareCodec.maxShortNameLength + 1);
      expect(ShareCodec.decode(_code(_body(s: 'S=Toán~$long~ff0088ff'))), isNull);
    });

    test('tên giáo viên quá dài thì bỏ cả mã', () {
      final long = 'T' * (ShareCodec.maxNameLength + 1);
      expect(ShareCodec.decode(_code('${_body(l: '1~0~1~0~0~0')}|T=$long')), isNull);
    });

    test('quá nhiều môn hoặc quá nhiều tiết thì bỏ cả mã', () {
      final subjects = [
        for (var i = 0; i <= ShareCodec.maxSubjects; i++) 'M$i~~ff0088ff',
      ].join(';');
      expect(ShareCodec.decode(_code(_body(s: 'S=$subjects'))), isNull);

      final lessons = [
        for (var i = 0; i <= ShareCodec.maxLessons; i++) '1~0~${i % 30 + 1}~0~0',
      ].join(';');
      expect(ShareCodec.decode(_code(_body(l: lessons))), isNull);
    });

    test('màu quá 32 bit hoặc không phải số hex thì bỏ cả mã', () {
      expect(ShareCodec.decode(_code(_body(s: 'S=Toán~~1ffffffff'))), isNull);
      expect(ShareCodec.decode(_code(_body(s: 'S=Toán~~xyz'))), isNull);
      expect(ShareCodec.decode(_code(_body(s: 'S=Toán~~ffffffff'))), isNotNull);
    });

    test('chuỗi mã dài hơn giới hạn thì không đọc, không treo', () {
      final huge = 'IHUOU1:${'A' * (ShareCodec.maxCodeLength + 1)}';
      expect(ShareCodec.decode(huge), isNull);
      expect(ShareCodec.isFromNewerVersion('IHUOU2:${'A' * ShareCodec.maxCodeLength}'),
          isFalse);
    });
  });
}
