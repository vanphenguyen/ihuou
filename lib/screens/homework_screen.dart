import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import '../models/tasks.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Bộ lọc danh sách bài tập (BR-05).
enum _HwFilter { all, todo, done }

/// Cách nhóm danh sách bài tập.
enum _HwGroup { due, subject }

/// Màn hình Bài tập (BR-05).
///
/// Mặc định nhóm theo hạn nộp, vì học sinh mở màn này để biết "hôm nay phải
/// nộp gì" trước khi quan tâm bài đó thuộc môn nào.
class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  _HwFilter _filter = _HwFilter.all;
  _HwGroup _group = _HwGroup.due;

  void _openForm({Homework? initial}) {
    final l10n = AppLocalizations.of(context);
    showFormSheet<void>(
      context,
      title: initial == null ? l10n.homeworkAdd : l10n.homeworkEdit,
      builder: (_) =>
          _HomeworkForm(controller: widget.controller, initial: initial),
    );
  }

  @override
  Widget build(BuildContext context) {
    // HomeShell đã bọc sẵn Scaffold + GlassBackdrop + SafeArea cho mỗi thẻ,
    // nên ở đây không bọc lại: thêm một nền đặc nữa sẽ che nền chuyển màu.
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) =>
          _body(context, widget.controller.activeProfile),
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

    final all = profile.homework;
    final today = DateKey.today();
    final doneCount = all.where((h) => h.isDone).length;
    final shown = switch (_filter) {
      _HwFilter.all => all,
      _HwFilter.todo => all.where((h) => !h.isDone).toList(),
      _HwFilter.done => all.where((h) => h.isDone).toList(),
    };

    final content = Column(
      children: [
        // Thẻ này không có AppBar riêng (HomeShell không cấp), nên tiêu đề và
        // nút Thêm nằm trong nội dung, giống thẻ "Thêm".
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.screen,
            Insets.md,
            Insets.sm,
            0,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeworkTitle,
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ),
              IconButton(
                onPressed: _openForm,
                tooltip: l10n.homeworkAdd,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.screen,
            Insets.md,
            Insets.screen,
            Insets.sm,
          ),
          child: _Header(
            total: all.length,
            done: doneCount,
            filter: _filter,
            group: _group,
            onFilter: (v) => setState(() => _filter = v),
            onGroup: (v) => setState(() => _group = v),
          ),
        ),
        Expanded(child: _list(context, profile, all, shown, today)),
      ],
    );

    return _constrain(context, content);
  }

  Widget _list(
    BuildContext context,
    StudentProfile profile,
    List<Homework> all,
    List<Homework> shown,
    DateKey today,
  ) {
    final l10n = AppLocalizations.of(context);
    if (all.isEmpty) {
      return EmptyState(
        title: l10n.homeworkEmpty,
        hint: l10n.homeworkEmptyHint,
        icon: Icons.assignment,
        action: FilledButton(
          onPressed: _openForm,
          child: Text(l10n.homeworkAdd),
        ),
      );
    }
    if (shown.isEmpty) {
      // Lọc "chưa làm" mà rỗng nghĩa là đã làm hết, khác với chưa có bài nào.
      return EmptyState(
        title: _filter == _HwFilter.done
            ? l10n.homeworkNoneInFilter
            : l10n.todayAllDone,
        icon: Icons.check_circle,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Insets.screen,
        0,
        Insets.screen,
        Insets.xl,
      ),
      children: _group == _HwGroup.due
          ? _dueGroups(context, profile, shown, today)
          : _subjectGroups(context, profile, shown, today),
    );
  }

  List<Widget> _dueGroups(
    BuildContext context,
    StudentProfile profile,
    List<Homework> shown,
    DateKey today,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final items = [...shown]..sort(_byDue);
    final overdue = items.where((h) => h.isOverdue(today)).toList();
    final rest = items.where((h) => !h.isOverdue(today)).toList();

    final out = <Widget>[];
    if (overdue.isNotEmpty) {
      out.add(_groupHeader(l10n.homeworkOverdue));
      out.addAll(overdue.map((h) => _tile(profile, h, today)));
    }
    DateKey? current;
    for (final h in rest) {
      if (current != h.due) {
        current = h.due;
        final days = h.due.daysSince(today);
        final title = switch (days) {
          0 => l10n.dateToday,
          1 => l10n.dateTomorrow,
          _ => fmt.weekdayAndDate(h.due),
        };
        out.add(_groupHeader(title));
      }
      out.add(_tile(profile, h, today));
    }
    return out;
  }

  List<Widget> _subjectGroups(
    BuildContext context,
    StudentProfile profile,
    List<Homework> shown,
    DateKey today,
  ) {
    final l10n = AppLocalizations.of(context);
    final grouped = <String, List<Homework>>{};
    for (final h in [...shown]..sort(_byDue)) {
      grouped.putIfAbsent(h.subjectId, () => <Homework>[]).add(h);
    }
    // Theo đúng thứ tự môn của hồ sơ, bài chưa chọn môn xuống cuối.
    final order = <String>[
      for (final s in profile.subjects)
        if (grouped.containsKey(s.id)) s.id,
      for (final key in grouped.keys)
        if (profile.subjectById(key) == null) key,
    ];

    final out = <Widget>[];
    for (final key in order) {
      final list = grouped[key];
      if (list == null) continue;
      out.add(_groupHeader(profile.subjectById(key)?.name ?? l10n.subjectNone));
      out.addAll(list.map((h) => _tile(profile, h, today)));
    }
    return out;
  }

  Widget _groupHeader(String title) => Padding(
    padding: const EdgeInsets.only(top: Insets.md),
    child: SectionHeader(title),
  );

  Widget _tile(StudentProfile profile, Homework item, DateKey today) =>
      _HomeworkTile(
        item: item,
        subject: profile.subjectById(item.subjectId),
        today: today,
        onToggle: () async {
          await widget.controller.toggleHomework(item.id);
        },
        onTap: () => _openForm(initial: item),
      );
}

/// Hạn gần xếp trước; cùng hạn thì bài chưa làm xếp trên bài đã xong.
int _byDue(Homework a, Homework b) {
  final byDate = a.due.compareTo(b.due);
  if (byDate != 0) return byDate;
  if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
  return a.title.compareTo(b.title);
}

/// Đầu màn hình: số bài đã xong, bộ lọc và cách nhóm.
class _Header extends StatelessWidget {
  const _Header({
    required this.total,
    required this.done,
    required this.filter,
    required this.group,
    required this.onFilter,
    required this.onGroup,
  });

  final int total;
  final int done;
  final _HwFilter filter;
  final _HwGroup group;
  final ValueChanged<_HwFilter> onFilter;
  final ValueChanged<_HwGroup> onGroup;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final allDone = total > 0 && done == total;
    return GlassSurface(
      radius: Radii.panel,
      padding: const EdgeInsets.all(Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.homeworkDoneCount(done, total),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          if (allDone)
            Padding(
              padding: const EdgeInsets.only(top: Insets.xs),
              child: Text(
                l10n.todayAllDone,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: Insets.md),
            child: Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                for (final v in _HwFilter.values)
                  _Chip(
                    label: switch (v) {
                      _HwFilter.all => l10n.homeworkFilterAll,
                      _HwFilter.todo => l10n.homeworkFilterTodo,
                      _HwFilter.done => l10n.homeworkFilterDone,
                    },
                    selected: v == filter,
                    onTap: () => onFilter(v),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                for (final v in _HwGroup.values)
                  _Chip(
                    label: v == _HwGroup.due
                        ? l10n.homeworkGroupByDue
                        : l10n.homeworkGroupBySubject,
                    selected: v == group,
                    onTap: () => onGroup(v),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Một dòng bài tập.
class _HomeworkTile extends StatelessWidget {
  const _HomeworkTile({
    required this.item,
    required this.subject,
    required this.today,
    required this.onToggle,
    required this.onTap,
  });

  final Homework item;
  final Subject? subject;
  final DateKey today;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final done = item.isDone;
    final overdue = item.isOverdue(today);
    final days = item.due.daysSince(today);
    final red = t.isDark ? AppleColors.redDark : AppleColors.redLight;
    final green = t.isDark ? AppleColors.greenDark : AppleColors.greenLight;
    final subjectName = subject?.name;
    final detail = item.detail;

    final dueLabel = days < 0
        ? l10n.homeworkOverdueByDays(-days)
        : switch (days) {
            0 => l10n.homeworkDueToday,
            1 => l10n.homeworkDueTomorrow,
            _ => l10n.homeworkDueInDays(days),
          };

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(
          Insets.sm,
          Insets.sm,
          Insets.screen,
          Insets.md,
        ),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vùng bấm riêng 44x44 để đánh dấu xong mà không mở biểu mẫu sửa.
            Semantics(
              button: true,
              checked: done,
              label: done ? l10n.homeworkDone : l10n.homeworkTodo,
              child: InkWell(
                onTap: onToggle,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: Insets.minTouch,
                  height: Insets.minTouch,
                  child: Center(
                    child: Icon(
                      done ? Icons.check_circle : Icons.radio_button_unchecked,
                      size: 26,
                      color: done ? green : t.secondaryLabel,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: Insets.md, left: Insets.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: text.bodyLarge?.copyWith(
                        color: done ? t.secondaryLabel : t.label,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: t.secondaryLabel,
                      ),
                    ),
                    if (subjectName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: Insets.xs),
                        child: Row(
                          children: [
                            ColorDot(Color(subject!.colorValue)),
                            const SizedBox(width: Insets.sm),
                            Expanded(
                              child: Text(subjectName, style: text.bodySmall),
                            ),
                          ],
                        ),
                      ),
                    if (detail != null && detail.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: Insets.xs),
                        child: Text(
                          detail,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall,
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.sm),
                      child: Wrap(
                        spacing: Insets.sm,
                        runSpacing: Insets.xs,
                        children: [
                          // Quá hạn phải nhận ra bằng chữ, không chỉ bằng màu.
                          if (overdue)
                            StatusPill(
                              l10n.homeworkOverdue,
                              color: red,
                              icon: Icons.error_outline,
                            ),
                          StatusPill(
                            dueLabel,
                            color: overdue
                                ? red
                                : (done ? t.secondaryLabel : t.accent),
                            icon: Icons.schedule,
                          ),
                          if (done)
                            StatusPill(
                              l10n.homeworkDone,
                              color: green,
                              icon: Icons.check,
                            ),
                          StatusPill(
                            fmt.dayMonth(item.due),
                            color: t.secondaryLabel,
                            icon: Icons.event,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
  String? _error;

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
      _error = null;
    });
  }

  Future<void> _pickAssigned() async {
    final picked = await _pickDate(context, _assigned);
    if (picked == null || !mounted) return;
    setState(() => _assigned = picked);
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = l10n.errorRequiredField);
      return;
    }
    final due = _due;
    if (due == null) {
      setState(() => _error = l10n.validationPickDate);
      return;
    }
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
        _PickerRow(
          label: l10n.homeworkAssigned,
          value: assigned == null ? l10n.valueNotSet : fmt.fullDate(assigned),
          onTap: _pickAssigned,
          onClear: assigned == null ? null : () => setState(() => _assigned = null),
        ),
        AppField(
          controller: _detail,
          label: l10n.homeworkDetail,
          maxLines: 4,
        ),
        if (_error != null) _ErrorText(_error!),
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
                foregroundColor: context.glass.isDark
                    ? AppleColors.redDark
                    : AppleColors.redLight,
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

/// Giới hạn bề ngang trên iPad để dòng chữ không kéo dài cả màn hình.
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
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: selected ? t.onAccent : t.label,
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
            color: t.isDark ? AppleColors.redDark : AppleColors.redLight,
          ),
          const SizedBox(width: Insets.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: t.isDark ? AppleColors.redDark : AppleColors.redLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
