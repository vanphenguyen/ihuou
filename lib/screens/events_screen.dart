import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../models/tasks.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Màn hình Lịch riêng (BR-17).
///
/// Hoạt động ở đây nằm cạnh lịch học nhưng không thuộc thời khóa biểu, nên mỗi
/// dòng đều nói rõ cách lặp để không bị hiểu là một tiết học.
class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key, required this.controller});

  final AppController controller;

  void _openForm(BuildContext context, {PersonalEvent? initial}) {
    final l10n = AppLocalizations.of(context);
    showFormSheet<void>(
      context,
      title: initial == null ? l10n.eventsAdd : l10n.eventsEdit,
      builder: (_) => _EventForm(controller: controller, initial: initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final profile = controller.activeProfile;

        return Scaffold(
          appBar: ContentAppBar(
            title: Text(l10n.eventsTitle),
            actions: profile == null
                ? null
                : [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: RoundButton(
                        icon: Icons.add,
                        tooltip: l10n.eventsAdd,
                        onPressed: () => _openForm(context),
                        filled: true,
                      ),
                    ),
                  ],
          ),
          body: GlassBackdrop(
            child: SafeArea(
              top: false,
              // Chưa có hồ sơ thì vẫn vẽ được, không làm app văng.
              child: _body(context, profile),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, StudentProfile? profile) {
    final l10n = AppLocalizations.of(context);
    if (profile == null) {
      return EmptyState(
        title: l10n.emptyNoData,
        hint: l10n.profileNeedOneHint,
        icon: Icons.person_outline,
      );
    }
    if (profile.personalEvents.isEmpty) {
      return _constrain(
        context,
        EmptyState(
          title: l10n.eventsEmpty,
          hint: l10n.eventsEmptyHint,
          icon: Icons.event_available,
          action: FilledButton(
            onPressed: () => _openForm(context),
            child: Text(l10n.eventsAdd),
          ),
        ),
      );
    }

    final items = [...profile.personalEvents]..sort(_byWhen);
    return _constrain(
      context,
      Column(
        children: [
          // Lớp kính nằm ngoài danh sách cuộn: mỗi mặt kính tốn một lần sao
          // chép nền, đặt trong ListView là mỗi dòng một lần.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.screen,
              Insets.sm,
              Insets.screen,
              Insets.md,
            ),
            child: GlassSurface(
              radius: Radii.panel,
              padding: const EdgeInsets.all(Insets.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 20,
                    color: context.glass.secondaryLabel,
                  ),
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Text(
                      l10n.eventsEmptyHint,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                0,
                Insets.screen,
                Insets.xl,
              ),
              children: [
                for (final e in items)
                  _EventTile(
                    event: e,
                    onTap: () => _openForm(context, initial: e),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Hoạt động hằng tuần xếp trước theo thứ, hoạt động một lần xếp theo ngày.
int _byWhen(PersonalEvent a, PersonalEvent b) {
  if (a.mode != b.mode) return a.mode == RecurrenceMode.weekly ? -1 : 1;
  if (a.mode == RecurrenceMode.weekly) {
    final byDay = (a.weekday ?? 0).compareTo(b.weekday ?? 0);
    if (byDay != 0) return byDay;
  } else {
    final ad = a.date;
    final bd = b.date;
    if (ad != null && bd != null) {
      final byDate = ad.compareTo(bd);
      if (byDate != 0) return byDate;
    }
  }
  return a.start.minutes.compareTo(b.start.minutes);
}

/// Một dòng hoạt động riêng.
class _EventTile extends StatelessWidget {
  const _EventTile({required this.event, required this.onTap});

  final PersonalEvent event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final place = event.place;
    final note = event.note;
    final weekday = event.weekday;
    final date = event.date;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: Insets.sm),
                  child: ColorDot(Color(event.colorValue), size: 12),
                ),
                Expanded(
                  child: Text(event.title, style: text.titleLarge),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: Insets.xs),
              child: Text(
                fmt.timeRange(event.start, event.end),
                style: text.bodyMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.xs,
                children: [
                  StatusPill(
                    l10n.recurrence(event.mode),
                    color: t.accent,
                    icon: event.mode == RecurrenceMode.weekly
                        ? Icons.repeat
                        : Icons.event,
                  ),
                  if (event.mode == RecurrenceMode.weekly && weekday != null)
                    StatusPill(
                      l10n.weekday(weekday),
                      color: t.secondaryLabel,
                      icon: Icons.calendar_view_week,
                    ),
                  if (event.mode == RecurrenceMode.once && date != null)
                    StatusPill(
                      fmt.weekdayAndDate(date),
                      color: t.secondaryLabel,
                      icon: Icons.today,
                    ),
                  if (place != null && place.isNotEmpty)
                    StatusPill(
                      place,
                      color: t.secondaryLabel,
                      icon: Icons.place_outlined,
                    ),
                ],
              ),
            ),
            if (note != null && note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: Text(note, style: text.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}

/// Biểu mẫu thêm hoặc sửa hoạt động riêng.
class _EventForm extends StatefulWidget {
  const _EventForm({required this.controller, this.initial});

  final AppController controller;
  final PersonalEvent? initial;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  late final TextEditingController _title;
  late final TextEditingController _place;
  late final TextEditingController _note;
  late RecurrenceMode _mode;
  late MinuteOfDay _start;
  late MinuteOfDay _end;
  DateKey? _date;
  int? _weekday;

  /// Lỗi của từng chỗ, hiện ngay dưới chỗ đó (không gom về cuối bảng).
  String? _titleError;
  String? _whenError;
  String? _timeError;

  @override
  void initState() {
    super.initState();
    final old = widget.initial;
    _title = TextEditingController(text: old?.title ?? '');
    _place = TextEditingController(text: old?.place ?? '');
    _note = TextEditingController(text: old?.note ?? '');
    _mode = old?.mode ?? RecurrenceMode.weekly;
    _start = old?.start ?? const MinuteOfDay(17 * 60);
    _end = old?.end ?? const MinuteOfDay(18 * 60 + 30);
    _date = old?.date;
    _weekday = old?.weekday;
  }

  @override
  void dispose() {
    _title.dispose();
    _place.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final picked = await _pickDate(context, _date);
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _whenError = null;
    });
  }

  Future<void> _pickStart() async {
    final picked = await _pickTime(context, _start);
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      _timeError = null;
    });
  }

  Future<void> _pickEnd() async {
    final picked = await _pickTime(context, _end);
    if (picked == null || !mounted) return;
    setState(() {
      _end = picked;
      _timeError = null;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final title = _title.text.trim();
    final missingWhen = (_mode == RecurrenceMode.once && _date == null) ||
        (_mode == RecurrenceMode.weekly && _weekday == null);
    // Giờ kết thúc phải sau giờ bắt đầu, nếu không dòng thời gian vô nghĩa.
    final badTime = _end.minutes <= _start.minutes;
    // Báo mọi chỗ sai cùng lúc, mỗi lỗi ngay dưới ô của nó.
    setState(() {
      _titleError = title.isEmpty ? l10n.errorRequiredField : null;
      _whenError = !missingWhen
          ? null
          : (_mode == RecurrenceMode.once
                ? l10n.validationPickDate
                : l10n.validationPickWeekday);
      _timeError = badTime ? l10n.eventsEndBeforeStart : null;
    });
    if (title.isEmpty || missingWhen || badTime) return;

    final place = _place.text.trim();
    final note = _note.text.trim();
    final old = widget.initial;

    if (old == null) {
      final created = _mode == RecurrenceMode.once
          ? PersonalEvent.once(
              title: title,
              date: _date!,
              start: _start,
              end: _end,
              place: place.isEmpty ? null : place,
              note: note.isEmpty ? null : note,
            )
          : PersonalEvent.weekly(
              title: title,
              weekday: _weekday!,
              start: _start,
              end: _end,
              place: place.isEmpty ? null : place,
              note: note.isEmpty ? null : note,
            );
      await widget.controller.addEvent(created);
    } else {
      await widget.controller.updateEvent(
        old.copyWith(
          title: title,
          start: _start,
          end: _end,
          mode: _mode,
          date: _date,
          weekday: _weekday,
          place: place.isEmpty ? null : place,
          clearPlace: place.isEmpty,
          note: note.isEmpty ? null : note,
          clearNote: note.isEmpty,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final old = widget.initial;
    if (old == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.eventsDeleteTitle,
      message: l10n.eventsDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.deleteEvent(old.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final date = _date;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: _title,
          label: l10n.eventsName,
          hint: l10n.eventsNameHint,
          error: _titleError,
          onChanged: (_) {
            if (_titleError != null) setState(() => _titleError = null);
          },
        ),
        _ChoiceWrap<RecurrenceMode>(
          label: l10n.eventsRepeat,
          options: RecurrenceMode.values,
          selected: _mode,
          labelOf: l10n.recurrence,
          onPick: (v) => setState(() {
            _mode = v;
            _whenError = null;
          }),
        ),
        if (_mode == RecurrenceMode.once)
          _PickerRow(
            label: l10n.eventsDate,
            value: date == null ? l10n.valueNotSet : fmt.fullDate(date),
            onTap: _pickDay,
          )
        else
          _ChoiceWrap<int>(
            label: l10n.lessonWeekday,
            options: const [1, 2, 3, 4, 5, 6, 7],
            selected: _weekday,
            labelOf: l10n.weekdayShort,
            onPick: (v) => setState(() {
              _weekday = v;
              _whenError = null;
            }),
          ),
        if (_whenError != null) _ErrorText(_whenError!),
        _PickerRow(
          label: l10n.eventsStart,
          value: fmt.time(_start),
          onTap: _pickStart,
        ),
        _PickerRow(
          label: l10n.eventsEnd,
          value: fmt.time(_end),
          onTap: _pickEnd,
        ),
        if (_timeError != null) _ErrorText(_timeError!),
        AppField(controller: _place, label: l10n.eventsPlace),
        AppField(controller: _note, label: l10n.lessonNote, maxLines: 3),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.actionCancel),
                ),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: Text(l10n.actionSave),
                ),
              ),
            ],
          ),
        ),
        if (widget.initial != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.xs),
            child: TextButton(
              onPressed: _delete,
              style: TextButton.styleFrom(
                foregroundColor: context.glass.danger,
              ),
              child: Text(l10n.actionDelete),
            ),
          ),
      ],
    );
  }
}

/// Chọn ngày bằng bộ chọn của hệ thống.
Future<DateKey?> _pickDate(BuildContext context, DateKey? current) async {
  final today = DateKey.today();
  final picked = await showDatePicker(
    context: context,
    initialDate: (current ?? today).toDateTime(),
    firstDate: DateTime(today.year - 2),
    lastDate: DateTime(today.year + 3, 12, 31),
  );
  return picked == null ? null : DateKey.fromDateTime(picked);
}

/// Chọn giờ bằng bộ chọn của hệ thống.
Future<MinuteOfDay?> _pickTime(
  BuildContext context,
  MinuteOfDay? current,
) async {
  final base = current ?? const MinuteOfDay(17 * 60);
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: base.hour, minute: base.minute),
  );
  return picked == null ? null : MinuteOfDay.of(picked.hour, picked.minute);
}

/// Giới hạn bề ngang trên iPad.
Widget _constrain(BuildContext context, Widget child) {
  if (MediaQuery.of(context).size.width <= 700) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}

/// Nhãn chọn được, cao tối thiểu 44 nhưng vẫn giãn theo cỡ chữ.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Material(
      color: selected ? t.accent : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? t.accent : t.separator, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: Insets.minTouch,
            minWidth: Insets.minTouch,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.md,
              vertical: Insets.sm,
            ),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: selected ? t.onAccent : t.label,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Một nhóm lựa chọn dạng nhãn bấm.
class _ChoiceWrap<T> extends StatelessWidget {
  const _ChoiceWrap({
    required this.label,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onPick,
  });

  final String label;
  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final o in options)
                _Chip(
                  label: labelOf(o),
                  selected: o == selected,
                  onTap: () => onPick(o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Dòng mở bộ chọn ngày hoặc giờ.
class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          Material(
            color: Colors.transparent,
            clipBehavior: Clip.antiAlias,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(Radii.control),
              side: BorderSide(color: t.separator, width: 0.5),
            ),
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: Insets.minTouch),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Insets.md,
                    vertical: Insets.sm,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lời nhắc khi biểu mẫu còn thiếu thông tin.
class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final red = t.danger;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 16, color: red),
          const SizedBox(width: Insets.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: red),
            ),
          ),
        ],
      ),
    );
  }
}
