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

  /// Thẻ tiêu đề lớn ở đầu màn Trang chủ (thẻ "Hôm nay có N tiết").
  static const double banner = 24;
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

/// Hình dạng của một theme: bo góc, độ dày viền, bóng đặc, phông nhãn, nền.
///
/// Mọi giá trị mặc định bằng ĐÚNG giá trị ba theme cũ đang dùng (góc squircle
/// theo [Radii], viền 1pt, không bóng, nhãn Nunito, nền một màu). Theme cũ
/// dùng [ThemeShape.rounded] nên giữ nguyên từng điểm ảnh.
@immutable
class ThemeShape {
  const ThemeShape({
    this.radiusScale = 1,
    this.borderWidth = 1,
    this.strongBorderWidth,
    this.shadowOffset = 0,
    this.labelFont,
    this.dotGrid = false,
    this.solidSubjects = false,
    this.fill,
    this.onFill,
    this.fill2,
    this.fillNow,
  });

  /// Ba theme cũ: góc bo, viền mảnh, không bóng.
  static const ThemeShape rounded = ThemeShape();

  /// Pixel Pop (Neo-brutalism + pixel, bản 2 của ảnh mẫu).
  static const ThemeShape pixel = ThemeShape(
    radiusScale: 0,
    borderWidth: 1.4,
    strongBorderWidth: 2.5,
    shadowOffset: 4,
    labelFont: pixelFont,
    dotGrid: true,
    solidSubjects: true,
    fill: Color(0xFFFFD23F),
    onFill: Color(0xFF111111),
    fill2: Color(0xFFFF7AA7),
    fillNow: Color(0xFFB0EE5C),
  );

  /// Tên họ phông pixel khai trong pubspec.yaml (Tiny5, giấy phép OFL).
  static const String pixelFont = 'Tiny5';

  /// Nhân với mọi bán kính góc. 1 = như cũ, 0 = góc vuông.
  final double radiusScale;

  /// Độ dày viền mảnh của thẻ và nút thường.
  final double borderWidth;

  /// Độ dày viền nổi (tiết đang học, ngày đang chọn, nút chính). Null: mỗi chỗ
  /// giữ độ dày riêng như cũ.
  final double? strongBorderWidth;

  /// Độ lệch của bóng đặc (sang phải và xuống dưới), không làm mờ. 0 = không
  /// có bóng. Chỉ phần có viền nổi mới có bóng.
  final double shadowOffset;

  /// Phông cho nhãn ngắn viết hoa. Null: giữ Nunito như cũ.
  final String? labelFont;

  /// Nền có lưới chấm thưa (24pt).
  final bool dotGrid;

  /// Ô môn học là khối màu đặc có viền, thay cho nền nhạt.
  final bool solidSubjects;

  /// Màu khối nhấn (nút chính, mục đang chọn). Null: dùng màu nhấn của theme.
  final Color? fill;
  final Color? onFill;

  /// Khối nhấn thứ hai (ngày đang chọn). Null: như [fill].
  final Color? fill2;

  /// Khối "đang học". Null: như [fill].
  final Color? fillNow;

  /// Theme có kiểu khối (viền dày, bóng đặc) hay không.
  bool get isBlock => shadowOffset > 0;
}

/// Màu chữ đặt trên một ô màu đặc (ô màu môn, khối nhấn).
///
/// Thử theo thứ tự: mực `#111111`, trắng, rồi đen tuyền; lấy màu đầu tiên đạt
/// [min]. Đen tuyền hoặc trắng luôn đạt ít nhất 4,58:1 với mọi màu nền, nên
/// hàm luôn trả về màu đủ tương phản.
Color inkOnColor(Color bg, {double min = 4.5}) {
  final solid = bg.withAlpha(255);
  const candidates = [Color(0xFF111111), Color(0xFFFFFFFF), Color(0xFF000000)];
  for (final c in candidates) {
    if (contrastRatio(c, solid) >= min) return c;
  }
  return contrastRatio(const Color(0xFF000000), solid) >=
          contrastRatio(const Color(0xFFFFFFFF), solid)
      ? const Color(0xFF000000)
      : const Color(0xFFFFFFFF);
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
    this.shape = ThemeShape.rounded,
    this.grid,
  });

  /// Hình dạng của theme (bo góc, viền, bóng, phông nhãn). Mặc định là hình
  /// dạng của ba theme cũ.
  final ThemeShape shape;

  /// Màu chấm lưới trên nền (chỉ khi [ThemeShape.dotGrid]). Chỉ để trang trí.
  final Color? grid;

  /// Bán kính góc theo theme: theme cũ giữ nguyên, theme góc vuông ra 0.
  double r(double radius) => radius * shape.radiusScale;

  /// Viền mảnh của thẻ và nút thường. Theme cũ: đúng `BorderSide(color: c)`.
  BorderSide thin([Color? color]) =>
      BorderSide(color: color ?? separator, width: shape.borderWidth);

  /// Viền nổi màu chữ chính, chỉ dùng khi [ThemeShape.isBlock].
  BorderSide get strong =>
      BorderSide(color: label, width: shape.strongBorderWidth ?? 2.5);

  /// Bóng đặc lệch sang phải và xuống dưới, không mờ. Null khi theme không có
  /// bóng, nên theme cũ không đổi gì.
  List<BoxShadow>? get blockShadow => shape.isBlock
      ? [
          BoxShadow(
            color: label,
            offset: Offset(shape.shadowOffset, shape.shadowOffset),
          ),
        ]
      : null;

  /// Khối nhấn (nút chính, mục đang chọn) và chữ trên nó.
  Color get blockFill => shape.fill ?? accent;
  Color get onBlockFill => shape.onFill ?? onAccent;

  /// Khối nhấn thứ hai (ngày đang chọn, nhãn "Đang học" trên thẻ vàng). Theme
  /// cũ: đúng màu nhấn như trước.
  Color get selectFill => shape.fill2 ?? accent;
  Color get onSelectFill => shape.onFill ?? onAccent;

  /// Nhãn ngắn: viết hoa khi theme có phông nhãn riêng.
  String caps(String s) => shape.labelFont == null ? s : s.toUpperCase();

  /// Nhãn VoiceOver cho chữ đã viết hoa bằng [caps]: đọc chữ thường gốc.
  /// Null khi chữ không đổi, để theme cũ không thêm lớp Semantics nào.
  String? capsSemantics(String s) => caps(s) == s ? null : s;

  /// Kiểu chữ nhãn ngắn viết hoa ("ĐANG HỌC", "BUỔI SÁNG"). Theme có phông
  /// pixel: phông pixel, không nhỏ hơn 13pt. Theme khác: trả lại đúng
  /// [fallback], nên theme cũ không đổi.
  ///
  /// Cỡ mặc định 16pt: một ô pixel của Tiny5 khi đó rộng đúng 2pt, nét chữ sắc
  /// trên màn @2x và @3x. Dòng cao 1,45 để dấu chồng (Ễ, Ỗ) không chạm dòng trên.
  TextStyle pixelLabel(TextStyle fallback, {double size = 16}) {
    final font = shape.labelFont;
    if (font == null) return fallback;
    return fallback.copyWith(
      fontFamily: font,
      fontSize: size < 13 ? 13 : size,
      fontWeight: FontWeight.w400,
      letterSpacing: 0.5,
      height: 1.45,
    );
  }

  /// Theme góc vuông (Pixel Pop).
  bool get square => shape.radiusScale == 0;

  /// Hình của thẻ hoặc nút bo góc [radius].
  ///
  /// Theme cũ: đúng `RoundedSuperellipseBorder(borderRadius:
  /// BorderRadius.circular(radius), side: side)` như trước. Theme góc vuông:
  /// hình chữ nhật góc 0; viền thường dày ít nhất [ThemeShape.borderWidth];
  /// [raised] thì viền nổi màu chữ chính (bóng đặc vẽ bằng [lift]).
  OutlinedBorder box(
    double radius, {
    BorderSide side = BorderSide.none,
    bool raised = false,
  }) => square
      ? _block(side, raised)
      : RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(radius),
          side: side,
        );

  /// Hình viên thuốc. Theme cũ: đúng `StadiumBorder(side: side)`.
  OutlinedBorder pill({
    BorderSide side = BorderSide.none,
    bool raised = false,
  }) => square ? _block(side, raised) : StadiumBorder(side: side);

  /// Hình tròn. Theme cũ: đúng `CircleBorder(side: side)`.
  OutlinedBorder circle({
    BorderSide side = BorderSide.none,
    bool raised = false,
  }) => square ? _block(side, raised) : CircleBorder(side: side);

  /// Góc vuông. [raised]: viền nổi và bóng đặc vẽ ngay trong [BlockBorder].
  OutlinedBorder _block(BorderSide side, bool raised) {
    if (raised && shape.isBlock) {
      return BlockBorder(
        side: strong,
        shadow: shape.shadowOffset,
        shadowColor: label,
      );
    }
    final thick =
        side.style == BorderStyle.none || side.width >= shape.borderWidth
        ? side
        : side.copyWith(width: shape.borderWidth);
    return BlockBorder(side: thick);
  }

  /// Cách cắt của `Material` có hình [box]. Theme cũ: `Clip.antiAlias` như
  /// trước. Theme góc vuông: không cắt, để bóng đặc nằm ngoài hình vẫn hiện
  /// (hình chữ nhật không cần cắt nội dung).
  Clip get clip => square ? Clip.none : Clip.antiAlias;

  /// Bọc [child] bằng bóng đặc khi theme có bóng và [on] bật.
  ///
  /// Theme cũ (không bóng) trả lại ĐÚNG [child], không thêm widget nào, nên
  /// cây widget và điểm ảnh không đổi. Bóng nằm sau [child]; [child] có nền
  /// đặc nên chỉ còn thấy dải bóng lệch phải và xuống dưới.
  Widget lift(Widget child, {bool on = true}) {
    final s = blockShadow;
    if (!on || s == null) return child;
    return DecoratedBox(
      decoration: BoxDecoration(boxShadow: s),
      child: child,
    );
  }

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
    ThemeShape? shape,
    Color? grid,
  }) => GlassTokens(
    shape: shape ?? this.shape,
    grid: grid ?? this.grid,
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
      // Hình dạng không nội suy: đổi hẳn khi đã qua nửa đường.
      shape: t < 0.5 ? shape : other.shape,
      grid: t < 0.5 ? grid : other.grid,
    );
  }

  /// Mức tương phản mục tiêu của đường kẻ và viền thẻ khi máy bật "Tăng độ
  /// tương phản". WCAG đòi tối thiểu 3:1 cho thành phần giao diện; đặt 3,2 để
  /// còn dư khi làm tròn màu.
  static const double highContrastLine = 3.2;

  /// Bản "Tăng độ tương phản" của bộ giá trị này (cài đặt Trợ năng của iOS).
  ///
  /// Đổi đúng ba thứ, giữ nguyên mọi màu khác để diện mạo theme không đổi:
  /// - [separator] và [glassBorder]: đậm lên cho đạt [highContrastLine] so với
  ///   cả nền thẻ lẫn nền trang. Ở chế độ thường, viền thẻ chỉ đạt khoảng
  ///   1,2 đến 1,3:1 nên người thị lực kém khó thấy ranh giới.
  /// - [secondaryLabel] và [tertiaryLabel]: dùng luôn màu chữ chính [label].
  ///
  /// Màu viền không chọn tay cho từng theme: lấy màu viền cũ rồi đẩy dần về
  /// đen (nền sáng) hoặc trắng (nền tối) bằng [readableOn] tới khi đủ mức,
  /// nên giữ được sắc của theme và mọi theme thêm sau cũng tự đạt.
  GlassTokens highContrast() {
    final line = readableOn(
      readableOn(separator, background, min: highContrastLine),
      card,
      min: highContrastLine,
    );
    return copyWith(
      separator: line,
      glassBorder: line,
      secondaryLabel: label,
      tertiaryLabel: label,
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

/// Viền góc vuông kiểu khối (Neo-brutalism): viền đặc, kèm bóng đặc lệch
/// [shadow] pt sang phải và xuống dưới, không làm mờ.
///
/// Bóng vẽ ngay trong viền nên `Material`, `ShapeDecoration` và nút đều có
/// bóng mà không phải bọc thêm widget. Viền được vẽ SAU nền, nên bóng chỉ vẽ
/// hai dải nằm ngoài hình (bên phải và bên dưới), không đè lên nội dung.
/// `Material` dùng hình này phải để `clipBehavior: Clip.none` (xem
/// [GlassTokens.clip]) thì dải bóng mới không bị cắt.
@immutable
class BlockBorder extends OutlinedBorder {
  const BlockBorder({
    super.side,
    this.shadow = 0,
    this.shadowColor = const Color(0xFF111111),
  });

  /// Độ lệch của bóng (pt). 0 = không có bóng.
  final double shadow;
  final Color shadowColor;

  RoundedRectangleBorder get _rect => RoundedRectangleBorder(side: side);

  @override
  EdgeInsetsGeometry get dimensions => _rect.dimensions;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _rect.getInnerPath(rect, textDirection: textDirection);

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _rect.getOuterPath(rect, textDirection: textDirection);

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) => canvas.drawRect(rect, paint);

  @override
  bool get preferPaintInterior => true;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (shadow > 0) {
      final p = Paint()..color = shadowColor;
      // Dải phải và dải dưới, liền nhau thành hình chữ L.
      canvas.drawRect(
        Rect.fromLTRB(
          rect.right,
          rect.top + shadow,
          rect.right + shadow,
          rect.bottom + shadow,
        ),
        p,
      );
      canvas.drawRect(
        Rect.fromLTRB(
          rect.left + shadow,
          rect.bottom,
          rect.right,
          rect.bottom + shadow,
        ),
        p,
      );
    }
    _rect.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  BlockBorder copyWith({
    BorderSide? side,
    double? shadow,
    Color? shadowColor,
  }) => BlockBorder(
    side: side ?? this.side,
    shadow: shadow ?? this.shadow,
    shadowColor: shadowColor ?? this.shadowColor,
  );

  @override
  ShapeBorder scale(double t) => BlockBorder(
    side: side.scale(t),
    shadow: shadow * t,
    shadowColor: shadowColor,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is BlockBorder) {
      return BlockBorder(
        side: BorderSide.lerp(a.side, side, t),
        shadow: ui.lerpDouble(a.shadow, shadow, t)!,
        shadowColor: Color.lerp(a.shadowColor, shadowColor, t)!,
      );
    }
    return super.lerpFrom(a, t);
  }

  @override
  bool operator ==(Object other) =>
      other is BlockBorder &&
      other.side == side &&
      other.shadow == shadow &&
      other.shadowColor == shadowColor;

  @override
  int get hashCode => Object.hash(side, shadow, shadowColor);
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
