// B2: dữ liệu mẫu phải khớp với thời khóa biểu của chính nó (BRD 2.3: mọi ảnh
// trong một bộ dùng chung dữ liệu và phải khớp nhau).
//   - Bài kiểm tra rơi đúng ngày môn đó có tiết, đúng giờ bắt đầu của tiết.
//   - Hạn bài tập rơi vào ngày môn đó có tiết.
// Chạy với nhiều "hôm nay" khác nhau, vì dữ liệu mẫu tính theo ngày chạy.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/logic/day_schedule.dart';
import 'package:ihuou/models/date_key.dart';

/// 14 ngày liên tiếp, bắt đầu từ thứ Hai 23/11/2026: đủ mọi thứ trong tuần,
/// kể cả thứ Bảy và Chủ nhật (nơi dữ liệu mẫu từng bị đặt sai).
final List<DateKey> _days = [
  for (var i = 0; i < 14; i++) const DateKey(2026, 11, 23).addDays(i),
];

void main() {
  for (final today in _days) {
    final label = '${today.iso} (thứ ${today.weekday})';

    test('$label: bài kiểm tra rơi đúng ngày và đúng giờ của tiết', () {
      final p = SampleData.profile(today: today);
      final engine = ScheduleEngine(p);
      expect(p.exams, isNotEmpty);
      for (final e in p.exams) {
        final name = p.subjectById(e.subjectId)?.name;
        final lessons = engine
            .resolve(e.date)
            .teachingLessons
            .where((l) => l.subject?.id == e.subjectId)
            .toList();
        expect(
          lessons,
          isNotEmpty,
          reason: '${e.id} ($name) ngày ${e.date.iso} không có tiết của môn',
        );
        expect(e.start, isNotNull, reason: '${e.id} thiếu giờ bắt đầu');
        expect(
          lessons.any((l) => l.slot?.start == e.start),
          isTrue,
          reason:
              '${e.id} ($name) lúc ${e.start} không trùng giờ của tiết nào '
              'của môn trong ngày ${e.date.iso}',
        );
      }
    });

    test('$label: hạn bài tập rơi vào ngày môn đó có tiết', () {
      final p = SampleData.profile(today: today);
      final engine = ScheduleEngine(p);
      expect(p.homework, isNotEmpty);
      for (final h in p.homework) {
        final name = p.subjectById(h.subjectId)?.name;
        final has = engine
            .resolve(h.due)
            .teachingLessons
            .any((l) => l.subject?.id == h.subjectId);
        expect(
          has,
          isTrue,
          reason: '${h.id} ($name) hạn ${h.due.iso} không có tiết của môn',
        );
      }
    });
  }

  test('bài kiểm tra mẫu không rơi vào cuối tuần', () {
    for (final today in _days) {
      final p = SampleData.profile(today: today);
      for (final e in p.exams) {
        expect(
          e.date.weekday,
          lessThanOrEqualTo(DateTime.friday),
          reason: '${e.id} rơi vào ${e.date.iso} (cuối tuần)',
        );
      }
    }
  });

  test('thứ Hai 23/11: ngày và giờ đúng như ảnh App Store', () {
    final p = SampleData.profile(today: const DateKey(2026, 11, 23));
    DateKey due(String id) => p.homework.firstWhere((h) => h.id == id).due;
    // "Hạn ngày mai" của ảnh Hôm nay: Ngữ văn có tiết thứ Ba.
    expect(due('hw-1'), const DateKey(2026, 11, 24));
    final quiz = p.exams.firstWhere((e) => e.id == 'ex-3');
    expect(quiz.date, const DateKey(2026, 11, 24));
    // Khung giờ mặc định: truy bài 7:00, tiết 1 lúc 7:15. Tiết 4 là 9:55 đến
    // 10:40 (7:15, 8:05, ra chơi giữa buổi 15 phút, 9:05, 9:55).
    expect(quiz.start, const MinuteOfDay(9 * 60 + 55));
    final midterm = p.exams.firstWhere((e) => e.id == 'ex-1');
    expect(midterm.date, const DateKey(2026, 11, 26));
    expect(midterm.start, const MinuteOfDay(9 * 60 + 55));
  });
}
