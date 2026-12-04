part of 'homework_screen.dart';

/// Biểu mẫu thêm hoặc sửa bài tập.
class _HomeworkForm extends StatefulWidget {
  const _HomeworkForm({required this.controller, this.initial});

  final AppController controller;
  final Homework? initial;

  @override
  State<_HomeworkForm> createState() => _HomeworkFormState();
}

class _HomeworkFormState extends State<_HomeworkForm> {
  late final TextEditingController _title;
  late final TextEditingController _detail;
  late String _subjectId;
  DateKey? _due;
  DateKey? _assigned;

  /// Lỗi của từng ô, hiện ngay dưới ô đó (không gom về cuối biểu mẫu).
  String? _titleError;
  String? _dueError;
  String? _assignedError;

  @override
  void initState() {
    super.initState();
    final old = widget.initial;
    _title = TextEditingController(text: old?.title ?? '');
    _detail = TextEditingController(text: old?.detail ?? '');
    _subjectId = old?.subjectId ?? '';
    _due = old?.due;
    _assigned = old?.assigned;
  }

  @override
  void dispose() {
    _title.dispose();
    _detail.dispose();
    super.dispose();
  }

  Future<void> _pickDue() async {
    final picked = await _pickDate(context, _due);
    if (picked == null || !mounted) return;
    setState(() {
      _due = picked;
      _dueError = null;
    });
  }

  Future<void> _pickAssigned() async {
    final picked = await _pickDate(context, _assigned);
    if (picked == null || !mounted) return;
    setState(() {
      _assigned = picked;
      _assignedError = null;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final title = _title.text.trim();
    final due = _due;
    final assigned = _assigned;
    // Ngày giao sau hạn nộp là nhập nhầm (F-03).
    final assignedLate =
        due != null && assigned != null && assigned.isAfter(due);
    // Kiểm tra mọi ô một lượt để người dùng thấy hết chỗ thiếu ngay.
    setState(() {
      _titleError = title.isEmpty ? l10n.errorRequiredField : null;
      _dueError = due == null ? l10n.validationPickDate : null;
      _assignedError = assignedLate ? l10n.homeworkAssignedAfterDue : null;
    });
    if (title.isEmpty || due == null || assignedLate) return;
    final detail = _detail.text.trim();
    final old = widget.initial;
    if (old == null) {
      await widget.controller.addHomework(
        Homework.create(
          subjectId: _subjectId,
          title: title,
          due: due,
          assigned: _assigned,
          detail: detail.isEmpty ? null : detail,
        ),
      );
    } else {
      await widget.controller.updateHomework(
        old.copyWith(
          subjectId: _subjectId,
          title: title,
          due: due,
          assigned: _assigned,
          clearAssigned: _assigned == null,
          detail: detail.isEmpty ? null : detail,
          clearDetail: detail.isEmpty,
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
      title: l10n.homeworkDeleteTitle,
      message: l10n.homeworkDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.deleteHomework(old.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final profile = widget.controller.activeProfile;
    final subjects = profile?.subjects ?? const <Subject>[];
    final due = _due;
    final assigned = _assigned;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: _title,
          label: l10n.homeworkWhat,
          hint: l10n.homeworkWhatHint,
          maxLines: 3,
          error: _titleError,
          onChanged: (_) {
            if (_titleError != null) setState(() => _titleError = null);
          },
        ),
        _ChoiceWrap<String>(
          label: l10n.lessonSubject,
          help: subjects.isEmpty ? l10n.lessonNoSubjectYet : null,
          options: ['', ...subjects.map((s) => s.id)],
          selected: _subjectId,
          labelOf: (id) =>
              profile?.subjectById(id)?.name ?? l10n.subjectNone,
          colorOf: (id) {
            final s = profile?.subjectById(id);
            return s == null ? null : Color(s.colorValue);
          },
          onPick: (id) => setState(() => _subjectId = id),
        ),
        _PickerRow(
          label: l10n.homeworkDue,
          value: due == null ? l10n.valueNotSet : fmt.fullDate(due),
          onTap: _pickDue,
        ),
        if (_dueError != null) _ErrorText(_dueError!),
        _PickerRow(
          label: l10n.homeworkAssigned,
          value: assigned == null ? l10n.valueNotSet : fmt.fullDate(assigned),
          onTap: _pickAssigned,
          onClear: assigned == null
              ? null
              : () => setState(() {
                  _assigned = null;
                  _assignedError = null;
                }),
        ),
        if (_assignedError != null) _ErrorText(_assignedError!),
        AppField(
          controller: _detail,
          label: l10n.homeworkDetail,
          maxLines: 4,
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

/// Chọn ngày bằng bộ chọn của hệ thống, trả về [DateKey].
Future<DateKey?> _pickDate(BuildContext context, DateKey? current) async {
  final today = DateKey.today();
  final initial = (current ?? today).toDateTime();
  final picked = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(today.year - 2),
    lastDate: DateTime(today.year + 3, 12, 31),
  );
  return picked == null ? null : DateKey.fromDateTime(picked);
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
    return Material(
      color: selected ? t.accent : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? t.accent : t.separator,
          width: 0.5,
        ),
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
                // Flexible: tên môn dài ("Giáo dục quốc phòng và an ninh") phải
                // xuống dòng trong chip, không được tràn ra ngoài bảng nhập.
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: selected ? t.onAccent : t.label,
                    ),
                  ),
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
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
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
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(Radii.control),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: 16,
            color: t.danger,
          ),
          const SizedBox(width: Insets.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: t.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
