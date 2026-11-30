import 'package:material_ui/material_ui.dart';

/// Chọn icon cho một môn học theo tên môn.
///
/// Tên môn là chữ người dùng tự gõ (tiếng Việt hoặc tiếng Anh), nên chỉ dò
/// theo từ khóa. Không khớp từ nào thì dùng icon sách chung. Icon chỉ là dấu
/// hiệu phụ: tên môn luôn hiện bằng chữ bên cạnh.
IconData subjectIcon(String? name) {
  final n = (name ?? '').toLowerCase();
  if (n.isEmpty) return Icons.event_available_outlined;
  for (final (keys, icon) in _rules) {
    for (final k in keys) {
      if (n.contains(k)) return icon;
    }
  }
  return Icons.menu_book_outlined;
}

const List<(List<String>, IconData)> _rules = [
  (['toán', 'math'], Icons.calculate_outlined),
  (['anh', 'english', 'ngoại ngữ', 'pháp', 'nhật', 'trung', 'hàn'], Icons.translate),
  (['văn', 'tiếng việt', 'literature', 'vietnamese'], Icons.menu_book_outlined),
  (['lí', 'lý', 'physics'], Icons.science_outlined),
  (['hóa', 'hoá', 'chem'], Icons.biotech_outlined),
  (['sinh', 'bio'], Icons.eco_outlined),
  (['sử', 'history'], Icons.history_edu_outlined),
  (['địa', 'geo'], Icons.public),
  (['tin', 'computer', ' it', 'ict'], Icons.computer_outlined),
  (['thể dục', 'td', 'pe', 'sport', 'physical'], Icons.sports_soccer_outlined),
  (['mĩ thuật', 'mỹ thuật', 'art'], Icons.palette_outlined),
  (['nhạc', 'music'], Icons.music_note_outlined),
  (['gdcd', 'công dân', 'đạo đức', 'civic', 'ethic'], Icons.gavel_outlined),
  (['công nghệ', 'cn', 'tech'], Icons.build_outlined),
  (['quốc phòng', 'qp', 'defen'], Icons.shield_outlined),
  (['trải nghiệm', 'hướng nghiệp', 'career', 'experience'], Icons.explore_outlined),
  (['tự nhiên', 'xã hội', 'nature'], Icons.forest_outlined),
];
