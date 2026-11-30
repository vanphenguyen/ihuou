// Bảng màu 2 theme (sáng/tối) cho ảnh mẫu. Độ tương phản đã kiểm bằng
// tool/mockup/palette_check.py: mọi cặp chữ/nền đạt chuẩn WCAG.
import 'package:flutter/widgets.dart';

class MockTheme {
  const MockTheme({
    required this.file,
    required this.label,
    required this.mascot,
    required this.bg,
    required this.surface,
    required this.text,
    required this.text2,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.line,
    required this.deco,
    required this.subject,
  });

  final String file;
  final String label;

  /// Thư mục linh vật trong tool/mockup/deer/.
  final String mascot;
  final Color bg, surface, text, text2, primary, onPrimary;
  final Color accent, onAccent, line, deco;

  /// Màu vạch nhận diện môn: Toán, Văn, Anh, Lý.
  final List<Color> subject;
}

// Toán, Văn, Anh, Lý, Hóa, Sinh. Đã đo trong palette_check.py (>= 3:1).
const _subjectLight = [
  Color(0xFF2F6FED),
  Color(0xFFC2410C),
  Color(0xFF7C3AED),
  Color(0xFF15803D),
  Color(0xFF0F766E),
  Color(0xFFA16207),
];
const _subjectDark = [
  Color(0xFF7FA6FF),
  Color(0xFFFFB27A),
  Color(0xFFC4A8FF),
  Color(0xFF6EDC9A),
  Color(0xFF5EEAD4),
  Color(0xFFFCD34D),
];

const mockThemes = <MockTheme>[
  MockTheme(
    file: 'bloom_light',
    label: 'Sweet Bloom · Sáng',
    mascot: 'bloom',
    bg: Color(0xFFFFF6F8),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF3A2230),
    text2: Color(0xFF6E5160),
    primary: Color(0xFFC2185B),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFFCE4EC),
    onAccent: Color(0xFF8E1446),
    line: Color(0xFFF0DCE4),
    deco: Color(0xFFF8BBD0),
    subject: _subjectLight,
  ),
  MockTheme(
    file: 'bloom_dark',
    label: 'Sweet Bloom · Tối',
    mascot: 'bloom',
    bg: Color(0xFF1E1418),
    surface: Color(0xFF2A1C22),
    text: Color(0xFFFCEFF3),
    text2: Color(0xFFD2B7C1),
    primary: Color(0xFFF48FB1),
    onPrimary: Color(0xFF3A0E1F),
    accent: Color(0xFF4A2A36),
    onAccent: Color(0xFFFFD1E0),
    line: Color(0xFF3D2A32),
    deco: Color(0xFF6A3A4C),
    subject: _subjectDark,
  ),
  MockTheme(
    file: 'explorer_light',
    label: 'Brave Explorer · Sáng',
    mascot: 'explorer',
    bg: Color(0xFFF3F6FC),
    surface: Color(0xFFFFFFFF),
    text: Color(0xFF14203A),
    text2: Color(0xFF4A5874),
    primary: Color(0xFF1D4ED8),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFFFF1D6),
    onAccent: Color(0xFF8A4B00),
    line: Color(0xFFDCE3F0),
    deco: Color(0xFFFFD58A),
    subject: _subjectLight,
  ),
  MockTheme(
    file: 'explorer_dark',
    label: 'Brave Explorer · Tối',
    mascot: 'explorer',
    bg: Color(0xFF0E1526),
    surface: Color(0xFF18223A),
    text: Color(0xFFEEF2FA),
    text2: Color(0xFFAEB9D0),
    primary: Color(0xFF7FA6FF),
    onPrimary: Color(0xFF0B1A3D),
    accent: Color(0xFF3A2E12),
    onAccent: Color(0xFFFFC861),
    line: Color(0xFF26324F),
    deco: Color(0xFF5A4718),
    subject: _subjectDark,
  ),
];
