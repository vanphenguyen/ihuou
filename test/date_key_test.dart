import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/models/settings.dart';

void main() {
  group('DateKey', () {
    test('ghi và đọc lại đúng chuỗi ISO', () {
      const d = DateKey(2026, 11, 29);
      expect(d.iso, '2026-11-29');
      expect(DateKey.tryParse('2026-11-29'), d);
    });

    test('số tháng và ngày luôn có hai chữ số', () {
      expect(const DateKey(2026, 1, 5).iso, '2026-01-05');
    });

    test('bỏ qua chuỗi không hợp lệ thay vì ném lỗi', () {
      // Dữ liệu hỏng không được làm app văng (BRD 8.3).
      expect(DateKey.tryParse(null), isNull);
      expect(DateKey.tryParse(''), isNull);
      expect(DateKey.tryParse('hôm nay'), isNull);
      expect(DateKey.tryParse('2026-11'), isNull);
      expect(DateKey.tryParse('2026-13-01'), isNull);
      expect(DateKey.tryParse('2026-00-01'), isNull);
      expect(DateKey.tryParse('2026-11-32'), isNull);
      expect(DateKey.tryParse(20261129), isNull);
    });

    test('bỏ qua ngày không tồn tại', () {
      // DateTime tự dồn 31/02 sang tháng sau, phải chặn lại.
      expect(DateKey.tryParse('2026-02-31'), isNull);
      expect(DateKey.tryParse('2026-04-31'), isNull);
      // 2024 là năm nhuận nên 29/02 có thật.
      expect(DateKey.tryParse('2024-02-29'), const DateKey(2024, 2, 29));
      expect(DateKey.tryParse('2026-02-29'), isNull);
    });

    test('cộng ngày đi qua ranh giới tháng và năm', () {
      expect(const DateKey(2026, 11, 29).addDays(2), const DateKey(2026, 12, 1));
      expect(const DateKey(2026, 12, 31).addDays(1), const DateKey(2027, 1, 1));
      expect(const DateKey(2027, 1, 1).addDays(-1), const DateKey(2026, 12, 31));
    });

    test('addDays đúng với mọi ngày từ 2026-01-01 tới 2027-12-31', () {
      // Cộng Duration vào giờ máy sẽ sai ở múi giờ có giờ mùa hè (ngày dài 23
      // hoặc 25 giờ). addDays tính trên lịch UTC nên phải đúng ở mọi múi giờ.
      var d = const DateKey(2026, 1, 1);
      const last = DateKey(2027, 12, 31);
      var count = 0;
      while (d != last) {
        final next = d.addDays(1);
        expect(next.daysSince(d), 1, reason: '$d + 1 ngày');
        expect(next.addDays(-1), d, reason: '$next - 1 ngày');
        expect(d.addDays(-1).addDays(1), d, reason: '$d trừ rồi cộng 1 ngày');
        // Cộng 7 ngày giữ nguyên thứ trong tuần.
        expect(d.addDays(7).weekday, d.weekday, reason: '$d + 7 ngày');
        expect(d.addDays(7).daysSince(d), 7, reason: '$d + 7 ngày');
        d = next;
        count++;
      }
      // 365 ngày của 2026 + 365 ngày của 2027 - 1.
      expect(count, 729);
    });

    test('addDays qua ngày chuyển giờ mùa hè của Mỹ và châu Âu', () {
      // Các ngày chuyển giờ năm 2026: Mỹ 8/3 và 1/11, châu Âu 29/3 và 25/10.
      for (final day in const [
        DateKey(2026, 3, 8),
        DateKey(2026, 3, 29),
        DateKey(2026, 10, 25),
        DateKey(2026, 11, 1),
      ]) {
        expect(day.addDays(1).daysSince(day), 1, reason: '$day + 1');
        expect(day.addDays(-1).addDays(1), day, reason: '$day - 1 + 1');
      }
      expect(const DateKey(2026, 3, 8).addDays(1), const DateKey(2026, 3, 9));
      expect(const DateKey(2026, 10, 25).addDays(1), const DateKey(2026, 10, 26));
    });

    test('đếm số ngày không bị lệch vì giờ mùa hè', () {
      // Tính trên UTC nên khoảng cách luôn đúng.
      expect(
        const DateKey(2026, 3, 30).daysSince(const DateKey(2026, 3, 28)),
        2,
      );
      expect(
        const DateKey(2026, 1, 1).daysSince(const DateKey(2026, 12, 31)),
        -364,
      );
    });

    test('thứ trong tuần theo quy ước Dart', () {
      // 29/11/2026 là Chủ nhật.
      expect(const DateKey(2026, 11, 29).weekday, DateTime.sunday);
      expect(const DateKey(2026, 11, 30).weekday, DateTime.monday);
    });

    test('đầu tuần tính theo thứ Hai', () {
      // Chủ nhật 29/11 thuộc tuần bắt đầu từ thứ Hai 23/11.
      expect(
        const DateKey(2026, 11, 29).startOfWeek(),
        const DateKey(2026, 11, 23),
      );
      expect(
        const DateKey(2026, 11, 23).startOfWeek(),
        const DateKey(2026, 11, 23),
      );
    });

    test('đầu tuần tính theo Chủ nhật khi người dùng chọn vậy', () {
      expect(
        const DateKey(2026, 11, 25).startOfWeek(firstWeekday: DateTime.sunday),
        const DateKey(2026, 11, 22),
      );
    });

    test('isWithin tính cả hai đầu khoảng', () {
      const from = DateKey(2026, 11, 20);
      const to = DateKey(2026, 11, 25);
      expect(const DateKey(2026, 11, 20).isWithin(from, to), isTrue);
      expect(const DateKey(2026, 11, 25).isWithin(from, to), isTrue);
      expect(const DateKey(2026, 11, 22).isWithin(from, to), isTrue);
      expect(const DateKey(2026, 11, 19).isWithin(from, to), isFalse);
      expect(const DateKey(2026, 11, 26).isWithin(from, to), isFalse);
    });

    test('isWithin với ngày cuối rỗng chỉ khớp đúng một ngày', () {
      const from = DateKey(2026, 11, 20);
      expect(const DateKey(2026, 11, 20).isWithin(from, null), isTrue);
      expect(const DateKey(2026, 11, 21).isWithin(from, null), isFalse);
    });

    test('so sánh và sắp xếp đúng thứ tự thời gian', () {
      final list = [
        const DateKey(2027, 1, 1),
        const DateKey(2026, 11, 29),
        const DateKey(2026, 12, 5),
      ]..sort();
      expect(list.first, const DateKey(2026, 11, 29));
      expect(list.last, const DateKey(2027, 1, 1));
    });
  });

  group('MinuteOfDay', () {
    test('đổi qua lại giữa giờ phút và số phút', () {
      final m = MinuteOfDay.of(7, 30);
      expect(m.minutes, 450);
      expect(m.hour, 7);
      expect(m.minute, 30);
      expect(m.toString(), '07:30');
    });

    test('chỉ nhận số phút trong một ngày', () {
      expect(MinuteOfDay.tryParse(0)?.minutes, 0);
      expect(MinuteOfDay.tryParse(1439)?.minutes, 1439);
      expect(MinuteOfDay.tryParse(1440), isNull);
      expect(MinuteOfDay.tryParse(-1), isNull);
      expect(MinuteOfDay.tryParse('07:30'), isNull);
      expect(MinuteOfDay.tryParse(null), isNull);
    });

    test('cộng phút bị kẹp lại trong ngày', () {
      expect(MinuteOfDay.of(23, 50).addMinutes(30).minutes, 1439);
      expect(MinuteOfDay.of(0, 10).addMinutes(-30).minutes, 0);
    });
  });

  group('isoWeekNumber', () {
    test('tuần đầu năm tính theo thứ Năm đầu tiên', () {
      // 1/1/2026 là thứ Năm, nên tuần đó là tuần 1.
      expect(isoWeekNumber(const DateKey(2026, 1, 1)), 1);
      expect(isoWeekNumber(const DateKey(2026, 1, 5)), 2);
    });

    test('ngày cuối năm có thể thuộc tuần 1 của năm sau', () {
      // 31/12/2026 là thứ Năm, thuộc tuần 53 của 2026.
      expect(isoWeekNumber(const DateKey(2026, 12, 31)), 53);
      // 1/1/2024 là thứ Hai, tuần 1.
      expect(isoWeekNumber(const DateKey(2024, 1, 1)), 1);
    });

    test('mọi ngày trong cùng một tuần cho cùng số tuần', () {
      // Tuần 23-29/11/2026.
      final numbers = {
        for (var i = 0; i < 7; i++)
          isoWeekNumber(const DateKey(2026, 11, 23).addDays(i)),
      };
      expect(numbers.length, 1);
    });
  });

  group('SchoolYear.weekNumberOn', () {
    // Khai giảng thứ Bảy 5/9/2026; tuần đó là tuần 1.
    final year = SchoolYear(
      id: 'y',
      name: '2026-2027',
      start: const DateKey(2026, 9, 5),
      end: const DateKey(2027, 5, 31),
    );

    test('tuần chứa ngày khai giảng là tuần 1', () {
      expect(year.weekNumberOn(const DateKey(2026, 9, 5)), 1);
      expect(year.weekNumberOn(const DateKey(2026, 9, 6)), 1);
    });

    test('thứ Hai kế tiếp sang tuần 2, 23/11/2026 là tuần 13', () {
      expect(year.weekNumberOn(const DateKey(2026, 9, 7)), 2);
      // Thứ Hai tuần 1 là 31/8; 31/8 → 23/11 là 84 ngày = 12 tuần.
      expect(year.weekNumberOn(const DateKey(2026, 11, 23)), 13);
    });

    test('ngày ngoài năm học trả null', () {
      expect(year.weekNumberOn(const DateKey(2026, 9, 4)), isNull);
      expect(year.weekNumberOn(const DateKey(2027, 6, 1)), isNull);
    });

    test('tôn trọng ngày đầu tuần là Chủ nhật', () {
      // Tuần bắt đầu Chủ nhật: 30/8–5/9 là tuần 1, Chủ nhật 6/9 sang tuần 2.
      expect(
        year.weekNumberOn(
          const DateKey(2026, 9, 6),
          firstWeekday: DateTime.sunday,
        ),
        2,
      );
    });
  });
}
