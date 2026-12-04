import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../data/bell_templates.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/bell_calc.dart';
import '../models/enums.dart';
import '../models/ids.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/bell_preview.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import 'bell_edit_screen.dart';

/// Chọn một mẫu khung giờ theo cấp học, miền và mùa (BR-25, mục 25.4).
///
/// Miền và mùa có thể bỏ qua. Chọn mẫu thì hiện ngay toàn bộ ngày học; chỉ khi
/// bấm "Dùng mẫu này" mới tạo bản sao vào hồ sơ. Mẫu gốc không bao giờ đổi.
class BellTemplateScreen extends StatefulWidget {
  const BellTemplateScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<BellTemplateScreen> createState() => _BellTemplateScreenState();
}

class _BellTemplateScreenState extends State<BellTemplateScreen> {
  late EducationLevel _level =
      widget.controller.activeProfile?.level ?? EducationLevel.highSchool;
  BellRegion? _region;
  BellSeason? _season;
  String? _selectedId;

  List<BellTemplate> get _matches => BellTemplates.filter(
    level: _level,
    region: _region,
    season: _season,
  );

  /// Mẫu đang xem trước: mẫu đã chọn nếu còn khớp bộ lọc, không thì mẫu đầu.
  BellTemplate? get _current {
    final list = _matches;
    if (list.isEmpty) return null;
    for (final t in list) {
      if (t.id == _selectedId) return t;
    }
    return list.first;
  }

  String _name(AppLocalizations l10n, BellTemplate t) {
    final level = l10n.level(t.level);
    final region = switch (t.region) {
      BellRegion.north => l10n.bellRegionNorth,
      BellRegion.central => l10n.bellRegionCentral,
      BellRegion.south => l10n.bellRegionSouth,
    };
    final season = switch (t.season) {
      BellSeason.summer => l10n.bellSeasonSummer,
      BellSeason.winter => l10n.bellSeasonWinter,
      BellSeason.none => null,
    };
    return [level, region, ?season].join(' · ');
  }

  Future<void> _use(BellTemplate template) async {
    final l10n = AppLocalizations.of(context);
    final c = widget.controller;
    final profile = c.activeProfile;
    if (profile == null) return;

    // Có tiết học đã xếp mà khung giờ mới không có giờ cho tiết đó thì báo
    // trước. Tiết học không bị xóa (BR-25, quy tắc 5).
    final timeline = BellCalc.timeline(
      template.toSchedule(scheduleId: 'preview', name: ''),
    );
    final known = {
      for (final s in timeline.slots) '${s.part.name}#${s.index}',
    };
    final lost = profile.lessons
        .where((x) => !known.contains('${x.dayPart.name}#${x.periodIndex}'))
        .length;
    if (lost > 0) {
      final ok = await confirmAction(
        context,
        title: l10n.bellUseTemplate,
        message: l10n.bellLessonsLoseTime(lost),
        confirmLabel: l10n.actionConfirm,
        cancelLabel: l10n.actionCancel,
        destructive: false,
      );
      if (!ok || !mounted) return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    await c.addBellFromTemplate(template.id, name: _name(l10n, template));
    messenger.showSnackBar(SnackBar(content: Text(l10n.bellApplied)));
    if (mounted) navigator.pop();
  }

  /// "Tùy chỉnh" (BR-25, mục 25.4 bước 5; F25-09): mở màn sửa với BẢN SAO của
  /// mẫu. Bản sao chỉ ghi vào hồ sơ khi bấm Lưu ở màn sửa; màn sửa tự hỏi
  /// trước nếu có tiết học mất giờ. Mẫu gốc không đổi.
  Future<void> _customize(BellTemplate template) async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final copy = template.toSchedule(
      scheduleId: IdGen.next(),
      name: _name(l10n, template),
    );
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => BellEditScreen(
          controller: widget.controller,
          scheduleId: copy.id,
          initial: copy,
          makeActiveOnSave: true,
        ),
      ),
    );
    // Đã lưu bản sao thì quay về màn quản lý khung giờ.
    final saved =
        widget.controller.activeProfile?.bell.scheduleById(copy.id) != null;
    if (saved && mounted) navigator.pop();
  }

  Widget _chips<T>({
    required String label,
    required List<(T?, String)> options,
    required T? selected,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: Insets.xs),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final (value, text) in options)
                ChoiceChip(
                  label: Text(text),
                  selected: selected == value,
                  showCheckmark: false,
                  onSelected: (_) => onChanged(value),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final current = _current;

    final body = ListView(
      padding: const EdgeInsets.all(Insets.screen),
      children: [
        Text(
          l10n.bellTemplateNote,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: t.secondaryLabel),
        ),
        const SizedBox(height: Insets.lg),
        _chips<EducationLevel>(
          label: l10n.bellLevel,
          options: [
            for (final v in EducationLevel.values) (v, l10n.level(v)),
          ],
          selected: _level,
          onChanged: (v) => setState(() => _level = v ?? _level),
        ),
        _chips<BellRegion>(
          label: l10n.bellRegion,
          options: [
            (null, l10n.bellAny),
            (BellRegion.north, l10n.bellRegionNorth),
            (BellRegion.central, l10n.bellRegionCentral),
            (BellRegion.south, l10n.bellRegionSouth),
          ],
          selected: _region,
          onChanged: (v) => setState(() {
            _region = v;
            // Mùa chỉ có ý nghĩa với miền Bắc: đổi miền khác thì bỏ lọc mùa.
            if (v != null && v != BellRegion.north) _season = null;
          }),
        ),
        if (_region == null || _region == BellRegion.north)
          _chips<BellSeason>(
            label: l10n.bellSeason,
            options: [
              (null, l10n.bellAny),
              (BellSeason.summer, l10n.bellSeasonSummer),
              (BellSeason.winter, l10n.bellSeasonWinter),
            ],
            selected: _season,
            onChanged: (v) => setState(() => _season = v),
          ),
        const SizedBox(height: Insets.sm),
        if (current == null)
          EmptyState(
            title: l10n.bellNoTemplate,
            icon: Icons.schedule_outlined,
          )
        else ...[
          RowGroup(
            children: [
              for (final tpl in _matches)
                AppRow(
                  title: _name(l10n, tpl),
                  leading: Icon(
                    tpl.id == current.id
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: t.accent,
                  ),
                  onTap: () => setState(() => _selectedId = tpl.id),
                ),
            ],
          ),
          const SizedBox(height: Insets.lg),
          SectionHeader(l10n.bellPreview),
          RowGroup(
            children: [
              BellPreview(
                timeline: BellCalc.timeline(
                  current.toSchedule(scheduleId: 'preview', name: ''),
                ),
              ),
              const SizedBox(height: Insets.md),
            ],
          ),
          const SizedBox(height: Insets.lg),
          FilledButton(
            onPressed: () => _use(current),
            child: Text(l10n.bellUseTemplate),
          ),
          const SizedBox(height: Insets.sm),
          OutlinedButton(
            onPressed: () => _customize(current),
            child: Text(l10n.bellCustomize),
          ),
        ],
        const SizedBox(height: Insets.xl),
      ],
    );

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.bellPickTemplate)),
      body: GlassBackdrop(child: body),
    );
  }
}
