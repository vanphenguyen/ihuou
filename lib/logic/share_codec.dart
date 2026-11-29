import 'dart:convert';

import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/ids.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../models/profile.dart';
import '../models/subject.dart';

/// Mã hóa thời khóa biểu để chia sẻ ngoại tuyến (BR-11).
///
/// RIÊNG TƯ: bản chia sẻ **chỉ** gồm môn học, khung giờ và các tiết. Không mang
/// tên học sinh, tên trường, tên lớp, ghi chú riêng, bài tập, điểm hay lịch cá
/// nhân (BRD quy tắc 7.7, 7.8).
///
/// Dùng định dạng gọn tự viết thay cho JSON, vì mã QR chứa được rất ít dữ
/// liệu. Một thời khóa biểu thường ngắn hơn JSON khoảng ba lần.
///
/// Cấu trúc sau khi giải mã base64:
/// ```
/// 1|S=tên~viết tắt~màu;...|P=buổi~tiết~đầu~cuối;...|L=thứ~buổi~tiết~mônsố~mẫu;...|C=tổngkiểm
/// ```
/// Số `1` đầu là phiên bản định dạng. `C` là tổng kiểm để phát hiện chuỗi bị
/// thiếu khi chép (BR-11: phải kiểm tra tính toàn vẹn).
abstract final class ShareCodec {
  /// Tiền tố để nhận ra chuỗi của iHuou và để biết phiên bản.
  static const String prefix = 'IHUOU1:';

  /// Phiên bản định dạng dữ liệu chia sẻ.
  static const int version = 1;

  /// Giới hạn an toàn cho một mã QR.
  ///
  /// QR cỡ lớn nhất ở mức sửa lỗi thấp chứa được khoảng 2.950 byte, nhưng mã
  /// quá dày thì điện thoại quét rất khó. Vượt mức này thì app phải hướng người
  /// dùng sang chuỗi mã hoặc file, **không** được cắt bớt dữ liệu
  /// (BRD BR-10, BR-11).
  static const int qrSafeLimit = 1200;

  /// Tạo chuỗi chia sẻ từ một hồ sơ.
  static String encode(StudentProfile profile) {
    // Chỉ lấy những môn thật sự được dùng trong thời khóa biểu, để chuỗi ngắn.
    final usedIds = <String>{for (final l in profile.lessons) l.subjectId};
    final subjects = profile.subjects
        .where((s) => usedIds.contains(s.id))
        .toList();
    final indexOf = <String, int>{
      for (var i = 0; i < subjects.length; i++) subjects[i].id: i,
    };

    final s = subjects
        .map(
          (x) => [
            _esc(x.name),
            _esc(x.shortName ?? ''),
            x.colorValue.toRadixString(16),
          ].join('~'),
        )
        .join(';');

    final p = profile.periods
        .map(
          (x) => [
            x.dayPart.index,
            x.index,
            x.start.minutes,
            x.end.minutes,
          ].join('~'),
        )
        .join(';');

    final l = profile.lessons
        .where((x) => indexOf.containsKey(x.subjectId))
        .map(
          (x) => [
            x.weekday,
            x.dayPart.index,
            x.periodIndex,
            indexOf[x.subjectId],
            x.weekPattern.index,
          ].join('~'),
        )
        .join(';');

    final body = '$version|S=$s|P=$p|L=$l';
    final payload = '$body|C=${_checksum(body)}';
    return prefix + base64Url.encode(utf8.encode(payload));
  }

  /// Đọc chuỗi chia sẻ.
  ///
  /// Trả về null nếu chuỗi không phải của iHuou, bị sai định dạng, hoặc tổng
  /// kiểm không khớp (nghĩa là chuỗi bị thiếu hoặc bị sửa). Không bao giờ ném
  /// lỗi ra ngoài (BRD 8.3).
  static SharedTimetable? decode(String raw) {
    try {
      var text = raw.trim();
      // Chuỗi gửi qua tin nhắn hay bị kèm khoảng trắng hoặc xuống dòng.
      text = text.replaceAll(RegExp(r'\s'), '');
      if (!text.startsWith(prefix)) return null;
      text = text.substring(prefix.length);

      // base64Url cần độ dài chia hết cho 4; bù '=' nếu bị mất khi chép.
      final pad = (4 - text.length % 4) % 4;
      final decoded = utf8.decode(base64Url.decode(text + '=' * pad));

      final parts = decoded.split('|');
      if (parts.length < 2) return null;
      if (int.tryParse(parts.first) != version) return null;

      final fields = <String, String>{};
      for (final part in parts.skip(1)) {
        final eq = part.indexOf('=');
        if (eq < 1) continue;
        fields[part.substring(0, eq)] = part.substring(eq + 1);
      }

      // Kiểm tra tính toàn vẹn: tính lại tổng kiểm trên phần thân.
      final given = fields['C'];
      if (given == null) return null;
      final bodyEnd = decoded.lastIndexOf('|C=');
      if (bodyEnd < 0) return null;
      if (_checksum(decoded.substring(0, bodyEnd)) != given) return null;

      final subjects = <Subject>[];
      for (final rec in _records(fields['S'])) {
        final f = rec.split('~');
        if (f.isEmpty) continue;
        final name = _unesc(f[0]).trim();
        if (name.isEmpty) continue;
        final short = f.length > 1 ? _unesc(f[1]).trim() : '';
        final color = f.length > 2
            ? (int.tryParse(f[2], radix: 16) ?? 0xFF00C3D0)
            : 0xFF00C3D0;
        subjects.add(
          Subject(
            id: IdGen.next(),
            name: name,
            colorValue: color,
            shortName: short.isEmpty ? null : short,
          ),
        );
      }

      final periods = <PeriodSlot>[];
      for (final rec in _records(fields['P'])) {
        final f = rec.split('~');
        if (f.length < 4) continue;
        final partIdx = int.tryParse(f[0]);
        final index = int.tryParse(f[1]);
        final start = int.tryParse(f[2]);
        final end = int.tryParse(f[3]);
        if (partIdx == null || index == null || start == null || end == null) {
          continue;
        }
        if (partIdx < 0 || partIdx >= DayPart.values.length) continue;
        if (index < 1 || end <= start) continue;
        periods.add(
          PeriodSlot(
            index: index,
            dayPart: DayPart.values[partIdx],
            start: MinuteOfDay(start),
            end: MinuteOfDay(end),
          ),
        );
      }

      final lessons = <Lesson>[];
      for (final rec in _records(fields['L'])) {
        final f = rec.split('~');
        if (f.length < 4) continue;
        final weekday = int.tryParse(f[0]);
        final partIdx = int.tryParse(f[1]);
        final period = int.tryParse(f[2]);
        final subjIdx = int.tryParse(f[3]);
        final patIdx = f.length > 4 ? int.tryParse(f[4]) : 0;
        if (weekday == null ||
            partIdx == null ||
            period == null ||
            subjIdx == null) {
          continue;
        }
        if (weekday < 1 || weekday > 7) continue;
        if (partIdx < 0 || partIdx >= DayPart.values.length) continue;
        if (period < 1) continue;
        if (subjIdx < 0 || subjIdx >= subjects.length) continue;
        lessons.add(
          Lesson(
            id: IdGen.next(),
            subjectId: subjects[subjIdx].id,
            weekday: weekday,
            dayPart: DayPart.values[partIdx],
            periodIndex: period,
            weekPattern:
                (patIdx != null &&
                    patIdx >= 0 &&
                    patIdx < WeekPattern.values.length)
                ? WeekPattern.values[patIdx]
                : WeekPattern.every,
          ),
        );
      }

      if (lessons.isEmpty) return null;
      return SharedTimetable(
        subjects: subjects,
        periods: periods,
        lessons: lessons,
      );
    } catch (_) {
      // Chuỗi rác: coi như không đọc được, không làm app văng.
      return null;
    }
  }

  static Iterable<String> _records(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    return raw.split(';').where((e) => e.isNotEmpty);
  }

  /// Thay các ký tự dùng làm dấu phân cách, để tên môn có '~' hay ';' vẫn đúng.
  static String _esc(String v) => v
      .replaceAll('\\', r'\\')
      .replaceAll('~', r'\t')
      .replaceAll(';', r'\s')
      .replaceAll('|', r'\p');

  static String _unesc(String v) {
    final out = StringBuffer();
    for (var i = 0; i < v.length; i++) {
      if (v[i] == r'\' && i + 1 < v.length) {
        i++;
        out.write(switch (v[i]) {
          't' => '~',
          's' => ';',
          'p' => '|',
          r'\' => r'\',
          _ => v[i],
        });
      } else {
        out.write(v[i]);
      }
    }
    return out.toString();
  }

  /// Tổng kiểm FNV-1a 32 bit, ghi ở hệ 36 cho ngắn.
  ///
  /// Mục đích là phát hiện chuỗi bị thiếu hoặc bị sửa khi chép, **không** phải
  /// để bảo mật (BRD 4.1: Preview Only không phải cơ chế bảo mật).
  static String _checksum(String body) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(body)) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xFFFFFFFF;
    }
    return hash.toRadixString(36);
  }
}

/// Thời khóa biểu đọc được từ một chuỗi chia sẻ.
///
/// Chưa ghi vào đâu cả: giao diện phải cho người dùng xem trước rồi mới hỏi
/// nhập (BRD quy tắc 7.6).
class SharedTimetable {
  const SharedTimetable({
    required this.subjects,
    required this.periods,
    required this.lessons,
  });

  final List<Subject> subjects;
  final List<PeriodSlot> periods;
  final List<Lesson> lessons;

  /// Ghép dữ liệu nhận được vào một hồ sơ.
  ///
  /// [ImportMode.merge] giữ nguyên lịch đang có và chỉ thêm tiết vào chỗ còn
  /// trống. [ImportMode.replace] thay toàn bộ thời khóa biểu của hồ sơ.
  /// Cả hai cách đều không chạm tới bài tập, lịch kiểm tra hay lịch cá nhân.
  StudentProfile applyTo(StudentProfile profile, ImportMode mode) {
    // Môn trùng tên thì dùng lại môn đang có, để không tạo môn lặp.
    final byName = <String, Subject>{
      for (final s in profile.subjects) s.name.toLowerCase().trim(): s,
    };
    final newSubjects = <Subject>[...profile.subjects];
    final mapped = <String, String>{};

    for (final incoming in subjects) {
      final key = incoming.name.toLowerCase().trim();
      final existing = byName[key];
      if (existing != null) {
        mapped[incoming.id] = existing.id;
      } else {
        final added = Subject(
          id: IdGen.next(),
          name: incoming.name,
          colorValue: incoming.colorValue,
          shortName: incoming.shortName,
        );
        newSubjects.add(added);
        byName[key] = added;
        mapped[incoming.id] = added.id;
      }
    }

    final incomingLessons = [
      for (final l in lessons)
        if (mapped.containsKey(l.subjectId))
          Lesson(
            id: IdGen.next(),
            subjectId: mapped[l.subjectId]!,
            weekday: l.weekday,
            dayPart: l.dayPart,
            periodIndex: l.periodIndex,
            weekPattern: l.weekPattern,
          ),
    ];

    final List<Lesson> finalLessons;
    if (mode == ImportMode.replace) {
      finalLessons = incomingLessons;
    } else {
      // Chỗ nào đã có tiết thì giữ tiết cũ.
      final taken = <String>{
        for (final l in profile.lessons)
          '${l.weekday}#${l.dayPart.index}#${l.periodIndex}#${l.weekPattern.index}',
      };
      finalLessons = [
        ...profile.lessons,
        for (final l in incomingLessons)
          if (taken.add(
            '${l.weekday}#${l.dayPart.index}#${l.periodIndex}#${l.weekPattern.index}',
          ))
            l,
      ];
    }

    return profile.copyWith(
      subjects: newSubjects,
      lessons: finalLessons,
      // Chỉ lấy khung giờ của người gửi khi hồ sơ này chưa có khung giờ nào.
      periods: profile.periods.isEmpty ? periods : profile.periods,
    );
  }
}
