import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../style/themes.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Chọn giao diện (BR-20).
///
/// Danh sách lấy thẳng từ [ThemeCatalog.all], nên thêm theme mới vào danh mục
/// là màn hình này tự có thêm lựa chọn, không phải sửa gì ở đây (BR-20.4).
class ThemePickerScreen extends StatefulWidget {
  const ThemePickerScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ThemePickerScreen> createState() => _ThemePickerScreenState();
}

class _ThemePickerScreenState extends State<ThemePickerScreen> {
  Future<void> _apply(String id) async {
    final l10n = AppLocalizations.of(context);
    await widget.controller.setTheme(id);
    // Áp dụng ngay rồi báo, để người dùng thấy kết quả thật thay vì phải đoán
    // (BR-20.1).
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.themeApplied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsThemePick)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final t = context.glass;
          final profile = widget.controller.activeProfile;
          if (profile == null) {
            return EmptyState(
              title: l10n.emptyNoData,
              icon: Icons.palette_outlined,
            );
          }

          final currentId = profile.settings.themeId;

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              for (final group in ThemeGroup.values)
                if (ThemeCatalog.inGroup(group).isNotEmpty) ...[
                  SectionHeader(l10n.themeGroup(group)),
                  RowGroup(
                    children: [
                      for (final spec in ThemeCatalog.inGroup(group))
                        AppRow(
                          title: l10n.themeName(spec.id),
                          leading: _ThemeSwatch(spec: spec, dark: t.isDark),
                          trailing: spec.id == currentId
                              ? Icon(Icons.check, color: t.accent)
                              : null,
                          onTap: () => _apply(spec.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: Insets.lg),
                ],
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.xs),
                child: Text(
                  l10n.themeSavedPerProfile,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
                ),
              ),
              const SizedBox(height: Insets.xl),
            ],
          );

          if (MediaQuery.of(context).size.width <= 700) return body;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: body,
            ),
          );
        },
      ),
    );
  }
}

/// Ô xem trước một theme: nền thẻ, màu nhấn và màu chữ của chính theme đó.
///
/// Không có chữ bên trong nên đặt kích thước cố định được; người dùng cần thấy
/// màu trước khi đổi (BR-20.1).
class _ThemeSwatch extends StatelessWidget {
  const _ThemeSwatch({required this.spec, required this.dark});

  final ThemeSpec spec;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final p = spec.tokens(dark: dark);
    return SizedBox(
      width: Insets.minTouch,
      height: 32,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: p.card,
          shape: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(Radii.chip),
            side: BorderSide(color: p.separator, width: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Insets.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ColorDot(p.accent, size: 12),
              const SizedBox(width: Insets.xs),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Bar(color: p.label, widthFactor: 1),
                    const SizedBox(height: 3),
                    _Bar(color: p.secondaryLabel, widthFactor: 0.6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vạch giả làm chữ trong ô xem trước.
class _Bar extends StatelessWidget {
  const _Bar({required this.color, required this.widthFactor});

  final Color color;
  final double widthFactor;

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
    alignment: Alignment.centerLeft,
    widthFactor: widthFactor,
    child: DecoratedBox(
      decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
      child: const SizedBox(height: 3, width: double.infinity),
    ),
  );
}
