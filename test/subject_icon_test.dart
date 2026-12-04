// B4: icon môn học không được nhầm lẫn nhau. Lý và Hóa từng dùng icon gần giống
// (bình thí nghiệm / kính hiển vi), và "Địa lí" từng nhận icon của Vật lí.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/widgets/subject_icon.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Lý và Hóa', () {
    test('Hóa là bình thí nghiệm', () {
      for (final n in ['Hóa', 'Hóa học', 'Hoá', 'Chemistry']) {
        expect(subjectIcon(n), Icons.science_outlined, reason: n);
      }
    });

    test('Lý là tia điện', () {
      for (final n in ['Lý', 'Vật lí', 'Vật lý', 'Lí', 'Physics']) {
        expect(subjectIcon(n), Icons.bolt_outlined, reason: n);
      }
    });

    test('Lý và Hóa khác nhau, Sinh khác cả hai', () {
      final ly = subjectIcon('Lý');
      final hoa = subjectIcon('Hóa');
      final sinh = subjectIcon('Sinh');
      expect({ly, hoa, sinh}.length, 3);
      expect(sinh, Icons.eco_outlined);
    });

    test('chuyên đề học tập theo môn gốc', () {
      expect(subjectIcon('Hóa CĐHT'), Icons.science_outlined);
      expect(subjectIcon('Chuyên đề học tập Hóa học'), Icons.science_outlined);
      expect(subjectIcon('Sinh CĐHT'), Icons.eco_outlined);
    });
  });

  group('Địa lí không nhận icon của Vật lí', () {
    test('mọi cách viết', () {
      for (final n in ['Địa', 'Địa lí', 'Địa lý', 'Geography']) {
        expect(subjectIcon(n), Icons.public, reason: n);
      }
    });

    test('Giáo dục địa phương cũng là địa', () {
      expect(subjectIcon('Giáo dục địa phương'), Icons.public);
    });
  });

  group('các môn khác không đổi', () {
    test('Toán, Văn, Anh, Sử, thể dục, chào cờ, sinh hoạt lớp', () {
      expect(subjectIcon('Toán'), Icons.calculate_outlined);
      expect(subjectIcon('Ngữ văn'), Icons.menu_book_outlined);
      expect(subjectIcon('Tiếng Anh'), Icons.translate);
      expect(subjectIcon('Lịch sử'), Icons.history_edu_outlined);
      expect(subjectIcon('Giáo dục thể chất'), Icons.sports_soccer_outlined);
      expect(subjectIcon('Chào cờ'), Icons.flag_outlined);
      expect(subjectIcon('Sinh hoạt lớp'), Icons.groups_outlined);
    });

    test('tên rỗng và tên lạ', () {
      expect(subjectIcon(null), Icons.event_available_outlined);
      expect(subjectIcon('Xyz'), Icons.menu_book_outlined);
    });
  });
}
