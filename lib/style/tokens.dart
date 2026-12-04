import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

/// Bảng màu hệ thống của iOS theo bộ "unified" hiện hành (iOS 26/27).
///
/// Phải tự khai báo thay vì dùng `CupertinoColors`, vì Flutter bản stable vẫn
/// đang dùng bộ màu trước 2025: `systemBlue` của Flutter là rgb(0,122,255),
/// còn Apple hiện dùng #0088FF. Dùng màu cũ thì giao diện trông lỗi thời.
///
/// Số liệu lấy từ Human Interface Guidelines, mục Color (xem
/// `docs/design/ios-liquid-glass.md`).
abstract final class AppleColors {
  static const Color blueLight = Color(0xFF0088FF);
  static const Color blueDark = Color(0xFF0091FF);
  static const Color indigoLight = Color(0xFF6155F5);
  static const Color indigoDark = Color(0xFF6D7CFF);
  static const Color tealLight = Color(0xFF00C3D0);
  static const Color tealDark = Color(0xFF00D2E0);
  static const Color mintLight = Color(0xFF00C8B3);
  static const Color mintDark = Color(0xFF00DAC3);
  static const Color greenLight = Color(0xFF34C759);
  static const Color greenDark = Color(0xFF30D158);
  static const Color orangeLight = Color(0xFFFF8D28);
  static const Color orangeDark = Color(0xFFFF9230);
  static const Color yellowLight = Color(0xFFFFCC00);
  static const Color yellowDark = Color(0xFFFFD600);
  static const Color redLight = Color(0xFFFF383C);
  static const Color redDark = Color(0xFFFF4245);
  static const Color pinkLight = Color(0xFFFF2D55);
  static const Color pinkDark = Color(0xFFFF375F);
  static const Color purpleLight = Color(0xFFCB30E0);
  static const Color purpleDark = Color(0xFFDB34F2);
  static const Color brownLight = Color(0xFFAC7F5E);
  static const Color brownDark = Color(0xFFB78A66);

  /// Màu chữ và nền theo ngữ nghĩa. Có kênh alpha nên ghi dạng ARGB.
  static const Color labelLight = Color(0xFF000000);
  static const Color labelDark = Color(0xFFFFFFFF);
  static const Color secondaryLabelLight = Color(0x993C3C43);
  static const Color secondaryLabelDark = Color(0x99EBEBF5);
  static const Color tertiaryLabelLight = Color(0x4C3C3C43);
  static const Color tertiaryLabelDark = Color(0x4CEBEBF5);
  static const Color separatorLight = Color(0x493C3C43);
  static const Color separatorDark = Color(0x99545458);

  static const Color groupedBgLight = Color(0xFFF2F2F7);
  static const Color groupedBgDark = Color(0xFF000000);

  /// Nền của thẻ nổi trên nền nhóm.
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1C1C1E);

  /// iOS làm sáng nền cho màn hình dạng modal. Thiếu bước này thì chế độ tối
  /// trông phẳng.
  static const Color elevatedBgDark = Color(0xFF1C1C1E);
  static const Color elevatedCardDark = Color(0xFF2C2C2E);
}

/// Bán kính góc theo kiểu squircle của Apple.
///
/// Dùng với [ClipRSuperellipse], không dùng [ClipRRect]: góc superellipse mới
/// cho ra đúng dáng góc của iOS. Flutter bản stable đã có sẵn kiểu này.
abstract final class Radii {
  static const double chip = 10;
  static const double control = 14;

  /// Hộp thoại của iOS dùng đúng 14 (hằng số trong Flutter Cupertino).
  static const double dialog = 14;
  static const double card = 20;
  static const double panel = 28;
  static const double sheet = 36;
}

/// Độ mờ của lớp kính, theo từng mức.
///
/// Apple không công bố số thật của Liquid Glass (phần trong `UIGlassEffect` là
/// riêng tư). Các mức dưới đây lấy theo hằng số Cupertino của Flutter: thanh
/// điều hướng dùng 10, hộp thoại dùng 30.
///
/// Không đặt mức rất nhỏ: Impeller chỉ bắt đầu giảm mẫu khi vùng mờ lớn hơn
/// khoảng 5,8 pixel, nên sigma 2 có thể tốn hơn sigma 20.
abstract final class Blur {
  static const double thin = 10;
  static const double regular = 20;
  static const double thick = 30;
}

/// Thang khoảng cách và cỡ tối thiểu, theo Human Interface Guidelines.
abstract final class Insets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;

  /// Lề hai bên màn hình của iOS.
  static const double screen = 16;
  static const double lg = 20;
  static const double xl = 28;

  /// Vùng bấm nhỏ nhất Apple cho phép: 44x44pt.
  static const double minTouch = 44;
}

/// Bộ giá trị giao diện của một theme, sau khi đã tính cho một chế độ sáng/tối.
///
/// Đi qua [ThemeExtension] nên đổi theme có hiệu ứng chuyển mượt sẵn nhờ
/// [lerp]. Cả app chỉ có **một** lớp này; mỗi theme là một *thực thể* khác
/// nhau, nên thêm 50 theme vẫn không phải viết thêm lớp nào (BR-20.4).
@immutable
class GlassTokens extends ThemeExtension<GlassTokens> {
  const GlassTokens({
    required this.themeId,
    required this.themeVersion,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.card,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.separator,
    required this.glassTint,
    required this.glassBorder,
    required this.glassSigma,
    required this.saturation,
    required this.isDark,
    this.highlight = const Color(0xFFFFF4D6),
    this.onHighlight = const Color(0xFF7A4E00),
    this.exam = const Color(0xFFDCD3F5),
    this.onExam = const Color(0xFF4A2C85),
    this.deco = const Color(0xFFCFE8B5),
    this.warning = const Color(0xFFC2410C),
    this.danger = const Color(0xFFB3261E),
    this.mascotSet = 'explorer',
  });

  /// Nền nhấn nhẹ: tiết đang học, ô icon trong danh sách.
  final Color highlight;

  /// Chữ đặt trên [highlight]. Đã kiểm tra tương phản >= 4,5:1.
  final Color onHighlight;

  /// Nền riêng của bài kiểm tra (B8). Trước đây thẻ kiểm tra dùng chung màu
  /// vàng [highlight] với "tiết đang học", nên một màu mang hai nghĩa. Màu tím
  /// nhạt (sáng) hoặc chàm đậm (tối) không trùng với vàng của [highlight], hồng
  /// của theme Sweet Bloom, hay xanh lá và xanh dương của hai theme còn lại.
  final Color exam;

  /// Chữ và icon đặt trên [exam]. Đã kiểm tra tương phản >= 4,5:1 với [exam]
  /// và >= 3:1 với nền thẻ, ở cả 3 theme, sáng và tối.
  final Color onExam;

  /// Màu trang trí (vòng tròn sau linh vật). Không dùng cho chữ.
  final Color deco;

  /// Màu "quá hạn", dùng chung một tông cam đỏ cho mọi theme.
  final Color warning;

  /// Màu lỗi và thao tác xóa.
  final Color danger;

  /// Thư mục ảnh linh vật trong assets/mascot/.
  final String mascotSet;

  /// Mã theme đang dùng, để lưu vào hồ sơ (BR-20.4: theme có định danh).
  final String themeId;

  /// Phiên bản theme. Nếu sau này đổi ý nghĩa các giá trị thì tăng số này.
  final int themeVersion;

  final Color accent;
  final Color onAccent;
  final Color background;
  final Color card;
  final Color label;
  final Color secondaryLabel;
  final Color tertiaryLabel;
  final Color separator;

  /// Màu phủ trên lớp kính.
  final Color glassTint;

  /// Viền mảnh của lớp kính. Không để dày quá 1.
  final Color glassBorder;

  final double glassSigma;

  /// Mức tăng độ rực của màu phía sau lớp kính.
  final double saturation;

  final bool isDark;

  @override
  GlassTokens copyWith({
    String? themeId,
    int? themeVersion,
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? card,
    Color? label,
    Color? secondaryLabel,
    Color? tertiaryLabel,
    Color? separator,
    Color? glassTint,
    Color? glassBorder,
    double? glassSigma,
    double? saturation,
    bool? isDark,
    Color? highlight,
    Color? onHighlight,
    Color? exam,
    Color? onExam,
    Color? deco,
    Color? warning,
    Color? danger,
    String? mascotSet,
  }) => GlassTokens(
    highlight: highlight ?? this.highlight,
    onHighlight: onHighlight ?? this.onHighlight,
    exam: exam ?? this.exam,
    onExam: onExam ?? this.onExam,
    deco: deco ?? this.deco,
    warning: warning ?? this.warning,
    danger: danger ?? this.danger,
    mascotSet: mascotSet ?? this.mascotSet,
    themeId: themeId ?? this.themeId,
    themeVersion: themeVersion ?? this.themeVersion,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
    background: background ?? this.background,
    card: card ?? this.card,
    label: label ?? this.label,
    secondaryLabel: secondaryLabel ?? this.secondaryLabel,
    tertiaryLabel: tertiaryLabel ?? this.tertiaryLabel,
    separator: separator ?? this.separator,
    glassTint: glassTint ?? this.glassTint,
    glassBorder: glassBorder ?? this.glassBorder,
    glassSigma: glassSigma ?? this.glassSigma,
    saturation: saturation ?? this.saturation,
    isDark: isDark ?? this.isDark,
  );

  @override
  GlassTokens lerp(GlassTokens? other, double t) {
    if (other == null) return this;
    return GlassTokens(
      // Mã và phiên bản không nội suy được: lấy theo đích khi đã qua nửa đường.
      themeId: t < 0.5 ? themeId : other.themeId,
      themeVersion: t < 0.5 ? themeVersion : other.themeVersion,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      card: Color.lerp(card, other.card, t)!,
      label: Color.lerp(label, other.label, t)!,
      secondaryLabel: Color.lerp(secondaryLabel, other.secondaryLabel, t)!,
      tertiaryLabel: Color.lerp(tertiaryLabel, other.tertiaryLabel, t)!,
      separator: Color.lerp(separator, other.separator, t)!,
      glassTint: Color.lerp(glassTint, other.glassTint, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      glassSigma: ui.lerpDouble(glassSigma, other.glassSigma, t)!,
      saturation: ui.lerpDouble(saturation, other.saturation, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      onHighlight: Color.lerp(onHighlight, other.onHighlight, t)!,
      exam: Color.lerp(exam, other.exam, t)!,
      onExam: Color.lerp(onExam, other.onExam, t)!,
      deco: Color.lerp(deco, other.deco, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      mascotSet: t < 0.5 ? mascotSet : other.mascotSet,
    );
  }

  /// Màu môn học đã chỉnh độ sáng cho đủ tương phản (>= 3:1) trên thẻ.
  ///
  /// Màu môn do người dùng chọn, có thể quá nhạt trên nền trắng hoặc quá tối
  /// trên nền tối. Giữ nguyên sắc màu, chỉ đổi độ sáng.
  Color subjectInk(int colorValue) =>
      readableOn(Color(colorValue).withAlpha(255), card, min: 3.4);

  /// Nền nhạt của ô icon môn học.
  Color subjectFill(int colorValue) =>
      Color.alphaBlend(subjectInk(colorValue).withValues(alpha: 0.16), card);

  /// Màu icon đặt trên ô [subjectFill]: đo với nền ô chứ không đo với nền
  /// thẻ, vì nền ô đã pha màu nên tối/sáng hơn thẻ (L-01).
  Color subjectTileInk(int colorValue) =>
      readableOn(subjectInk(colorValue), subjectFill(colorValue), min: 3.4);
}

/// Tỉ lệ tương phản WCAG giữa hai màu (1 đến 21).
double contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

/// Đổi dần [fg] về đen (nền sáng) hoặc trắng (nền tối) tới khi đủ [min].
///
/// Dùng cho chữ có màu do chỗ gọi truyền vào (nhãn trạng thái, màu môn), để
/// màu nào truyền vào cũng đọc được.
Color readableOn(Color fg, Color bg, {double min = 4.5}) {
  if (contrastRatio(fg, bg) >= min) return fg;
  final towards = bg.computeLuminance() > 0.35
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
  for (var i = 1; i <= 20; i++) {
    final c = Color.lerp(fg, towards, i / 20)!;
    if (contrastRatio(c, bg) >= min) return c;
  }
  return towards;
}

/// Lấy bộ giá trị giao diện từ context.
///
/// Có bản dự phòng để widget vẫn vẽ được khi nằm ngoài [Theme] đã cài token,
/// ví dụ trong test widget lẻ (BR-20.4: luôn có theme dự phòng).
extension GlassTokensX on BuildContext {
  GlassTokens get glass =>
      Theme.of(this).extension<GlassTokens>() ?? _fallbackTokens;
}

/// Dự phòng: bản sáng của theme Little Forest (giống theme mặc định).
const GlassTokens _fallbackTokens = GlassTokens(
  themeId: 'default',
  themeVersion: 2,
  accent: Color(0xFF2E7D32),
  onAccent: Color(0xFFFFFFFF),
  background: Color(0xFFF4F9EF),
  card: Color(0xFFFFFFFF),
  label: Color(0xFF1F2A1C),
  secondaryLabel: Color(0xFF4D5B48),
  tertiaryLabel: Color(0xFF7A8576),
  separator: Color(0xFFDCE8D3),
  glassTint: Color(0xFFFFFFFF),
  glassBorder: Color(0xFFDCE8D3),
  glassSigma: 0,
  saturation: 1,
  isDark: false,
);
