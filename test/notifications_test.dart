import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/logic/reminder_plan.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/services/notifications.dart';

final vi = lookupAppLocalizations(const Locale('vi'));
final en = lookupAppLocalizations(const Locale('en'));

PlannedReminder _r(
  ReminderKind kind, {
  String? subject,
  String? title,
  int? period,
  MinuteOfDay? start,
  int? count,
}) => PlannedReminder(
  id: 1,
  kind: kind,
  when: DateTime(2026, 11, 23, 6, 45),
  subjectName: subject,
  title: title,
  periodIndex: period,
  startTime: start,
  lessonCount: count,
);

void main() {
  // Giờ trong thông báo dùng Fmt (intl), nên phải nạp dữ liệu ngày giờ như
  // main.dart làm khi mở app.
  setUpAll(initializeDateFormatting);

  group('câu chữ thông báo (BRD 8.6: phải dịch được)', () {
    test('nhắc tiết học nêu tên môn, số tiết và giờ', () {
      final t = reminderText(
        vi,
        _r(
          ReminderKind.lesson,
          subject: 'Toán',
          period: 1,
          start: MinuteOfDay.of(7, 0),
        ),
      );
      expect(t.title, 'Sắp tới tiết Toán');
      expect(t.body, 'Tiết 1 bắt đầu lúc 7:00.');
    });

    test('nhắc tiết học bản tiếng Anh', () {
      final t = reminderText(
        en,
        _r(
          ReminderKind.lesson,
          subject: 'Toán',
          period: 1,
          start: MinuteOfDay.of(7, 0),
        ),
      );
      expect(t.title, 'Toán is coming up');
      // Cùng định dạng giờ với app (Fmt.time), tiếng Anh có AM/PM.
      expect(t.body, matches(RegExp(r'^Period 1 starts at 7:00\sAM\.$')));
    });

    test('nhắc lịch ngày mai nêu số tiết', () {
      final one = reminderText(
        vi,
        _r(ReminderKind.tomorrow, count: 1, start: MinuteOfDay.of(7, 0)),
      );
      expect(one.title, 'Lịch học ngày mai');
      expect(one.body, 'Mai có 1 tiết, bắt đầu lúc 7:00.');

      final many = reminderText(
        vi,
        _r(ReminderKind.tomorrow, count: 5, start: MinuteOfDay.of(7, 0)),
      );
      expect(many.body, 'Mai có 5 tiết, bắt đầu lúc 7:00.');
    });

    test('nhắc lịch ngày mai thiếu giờ bắt đầu thì không ghi "lúc ."', () {
      // Tiết đầu chưa có khung giờ: startTime null. Trước đây ra câu hỏng
      // "Mai có 3 tiết, bắt đầu lúc ." (giờ rỗng).
      final vn = reminderText(vi, _r(ReminderKind.tomorrow, count: 3));
      expect(vn.body, 'Có 3 tiết');
      expect(vn.body, isNot(contains('lúc')));
      expect(vn.body, isNot(contains('.')));

      final one = reminderText(vi, _r(ReminderKind.tomorrow, count: 1));
      expect(one.body, 'Có 1 tiết');

      final english = reminderText(en, _r(ReminderKind.tomorrow, count: 3));
      expect(english.body, '3 lessons');
      expect(english.body, isNot(contains('starting at')));

      // Có giờ thì vẫn dùng câu đầy đủ.
      final full = reminderText(
        vi,
        _r(ReminderKind.tomorrow, count: 3, start: MinuteOfDay.of(7, 0)),
      );
      expect(full.body, 'Mai có 3 tiết, bắt đầu lúc 7:00.');
    });

    test('nhắc bài tập giữ nguyên tên bài do người dùng nhập', () {
      // Nội dung người dùng nhập không được dịch, kể cả khi app đang tiếng Anh.
      final t = reminderText(
        en,
        _r(ReminderKind.homework, subject: 'Toán', title: 'Làm bài 5 trang 20'),
      );
      expect(t.title, 'Homework due soon');
      expect(t.body, 'Toán: Làm bài 5 trang 20');
    });

    test('nhắc kiểm tra dùng nội dung ôn nếu có', () {
      final withScope = reminderText(
        vi,
        _r(ReminderKind.exam, subject: 'Vật lý', title: 'Chương 1 và 2'),
      );
      expect(withScope.title, 'Sắp kiểm tra Vật lý');
      expect(withScope.body, 'Chương 1 và 2');
    });

    test('nhắc kiểm tra không có nội dung ôn thì dùng câu chung', () {
      final noScope = reminderText(
        vi,
        _r(ReminderKind.exam, subject: 'Vật lý'),
      );
      expect(noScope.body, 'Nhớ ôn bài trước nhé.');

      // Nội dung chỉ có khoảng trắng cũng coi như không có.
      final blank = reminderText(
        vi,
        _r(ReminderKind.exam, subject: 'Vật lý', title: '   '),
      );
      expect(blank.body, 'Nhớ ôn bài trước nhé.');
    });

    test('nhắc lịch thay đổi', () {
      final t = reminderText(vi, _r(ReminderKind.change));
      expect(t.title, 'Mai lịch học có thay đổi');
      expect(t.body, 'Mở iHuou xem lại cho chắc.');
    });

    test('mọi loại nhắc đều ra chữ, không để trống', () {
      for (final l10n in [vi, en]) {
        for (final kind in ReminderKind.values) {
          final t = reminderText(l10n, _r(kind));
          expect(t.title.trim(), isNotEmpty, reason: 'thiếu tiêu đề: $kind');
          expect(t.body.trim(), isNotEmpty, reason: 'thiếu nội dung: $kind');
          // Không được lộ dấu ngoặc của mẫu câu ra thông báo.
          expect(t.title, isNot(contains('{')));
          expect(t.body, isNot(contains('{')));
        }
      }
    });

    test('thiếu dữ liệu cũng không làm thông báo lỗi', () {
      // Môn bị xóa thì subjectName là null: vẫn phải ra câu đọc được.
      for (final kind in ReminderKind.values) {
        final t = reminderText(vi, _r(kind));
        expect(t.title, isNot(contains('null')));
        expect(t.body, isNot(contains('null')));
      }
    });
  });

  group('chọn ngôn ngữ cho thông báo', () {
    test('tôn trọng ngôn ngữ người dùng đã chọn', () {
      expect(resolveLocale('vi').languageCode, 'vi');
      expect(resolveLocale('en').languageCode, 'en');
    });

    test('ngôn ngữ lạ hoặc để trống thì không văng', () {
      // Máy chạy test thường là en-US, nên chỉ cần chắc là một trong hai.
      expect(resolveLocale(null).languageCode, anyOf('vi', 'en'));
      expect(resolveLocale('fr').languageCode, anyOf('vi', 'en'));
      expect(resolveLocale('').languageCode, anyOf('vi', 'en'));
    });
  });

  group('một lời nhắc lỗi không làm dừng cả vòng đặt', () {
    List<PlannedReminder> plan(int n) => [
      for (var i = 1; i <= n; i++)
        PlannedReminder(
          id: i,
          kind: ReminderKind.change,
          when: DateTime(2026, 11, 23, 6, i),
        ),
    ];

    test('lỗi ở phần tử giữa thì các phần tử sau vẫn được đặt', () async {
      final placed = <int>[];
      final failed = await NotificationService.scheduleEach(plan(5), (r) async {
        if (r.id == 2 || r.id == 4) throw StateError('lỗi giả ${r.id}');
        placed.add(r.id);
      });
      expect(failed, 2);
      expect(placed, [1, 3, 5]);
    });

    test('lỗi ở phần tử đầu không chặn các phần tử sau', () async {
      final placed = <int>[];
      final failed = await NotificationService.scheduleEach(plan(3), (r) async {
        if (r.id == 1) throw Exception('lỗi giả');
        placed.add(r.id);
      });
      expect(failed, 1);
      expect(placed, [2, 3]);
    });

    test('lỗi bất đồng bộ (Future lỗi) cũng được đếm', () async {
      final placed = <int>[];
      final failed = await NotificationService.scheduleEach(plan(3), (r) {
        if (r.id == 2) return Future<void>.error(StateError('lỗi giả'));
        placed.add(r.id);
        return Future<void>.value();
      });
      expect(failed, 1);
      expect(placed, [1, 3]);
    });

    test('không lỗi thì đếm 0 và đặt đủ theo thứ tự', () async {
      final placed = <int>[];
      final failed = await NotificationService.scheduleEach(plan(4), (r) async {
        placed.add(r.id);
      });
      expect(failed, 0);
      expect(placed, [1, 2, 3, 4]);
    });

    test('danh sách rỗng không gọi gì', () async {
      var calls = 0;
      final failed = await NotificationService.scheduleEach(const [], (_) async {
        calls++;
      });
      expect(failed, 0);
      expect(calls, 0);
    });
  });

  group('không có nền tảng thì lặng lẽ bỏ qua', () {
    test('tắt service thì mọi lệnh đều không ném lỗi', () async {
      final service = NotificationService(enabled: false);
      await service.init();
      expect(await service.requestPermission(), isFalse);
      await service.reschedule(const []);
      expect(await service.sendTest(), TestNotificationResult.unavailable);
      await service.cancelAll();
    });
  });
}
