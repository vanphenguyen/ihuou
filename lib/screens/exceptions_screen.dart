import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/lesson.dart';
import '../models/profile.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Màn hình thay đổi lịch: nghỉ học, đổi tiết, học bù (BR-04, BR-16).
///
/// Ngoại lệ không bao giờ sửa mẫu lịch tuần, nên bỏ ngoại lệ là lịch trở lại
/// như cũ (BRD quy tắc 7.4). Chữ trong màn hình phải nói rõ điều đó.
class ExceptionsScreen extends StatelessWidget {
  const ExceptionsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final profile = controller.activeProfile;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.exceptionsTitle),
            actions: profile == null
                ? null
                : [
                    IconButton(
                      tooltip: l10n.exceptionsAdd,
                      onPressed: () => _openForm(context),
                      icon: const Icon(Icons.add),
                    ),
                  ],
          ),
          body: GlassBackdrop(
            child: SafeArea(
              top: false,
              // Chưa có hồ sơ thì vẫn vẽ được, không làm app văng.
              child: profile == null
                  ? EmptyState(
                      title: l10n.emptyNoData,
                      hint: l10n.exceptionsEmptyHint,
                      icon: Icons.event_busy_outlined,
                    )
                  : _body(context, profile),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, StudentProfile profile) {
    final l10n = AppLocalizations.of(context);

    if (profile.exceptions.isEmpty) {
      return EmptyState(
        title: l10n.exceptionsEmpty,
        hint: l10n.exceptionsEmptyHint,
        icon: Icons.event_busy_outlined,
        action: FilledButton(
          onPressed: () => _openForm(context),
          child: Text(l10n.exceptionsAdd),
        ),
      );
    }

    final sorted = [...profile.exceptions]
      ..sort((a, b) => a.date.compareTo(b.date));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Insets.screen,
        Insets.screen,
        Insets.screen,
        Insets.xl,
      ),
      children: [
        _constrain(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nhắc lại luật 7.4 ngay trên danh sách: người dùng phải thấy rõ
              // thời khóa biểu gốc không bị sửa.
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.md),
                child: _noteCard(context, l10n.exceptionsEmptyHint),
              ),
              for (final e in sorted)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.sm),
                  child: _exceptionCard(context, profile, e),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _noteCard(BuildContext context, String message) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    return AppCard(
      color: Color.alphaBlend(t.accent.withValues(alpha: 0.10), t.card),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.md),
            child: Icon(Icons.info_outline, size: 20, color: t.accent),
          ),
          Expanded(
            child: Text(
              message,
              style: text.bodySmall?.copyWith(color: t.label),
            ),
          ),
        ],
      ),
    );
  }

  Widget _exceptionCard(
    BuildContext context,
    StudentProfile profile,
    ScheduleException e,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    final to = e.dateTo;
    final scope = to == null
        ? l10n.exceptionsAppliesOneDay(fmt.fullDate(e.date))
        : l10n.exceptionsAppliesRange(
            fmt.dayMonth(e.date),
            fmt.dayMonth(to),
          );

    final where = <String>[
      if (e.dayPart != null) l10n.dayPart(e.dayPart!),
      if (e.periodIndex != null) l10n.periodLabel(e.periodIndex!),
    ];
    final subject = profile.subjectById(e.subjectId);
    final who = <String>[
      if (e.teacher != null && e.teacher!.isNotEmpty) e.teacher!,
      if (e.room != null && e.room!.isNotEmpty) e.room!,
    ];

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.exceptionKind(e.kind), style: text.bodyLarge),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    scope,
                    style: text.bodySmall?.copyWith(
                      color: t.secondaryLabel,
                    ),
                  ),
                ),
                if (where.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      where.join(' · '),
                      style: text.bodySmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                  ),
                if (subject != null)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.sm),
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: Insets.sm),
                          child: ColorDot(Color(subject.colorValue)),
                        ),
                        // Tên môn là chữ người dùng nhập: giữ nguyên văn.
                        Expanded(
                          child: Text(subject.name, style: text.bodyMedium),
                        ),
                      ],
                    ),
                  ),
                if (who.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      who.join(' · '),
                      style: text.bodySmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                  ),
                if (e.note != null && e.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.sm),
                    child: Text(e.note!, style: text.bodyMedium),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.actionDelete,
            onPressed: () => _delete(context, e),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  Future<void> _openForm(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await showFormSheet<void>(
      context,
      title: l10n.exceptionsAdd,
      builder: (_) => _ExceptionForm(controller: controller),
    );
  }

  Future<void> _delete(BuildContext context, ScheduleException e) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.exceptionsDeleteTitle,
      message: l10n.exceptionsDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await controller.deleteException(e.id);
  }

  /// iPad: giới hạn bề ngang cho dễ đọc.
  Widget _constrain(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}

/// Loại ngoại lệ có cần chọn buổi hay không.
bool _needsPart(ScheduleExceptionKind kind) =>
    kind != ScheduleExceptionKind.dayOff;

/// Loại ngoại lệ có cần chọn tiết hay không.
bool _needsPeriod(ScheduleExceptionKind kind) =>
    kind == ScheduleExceptionKind.lessonOff ||
    kind == ScheduleExceptionKind.lessonChanged ||
    kind == ScheduleExceptionKind.makeupLesson;

/// Loại ngoại lệ có cần môn, giáo viên, phòng thay thế hay không.
bool _needsSubject(ScheduleExceptionKind kind) =>
    kind == ScheduleExceptionKind.lessonChanged ||
    kind == ScheduleExceptionKind.makeupLesson;

/// Biểu mẫu khai báo một thay đổi lịch.
class _ExceptionForm extends StatefulWidget {
  const _ExceptionForm({required this.controller});

  final AppController controller;

  @override
  State<_ExceptionForm> createState() => _ExceptionFormState();
}

class _ExceptionFormState extends State<_ExceptionForm> {
  ScheduleExceptionKind _kind = ScheduleExceptionKind.dayOff;
  DateKey _from = DateKey.today();
  DateKey? _to;
  DayPart _part = DayPart.morning;
  int _period = 1;
  String? _subjectId;
  final TextEditingController _teacher = TextEditingController();
  final TextEditingController _room = TextEditingController();
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _teacher.dispose();
    _room.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final text = Theme.of(context).textTheme;
    final profile = widget.controller.activeProfile;
    if (profile == null) return const SizedBox.shrink();

    final slots = profile.periodsOf(_part);
    final indices = slots.isEmpty
        ? const [1, 2, 3, 4, 5]
        : [for (final s in slots) s.index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _label(context, l10n.exceptionsKind),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (final k in ScheduleExceptionKind.values)
              ChoiceChip(
                selected: k == _kind,
                onSelected: (_) => setState(() => _kind = k),
                label: Text(l10n.exceptionKind(k)),
              ),
          ],
        ),
        const SizedBox(height: Insets.md),
        _label(context, l10n.exceptionsFrom),
        _dateButton(context, fmt.fullDate(_from), () => _pickFrom(context)),
        const SizedBox(height: Insets.md),
        _label(context, l10n.exceptionsTo),
        _dateButton(
          context,
          _to == null ? l10n.exceptionsToHelp : fmt.fullDate(_to!),
          () => _pickTo(context),
          muted: _to == null,
          onClear: _to == null ? null : () => setState(() => _to = null),
        ),
        Padding(
          padding: const EdgeInsets.only(top: Insets.xs, left: 2),
          child: Text(
            l10n.exceptionsToHelp,
            style: text.bodySmall?.copyWith(color: context.glass.secondaryLabel),
          ),
        ),
        const SizedBox(height: Insets.md),
        if (_needsPart(_kind)) ...[
          _label(context, l10n.lessonPart),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final p in DayPart.values)
                if (p != DayPart.evening ||
                    profile.settings.showEveningPart ||
                    _part == DayPart.evening)
                  ChoiceChip(
                    selected: p == _part,
                    onSelected: (_) => setState(() => _part = p),
                    label: Text(l10n.dayPart(p)),
                  ),
            ],
          ),
          const SizedBox(height: Insets.md),
        ],
        if (_needsPeriod(_kind)) ...[
          _label(context, l10n.lessonPeriod),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final i in indices)
                ChoiceChip(
                  selected: i == _period,
                  onSelected: (_) => setState(() => _period = i),
                  label: Text(l10n.periodLabel(i)),
                ),
            ],
          ),
          const SizedBox(height: Insets.md),
        ],
        if (_needsSubject(_kind)) ...[
          _label(context, l10n.exceptionsNewSubject),
          if (profile.subjects.isEmpty)
            Text(
              l10n.lessonNoSubjectYet,
              style: text.bodyMedium?.copyWith(
                color: context.glass.secondaryLabel,
              ),
            )
          else
            Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                for (final s in profile.subjects)
                  ChoiceChip(
                    selected: s.id == _subjectId,
                    onSelected: (_) => setState(() => _subjectId = s.id),
                    avatar: ColorDot(Color(s.colorValue)),
                    label: Text(s.name),
                  ),
              ],
            ),
          const SizedBox(height: Insets.md),
          AppField(controller: _teacher, label: l10n.lessonTeacher),
          AppField(controller: _room, label: l10n.lessonRoom),
        ],
        AppField(
          controller: _reason,
          label: l10n.exceptionsReason,
          hint: l10n.exceptionsReasonHint,
          maxLines: 3,
        ),
        const SizedBox(height: Insets.sm),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
      ],
    );
  }

  Widget _label(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _dateButton(
    BuildContext context,
    String label,
    VoidCallback onTap, {
    bool muted = false,
    VoidCallback? onClear,
  }) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              // Chỉ đặt chiều cao *tối thiểu*: chữ to thì nút tự cao thêm.
              minimumSize: const Size.fromHeight(Insets.minTouch),
              alignment: Alignment.centerLeft,
              foregroundColor: muted ? t.secondaryLabel : t.label,
            ),
            child: Text(label),
          ),
        ),
        if (onClear != null)
          IconButton(
            tooltip: l10n.actionDelete,
            onPressed: onClear,
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }

  Future<void> _pickFrom(BuildContext context) async {
    final picked = await _pickDate(context, _from);
    if (picked == null) return;
    setState(() {
      _from = picked;
      // Khoảng ngược thì bỏ ngày cuối, để dữ liệu không vô nghĩa.
      if (_to != null && _to!.isBefore(picked)) _to = null;
    });
  }

  Future<void> _pickTo(BuildContext context) async {
    final picked = await _pickDate(context, _to ?? _from);
    if (picked == null) return;
    if (picked.isBefore(_from)) return;
    setState(() => _to = picked);
  }

  Future<DateKey?> _pickDate(BuildContext context, DateKey initial) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toDateTime(),
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2, 12, 31),
    );
    return picked == null ? null : DateKey.fromDateTime(picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    if (_needsSubject(_kind) && (_subjectId == null || _subjectId!.isEmpty)) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.validationPickSubject)),
      );
      return;
    }

    final teacher = _teacher.text.trim();
    final room = _room.text.trim();
    final reason = _reason.text.trim();

    await widget.controller.addException(
      ScheduleException.create(
        kind: _kind,
        date: _from,
        dateTo: _to,
        dayPart: _needsPart(_kind) ? _part : null,
        periodIndex: _needsPeriod(_kind) ? _period : null,
        subjectId: _needsSubject(_kind) ? _subjectId : null,
        teacher: _needsSubject(_kind) && teacher.isNotEmpty ? teacher : null,
        room: _needsSubject(_kind) && room.isNotEmpty ? room : null,
        note: reason.isEmpty ? null : reason,
      ),
    );
    if (!mounted) return;
    navigator.pop();
  }
}
