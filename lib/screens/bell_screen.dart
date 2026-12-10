import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/bell_config.dart';
import '../models/bell_schedule.dart';
import '../l10n/labels.dart';
import '../models/ids.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import 'bell_edit_screen.dart';
import 'bell_template_screen.dart';

/// Tên hiển thị của một khung giờ. Khung giờ mặc định (BR-25, mục 25.11) lưu
/// tên rỗng để hiện nhãn theo ngôn ngữ của máy; tên do người dùng đặt thì giữ
/// nguyên, không dịch.
String bellDisplayName(AppLocalizations l10n, BellSchedule? s) {
  if (s == null) return '';
  return s.name.trim().isEmpty ? l10n.bellDefaultName : s.name;
}

/// Khung giờ theo trường (BR-25): các khung giờ của hồ sơ, đổi mùa, gán theo thứ.
///
/// Màn này chỉ quản lý. Chọn mẫu ở `BellTemplateScreen`, sửa từng tiết ở
/// `BellEditScreen`. Tiết học không bao giờ bị chạm tới ở đây.
class BellScreen extends StatelessWidget {
  const BellScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _delete(
    BuildContext context,
    AppLocalizations l10n,
    BellSchedule schedule,
  ) async {
    final refs = controller.bellReferencesTo(schedule.id);
    final ok = await confirmAction(
      context,
      title: l10n.bellDeleteTitle(bellDisplayName(l10n, schedule)),
      message: refs > 0 ? l10n.bellDeleteBody(refs) : l10n.bellDeleteSimple,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (ok) await controller.deleteBellSchedule(schedule.id);
  }

  Future<void> _duplicate(AppLocalizations l10n, BellSchedule s) =>
      controller.saveBellSchedule(
        BellSchedule(
          id: IdGen.next(),
          name: l10n.bellCopyName(bellDisplayName(l10n, s)),
          templateId: s.templateId,
          sessions: s.sessions,
        ),
      );

  Future<void> _addRule(BuildContext context, BellConfig bell) async {
    final l10n = AppLocalizations.of(context);
    if (bell.schedules.isEmpty) return;
    // Chọn ngày bằng bộ chọn ngày, lấy tháng và ngày. Năm 2024 nhuận nên chọn
    // được 29/2.
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2024, 10, 15),
      firstDate: DateTime(2024),
      lastDate: DateTime(2024, 12, 31),
    );
    if (picked == null || !context.mounted) return;
    final id = await _pickSchedule(context, l10n, bell, null);
    if (id == null) return;
    final rule = SeasonRule(
      month: picked.month,
      day: picked.day,
      scheduleId: id,
    );
    // Cùng ngày tháng thì thay mốc cũ, không để hai mốc trùng nhau.
    final next = [
      for (final r in bell.rules)
        if (r.order != rule.order) r,
      rule,
    ];
    await controller.setBellRules(next);
  }

  /// Hộp chọn một khung giờ. [noneLabel] khác null thì có thêm lựa chọn "không".
  Future<String?> _pickSchedule(
    BuildContext context,
    AppLocalizations l10n,
    BellConfig bell,
    String? noneLabel,
  ) {
    return showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        children: [
          if (noneLabel != null)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(_noneId),
              child: Text(noneLabel),
            ),
          for (final s in bell.schedules)
            SimpleDialogOption(
              onPressed: () => Navigator.of(ctx).pop(s.id),
              child: Text(bellDisplayName(l10n, s)),
            ),
        ],
      ),
    );
  }

  /// Giá trị trả về khi người dùng chọn "không" trong hộp chọn khung giờ.
  static const String _noneId = '\u0000none';

  /// Phần "Đổi mùa": công tắc tự đổi theo ngày và danh sách mốc (BR-25, 25.5).
  /// Không dùng vị trí của máy: chỉ các mốc do người dùng tự đặt.
  List<Widget> _seasonSection(
    BuildContext context,
    AppLocalizations l10n,
    BellConfig bell,
  ) {
    final t = context.glass;
    final rules = [...bell.rules]..sort((a, b) => a.order.compareTo(b.order));
    return [
      SectionHeader(l10n.bellSeasonSection),
      RowGroup(
        children: [
          AppRow(
            title: l10n.bellSeasonAuto,
            subtitle: l10n.bellSeasonAutoHelp,
            trailing: Switch.adaptive(
              value: bell.seasonAuto,
              onChanged: controller.setBellSeasonAuto,
            ),
            onTap: () => controller.setBellSeasonAuto(!bell.seasonAuto),
          ),
          for (final r in rules)
            AppRow(
              title: l10n.bellRuleLine(
                r.day,
                r.month,
                bellDisplayName(l10n, bell.scheduleById(r.scheduleId)),
              ),
              leading: Icon(Icons.event_repeat_outlined, color: t.accent),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.bellRuleDelete,
                color: t.danger,
                onPressed: () => controller.setBellRules([
                  for (final x in bell.rules)
                    if (x != r) x,
                ]),
              ),
            ),
          AppRow(
            title: l10n.bellRuleAdd,
            leading: Icon(Icons.add, color: t.accent),
            onTap: () => _addRule(context, bell),
          ),
        ],
      ),
    ];
  }

  /// Phần "Theo thứ": mỗi thứ theo cấu hình chung hoặc một khung giờ riêng.
  List<Widget> _weekdaySection(
    BuildContext context,
    AppLocalizations l10n,
    BellConfig bell,
  ) {
    final t = context.glass;
    return [
      SectionHeader(l10n.bellWeekdaySection, subtitle: l10n.bellWeekdayHelp),
      RowGroup(
        children: [
          for (var day = 1; day <= 7; day++)
            AppRow(
              title: l10n.weekdayShort(day),
              subtitle: bell.scheduleById(bell.weekdays[day]) == null
                  ? l10n.bellWeekdayFollow
                  : bellDisplayName(
                      l10n,
                      bell.scheduleById(bell.weekdays[day]),
                    ),
              leading: Icon(Icons.calendar_today_outlined, color: t.accent),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final id = await _pickSchedule(
                  context,
                  l10n,
                  bell,
                  l10n.bellWeekdayFollow,
                );
                if (id == null) return;
                await controller.setBellForWeekday(
                  day,
                  id == _noneId ? null : id,
                );
              },
            ),
        ],
      ),
    ];
  }

  /// Đổi khung giờ đang dùng. Tiết học đang có giờ mà khung mới không có giờ
  /// (khung mới ít tiết hơn, thiếu buổi) thì hỏi trước: các tiết đó sẽ không
  /// hiện ở Trang chủ và không được nhắc (F25-05).
  Future<void> _setActive(
    BuildContext context,
    AppLocalizations l10n,
    BellConfig bell,
    BellSchedule s,
  ) async {
    final lost = controller.lessonsLosingTime(bell.copyWith(activeId: s.id));
    if (lost > 0) {
      final ok = await confirmAction(
        context,
        title: l10n.bellChangeTitle,
        message: l10n.bellChangeLoseTime(lost),
        confirmLabel: l10n.bellSetActive,
        cancelLabel: l10n.actionCancel,
        destructive: false,
      );
      if (!ok) return;
    }
    await controller.setActiveBell(s.id);
  }

  /// Một dòng khung giờ: tên, nhãn "Đang dùng", và các việc sửa, nhân bản, xóa.
  Widget _scheduleRow(
    BuildContext context,
    AppLocalizations l10n,
    BellConfig bell,
    BellSchedule s,
  ) {
    final t = context.glass;
    final active = bell.active?.id == s.id;
    return AppRow(
      title: bellDisplayName(l10n, s),
      subtitle: active ? l10n.bellActive : l10n.bellSetActive,
      leading: Icon(
        active ? Icons.check_circle : Icons.radio_button_unchecked,
        color: active ? t.accent : t.secondaryLabel,
      ),
      onTap: active ? null : () => _setActive(context, l10n, bell, s),
      trailing: PopupMenuButton<String>(
        tooltip: l10n.bellEdit,
        onSelected: (v) async {
          switch (v) {
            case 'edit':
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      BellEditScreen(controller: controller, scheduleId: s.id),
                ),
              );
            case 'copy':
              await _duplicate(l10n, s);
            case 'delete':
              await _delete(context, l10n, s);
          }
        },
        itemBuilder: (_) => [
          PopupMenuItem(value: 'edit', child: Text(l10n.bellEdit)),
          PopupMenuItem(value: 'copy', child: Text(l10n.bellDuplicate)),
          PopupMenuItem(value: 'delete', child: Text(l10n.bellDelete)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.bellTitle)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final t = context.glass;
          final profile = controller.activeProfile;
          if (profile == null) {
            return EmptyState(title: l10n.emptyNoData, icon: Icons.schedule);
          }
          final bell = profile.bell;
          return GlassBackdrop(
            child: ListView(
              padding: const EdgeInsets.all(Insets.screen),
              children: [
                Text(
                  l10n.bellIntro,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: t.secondaryLabel),
                ),
                const SizedBox(height: Insets.lg),
                RowGroup(
                  children: [
                    AppRow(
                      title: l10n.bellPickTemplate,
                      leading: Icon(
                        Icons.auto_awesome_outlined,
                        color: t.accent,
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              BellTemplateScreen(controller: controller),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.lg),
                SectionHeader(l10n.bellYourSchedules),
                if (bell.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(Insets.xs),
                    child: Text(l10n.bellNone),
                  )
                else
                  RowGroup(
                    children: [
                      for (final s in bell.schedules)
                        _scheduleRow(context, l10n, bell, s),
                    ],
                  ),
                if (!bell.isEmpty) ...[
                  const SizedBox(height: Insets.lg),
                  ..._seasonSection(context, l10n, bell),
                  const SizedBox(height: Insets.lg),
                  ..._weekdaySection(context, l10n, bell),
                ],
                const SizedBox(height: Insets.xl),
              ],
            ),
          );
        },
      ),
    );
  }
}
