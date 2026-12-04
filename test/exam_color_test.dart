// B8: bài kiểm tra có màu riêng (tím nhạt / chàm đậm), không dùng chung vàng
// "đang học" (highlight). Chữ và icon trên màu đó phải đủ tương phản ở cả 3
// theme, sáng và tối.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:material_ui/material_ui.dart';

Iterable<(String, GlassTokens)> _allTokens() sync* {
  for (final spec in ThemeCatalog.all) {
    for (final dark in [false, true]) {
      yield ('${spec.id}/${dark ? 'dark' : 'light'}', spec.tokens(dark: dark));
    }
  }
}

String _hex(Color c) =>
    '#${c.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';

/// Khoảng cách màu thô trong không gian RGB (0..441).
double _distance(Color a, Color b) {
  final dr = (a.r - b.r) * 255;
  final dg = (a.g - b.g) * 255;
  final db = (a.b - b.b) * 255;
  return (dr * dr + dg * dg + db * db).abs() == 0
      ? 0
      : _sqrt(dr * dr + dg * dg + db * db);
}

double _sqrt(double v) {
  var x = v;
  for (var i = 0; i < 40; i++) {
    x = (x + v / x) / 2;
  }
  return x;
}

void main() {
  test('chữ trên nền kiểm tra đủ 4,5:1, mọi theme sáng/tối', () {
    for (final (name, t) in _allTokens()) {
      expect(
        contrastRatio(t.onExam, t.exam),
        greaterThanOrEqualTo(4.5),
        reason: '$name: ${_hex(t.onExam)} trên ${_hex(t.exam)}',
      );
    }
  });

  test('icon kiểm tra đặt trên nền thẻ (dòng ở Hôm nay) đủ 3:1', () {
    for (final (name, t) in _allTokens()) {
      expect(
        contrastRatio(t.onExam, t.card),
        greaterThanOrEqualTo(3.0),
        reason: '$name: ${_hex(t.onExam)} trên thẻ ${_hex(t.card)}',
      );
    }
  });

  test('nền kiểm tra khác hẳn nền "đang học", mọi theme sáng/tối', () {
    for (final (name, t) in _allTokens()) {
      expect(t.exam, isNot(t.highlight), reason: name);
      expect(
        _distance(t.exam, t.highlight),
        greaterThan(30),
        reason: '$name: ${_hex(t.exam)} quá gần ${_hex(t.highlight)}',
      );
      expect(t.onExam, isNot(t.onHighlight), reason: name);
    }
  });

  test('nền kiểm tra tách khỏi nền màn hình', () {
    for (final (name, t) in _allTokens()) {
      expect(
        _distance(t.exam, t.background),
        greaterThan(8),
        reason: '$name: thẻ kiểm tra chìm vào nền',
      );
    }
  });

  test('copyWith và lerp mang theo màu kiểm tra', () {
    final light = ThemeCatalog.byId(null).tokens(dark: false);
    final dark = ThemeCatalog.byId(null).tokens(dark: true);
    final copy = light.copyWith(exam: const Color(0xFF123456));
    expect(copy.exam, const Color(0xFF123456));
    expect(copy.onExam, light.onExam);
    expect(light.lerp(dark, 0).exam, light.exam);
    expect(light.lerp(dark, 1).exam, dark.exam);
    expect(light.lerp(dark, 1).onExam, dark.onExam);
  });
}
