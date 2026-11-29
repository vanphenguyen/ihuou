import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/period_slot.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Khung giờ các tiết của trường (BR-13).
///
/// BRD nói rõ không trường nào giống trường nào, nên toàn bộ khung giờ là dữ
/// liệu của hồ sơ và người dùng sửa được từng tiết.
class PeriodsScreen extends StatefulWidget {
  const PeriodsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<PeriodsScreen> createState() => _PeriodsScreenState();
}

class _PeriodsScreenState extends State<PeriodsScreen> {
  AppController get _c => widget.controller;

  /// Sắp theo buổi rồi theo số tiết, để danh sách không nhảy chỗ sau khi sửa.
  List<PeriodSlot> _sorted(List<PeriodSlot> list) {
    final out = [...list];
    out.sort((a, b) {
      final byPart = DayPart.values
          .indexOf(a.dayPart)
          .compareTo(DayPart.values.indexOf(b.dayPart));
      if (byPart != 0) return byPart;
      return a.index.compareTo(b.index);
    });
    return out;
  }

  void _toast(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Hỏi giờ bắt đầu rồi giờ kết thúc. Trả null nếu người dùng bỏ giữa đường.
  Future<(MinuteOfDay, MinuteOfDay)?> _askRange(
    MinuteOfDay start,
    MinuteOfDay end,
  ) async {
    final l10n = AppLocalizations.of(context);
    final pickedStart = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start.hour, minute: start.minute),
      helpText: l10n.eventsStart,
    );
    if (pickedStart == null) return null;
    if (!mounted) return null;
    final pickedEnd = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: end.hour, minute: end.minute),
      helpText: l10n.eventsEnd,
    );
    if (pickedEnd == null) return null;
    if (!mounted) return null;

    final s = MinuteOfDay.of(pickedStart.hour, pickedStart.minute);
    final e = MinuteOfDay.of(pickedEnd.hour, pickedEnd.minute);
    // Tiết kết thúc trước lúc bắt đầu thì mọi phép tính lịch sau đó sai hết.
    if (e.minutes <= s.minutes) {
      _toast(l10n.eventsEndBeforeStart);
      return null;
    }
    return (s, e);
  }

  Future<void> _editSlot(List<PeriodSlot> all, PeriodSlot slot) async {
    final range = await _askRange(slot.start, slot.end);
    if (range == null) return;
    final next = [
      for (final p in all)
        if (p.dayPart == slot.dayPart && p.index == slot.index)
          p.copyWith(start: range.$1, end: range.$2)
        else
          p,
    ];
    await _c.setPeriods(_sorted(next));
  }

  Future<void> _addSlot(List<PeriodSlot> all, DayPart part) async {
    final inPart = _sorted(all.where((p) => p.dayPart == part).toList());
    final last = inPart.isEmpty ? null : inPart.last;
    // Gợi ý tiếp ngay sau tiết cuối của buổi, nghỉ 5 phút, dài 45 phút.
    final suggestedStart = last == null
        ? MinuteOfDay.of(part == DayPart.evening ? 18 : 7, 0)
        : last.end.addMinutes(5);
    final range = await _askRange(
      suggestedStart,
      suggestedStart.addMinutes(45),
    );
    if (range == null) return;
    final nextIndex = inPart.isEmpty ? 1 : inPart.last.index + 1;
    await _c.setPeriods(
      _sorted([
        ...all,
        PeriodSlot(
          index: nextIndex,
          dayPart: part,
          start: range.$1,
          end: range.$2,
        ),
      ]),
    );
  }

  Future<void> _deleteSlot(List<PeriodSlot> all, PeriodSlot slot) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.periodsDeleteTitle(slot.index),
      message: l10n.periodsDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    final next = all
        .where((p) => !(p.dayPart == slot.dayPart && p.index == slot.index))
        .toList();
    await _c.setPeriods(_sorted(next));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPeriods)),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final t = context.glass;
          final fmt = Fmt.of(context);
          final profile = _c.activeProfile;
          if (profile == null) {
            return EmptyState(
              title: l10n.emptyNoData,
              icon: Icons.schedule_outlined,
            );
          }

          final all = _sorted(profile.periods);

          // Buổi tối chỉ hiện khi hồ sơ bật buổi tối hoặc đã có tiết tối, để
          // danh sách không dài vô ích với phần lớn trường học hai buổi.
          final parts = [
            DayPart.morning,
            DayPart.afternoon,
            if (profile.settings.showEveningPart ||
                all.any((p) => p.dayPart == DayPart.evening))
              DayPart.evening,
          ];

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: Insets.xs,
                  right: Insets.xs,
                  bottom: Insets.lg,
                ),
                child: Text(
                  l10n.settingsPeriodsHelp,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: t.secondaryLabel),
                ),
              ),
              for (final part in parts) ...[
                SectionHeader(l10n.dayPart(part)),
                RowGroup(
                  children: [
                    for (final slot in all.where((p) => p.dayPart == part))
                      AppRow(
                        title: l10n.periodLabel(slot.index),
                        subtitle: fmt.timeRange(slot.start, slot.end),
                        onTap: () => _editSlot(all, slot),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: l10n.actionDelete,
                          color: t.isDark
                              ? AppleColors.redDark
                              : AppleColors.redLight,
                          onPressed: () => _deleteSlot(all, slot),
                        ),
                      ),
                    AppRow(
                      title: l10n.periodsAdd,
                      leading: Icon(Icons.add, color: t.accent),
                      onTap: () => _addSlot(all, part),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.lg),
              ],
              const SizedBox(height: Insets.lg),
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
