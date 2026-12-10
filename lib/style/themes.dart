import 'package:cupertino_ui/cupertino_ui.dart'
    show NoDefaultCupertinoThemeData;
import 'package:material_ui/material_ui.dart';

import 'mascot.dart';
import 'tokens.dart';

export 'mascot.dart' show MascotArt, MascotPose;

/// Nhóm gợi ý theme (BR-20.2).
///
/// Chỉ để giúp tìm theme cho dễ. **Không** giới hạn theme theo độ tuổi hay giới
/// tính: người dùng chọn theme nào cũng được (BRD 20.2).
enum ThemeGroup { playful, calm, modern, nature }

/// Bảng màu của một chế độ (sáng hoặc tối) trong một theme.
///
/// Mọi cặp chữ/nền đã đo bằng `tool/mockup/palette_check.py`: chữ >= 4,5:1,
/// màu chính và icon >= 3:1. Sửa màu ở đây thì sửa cả file đó rồi chạy lại.
@immutable
class ThemePalette {
  const ThemePalette({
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
    this.grid,
  });

  /// Màu chấm lưới trên nền. Null: nền một màu (ba theme cũ).
  final Color? grid;

  final Color bg;
  final Color surface;
  final Color text;
  final Color text2;
  final Color primary;
  final Color onPrimary;

  /// Nền nhấn nhẹ (tiết đang học, thẻ kiểm tra) và chữ đặt trên nó.
  final Color accent;
  final Color onAccent;
  final Color line;

  /// Màu trang trí, không dùng cho chữ.
  final Color deco;
}

/// Mô tả một theme: phần dữ liệu, không phải code.
///
/// Thêm theme mới chỉ là thêm một [ThemeSpec] vào [ThemeCatalog.all]. Không
/// phải sửa logic nghiệp vụ hay bất kỳ màn hình nào (BR-20.4).
@immutable
class ThemeSpec {
  const ThemeSpec({
    required this.id,
    required this.version,
    required this.group,
    required this.light,
    required this.dark,
    this.shape = ThemeShape.rounded,
  });

  /// Hình dạng (bo góc, viền, bóng, phông nhãn). Mặc định là hình dạng của ba
  /// theme cũ, nên theme cũ không phải khai gì thêm.
  final ThemeShape shape;

  /// Mã định danh lưu vào hồ sơ. **Không đổi** sau khi đã phát hành, vì hồ sơ
  /// cũ lưu mã này (BR-20.4).
  final String id;
  final int version;
  final ThemeGroup group;

  final ThemePalette light;
  final ThemePalette dark;

  Color get accentLight => light.primary;
  Color get accentDark => dark.primary;

  /// Thư mục ảnh linh vật của theme (xem [MascotArt.setByTheme]).
  String get mascotSet => MascotArt.setFor(id);

  /// Tính bộ giá trị giao diện cho một chế độ sáng/tối.
  ///
  /// Không còn kính mờ: [GlassTokens.glassSigma] luôn bằng 0 và lớp "kính"
  /// chỉ là nền đặc [ThemePalette.surface]. Máy cũ của học sinh không phải
  /// làm mờ nền nữa.
  ///
  /// [highContrast] bật khi máy đang dùng "Tăng độ tương phản" (iOS: Cài đặt >
  /// Trợ năng > Cỡ hiển thị & chữ). Xem [GlassTokens.highContrast].
  GlassTokens tokens({required bool dark, bool highContrast = false}) {
    final p = dark ? this.dark : light;
    final base = GlassTokens(
      themeId: id,
      themeVersion: version,
      accent: p.primary,
      onAccent: p.onPrimary,
      background: p.bg,
      card: p.surface,
      label: p.text,
      secondaryLabel: p.text2,
      // Chữ "mờ" vẫn phải đọc được, nên dùng đúng màu chữ phụ (>= 4,5:1).
      tertiaryLabel: p.text2,
      separator: p.line,
      glassTint: p.surface,
      glassBorder: p.line,
      glassSigma: 0,
      saturation: 1,
      isDark: dark,
      highlight: p.accent,
      onHighlight: p.onAccent,
      // Màu riêng của bài kiểm tra (B8), dùng chung một tông cho mọi theme như
      // [warning]: tím nhạt khi sáng, chàm đậm khi tối. Không trùng với vàng
      // "đang học" (highlight) ở bất kỳ theme nào.
      // Tím nhạt đủ đậm để khác rõ hồng nhạt của Sweet Bloom (khoảng cách màu
      // trên 30), vẫn cho chữ 4A2C85 đạt khoảng 7:1.
      exam: dark ? const Color(0xFF2B2A57) : const Color(0xFFDCD3F5),
      onExam: dark ? const Color(0xFFD6D3FF) : const Color(0xFF4A2C85),
      deco: p.deco,
      warning: dark ? const Color(0xFFFF9466) : const Color(0xFFC2410C),
      danger: dark ? const Color(0xFFFF8A80) : const Color(0xFFB3261E),
      mascotSet: mascotSet,
      shape: shape,
      grid: p.grid,
    );
    return highContrast ? base.highContrast() : base;
  }
}

/// Danh sách theme có trong app.
///
/// Theme là tài nguyên đóng gói sẵn trong app ở giai đoạn này (BR-20.4), nên
/// không tải gì từ mạng và không chạy mã từ bên ngoài.
abstract final class ThemeCatalog {
  /// Theme dùng khi hồ sơ chưa chọn, hoặc khi mã theme đã lưu không còn tồn
  /// tại (BR-20.4: luôn phải có theme dự phòng).
  static const String defaultId = 'default';

  static const String bloomId = 'bloom';
  static const String explorerId = 'explorer';
  static const String pixelId = 'pixel';

  /// Ba theme, mỗi theme có bản sáng và bản tối. Tên không theo giới tính.
  static const List<ThemeSpec> all = [
    ThemeSpec(
      id: defaultId, // Little Forest
      version: 2,
      group: ThemeGroup.nature,
      light: ThemePalette(
        bg: Color(0xFFF4F9EF),
        surface: Color(0xFFFFFFFF),
        text: Color(0xFF1F2A1C),
        text2: Color(0xFF4D5B48),
        primary: Color(0xFF2E7D32),
        onPrimary: Color(0xFFFFFFFF),
        accent: Color(0xFFFFF4D6),
        onAccent: Color(0xFF7A4E00),
        line: Color(0xFFDCE8D3),
        deco: Color(0xFFCFE8B5),
      ),
      dark: ThemePalette(
        bg: Color(0xFF101A12),
        surface: Color(0xFF1A271C),
        text: Color(0xFFEEF5EA),
        text2: Color(0xFFB4C4AE),
        primary: Color(0xFF7FD48A),
        onPrimary: Color(0xFF0C2410),
        accent: Color(0xFF3A3214),
        onAccent: Color(0xFFFFD27A),
        line: Color(0xFF2A3A2C),
        deco: Color(0xFF2F4A2A),
      ),
    ),
    ThemeSpec(
      id: bloomId, // Sweet Bloom
      version: 1,
      group: ThemeGroup.playful,
      light: ThemePalette(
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
      ),
      dark: ThemePalette(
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
      ),
    ),
    ThemeSpec(
      id: explorerId, // Brave Explorer
      version: 1,
      group: ThemeGroup.modern,
      light: ThemePalette(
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
      ),
      dark: ThemePalette(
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
      ),
    ),
    // Pixel Pop: Neo-brutalism + retro pixel (ảnh mẫu bản 2). Thêm ở CUỐI danh
    // sách để thứ tự ba theme cũ không đổi. Màu lấy từ neo_lib.py.
    //
    // `primary` hay dùng làm MÀU CHỮ (link "Xem tuần", nhãn tab đang chọn), nên
    // là màu mực, không phải vàng: vàng trên nền kem chỉ đạt khoảng 1,4:1.
    // Vàng/hồng chỉ dùng làm khối nền có viền ([ThemeShape.pixel]).
    ThemeSpec(
      id: pixelId,
      version: 1,
      group: ThemeGroup.playful,
      shape: ThemeShape.pixel,
      light: ThemePalette(
        bg: Color(0xFFFFF6E5),
        surface: Color(0xFFFFFFFF),
        text: Color(0xFF111111),
        text2: Color(0xFF544A3C),
        primary: Color(0xFF111111),
        onPrimary: Color(0xFFFFD23F),
        accent: Color(0xFFFFD23F),
        onAccent: Color(0xFF111111),
        line: Color(0xFF111111),
        // Nền khung ảnh đại diện mặc định (tím, như ảnh mẫu bản 2).
        deco: Color(0xFFBE9CFF),
        grid: Color(0xFFECDEC4),
      ),
      dark: ThemePalette(
        bg: Color(0xFF16141E),
        surface: Color(0xFF262332),
        text: Color(0xFFFAF4E8),
        text2: Color(0xFFC8C0D2),
        primary: Color(0xFFFAF4E8),
        onPrimary: Color(0xFF16141E),
        accent: Color(0xFFFFD23F),
        onAccent: Color(0xFF111111),
        line: Color(0xFFFAF4E8),
        deco: Color(0xFFBE9CFF),
        grid: Color(0xFF2C283A),
      ),
    ),
  ];

  /// Mã theme cũ (bản có 8 theme màu) đổi sang theme mới gần giống nhất.
  /// Hồ sơ cũ vẫn lưu mã cũ; chỉ đổi lúc hiển thị, không sửa dữ liệu.
  static const Map<String, String> legacyIds = {
    'blossom': bloomId,
    'ink': explorerId,
    'ocean': explorerId,
    'mint': defaultId,
    'leaf': defaultId,
    'sunrise': defaultId,
    'grape': defaultId,
  };

  /// Mã theme thật sẽ dùng cho [id] (đã đổi mã cũ, mã lạ về mặc định).
  static String resolveId(String? id) => byId(id).id;

  /// Tìm theme theo mã. Mã cũ được đổi theo [legacyIds]; mã lạ hoặc rỗng thì
  /// trả về theme mặc định, để app không bao giờ lỗi vì theme không hợp lệ
  /// (BR-20.4).
  static ThemeSpec byId(String? id) {
    final key = legacyIds[id] ?? id;
    for (final t in all) {
      if (t.id == key) return t;
    }
    return all.first;
  }

  static List<ThemeSpec> inGroup(ThemeGroup group) =>
      all.where((t) => t.group == group).toList();
}

/// Dựng [ThemeData] từ một theme và chế độ sáng/tối.
///
/// Chỉ ảnh hưởng cách trình bày; không chạm vào dữ liệu hay nghiệp vụ
/// (BRD quy tắc 7.10).
///
/// [highContrast]: máy bật "Tăng độ tương phản" thì viền và chữ phụ đậm hơn.
/// [reduceMotion]: máy bật "Giảm chuyển động". Từ Đợt 2, hiệu ứng chạm luôn là
/// [NoSplash] (không gợn sóng) nên tham số này không còn đổi hiệu ứng chạm;
/// giữ lại để chỗ gọi không phải đổi và để dùng cho thay đổi sau. Cả hai tham
/// số mặc định tắt.
ThemeData buildAppTheme(
  ThemeSpec spec, {
  required bool dark,
  bool highContrast = false,
  bool reduceMotion = false,
}) {
  final t = spec.tokens(dark: dark, highContrast: highContrast);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: t.accent,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: t.accent,
        onPrimary: t.onAccent,
        surface: t.background,
        // Chữ lỗi (errorText của ô nhập) phải >= 4,5:1 trên mọi theme (L-03).
        error: t.danger,
        onError: dark ? const Color(0xFF3B0A06) : const Color(0xFFFFFFFF),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: dark ? Brightness.dark : Brightness.light,
    colorScheme: scheme,
    scaffoldBackgroundColor: t.background,
    // Nunito có đủ dấu tiếng Việt. Dấu chồng (ế, ộ, ữ) cần khoảng dòng rộng,
    // nên không bóp line height xuống dưới 1,2.
    fontFamily: 'Nunito',
    extensions: [t],
    dividerColor: t.separator,
    // Chạm không có gợn sóng kiểu Android (InkSparkle): iOS không có hiệu ứng
    // này. Phản hồi khi chạm là một lớp màu nhẹ phủ lên chỗ đang nhấn giữ
    // (highlightColor), nên người dùng vẫn thấy mình đã chạm trúng.
    // Chữ và icon nằm trên lớp phủ này vẫn đọc được: lớp phủ chỉ 8% màu chữ.
    splashFactory: NoSplash.splashFactory,
    highlightColor: t.label.withValues(alpha: 0.08),
    // Công tắc `.adaptive` trên iOS vẽ kiểu iOS và mặc định tô xanh lá hệ
    // thống. `applyThemeToAll` bắt nó dùng màu chủ đạo của theme (`primary`, đã
    // đặt là `t.accent` ở trên), nên công tắc bật vẫn đúng màu từng theme. Trên
    // nền tảng khác, `switchTheme` bên dưới vẫn là thứ quyết định màu.
    cupertinoOverrideTheme: const NoDefaultCupertinoThemeData(
      applyThemeToAll: true,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      foregroundColor: t.label,
      titleTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w800,
        color: t.label,
      ),
    ),
    textTheme: _textTheme(t.label, t.secondaryLabel),
    // Pixel Pop (t.square): góc vuông, viền mảnh màu chữ chính. Ba theme cũ
    // giữ đúng hình squircle như trước.
    cardTheme: CardThemeData(
      color: t.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: t.square
          ? t.box(0, side: t.thin())
          : const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(Radii.card)),
            ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      shape: t.square
          ? t.box(0, raised: true)
          : const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.all(Radius.circular(Radii.dialog)),
            ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      shape: t.square
          ? Border(top: t.strong)
          : const RoundedSuperellipseBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(Radii.sheet),
              ),
            ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        // Pixel Pop: nút chính là khối vàng chữ đen, viền dày, bóng đặc.
        backgroundColor: t.square ? t.blockFill : t.accent,
        foregroundColor: t.square ? t.onBlockFill : t.onAccent,
        // Apple yêu cầu vùng bấm tối thiểu 44x44pt.
        minimumSize: const Size(0, Insets.minTouch),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        shape: t.square
            ? t.box(0, raised: true)
            : const RoundedSuperellipseBorder(
                borderRadius: BorderRadius.all(Radius.circular(Radii.control)),
              ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: t.accent,
        minimumSize: const Size(0, Insets.minTouch),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: t.square
          ? t.card
          : (dark ? const Color(0x5C787880) : const Color(0x1F787880)),
      // Pixel Pop: ô nhập góc vuông, viền mảnh màu chữ chính, viền dày khi
      // đang gõ. Theme cũ: đúng như trước (không viền, bo góc).
      border: t.square
          ? OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: t.thin(),
            )
          : const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(Radii.control)),
              borderSide: BorderSide.none,
            ),
      enabledBorder: t.square
          ? OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: t.thin(),
            )
          : const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(Radii.control)),
              borderSide: BorderSide.none,
            ),
      focusedBorder: t.square
          ? OutlineInputBorder(
              borderRadius: BorderRadius.zero,
              borderSide: t.strong,
            )
          : null,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Insets.md,
        vertical: Insets.md,
      ),
      errorStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: t.danger,
      ),
      errorMaxLines: 3,
    ),
    // Thanh thẻ dưới: nền đặc, chữ 13pt, không có lớp mờ.
    // Pixel Pop: tab đang chọn là khối vàng góc vuông, viền dày, bóng đặc;
    // icon và chữ màu mực. Chữ dưới tab vẫn Nunito 13pt (không dùng phông
    // pixel). Theme cũ: đúng như trước (indicatorShape null = mặc định).
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      indicatorColor: t.square ? t.blockFill : t.accent.withValues(alpha: 0.14),
      indicatorShape: t.square ? t.box(0, raised: true) : null,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => IconThemeData(
          size: 28,
          color: s.contains(WidgetState.selected)
              ? (t.square ? t.onBlockFill : t.accent)
              : t.secondaryLabel,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => TextStyle(
          fontFamily: 'Nunito',
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: s.contains(WidgetState.selected)
              ? (t.square ? t.label : t.accent)
              : t.secondaryLabel,
        ),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: t.card,
      indicatorColor: t.square ? t.blockFill : t.accent.withValues(alpha: 0.14),
      indicatorShape: t.square ? t.box(0, raised: true) : null,
      selectedIconTheme: IconThemeData(
        color: t.square ? t.onBlockFill : t.accent,
        size: 28,
      ),
      unselectedIconTheme: IconThemeData(color: t.secondaryLabel, size: 28),
      selectedLabelTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 15,
        fontWeight: FontWeight.w800,
        color: t.accent,
      ),
      unselectedLabelTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: t.secondaryLabel,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: t.label,
      contentTextStyle: TextStyle(
        fontFamily: 'Nunito',
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: t.background,
      ),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: t.secondaryLabel,
      textColor: t.label,
      minVerticalPadding: Insets.sm,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? Colors.white : null,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? t.accent : null,
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: t.square
            ? WidgetStatePropertyAll(t.box(0, side: t.thin()))
            : const WidgetStatePropertyAll(
                RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.all(Radius.circular(Radii.chip)),
                ),
              ),
      ),
    ),
    // Chip (Ngày/Tuần ở màn Xuất và in): Pixel Pop góc vuông, viền mảnh, mục
    // đang chọn nền vàng. Theme cũ: null = giữ mặc định như trước.
    chipTheme: t.square
        ? ChipThemeData(
            shape: t.box(0, side: t.thin()),
            side: t.thin(),
            backgroundColor: t.card,
            selectedColor: t.blockFill,
            labelStyle: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: t.label,
            ),
            secondaryLabelStyle: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: t.onBlockFill,
            ),
          )
        : null,
  );
}

/// Thang chữ theo Dynamic Type của iOS: cỡ và khoảng dòng đúng như HIG.
TextTheme _textTheme(Color label, Color secondary) {
  TextStyle s(
    double size,
    double lineHeight,
    FontWeight weight, {
    Color? color,
  }) => TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    color: color ?? label,
  );

  return TextTheme(
    // Large Title 34/41.
    displayLarge: s(34, 41, FontWeight.w900),
    // Title 1 28/34, Title 2 22/28, Title 3 20/25.
    headlineLarge: s(28, 34, FontWeight.w800),
    headlineMedium: s(22, 28, FontWeight.w800),
    headlineSmall: s(20, 25, FontWeight.w700),
    // Headline 17/22 semibold.
    titleLarge: s(17, 22, FontWeight.w700),
    titleMedium: s(16, 21, FontWeight.w600),
    // Subhead 15/20.
    titleSmall: s(15, 20, FontWeight.w600),
    // Body 17/22.
    bodyLarge: s(17, 22, FontWeight.w400),
    // Callout 16/21.
    bodyMedium: s(16, 21, FontWeight.w400),
    // Footnote 13/18.
    bodySmall: s(13, 18, FontWeight.w400, color: secondary),
    labelLarge: s(15, 20, FontWeight.w700),
    // Chữ phụ nhỏ nhất của app là 13pt (Footnote). Không dùng Caption 11–12pt:
    // học sinh đọc trên máy cũ, chữ 11pt quá nhỏ (báo cáo A-13).
    labelMedium: s(13, 18, FontWeight.w700, color: secondary),
    labelSmall: s(13, 18, FontWeight.w600, color: secondary),
  );
}
