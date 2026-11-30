import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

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

  /// Hỏi giờ bắt đầu và giờ kết thúc trong một hộp nhỏ có hai dòng.
  ///
  /// Giờ sai thì báo ngay dưới dòng "Kết thúc" và giữ nguyên giờ đã chọn
  /// (A-17). Trả null nếu người dùng bấm Hủy.
  Future<(MinuteOfDay, MinuteOfDay)?> _askRange(
    MinuteOfDay start,
    MinuteOfDay end, {
    List<PeriodSlot> others = const [],
  }) => showDialog<(MinuteOfDay, MinuteOfDay)>(
    context: context,
    builder: (_) => _RangeDialog(start: start, end: end, others: others),
  );

  /// Các tiết khác cùng buổi, để không cho giờ chồng lên nhau (F-04).
  List<PeriodSlot> _siblings(
    List<PeriodSlot> all,
    DayPart part, {
    int? exceptIndex,
  }) => [
    for (final p in all)
      if (p.dayPart == part && p.index != exceptIndex) p,
  ];

  Future<void> _editSlot(List<PeriodSlot> all, PeriodSlot slot) async {
    final range = await _askRange(
      slot.start,
      slot.end,
      others: _siblings(all, slot.dayPart, exceptIndex: slot.index),
    );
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
      others: _siblings(all, part),
    );
    if (range == null) return;
    // Lấp chỗ trống trước: xóa Tiết 2 rồi thêm thì được lại Tiết 2 (A-15).
    final used = {for (final p in inPart) p.index};
    var nextIndex = 1;
    while (used.contains(nextIndex)) {
      nextIndex++;
    }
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
    // Nói rõ bao nhiêu tiết học sẽ mất giờ (A-15).
    final affected = lessonsInSlot(_c.activeProfile?.lessons ?? const [], slot);
    final ok = await confirmAction(
      context,
      title: l10n.periodsDeleteTitle(slot.index),
      message: l10n.periodsDeleteAffected(affected),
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
      appBar: ContentAppBar(title: Text(l10n.settingsPeriods)),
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
                          color: t.danger,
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

/// Số tiết học đang xếp vào một khung giờ, để báo trước khi xóa khung đó.
int lessonsInSlot(List<Lesson> lessons, PeriodSlot slot) => lessons
    .where((l) => l.dayPart == slot.dayPart && l.periodIndex == slot.index)
    .length;

/// Hộp chọn giờ bắt đầu và kết thúc của một tiết, thấy cả hai giờ cùng lúc.
class _RangeDialog extends StatefulWidget {
  const _RangeDialog({
    required this.start,
    required this.end,
    this.others = const [],
  });

  final MinuteOfDay start;
  final MinuteOfDay end;

  /// Các tiết khác cùng buổi; giờ mới không được chồng lên chúng.
  final List<PeriodSlot> others;

  @override
  State<_RangeDialog> createState() => _RangeDialogState();
}

class _RangeDialogState extends State<_RangeDialog> {
  late MinuteOfDay _start = widget.start;
  late MinuteOfDay _end = widget.end;
  String? _error;

  Future<void> _pick({required bool isStart}) async {
    final l10n = AppLocalizations.of(context);
    final current = isStart ? _start : _end;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
      helpText: isStart ? l10n.eventsStart : l10n.eventsEnd,
    );
    if (picked == null || !mounted) return;
    final m = MinuteOfDay.of(picked.hour, picked.minute);
    setState(() {
      if (isStart) {
        _start = m;
      } else {
        _end = m;
      }
      _error = null;
    });
  }

  void _save() {
    // Tiết kết thúc trước lúc bắt đầu thì mọi phép tính lịch sau đó sai hết.
    if (_end.minutes <= _start.minutes) {
      setState(
        () => _error = AppLocalizations.of(context).eventsEndBeforeStart,
      );
      return;
    }
    // Hai tiết cùng buổi chồng giờ thì lịch, lời nhắc và widget đều sai (F-04).
    for (final o in widget.others) {
      if (_start.minutes < o.end.minutes && o.start.minutes < _end.minutes) {
        final l10n = AppLocalizations.of(context);
        setState(
          () => _error = l10n.periodsOverlap(
            l10n.periodLabel(o.index),
            Fmt.of(context).timeRange(o.start, o.end),
          ),
        );
        return;
      }
    }
    Navigator.of(context).pop((_start, _end));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    return AlertDialog(
      title: Text(l10n.settingsPeriods),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.eventsStart),
            trailing: Text(fmt.time(_start)),
            onTap: () => _pick(isStart: true),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.eventsEnd),
            trailing: Text(fmt.time(_end)),
            onTap: () => _pick(isStart: false),
          ),
          if (_error != null) FieldError(_error!),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
      ],
    );
  }
}
