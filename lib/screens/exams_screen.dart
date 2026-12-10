import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import '../models/tasks.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Mở biểu mẫu thêm hoặc sửa lịch kiểm tra (dùng chung cho thẻ Việc cần làm).
Future<void> showExamForm(
  BuildContext context,
  AppController controller, {
  Exam? initial,
}) {
  final l10n = AppLocalizations.of(context);
  return showFormSheet<void>(
    context,
    title: initial == null ? l10n.examsAdd : l10n.examsEdit,
    builder: (_) => _ExamForm(controller: controller, initial: initial),
  );
}

/// Màn hình Kiểm tra (BR-06).
///
/// Chia hai mục: bài sắp tới xếp gần nhất lên trước để học sinh biết ôn gì
/// trước, bài đã qua xếp mới nhất lên trước vì thường chỉ xem lại bài vừa thi.
class ExamsScreen extends StatelessWidget {
  const ExamsScreen({super.key, required this.controller});

  final AppController controller;

  void _openForm(BuildContext context, {Exam? initial}) {
    final l10n = AppLocalizations.of(context);
    showFormSheet<void>(
      context,
      title: initial == null ? l10n.examsAdd : l10n.examsEdit,
      builder: (_) => _ExamForm(controller: controller, initial: initial),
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
            title: Text(l10n.examsTitle),
            actions: profile == null
                ? null
                : [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: RoundButton(
                        icon: Icons.add,
                        tooltip: l10n.examsAdd,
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
    if (profile.exams.isEmpty) {
      return _constrain(
        context,
        EmptyState(
          title: l10n.examsEmpty,
          hint: l10n.examsEmptyHint,
          icon: Icons.fact_check,
          action: FilledButton(
            onPressed: () => _openForm(context),
            child: Text(l10n.examsAdd),
          ),
        ),
      );
    }

    final today = DateKey.today();
    final upcoming =
        profile.exams.where((e) => !e.date.isBefore(today)).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final past = profile.exams.where((e) => e.date.isBefore(today)).toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return _constrain(
      context,
      ListView(
        padding: const EdgeInsets.fromLTRB(
          Insets.screen,
          Insets.sm,
          Insets.screen,
          Insets.xl,
        ),
        children: [
          if (upcoming.isNotEmpty) ...[
            SectionHeader(l10n.examsUpcoming),
            for (final e in upcoming)
              _ExamTile(
                exam: e,
                subject: profile.subjectById(e.subjectId),
                today: today,
                onTap: () => _openForm(context, initial: e),
              ),
          ],
          if (past.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: Insets.lg),
              child: SectionHeader(l10n.examsPast),
            ),
            for (final e in past)
              _ExamTile(
                exam: e,
                subject: profile.subjectById(e.subjectId),
                today: today,
                onTap: () => _openForm(context, initial: e),
              ),
          ],
        ],
      ),
    );
  }
}

/// Một dòng lịch kiểm tra.
class _ExamTile extends StatelessWidget {
  const _ExamTile({
    required this.exam,
    required this.subject,
    required this.today,
    required this.onTap,
  });

  final Exam exam;
  final Subject? subject;
  final DateKey today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final isPast = exam.date.isBefore(today);
    final days = exam.date.daysSince(today);
    final start = exam.start;
    final room = exam.room;
    final scope = exam.scope;
    final remind = exam.remindDaysBefore;
    final orange = t.warning;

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
                  child: ColorDot(
                    subject == null
                        ? t.tertiaryLabel
                        : Color(subject!.colorValue),
                    size: 12,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject?.name ?? l10n.subjectNone,
                        style: text.titleLarge?.copyWith(
                          color: isPast ? t.secondaryLabel : t.label,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          l10n.examKind(exam.kind),
                          style: text.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.xs,
                children: [
                  StatusPill(
                    fmt.weekdayAndDate(exam.date),
                    color: t.secondaryLabel,
                    icon: Icons.event,
                  ),
                  // Đếm ngày chỉ có nghĩa với bài chưa thi.
                  if (!isPast)
                    StatusPill(
                      l10n.examsInDays(days),
                      color: days <= 1 ? orange : t.accent,
                      icon: Icons.timelapse,
                    ),
                  if (start != null)
                    StatusPill(
                      fmt.time(start),
                      color: t.secondaryLabel,
                      icon: Icons.schedule,
                    ),
                  if (room != null && room.isNotEmpty)
                    StatusPill(
                      room,
                      color: t.secondaryLabel,
                      icon: Icons.meeting_room,
                    ),
                  if (remind != null && !isPast)
                    StatusPill(
                      l10n.remindersDaysBefore(remind),
                      color: t.secondaryLabel,
                      icon: Icons.notifications_none,
                    ),
                ],
              ),
            ),
            if (scope != null && scope.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.examsScope, style: text.labelMedium),
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(scope, style: text.bodyMedium),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Biểu mẫu thêm hoặc sửa lịch kiểm tra.
class _ExamForm extends StatefulWidget {
  const _ExamForm({required this.controller, this.initial});

  final AppController controller;
  final Exam? initial;

  @override
  State<_ExamForm> createState() => _ExamFormState();
}

class _ExamFormState extends State<_ExamForm> {
  late final TextEditingController _room;
  late final TextEditingController _scope;
  late String _subjectId;
  late ExamKind _kind;
  DateKey? _date;
  MinuteOfDay? _start;
  int? _remind;

  /// Lỗi của từng chỗ, hiện ngay dưới chỗ đó (không gom về cuối bảng).
  String? _subjectError;
  String? _dateError;

  /// Các mức nhắc trước hay dùng. Null nghĩa là theo cài đặt chung.
  static const List<int?> _remindChoices = [null, 0, 1, 2, 3, 7];

  @override
  void initState() {
    super.initState();
    final old = widget.initial;
    _room = TextEditingController(text: old?.room ?? '');
    _scope = TextEditingController(text: old?.scope ?? '');
    _subjectId = old?.subjectId ?? '';
    _kind = old?.kind ?? ExamKind.quiz;
    _date = old?.date;
    _start = old?.start;
    _remind = old?.remindDaysBefore;
  }

  @override
  void dispose() {
    _room.dispose();
    _scope.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final picked = await _pickDate(context, _date);
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _dateError = null;
    });
  }

  Future<void> _pickStart() async {
    final picked = await _pickTime(context, _start);
    if (picked == null || !mounted) return;
    setState(() => _start = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final date = _date;
    // Báo mọi chỗ thiếu cùng lúc.
    setState(() {
      _subjectError = _subjectId.isEmpty ? l10n.validationPickSubject : null;
      _dateError = date == null ? l10n.validationPickDate : null;
    });
    if (_subjectId.isEmpty || date == null) return;
    final room = _room.text.trim();
    final scope = _scope.text.trim();
    final old = widget.initial;
    if (old == null) {
      await widget.controller.addExam(
        Exam.create(
          subjectId: _subjectId,
          date: date,
          kind: _kind,
          start: _start,
          room: room.isEmpty ? null : room,
          scope: scope.isEmpty ? null : scope,
          remindDaysBefore: _remind,
        ),
      );
    } else {
      await widget.controller.updateExam(
        old.copyWith(
          subjectId: _subjectId,
          date: date,
          kind: _kind,
          start: _start,
          clearStart: _start == null,
          room: room.isEmpty ? null : room,
          clearRoom: room.isEmpty,
          scope: scope.isEmpty ? null : scope,
          clearScope: scope.isEmpty,
          remindDaysBefore: _remind,
          clearRemind: _remind == null,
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
      title: l10n.examsDeleteTitle,
      message: l10n.examsDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.deleteExam(old.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final profile = widget.controller.activeProfile;
    final subjects = profile?.subjects ?? const <Subject>[];
    final date = _date;
    final start = _start;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChoiceWrap<String>(
          label: l10n.lessonSubject,
          help: subjects.isEmpty ? l10n.lessonNoSubjectYet : null,
          options: subjects.map((s) => s.id).toList(),
          selected: _subjectId.isEmpty ? null : _subjectId,
          labelOf: (id) => profile?.subjectById(id)?.name ?? l10n.subjectNone,
          colorOf: (id) {
            final s = profile?.subjectById(id);
            return s == null ? null : Color(s.colorValue);
          },
          onPick: (id) => setState(() {
            _subjectId = id;
            _subjectError = null;
          }),
        ),
        if (_subjectError != null) _ErrorText(_subjectError!),
        _ChoiceWrap<ExamKind>(
          label: l10n.examsKind,
          options: ExamKind.values,
          selected: _kind,
          labelOf: l10n.examKind,
          onPick: (v) => setState(() => _kind = v),
        ),
        _PickerRow(
          label: l10n.examsDate,
          value: date == null ? l10n.valueNotSet : fmt.fullDate(date),
          onTap: _pickDay,
        ),
        if (_dateError != null) _ErrorText(_dateError!),
        _PickerRow(
          label: l10n.examsTime,
          value: start == null ? l10n.valueNotSet : fmt.time(start),
          onTap: _pickStart,
          onClear: start == null ? null : () => setState(() => _start = null),
        ),
        AppField(controller: _room, label: l10n.examsRoom),
        AppField(
          controller: _scope,
          label: l10n.examsScope,
          hint: l10n.examsScopeHint,
          maxLines: 4,
        ),
        _ChoiceWrap<int?>(
          label: l10n.remindersTitle,
          options: _remindChoices,
          selected: _remind,
          labelOf: (v) => v == null
              ? l10n.remindersUseDefault
              : l10n.remindersDaysBefore(v),
          onPick: (v) => setState(() => _remind = v),
        ),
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
  final base = current ?? const MinuteOfDay(8 * 60);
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
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final dot = dotColor;
    // Theme cũ: blockFill = accent, pill = StadiumBorder, clip = antiAlias,
    // nên giống hệt trước. Pixel Pop: khối vàng góc vuông, viền mảnh.
    return Material(
      color: selected ? t.blockFill : Colors.transparent,
      clipBehavior: t.clip,
      shape: t.pill(
        side: BorderSide(color: selected ? t.accent : t.separator, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Insets.minTouch),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.screen,
              vertical: Insets.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dot != null)
                  Padding(
                    padding: const EdgeInsets.only(right: Insets.sm),
                    child: ColorDot(dot),
                  ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: selected ? t.onBlockFill : t.label),
                ),
              ],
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
    this.colorOf,
    this.help,
  });

  final String label;
  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onPick;
  final Color? Function(T)? colorOf;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final helpText = help;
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
                  dotColor: colorOf?.call(o),
                  onTap: () => onPick(o),
                ),
            ],
          ),
          if (helpText != null)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm, left: 2),
              child: Text(
                helpText,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: t.secondaryLabel),
              ),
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
    this.onClear,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final clear = onClear;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: Colors.transparent,
                  clipBehavior: t.clip,
                  shape: t.box(
                    Radii.control,
                    side: BorderSide(color: t.separator, width: 0.5),
                  ),
                  child: InkWell(
                    onTap: onTap,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: Insets.minTouch,
                      ),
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
              ),
              if (clear != null)
                IconButton(
                  onPressed: clear,
                  tooltip: l10n.actionDelete,
                  icon: const Icon(Icons.close),
                ),
            ],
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
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: red),
            ),
          ),
        ],
      ),
    );
  }
}
