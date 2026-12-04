import 'dart:convert';

import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/ids.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import 'bell_calc.dart';
import 'timetable_editions.dart';

/// Mã hóa thời khóa biểu để chia sẻ ngoại tuyến (BR-11).
///
/// RIÊNG TƯ: bản chia sẻ **chỉ** gồm môn học, khung giờ và các tiết. Không mang
/// tên học sinh, tên trường, tên lớp, ghi chú riêng, phòng học, bài tập, điểm,
/// lịch cá nhân hay ảnh đại diện (BRD quy tắc 7.7, 7.8). Ngoại lệ duy nhất là
/// tên giáo viên, và chỉ khi người gửi tự bật (BR-23).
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

  // Giới hạn khi ĐỌC mã (F-30). Mã thật chỉ vài KB, nhưng ai cũng tự tạo được một
  // mã có tổng kiểm đúng, nên không tin kích thước nào trong mã. Vượt giới hạn
  // thì cả mã bị coi là không đọc được: không cắt bớt, vì cắt là đổi dữ liệu.
  /// Độ dài tối đa của cả chuỗi mã (ký tự), trước khi giải mã.
  static const int maxCodeLength = 1024 * 1024;

  /// Độ dài tối đa của tên môn và tên giáo viên (ký tự).
  static const int maxNameLength = 100;

  /// Độ dài tối đa của tên viết tắt (ký tự).
  static const int maxShortNameLength = 40;

  /// Số bản ghi tối đa mỗi loại trong một mã.
  static const int maxSubjects = 100;
  static const int maxPeriods = 100;
  static const int maxLessons = 1000;
  static const int maxTeachers = 300;

  /// Mã này do một bản iHuou MỚI HƠN tạo ra (ví dụ `IHUOU2:`) không?
  ///
  /// Bản này không đọc được mã đó, nhưng khác với mã hỏng: người nhận cần được
  /// bảo "cập nhật app rồi thử lại", không phải "chép thiếu một đoạn" (F-29,
  /// BR-11).
  static bool isFromNewerVersion(String raw) {
    final text = raw.trim();
    if (text.length > maxCodeLength) return false;
    final m = RegExp(r'^IHUOU(\d{1,6}):').firstMatch(text);
    if (m == null) return false;
    final v = int.tryParse(m.group(1)!);
    return v != null && v > version;
  }

  /// Tạo chuỗi chia sẻ từ một hồ sơ.
  ///
  /// Chỉ mang các tiết của đợt thời khóa biểu đang có hiệu lực vào [today]
  /// (mặc định là hôm nay), không mang các đợt khác (BR-22).
  ///
  /// [includeTeachers] bật thì thêm bảng tên giáo viên `T=` và mỗi tiết có thêm
  /// một trường chỉ tới bảng đó. Đây là thông tin cá nhân DUY NHẤT được phép
  /// chia sẻ, và chỉ khi người gửi tự bật (BR-23); mặc định tắt. Tắt thì mã
  /// giống hệt bản trước, không có tên giáo viên. App bản cũ nhận mã có giáo
  /// viên vẫn đọc được và chỉ bỏ qua phần giáo viên.
  static String encode(
    StudentProfile profile, {
    bool includeTeachers = false,
    DateKey? today,
  }) {
    final shared = TimetableEditions.lessonsOn(
      profile,
      today ?? DateKey.today(),
    );
    // Chỉ lấy những môn thật sự được dùng trong thời khóa biểu, để chuỗi ngắn.
    final usedIds = <String>{for (final l in shared) l.subjectId};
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

    // Khung giờ CHUNG có hiệu lực hôm nay (BR-25, quy tắc 7; F25-13): theo mốc
    // đổi mùa nếu bật "Tự đổi theo ngày", nếu không thì khung đang dùng. KHÔNG
    // dùng khung gán riêng cho thứ hôm nay: người nhận dùng giờ này cho cả
    // tuần. Hồ sơ chưa dùng khung giờ theo trường thì là `profile.periods` như
    // trước. Mã không mang tên khung giờ, quy tắc, gán theo thứ hay truy bài.
    final day = today ?? DateKey.today();
    final bellToday = profile.bell.resolveGeneral(day);
    final periodsToday = bellToday == null
        ? profile.periods
        : BellCalc.timeline(bellToday).toPeriodSlots();
    final p = periodsToday
        .map(
          (x) => [
            x.dayPart.index,
            x.index,
            x.start.minutes,
            x.end.minutes,
          ].join('~'),
        )
        .join(';');

    // Tên giáo viên của từng tiết: ưu tiên giáo viên ghi riêng cho tiết, rồi
    // tới giáo viên mặc định của môn. Chỉ dùng khi người gửi bật.
    final teacherIndex = <String, int>{};
    String teacherOf(Lesson x) {
      if (!includeTeachers) return '';
      final own = x.teacher?.trim() ?? '';
      if (own.isNotEmpty) return own;
      final subject = profile.subjectById(x.subjectId);
      return subject?.teacher?.trim() ?? '';
    }

    for (final x in shared) {
      final name = teacherOf(x);
      if (name.isNotEmpty) teacherIndex.putIfAbsent(name, () => teacherIndex.length);
    }

    final l = shared
        .where((x) => indexOf.containsKey(x.subjectId))
        .map((x) {
          final fields = <Object?>[
            x.weekday,
            x.dayPart.index,
            x.periodIndex,
            indexOf[x.subjectId],
            x.weekPattern.index,
          ];
          // Chỉ thêm trường thứ 6 khi thật sự có giáo viên nào để gửi: không có
          // thì mã giống hệt mã không kèm giáo viên.
          if (teacherIndex.isNotEmpty) {
            // Trường thứ 6: chỉ số giáo viên, để trống nếu tiết không có.
            final name = teacherOf(x);
            fields.add(name.isEmpty ? '' : teacherIndex[name]);
          }
          return fields.join('~');
        })
        .join(';');

    var body = '$version|S=$s|P=$p|L=$l';
    if (teacherIndex.isNotEmpty) {
      final t = teacherIndex.keys.map(_esc).join(';');
      body = '$body|T=$t';
    }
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
      // Chặn chuỗi khổng lồ trước khi làm bất cứ việc gì với nó (F-30).
      if (raw.length > maxCodeLength) return null;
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

      final subjectRecords = _records(fields['S']).toList();
      // Quá nhiều bản ghi: mã không đáng tin, bỏ cả mã (F-30).
      if (subjectRecords.length > maxSubjects) return null;
      final subjects = <Subject>[];
      for (final rec in subjectRecords) {
        final f = rec.split('~');
        if (f.isEmpty) continue;
        final name = _unesc(f[0]).trim();
        if (name.isEmpty) continue;
        // Tên quá dài là mã bị làm giả hoặc hỏng: bỏ cả mã, không cắt tên.
        if (name.length > maxNameLength) return null;
        final short = f.length > 1 ? _unesc(f[1]).trim() : '';
        if (short.length > maxShortNameLength) return null;
        // Màu phải nằm trong 32 bit (ARGB). Thiếu trường màu thì dùng màu mặc
        // định; có mà sai (không phải số hex, hoặc quá 32 bit) thì bỏ cả mã,
        // không đổi thành màu khác (F-30).
        final int color;
        if (f.length > 2) {
          final parsed = int.tryParse(f[2], radix: 16);
          if (parsed == null || parsed < 0 || parsed > 0xFFFFFFFF) return null;
          color = parsed;
        } else {
          color = 0xFF00C3D0;
        }
        subjects.add(
          Subject(
            id: IdGen.next(),
            name: name,
            colorValue: color,
            shortName: short.isEmpty ? null : short,
          ),
        );
      }

      final periodRecords = _records(fields['P']).toList();
      if (periodRecords.length > maxPeriods) return null;
      final periods = <PeriodSlot>[];
      for (final rec in periodRecords) {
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
        // Cùng giới hạn với PeriodSlot.fromJson: tiết 1..30, giờ 0..1439,
        // bắt đầu trước kết thúc. Sai thì bỏ tiết, không kẹp.
        if (index < 1 || index > 30) continue;
        if (MinuteOfDay.tryParse(start) == null ||
            MinuteOfDay.tryParse(end) == null) {
          continue;
        }
        if (end <= start) continue;
        periods.add(
          PeriodSlot(
            index: index,
            dayPart: DayPart.values[partIdx],
            start: MinuteOfDay(start),
            end: MinuteOfDay(end),
          ),
        );
      }

      // Bảng tên giáo viên (BR-23). Mã không kèm giáo viên thì không có khóa T.
      final teacherRecords = _records(fields['T']).toList();
      if (teacherRecords.length > maxTeachers) return null;
      final teachers = <String>[
        for (final rec in teacherRecords) _unesc(rec).trim(),
      ];
      if (teachers.any((t) => t.length > maxNameLength)) return null;

      final lessonRecords = _records(fields['L']).toList();
      if (lessonRecords.length > maxLessons) return null;
      // Hai tiết cùng ô (thứ, buổi, tiết, tuần) là mã bị sửa tay: chỉ giữ tiết
      // đầu tiên. Nếu không, nhập kiểu "Thay thế" sẽ ghi hai tiết vào một ô
      // (chế độ "Gộp" thì đã loại trùng) (F-28).
      final seenSlots = <String>{};
      final lessons = <Lesson>[];
      for (final rec in lessonRecords) {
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
        if (period < 1 || period > 30) continue;
        if (subjIdx < 0 || subjIdx >= subjects.length) continue;
        // Mẫu tuần có mặt mà sai giá trị thì bỏ tiết, không đổi thành "mọi
        // tuần". Thiếu hẳn trường thứ 5 thì coi là mọi tuần (mã cũ).
        if (patIdx == null ||
            patIdx < 0 ||
            patIdx >= WeekPattern.values.length) {
          continue;
        }
        // Trường thứ 6 là chỉ số giáo viên (không bắt buộc). Chỉ số hỏng hoặc
        // ngoài bảng thì chỉ bỏ tên giáo viên, vẫn giữ tiết: tên giáo viên chỉ
        // là phần phụ, còn tiết học là phần chính.
        String? teacher;
        if (f.length > 5 && f[5].isNotEmpty) {
          final tIdx = int.tryParse(f[5]);
          if (tIdx != null && tIdx >= 0 && tIdx < teachers.length) {
            final name = teachers[tIdx];
            if (name.isNotEmpty) teacher = name;
          }
        }
        // Bỏ tiết trùng ô (F-28).
        if (!seenSlots.add('$weekday#$partIdx#$period#$patIdx')) continue;
        lessons.add(
          Lesson(
            id: IdGen.next(),
            subjectId: subjects[subjIdx].id,
            weekday: weekday,
            dayPart: DayPart.values[partIdx],
            periodIndex: period,
            weekPattern: WeekPattern.values[patIdx],
            teacher: teacher,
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

  /// Mã này có kèm tên giáo viên không (BR-23). Màn xem trước nói rõ điều này
  /// để người nhận biết mình sắp nhập tên giáo viên của người khác.
  bool get hasTeachers => lessons.any((l) => l.teacher != null);

  /// Ghép dữ liệu nhận được vào một hồ sơ.
  ///
  /// [ImportMode.merge] giữ nguyên lịch đang có và chỉ thêm tiết vào chỗ còn
  /// trống. [ImportMode.replace] thay thời khóa biểu của hồ sơ.
  /// Cả hai cách đều không chạm tới bài tập, lịch kiểm tra hay lịch cá nhân.
  ///
  /// Chỉ làm việc trong đợt thời khóa biểu đang có hiệu lực vào [today] (mặc
  /// định là hôm nay): tiết nhận về thuộc đợt đó, "thay thế" chỉ thay các tiết
  /// của đợt đó, các đợt khác giữ nguyên (BR-22).
  StudentProfile applyTo(
    StudentProfile profile,
    ImportMode mode, {
    DateKey? today,
  }) {
    final edition = TimetableEditions.activeOn(
      profile,
      today ?? DateKey.today(),
    );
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
            teacher: l.teacher,
            effectiveFrom: edition,
          ),
    ];

    final List<Lesson> finalLessons;
    if (mode == ImportMode.replace) {
      // Giữ nguyên tiết của các đợt khác, chỉ thay tiết của đợt này.
      finalLessons = [
        for (final l in profile.lessons)
          if (l.effectiveFrom != edition) l,
        ...incomingLessons,
      ];
    } else {
      // Chỗ nào đã có tiết (cùng đợt) thì giữ tiết cũ.
      final taken = <String>{
        for (final l in profile.lessons)
          if (l.effectiveFrom == edition)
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
