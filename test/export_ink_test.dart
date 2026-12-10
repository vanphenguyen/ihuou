import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/export_table.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';

void main() {
  const white = Color(0xFFFFFFFF);

  group('màu bản in luôn đọc được trên giấy trắng', () {
    for (final spec in ThemeCatalog.all) {
      test('theme ${spec.id}: màu nhấn và chữ trên nền nhấn >= 4,5:1', () {
        final ink = exportInkFor(spec.id);
        expect(contrastRatio(ink.accent, white), greaterThanOrEqualTo(4.5));
        expect(
          contrastRatio(ink.onAccent, ink.accent),
          greaterThanOrEqualTo(4.5),
        );
      });

      test('theme ${spec.id}: dùng bảng màu Sáng, không phải bảng Tối', () {
        final ink = exportInkFor(spec.id);
        expect(ink.accent, spec.light.primary);
        expect(ink.accent, isNot(spec.dark.primary));
      });

      // Khóa lỗi cũ: màu nhấn bản Tối trên giấy trắng quá nhạt (1,8 đến 2,4:1).
      test(
        'theme ${spec.id}: màu bản Tối sẽ KHÔNG đạt (chứng minh test có răng)',
        () {
          expect(contrastRatio(spec.dark.primary, white), lessThan(4.5));
        },
      );
    }

    test('mã theme lạ rơi về theme mặc định, vẫn đạt', () {
      final ink = exportInkFor('khong-co-theme-nay');
      expect(contrastRatio(ink.accent, white), greaterThanOrEqualTo(4.5));
    });
  });
}
