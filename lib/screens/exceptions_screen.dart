import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/day_schedule.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/ids.dart';
import '../models/lesson.dart';
import '../models/profile.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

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
          appBar: ContentAppBar(
            title: Text(l10n.exceptionsTitle),
            actions: profile == null
                ? null
                : [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: RoundButton(
                        icon: Icons.add,
                        tooltip: l10n.exceptionsAdd,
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
      // Bấm vào thẻ là mở bảng sửa, giống các màn hình khác (A-09).
      onTap: () => _openForm(context, initial: e),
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

  Future<void> _openForm(
    BuildContext context, {
    ScheduleException? initial,
  }) async {
    final l10n = AppLocalizations.of(context);
    await showFormSheet<void>(
      context,
      title: initial == null ? l10n.exceptionsAdd : l10n.exceptionsEdit,
      builder: (_) => _ExceptionForm(controller: controller, initial: initial),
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
  const _ExceptionForm({required this.controller, this.initial});

  final AppController controller;

  /// Thay đổi lịch đang sửa. Null nghĩa là thêm mới.
  final ScheduleException? initial;

  @override
  State<_ExceptionForm> createState() => _ExceptionFormState();
}

class _ExceptionFormState extends State<_ExceptionForm> {
  late ScheduleExceptionKind _kind =
      widget.initial?.kind ?? ScheduleExceptionKind.dayOff;
  late DateKey _from = widget.initial?.date ?? DateKey.today();
  late DateKey? _to = widget.initial?.dateTo;
  late DayPart _part = widget.initial?.dayPart ?? DayPart.morning;
  late int _period = widget.initial?.periodIndex ?? 1;
  late String? _subjectId = widget.initial?.subjectId;
  late final TextEditingController _teacher = TextEditingController(
    text: widget.initial?.teacher ?? '',
  );
  late final TextEditingController _room = TextEditingController(
    text: widget.initial?.room ?? '',
  );
  late final TextEditingController _reason = TextEditingController(
    text: widget.initial?.note ?? '',
  );

  /// Lỗi hiện ngay dưới hàng chọn môn, không dùng SnackBar (bị bảng che).
  String? _subjectError;

  /// Lỗi hiện ngay dưới ô "Đến ngày" (A-18).
  String? _toError;

  /// Lỗi hiện ngay dưới hàng chọn tiết (F-07, F-12).
  String? _slotError;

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

    // Như biểu mẫu tiết học: số tiết của mọi khung giờ của hồ sơ (F25-04).
    final known = profile.periodIndicesAnyDay(_part);
    final indices = known.isEmpty ? const [1, 2, 3, 4, 5] : known;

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
                onSelected: (_) => setState(() {
                  _kind = k;
                  _slotError = null;
                }),
                label: Text(l10n.exceptionKind(k)),
              ),
          ],
        ),
        const SizedBox(height: Insets.md),
        _label(context, l10n.exceptionsFrom),
        _dateButton(context, fmt.fullDate(_from), () => _pickFrom(context)),
        const SizedBox(height: Insets.md),
        _label(context, l10n.exceptionsTo),
        // Nút ghi "Chưa chọn"; câu hướng dẫn chỉ hiện một lần bên dưới (A-19).
        _dateButton(
          context,
          _to == null ? l10n.valueNotSet : fmt.fullDate(_to!),
          () => _pickTo(context),
          muted: _to == null,
          onClear: _to == null
              ? null
              : () => setState(() {
                  _to = null;
                  _toError = null;
                }),
        ),
        if (_toError != null) FieldError(_toError!),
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
                    onSelected: (_) => setState(() {
                      _part = p;
                      _slotError = null;
                    }),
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
                    onSelected: (_) => setState(() {
                      _subjectId = s.id;
                      _subjectError = null;
                    }),
                    avatar: ColorDot(Color(s.colorValue)),
                    label: Text(s.name),
                  ),
              ],
            ),
          if (_subjectError != null) FieldError(_subjectError!),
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
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _from = picked;
      _slotError = null;
      // Khoảng ngược thì giữ ngày cuối và báo ngay dưới ô (F-06), không xóa
      // im lặng.
      _toError = _to != null && _to!.isBefore(picked)
          ? l10n.yearEndBeforeStart
          : null;
    });
  }

  /// Lỗi của hàng chọn tiết: học bù vào tiết đã có môn (F-07), hoặc nghỉ một
  /// tiết vốn không có môn (F-12). Tính trên lịch đã áp dụng các thay đổi
  /// khác, bỏ chính thay đổi đang sửa. Không sửa lịch gốc.
  String? _slotProblem(AppLocalizations l10n, StudentProfile profile) {
    if (_kind != ScheduleExceptionKind.makeupLesson &&
        _kind != ScheduleExceptionKind.lessonOff) {
      return null;
    }
    final editingId = widget.initial?.id;
    final engine = ScheduleEngine(
      profile.copyWith(
        exceptions: [
          for (final e in profile.exceptions)
            if (e.id != editingId) e,
        ],
      ),
    );
    final last = _to ?? _from;
    var anyLesson = false;
    // Giới hạn một năm để khoảng ngày rất dài không làm treo biểu mẫu.
    for (var d = _from, n = 0; !last.isBefore(d) && n < 366; d = d.addDays(1), n++) {
      final day = engine.resolve(d);
      for (final x in day.lessons) {
        if (x.dayPart != _part || x.periodIndex != _period) continue;
        if (_kind == ScheduleExceptionKind.makeupLesson && !x.isCancelled) {
          final name = x.subject?.name ?? x.originalSubject?.name ?? '';
          return l10n.exceptionsMakeupSlotTaken(name);
        }
        if (x.status != LessonStatus.makeup) anyLesson = true;
      }
    }
    if (_kind == ScheduleExceptionKind.lessonOff && !anyLesson) {
      return l10n.exceptionsLessonOffEmpty;
    }
    return null;
  }

  Future<void> _pickTo(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    // Lịch chỉ cho chọn từ "Từ ngày" trở đi (A-18).
    final picked = await _pickDate(context, _to ?? _from, first: _from);
    if (picked == null) return;
    setState(() {
      if (picked.isBefore(_from)) {
        _toError = l10n.yearEndBeforeStart;
      } else {
        _to = picked;
        _toError = null;
      }
    });
  }

  Future<DateKey?> _pickDate(
    BuildContext context,
    DateKey initial, {
    DateKey? first,
  }) async {
    final now = DateTime.now();
    final firstDate = first?.toDateTime() ?? DateTime(now.year - 2);
    final lastDate = DateTime(now.year + 2, 12, 31);
    var start = initial.toDateTime();
    if (start.isBefore(firstDate)) start = firstDate;
    if (start.isAfter(lastDate)) start = lastDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: start,
      firstDate: firstDate.isAfter(lastDate) ? lastDate : firstDate,
      lastDate: lastDate,
    );
    return picked == null ? null : DateKey.fromDateTime(picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);

    final profile = widget.controller.activeProfile;
    if (profile == null) return;
    // Kiểm tra mọi ô một lượt để người dùng thấy hết lỗi ngay (F-09).
    final noSubject =
        _needsSubject(_kind) && (_subjectId == null || _subjectId!.isEmpty);
    final badRange = _to != null && _to!.isBefore(_from);
    final slotProblem = badRange ? null : _slotProblem(l10n, profile);
    if (noSubject || badRange || slotProblem != null) {
      setState(() {
        _subjectError = noSubject ? l10n.validationPickSubject : null;
        _toError = badRange ? l10n.yearEndBeforeStart : null;
        _slotError = slotProblem;
      });
      return;
    }

    final teacher = _teacher.text.trim();
    final room = _room.text.trim();
    final reason = _reason.text.trim();

    final initial = widget.initial;
    final save = initial == null
        ? widget.controller.addException
        : widget.controller.updateException;
    await save(
      ScheduleException(
        id: initial?.id ?? IdGen.next(),
        lessonId: initial?.lessonId,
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
