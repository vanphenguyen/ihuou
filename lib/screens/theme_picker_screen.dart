import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../style/mascot.dart';
import '../style/themes.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Chọn giao diện (BR-20).
///
/// Có bốn theme trong [ThemeCatalog.all]. Mỗi theme hiện một ô xem trước
/// thật: linh vật của theme và màu nền, thẻ, nút của chính theme đó, ở cả bản
/// sáng và bản tối. Theme lưu theo từng hồ sơ.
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
    // Áp dụng ngay rồi báo, để người dùng thấy kết quả thật (BR-20.1).
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.themeApplied)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.settingsThemePick)),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final t = context.glass;
          final profile = widget.controller.activeProfile;
          if (profile == null) {
            return EmptyState(title: l10n.emptyNoData);
          }
          // Mã cũ (ocean, blossom...) đã được đổi sang theme mới khi hiển thị.
          final currentId = ThemeCatalog.resolveId(profile.settings.themeId);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, Insets.xl),
                children: [
                  for (final spec in ThemeCatalog.all)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Insets.md),
                      child: _ThemeCard(
                        spec: spec,
                        name: l10n.themeName(spec.id),
                        selected: spec.id == currentId,
                        onTap: () => _apply(spec.id),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n.themeSavedPerProfile,
                      style: uiText(15, FontWeight.w600, t.secondaryLabel),
                    ),
                  ),
                  const SizedBox(height: Insets.sm),
                  // Hai ô Sáng/Tối chỉ là ảnh xem trước, không chọn được. Nói rõ
                  // để người dùng khỏi tưởng chọn được chế độ tối (B7).
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      l10n.themeFollowsSystem,
                      style: uiText(15, FontWeight.w600, t.secondaryLabel),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Thẻ một theme: tên, nhãn "Đang dùng", và hai ô xem trước sáng/tối.
class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.spec,
    required this.name,
    required this.selected,
    required this.onTap,
  });

  final ThemeSpec spec;
  final String name;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    return Semantics(
      button: true,
      selected: selected,
      label: name,
      // Theme cũ: đúng squircle như trước. Pixel Pop: góc vuông; thẻ đang
      // dùng viền dày có bóng đặc.
      child: Material(
        color: t.card,
        shape: t.box(
          Radii.card,
          side: BorderSide(
            color: selected ? t.accent : t.separator,
            width: selected ? 2.5 : 1,
          ),
          raised: selected,
        ),
        clipBehavior: t.clip,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Wrap thay cho Row: chữ to (2,0) thì nhãn xuống dòng, không tràn.
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(name, style: uiText(19, FontWeight.w800, t.label)),
                    // Theme mặc định (BR-20.1): người dùng biết đâu là bản gốc
                    // để quay về.
                    if (spec.id == ThemeCatalog.defaultId)
                      TagChip(
                        l10n.themeDefaultTag,
                        bg: t.separator,
                        fg: t.label,
                      ),
                    if (selected)
                      TagChip(l10n.themeInUse, bg: t.accent, fg: t.onAccent),
                  ],
                ),
                // Mô tả ngắn: chỉ theme mới có, theme cũ không thêm dòng nào.
                if (l10n.themeNote(spec.id) case final note?) ...[
                  const SizedBox(height: Insets.xs),
                  Text(
                    note,
                    style: uiText(15, FontWeight.w600, t.secondaryLabel),
                  ),
                ],
                const SizedBox(height: Insets.md),
                Row(
                  children: [
                    Expanded(
                      child: _Preview(
                        palette: spec.light,
                        mascotSet: spec.mascotSet,
                        label: l10n.themeLight,
                        square: spec.shape.radiusScale == 0,
                      ),
                    ),
                    const SizedBox(width: Insets.md),
                    Expanded(
                      child: _Preview(
                        palette: spec.dark,
                        mascotSet: spec.mascotSet,
                        label: l10n.themeDark,
                        square: spec.shape.radiusScale == 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ô xem trước nhỏ vẽ bằng đúng màu của theme: nền, thẻ, chữ, nút chính và
/// linh vật vẫy tay. Chữ trong ô cũng dùng cặp màu đã kiểm tương phản.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.palette,
    required this.mascotSet,
    required this.label,
    this.square = false,
  });

  final ThemePalette palette;
  final String mascotSet;
  final String label;

  /// Theme góc vuông (Pixel Pop): ô xem trước cũng góc vuông.
  final bool square;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: p.bg,
        shape: square
            ? RoundedRectangleBorder(side: BorderSide(color: p.line))
            : RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: p.line),
              ),
      ),
      // Trang chủ thu nhỏ (hướng dẫn mục 4.3): đầu trang có linh vật, thẻ
      // thời khóa biểu 2 tiết, thẻ bài tập, thanh 4 thẻ. Chỉ để nhìn, không
      // có chữ ngoài nhãn Sáng/Tối (L-13).
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                  ),
                  child: Mascot(MascotPose.face, size: 22, set: mascotSet),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: uiText(15, FontWeight.w800, p.text),
                  ),
                ),
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: p.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, size: 14, color: p.onPrimary),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _card(
              p,
              trailing: Mascot(MascotPose.wave, size: 34, set: mascotSet),
              children: [
                _lesson(p, const Color(0xFF0088FF), Icons.calculate_outlined),
                const SizedBox(height: 4),
                _lesson(p, const Color(0xFFFF383C), Icons.menu_book_outlined),
              ],
            ),
            const SizedBox(height: 5),
            _card(
              p,
              children: [
                Row(
                  children: [
                    Icon(Icons.check_circle, size: 13, color: p.primary),
                    const SizedBox(width: 5),
                    Expanded(child: _bar(p.text, widthFactor: 0.8)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 6),
            // Thanh 4 thẻ, thẻ đầu đang chọn.
            Container(
              padding: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: p.surface,
                border: Border(top: BorderSide(color: p.line)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final (i, icon) in const [
                    Icons.home_rounded,
                    Icons.calendar_month_outlined,
                    Icons.task_alt_outlined,
                    Icons.more_horiz,
                  ].indexed)
                    Icon(icon, size: 14, color: i == 0 ? p.primary : p.text2),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Thẻ giả trên nền thẻ của theme.
  static Widget _card(
    ThemePalette p, {
    required List<Widget> children,
    Widget? trailing,
  }) => Container(
    padding: const EdgeInsets.all(6),
    decoration: BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(8),
      border: Border.all(color: p.line),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
        ?trailing,
      ],
    ),
  );

  /// Một dòng tiết học: ô icon môn (màu đã kiểm tương phản) và 2 vạch chữ.
  static Widget _lesson(ThemePalette p, Color subject, IconData icon) {
    final ink = readableOn(subject, p.surface, min: 3.4);
    final fill = Color.alphaBlend(ink.withValues(alpha: 0.16), p.surface);
    return Row(
      children: [
        Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 12, color: readableOn(ink, fill, min: 3.4)),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _bar(p.text, widthFactor: 0.75),
              const SizedBox(height: 3),
              _bar(p.text2, widthFactor: 0.45),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _bar(Color c, {required double widthFactor}) =>
      FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: widthFactor,
        child: Container(
          height: 5,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      );
}
