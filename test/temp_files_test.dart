// F-19: file sao lưu, file chia sẻ, PDF và ảnh xuất được ghi vào thư mục tạm
// trước khi mở bảng chia sẻ. Chúng chứa dữ liệu của học sinh nên phải bị xóa
// sau khi chia sẻ xong, và việc xóa không bao giờ được làm hỏng thao tác.
//
// Lưu ý trung thực: test này khóa hàm xóa (`deleteTempFile`). Việc ba màn hình
// gọi hàm đó trong `finally` sau bảng chia sẻ của iPhone thì không test được
// trên máy Windows (không có bảng chia sẻ thật), chỉ kiểm bằng đọc code.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/services/temp_files.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('ihuou_tmp_'));

  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  File make(String name) =>
      File('${dir.path}${Platform.pathSeparator}$name')..writeAsStringSync('x');

  test('xóa file đang tồn tại', () async {
    final f = make('ihuou-backup.json');
    expect(f.existsSync(), isTrue);
    await deleteTempFile(f);
    expect(f.existsSync(), isFalse);
  });

  test('chỉ xóa đúng file được chỉ, file khác trong thư mục còn nguyên', () async {
    final a = make('a.json');
    final b = make('b.json');
    await deleteTempFile(a);
    expect(a.existsSync(), isFalse);
    expect(b.existsSync(), isTrue);
  });

  test('file không tồn tại hoặc null: không ném lỗi', () async {
    await deleteTempFile(null);
    await deleteTempFile(
      File('${dir.path}${Platform.pathSeparator}khong-co.pdf'),
    );
  });

  test('gọi hai lần liên tiếp: lần hai không ném lỗi', () async {
    final f = make('ihuou-tkb.png');
    await deleteTempFile(f);
    await deleteTempFile(f);
    expect(f.existsSync(), isFalse);
  });

  test('không xóa được (đường dẫn là thư mục): nuốt lỗi, không làm hỏng', () async {
    final sub = Directory('${dir.path}${Platform.pathSeparator}thu-muc')
      ..createSync();
    // Không đặt tên "con": trên Windows đó là tên thiết bị dành riêng.
    File('${sub.path}${Platform.pathSeparator}inner.txt').writeAsStringSync('x');
    // File() trỏ vào một thư mục không rỗng: exists() là false, nên bỏ qua.
    await deleteTempFile(File(sub.path));
    expect(sub.existsSync(), isTrue);
  });
}
