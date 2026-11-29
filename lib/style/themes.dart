import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Nhóm gợi ý theme (BR-20.2).
///
/// Chỉ để giúp tìm theme cho dễ. **Không** giới hạn theme theo độ tuổi hay giới
/// tính: người dùng chọn theme nào cũng được (BRD 20.2).
enum ThemeGroup { playful, calm, modern, nature }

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
    required this.accentLight,
    required this.accentDark,
    this.onAccent = Colors.white,
    this.sigma = Blur.regular,
    this.saturation = 1.6,
  });

  /// Mã định danh lưu vào hồ sơ. **Không đổi** sau khi đã phát hành, vì hồ sơ
  /// cũ lưu mã này (BR-20.4).
  final String id;
  final int version;
  final ThemeGroup group;

  final Color accentLight;
  final Color accentDark;
  final Color onAccent;
  final double sigma;
  final double saturation;

  /// Tính bộ giá trị giao diện cho một chế độ sáng/tối.
  GlassTokens tokens({required bool dark}) => GlassTokens(
    themeId: id,
    themeVersion: version,
    accent: dark ? accentDark : accentLight,
    onAccent: onAccent,
    background: dark ? AppleColors.groupedBgDark : AppleColors.groupedBgLight,
    card: dark ? AppleColors.cardDark : AppleColors.cardLight,
    label: dark ? AppleColors.labelDark : AppleColors.labelLight,
    secondaryLabel: dark
        ? AppleColors.secondaryLabelDark
        : AppleColors.secondaryLabelLight,
    tertiaryLabel: dark
        ? AppleColors.tertiaryLabelDark
        : AppleColors.tertiaryLabelLight,
    separator: dark ? AppleColors.separatorDark : AppleColors.separatorLight,
    glassTint: dark ? const Color(0x6B1C1C1E) : const Color(0x9EFFFFFF),
    glassBorder: dark ? const Color(0x38FFFFFF) : const Color(0x8CFFFFFF),
    glassSigma: sigma,
    saturation: saturation,
    isDark: dark,
  );
}

/// Danh sách theme có trong app.
///
/// Theme là tài nguyên đóng gói sẵn trong app ở giai đoạn này (BR-20.4), nên
/// không tải gì từ mạng và không chạy mã từ bên ngoài.
abstract final class ThemeCatalog {
  /// Theme dùng khi hồ sơ chưa chọn, hoặc khi mã theme đã lưu không còn tồn
  /// tại (BR-20.4: luôn phải có theme dự phòng).
  static const String defaultId = 'default';

  static const List<ThemeSpec> all = [
    ThemeSpec(
      id: defaultId,
      version: 1,
      group: ThemeGroup.calm,
      accentLight: AppleColors.tealLight,
      accentDark: AppleColors.tealDark,
    ),
    ThemeSpec(
      id: 'ocean',
      version: 1,
      group: ThemeGroup.calm,
      accentLight: AppleColors.blueLight,
      accentDark: AppleColors.blueDark,
    ),
    ThemeSpec(
      id: 'mint',
      version: 1,
      group: ThemeGroup.nature,
      accentLight: AppleColors.mintLight,
      accentDark: AppleColors.mintDark,
    ),
    ThemeSpec(
      id: 'leaf',
      version: 1,
      group: ThemeGroup.nature,
      accentLight: AppleColors.greenLight,
      accentDark: AppleColors.greenDark,
    ),
    ThemeSpec(
      id: 'sunrise',
      version: 1,
      group: ThemeGroup.playful,
      accentLight: AppleColors.orangeLight,
      accentDark: AppleColors.orangeDark,
    ),
    ThemeSpec(
      id: 'blossom',
      version: 1,
      group: ThemeGroup.playful,
      accentLight: AppleColors.pinkLight,
      accentDark: AppleColors.pinkDark,
    ),
    ThemeSpec(
      id: 'grape',
      version: 1,
      group: ThemeGroup.playful,
      accentLight: AppleColors.purpleLight,
      accentDark: AppleColors.purpleDark,
    ),
    ThemeSpec(
      id: 'ink',
      version: 1,
      group: ThemeGroup.modern,
      accentLight: AppleColors.indigoLight,
      accentDark: AppleColors.indigoDark,
    ),
  ];

  /// Tìm theme theo mã. Mã lạ hoặc rỗng thì trả về theme mặc định, để app
  /// không bao giờ lỗi vì theme không hợp lệ (BR-20.4).
  static ThemeSpec byId(String? id) {
    for (final t in all) {
      if (t.id == id) return t;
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
ThemeData buildAppTheme(ThemeSpec spec, {required bool dark}) {
  final t = spec.tokens(dark: dark);
  final scheme =
      ColorScheme.fromSeed(
        seedColor: t.accent,
        brightness: dark ? Brightness.dark : Brightness.light,
      ).copyWith(
        primary: t.accent,
        onPrimary: t.onAccent,
        surface: t.background,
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
    splashFactory: InkSparkle.splashFactory,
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
    cardTheme: CardThemeData(
      color: t.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.card)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.dialog)),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: t.card,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Radii.sheet),
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.accent,
        foregroundColor: t.onAccent,
        // Apple yêu cầu vùng bấm tối thiểu 44x44pt.
        minimumSize: const Size(0, Insets.minTouch),
        textStyle: const TextStyle(
          fontFamily: 'Nunito',
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        shape: const RoundedSuperellipseBorder(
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
      fillColor: dark ? const Color(0x5C787880) : const Color(0x1F787880),
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.control)),
        borderSide: BorderSide.none,
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(Radii.control)),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: Insets.md,
        vertical: Insets.md,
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
        shape: const WidgetStatePropertyAll(
          RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.chip)),
          ),
        ),
      ),
    ),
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
    // Caption 1 12/16, Caption 2 11/13.
    labelMedium: s(12, 16, FontWeight.w600, color: secondary),
    labelSmall: s(11, 13, FontWeight.w600, color: secondary),
  );
}
