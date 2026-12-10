import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/reminder_sound.dart';

void main() {
  group('file âm nhắc', () {
    test('là WAV PCM 16-bit, dưới 30 giây (giới hạn của iOS)', () {
      final bytes = File('assets/sounds/${ReminderSound.fileName}')
          .readAsBytesSync();
      final d = ByteData.sublistView(Uint8List.fromList(bytes));
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
      expect(d.getUint16(20, Endian.little), 1, reason: 'PCM');
      expect(d.getUint16(34, Endian.little), 16, reason: '16-bit');
      final rate = d.getUint32(24, Endian.little);
      final byteRate = d.getUint32(28, Endian.little);
      final seconds = (bytes.length - 44) / byteRate;
      expect(rate, 44100);
      expect(seconds, greaterThan(0.5));
      expect(seconds, lessThan(5), reason: 'ngắn, không như báo thức');
    });
  });

  group('chép âm sang Library/Sounds', () {
    late Directory tmp;
    setUp(() => tmp = Directory.systemTemp.createTempSync('ihuou_sound_'));
    tearDown(() => tmp.deleteSync(recursive: true));

    File target() =>
        File('${tmp.path}/Sounds/${ReminderSound.fileName}');

    test('tạo thư mục Sounds và ghi file', () async {
      final ok = await ReminderSound.install(
        libraryDir: tmp,
        loadBytes: () async => [1, 2, 3, 4],
      );
      expect(ok, isTrue);
      expect(target().readAsBytesSync(), [1, 2, 3, 4]);
    });

    test('file đã đúng kích thước thì không ghi lại', () async {
      await ReminderSound.install(
        libraryDir: tmp,
        loadBytes: () async => [1, 2, 3, 4],
      );
      final before = target().lastModifiedSync();
      // Cùng kích thước, nội dung khác: nếu ghi lại thì nội dung sẽ đổi.
      final ok = await ReminderSound.install(
        libraryDir: tmp,
        loadBytes: () async => [9, 9, 9, 9],
      );
      expect(ok, isTrue);
      expect(target().readAsBytesSync(), [1, 2, 3, 4]);
      expect(target().lastModifiedSync(), before);
    });

    test('bản trong app khác kích thước thì ghi đè', () async {
      await ReminderSound.install(
        libraryDir: tmp,
        loadBytes: () async => [1, 2],
      );
      await ReminderSound.install(
        libraryDir: tmp,
        loadBytes: () async => [5, 6, 7],
      );
      expect(target().readAsBytesSync(), [5, 6, 7]);
    });

    test('dữ liệu rỗng hoặc lỗi đọc thì trả false, không ném lỗi', () async {
      expect(
        await ReminderSound.install(
          libraryDir: tmp,
          loadBytes: () async => <int>[],
        ),
        isFalse,
      );
      expect(
        await ReminderSound.install(
          libraryDir: tmp,
          loadBytes: () async => throw StateError('hỏng'),
        ),
        isFalse,
      );
      expect(target().existsSync(), isFalse);
    });

    test('không phải iOS (test, web) thì bỏ qua, trả false', () async {
      expect(await ReminderSound.install(), isFalse);
    });
  });

  group('cài đặt chọn âm', () {
    test('mặc định bật, và không ghi khóa khi còn mặc định', () {
      const s = AppSettings();
      expect(s.customReminderSound, isTrue);
      expect(s.toJson().containsKey('customSound'), isFalse);
    });

    test('dữ liệu cũ không có khóa thì là bật', () {
      final s = AppSettings.fromJson(const {'seenWelcome': true});
      expect(s.customReminderSound, isTrue);
    });

    test('tắt rồi lưu và đọc lại vẫn tắt', () {
      final off = const AppSettings().copyWith(customReminderSound: false);
      final back = AppSettings.fromJson(off.toJson());
      expect(back.customReminderSound, isFalse);
    });

    test('khóa sai kiểu thì dùng mặc định (bật)', () {
      final s = AppSettings.fromJson(const {'customSound': 'không'});
      expect(s.customReminderSound, isTrue);
    });
  });

  group('tên âm gắn vào thông báo', () {
    test('chưa cài được âm thì dùng âm mặc định của iPhone (null)', () {
      final service = NotificationService(enabled: false);
      expect(service.useCustomSound, isTrue);
      expect(service.soundFileName, isNull);
    });
  });
}
