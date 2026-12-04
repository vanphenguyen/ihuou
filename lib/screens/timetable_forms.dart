part of 'timetable_screen.dart';

/// Biểu mẫu thêm hoặc sửa một tiết trong mẫu lịch tuần.
class _LessonForm extends StatefulWidget {
  const _LessonForm({
    required this.controller,
    required this.weekday,
    required this.part,
    required this.period,
    this.lesson,
    this.edition,
  });

  final AppController controller;
  final Lesson? lesson;
  final int weekday;
  final DayPart part;
  final int period;

  /// Đợt thời khóa biểu đang sửa (BR-22). Null là đợt đầu tiên. Tiết mới thuộc
  /// đợt này; tiết có sẵn giữ đợt của nó.
  final DateKey? edition;

  @override
  State<_LessonForm> createState() => _LessonFormState();
}

class _LessonFormState extends State<_LessonForm> {
  late String? _subjectId;
  late int _weekday;
  late DayPart _part;
  late int _period;
  late WeekPattern _pattern;
  late final TextEditingController _teacher;
  late final TextEditingController _room;
  late final TextEditingController _note;

  /// Lỗi hiện ngay trong bảng: chưa chọn môn, hoặc tiết đã có môn khác.
  String? _subjectError;
  String? _slotError;

  @override
  void initState() {
    super.initState();
    final lesson = widget.lesson;
    // Thêm mới thì không chọn sẵn môn nào, tránh lưu nhầm môn đầu danh sách.
    _subjectId = lesson?.subjectId;
    _weekday = lesson?.weekday ?? widget.weekday;
    _part = lesson?.dayPart ?? widget.part;
    _period = lesson?.periodIndex ?? widget.period;
    _pattern = lesson?.weekPattern ?? WeekPattern.every;
    _teacher = TextEditingController(text: lesson?.teacher ?? '');
    _room = TextEditingController(text: lesson?.room ?? '');
    _note = TextEditingController(text: lesson?.note ?? '');
  }

  @override
  void dispose() {
    _teacher.dispose();
    _room.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final profile = widget.controller.activeProfile;
    if (profile == null) return const SizedBox.shrink();

    final cycleOn = profile.settings.weekCycle.mode != WeekCycleMode.none;
    // Số tiết lấy từ MỌI khung giờ của hồ sơ, không chỉ khung đang dùng: thứ
    // có khung giờ riêng 6 tiết thì vẫn chọn được tiết 6 (F25-04). Buổi chưa
    // khai báo khung giờ thì vẫn cho chọn vài tiết đầu, nếu không biểu mẫu sẽ
    // bế tắc.
    final known = profile.periodIndicesAnyDay(_part);
    final indices = known.isEmpty ? const [1, 2, 3, 4, 5] : known;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.lessonPickSubject, style: text.titleSmall),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, bottom: Insets.md),
          child: profile.subjects.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.lessonNoSubjectYet,
                      style: text.bodyMedium?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.sm),
                      child: FilledButton(
                        onPressed: _goToSubjects,
                        child: Text(l10n.subjectsAdd),
                      ),
                    ),
                  ],
                )
              : Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    for (final s in profile.subjects)
                      ChoiceChip(
                        selected: s.id == _subjectId,
                        onSelected: (_) => setState(() {
                          _subjectId = s.id;
                          _subjectError = null;
                        }),
                        avatar: ColorDot(Color(s.colorValue)),
                        label: Text(s.name),
                      ),
                  ],
                ),
        ),
        if (_subjectError != null) FieldError(_subjectError!),
        _label(context, l10n.lessonWeekday),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (var d = DateTime.monday; d <= DateTime.sunday; d++)
              ChoiceChip(
                selected: d == _weekday,
                onSelected: (_) => setState(() {
                  _weekday = d;
                  _slotError = null;
                }),
                label: Text(l10n.weekdayShort(d)),
              ),
          ],
        ),
        const SizedBox(height: Insets.md),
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
                  onSelected: (_) => setState(() {
                    _part = p;
                    _slotError = null;
                  }),
                  label: Text(l10n.dayPart(p)),
                ),
          ],
        ),
        const SizedBox(height: Insets.md),
        _label(context, l10n.lessonPeriod),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (final i in indices)
              ChoiceChip(
                selected: i == _period,
                onSelected: (_) => setState(() {
                  _period = i;
                  _slotError = null;
                }),
                label: Text(l10n.periodLabel(i)),
              ),
          ],
        ),
        if (_slotError != null) FieldError(_slotError!),
        const SizedBox(height: Insets.md),
        // Chỉ hỏi mẫu tuần khi hồ sơ thật sự dùng chu kỳ tuần (BR-15).
        if (cycleOn) ...[
          _label(context, l10n.lessonWeekPattern),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final p in WeekPattern.values)
                ChoiceChip(
                  selected: p == _pattern,
                  onSelected: (_) => setState(() {
                    _pattern = p;
                    _slotError = null;
                  }),
                  label: Text(l10n.weekPattern(p)),
                ),
            ],
          ),
          const SizedBox(height: Insets.md),
        ],
        AppField(
          controller: _teacher,
          label: l10n.lessonTeacher,
          hint: l10n.lessonTeacherHint,
          // Tên giáo viên viết tắt như trên bảng của trường: giữ nguyên chữ hoa.
          textCapitalization: TextCapitalization.words,
          onChanged: (_) => setState(() {}),
        ),
        _teacherSuggestions(context, profile),
        AppField(controller: _room, label: l10n.lessonRoom),
        AppField(controller: _note, label: l10n.lessonNote, maxLines: 3),
        const SizedBox(height: Insets.sm),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
        if (widget.lesson != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: TextButton(
              onPressed: _delete,
              style: TextButton.styleFrom(
                foregroundColor: t.danger,
              ),
              child: Text(l10n.actionDelete),
            ),
          ),
      ],
    );
  }

  Widget _label(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  /// Giáo viên gợi ý cho môn đang chọn (BR-23): giáo viên mặc định của môn và
  /// những người đã dạy môn này ở các tiết khác. Một môn có thể do nhiều thầy cô
  /// dạy trong cùng một lớp, nên gợi ý lấy theo từng tiết chứ không chỉ theo môn.
  List<String> _suggestedTeachers(StudentProfile profile) {
    final id = _subjectId;
    if (id == null) return const [];
    final seen = <String>{};
    final out = <String>[];
    void add(String? name) {
      final n = name?.trim() ?? '';
      if (n.isNotEmpty && seen.add(n)) out.add(n);
    }

    add(profile.subjectById(id)?.teacher);
    for (final l in profile.lessons) {
      if (l.subjectId == id) add(l.teacher);
    }
    return out;
  }

  Widget _teacherSuggestions(BuildContext context, StudentProfile profile) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final t = context.glass;
    final current = _teacher.text.trim();
    // Không gợi ý lại đúng tên đang gõ.
    final names = _suggestedTeachers(profile)
        .where((n) => n != current)
        .toList();
    if (names.isEmpty) return const SizedBox(height: Insets.md);
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
            child: Text(
              l10n.lessonTeacherSuggest,
              style: text.bodySmall?.copyWith(color: t.secondaryLabel),
            ),
          ),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final name in names)
                ActionChip(
                  label: Text(name),
                  onPressed: () => setState(() {
                    _teacher.text = name;
                    _teacher.selection = TextSelection.collapsed(
                      offset: name.length,
                    );
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _goToSubjects() {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SubjectsScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);

    final subjectId = _subjectId;
    final noSubject = subjectId == null || subjectId.isEmpty;

    // Không xếp hai môn vào cùng một tiết: hỏi lõi trước khi lưu.
    // Chỉ xét các tiết cùng đợt: hai đợt khác nhau được phép trùng chỗ.
    final edition = widget.lesson?.effectiveFrom ?? widget.edition;
    final clash = widget.controller.lessonAt(
      weekday: _weekday,
      part: _part,
      period: _period,
      pattern: _pattern,
      ignoreId: widget.lesson?.id,
      edition: edition,
    );
    // Báo mọi lỗi cùng một lượt (F-09); lỗi trùng tiết nói rõ môn nào đang
    // chiếm chỗ (F-05).
    if (noSubject || clash != null) {
      final taken = clash == null
          ? null
          : widget.controller.activeProfile?.subjectById(clash.subjectId)?.name;
      setState(() {
        _subjectError = noSubject ? l10n.validationPickSubject : null;
        _slotError = clash == null
            ? null
            : taken == null
            ? l10n.timetableSlotTaken
            : l10n.timetableSlotTakenBy(taken);
      });
      return;
    }

    final teacher = _teacher.text.trim();
    final room = _room.text.trim();
    final note = _note.text.trim();
    final old = widget.lesson;

    if (old == null) {
      await widget.controller.addLesson(
        Lesson.create(
          subjectId: subjectId,
          weekday: _weekday,
          dayPart: _part,
          periodIndex: _period,
          weekPattern: _pattern,
          teacher: teacher.isEmpty ? null : teacher,
          room: room.isEmpty ? null : room,
          note: note.isEmpty ? null : note,
          effectiveFrom: edition,
        ),
      );
    } else {
      await widget.controller.updateLesson(
        old.copyWith(
          subjectId: subjectId,
          weekday: _weekday,
          dayPart: _part,
          periodIndex: _period,
          weekPattern: _pattern,
          teacher: teacher.isEmpty ? null : teacher,
          room: room.isEmpty ? null : room,
          note: note.isEmpty ? null : note,
          clearTeacher: teacher.isEmpty,
          clearRoom: room.isEmpty,
          clearNote: note.isEmpty,
        ),
      );
    }
    if (!mounted) return;
    navigator.pop();
  }

  Future<void> _delete() async {
    final old = widget.lesson;
    if (old == null) return;
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.timetableDeleteLessonTitle,
      message: l10n.timetableDeleteLessonBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.deleteLesson(old.id);
    if (!mounted) return;
    navigator.pop();
  }
}

/// Biểu mẫu chép lịch của một thứ sang thứ khác.
class _CopyDayForm extends StatefulWidget {
  const _CopyDayForm({required this.controller, this.edition});

  final AppController controller;

  /// Đợt thời khóa biểu đang sửa (BR-22). Chỉ chép trong đợt này.
  final DateKey? edition;

  @override
  State<_CopyDayForm> createState() => _CopyDayFormState();
}

class _CopyDayFormState extends State<_CopyDayForm> {
  int _from = DateTime.monday;
  int _to = DateTime.tuesday;

  /// Báo ngay trong bảng khi ngày nguồn không có tiết nào.
  String? _error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.timetableCopyFrom, style: text.titleSmall),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, bottom: Insets.md),
          child: Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                ChoiceChip(
                  selected: d == _from,
                  onSelected: (_) => setState(() {
                    _from = d;
                    _error = null;
                    // Không cho chép vào chính ngày nguồn.
                    if (_to == _from) {
                      _to = _from == DateTime.sunday
                          ? DateTime.monday
                          : _from + 1;
                    }
                  }),
                  label: Text(l10n.weekdayShort(d)),
                ),
            ],
          ),
        ),
        Text(l10n.timetableCopyTo, style: text.titleSmall),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, bottom: Insets.md),
          child: Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                if (d != _from)
                  ChoiceChip(
                    selected: d == _to,
                    onSelected: (_) => setState(() => _to = d),
                    label: Text(l10n.weekdayShort(d)),
                  ),
            ],
          ),
        ),
        if (_error != null) FieldError(_error!),
        FilledButton(onPressed: _copy, child: Text(l10n.actionCopy)),
      ],
    );
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Ngày nguồn không có tiết thì chép chỉ làm mất sạch lịch ngày đích.
    final lessons = widget.controller.activeProfile?.lessons ?? const [];
    if (!lessons.any(
      (l) => l.weekday == _from && l.effectiveFrom == widget.edition,
    )) {
      setState(() => _error = l10n.timetableCopyEmptySource);
      return;
    }
    // Chép là thay sạch lịch ngày đích, nên phải hỏi trước (BRD 7.11).
    final ok = await confirmAction(
      context,
      title: l10n.timetableCopyConfirmTitle(l10n.weekday(_to)),
      message: l10n.timetableCopyConfirmBody,
      confirmLabel: l10n.actionConfirm,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.copyDay(
      fromWeekday: _from,
      toWeekday: _to,
      edition: widget.edition,
    );
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.timetableCopiedDay(l10n.weekday(_from)))),
    );
  }
}
