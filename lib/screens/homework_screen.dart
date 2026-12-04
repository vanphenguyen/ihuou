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
import '../widgets/layout.dart';
import '../widgets/task_labels.dart';
import '../widgets/ui_kit.dart';
import 'exams_screen.dart';

part 'homework_forms.dart';

/// Bộ lọc của thẻ Việc cần làm.
enum TaskFilter { all, homework, exams }

/// Một việc trong danh sách: bài tập hoặc lịch kiểm tra.
class _Entry {
  _Entry.homework(Homework this.homework)
    : exam = null,
      date = homework.due,
      done = homework.isDone;

  _Entry.exam(Exam this.exam, DateKey today)
    : homework = null,
      date = exam.date,
      // Bài kiểm tra đã qua ngày thì coi như đã xong.
      done = exam.date.isBefore(today);

  final Homework? homework;
  final Exam? exam;
  final DateKey date;
  final bool done;
}

/// Thẻ Việc cần làm: bài tập và lịch kiểm tra trong cùng một danh sách
/// (bản mẫu tool/mockup/mock_tasks.dart).
///
/// Nhóm theo hạn: Quá hạn, Hôm nay và ngày mai, Trong tuần, Sau này, Đã xong.
/// Biểu mẫu thêm/sửa vẫn là biểu mẫu cũ của bài tập và của kiểm tra.
class HomeworkScreen extends StatefulWidget {
  const HomeworkScreen({
    super.key,
    required this.controller,
    this.initialFilter = TaskFilter.all,
  });

  final AppController controller;
  final TaskFilter initialFilter;

  @override
  State<HomeworkScreen> createState() => _HomeworkScreenState();
}

class _HomeworkScreenState extends State<HomeworkScreen> {
  late TaskFilter _filter = widget.initialFilter;

  /// Số việc đã xong hiện ra. Danh sách đã xong có thể rất dài.
  static const int _doneLimit = 20;

  void _openForm({Homework? initial}) {
    final l10n = AppLocalizations.of(context);
    showFormSheet<void>(
      context,
      title: initial == null ? l10n.homeworkAdd : l10n.homeworkEdit,
      builder: (_) =>
          _HomeworkForm(controller: widget.controller, initial: initial),
    );
  }

  void _openExam({Exam? initial}) =>
      showExamForm(context, widget.controller, initial: initial);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.glass.background,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) =>
              _body(context, widget.controller.activeProfile),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, StudentProfile? profile) {
    final l10n = AppLocalizations.of(context);
    if (profile == null) {
      return EmptyState(title: l10n.emptyNoData, hint: l10n.profileNeedOneHint);
    }

    final today = DateKey.today();
    final entries = <_Entry>[
      if (_filter != TaskFilter.exams)
        for (final h in profile.homework) _Entry.homework(h),
      if (_filter != TaskFilter.homework)
        for (final e in profile.exams) _Entry.exam(e, today),
    ];

    final addExam = _filter == TaskFilter.exams;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          l10n.navTasks,
          actionIcon: Icons.add,
          // Nút chính thêm bài tập; ở bộ lọc Kiểm tra thì thêm lịch kiểm tra.
          actionTooltip: addExam ? l10n.examsAdd : l10n.homeworkAdd,
          onAction: addExam ? _openExam : _openForm,
          trailing: _filter == TaskFilter.all
              ? Padding(
                  padding: const EdgeInsets.only(right: Insets.sm),
                  child: RoundButton(
                    icon: Icons.event_outlined,
                    tooltip: l10n.examsAdd,
                    // Chữ ngắn cạnh icon: hình lịch một mình không nói rõ nút
                    // này thêm lịch kiểm tra (B5).
                    label: l10n.examsAddShort,
                    onPressed: _openExam,
                  ),
                )
              : null,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: PillSegments<TaskFilter>(
            options: [
              (TaskFilter.all, l10n.homeworkFilterAll),
              (TaskFilter.homework, l10n.homeworkTitle),
              (TaskFilter.exams, l10n.examsTitle),
            ],
            selected: _filter,
            onChanged: (v) => setState(() => _filter = v),
          ),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        // iPad ngang, bộ lọc Tất cả: bài tập bên trái, kiểm tra bên phải
        // (L-14). Mỗi cột vẫn chia nhóm theo hạn như trên iPhone.
        final split = box.maxWidth >= wideLayoutMin &&
            _filter == TaskFilter.all &&
            profile.homework.isNotEmpty &&
            profile.exams.isNotEmpty;
        final hw = [for (final e in entries) if (e.homework != null) e];
        final ex = [for (final e in entries) if (e.exam != null) e];
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: split
                  ? twoColumnMaxWidth * 2 + twoColumnGap + 40
                  : contentMaxWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                Expanded(
                  child: split
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _list(context, profile, hw, today,
                                  right: twoColumnGap / 2),
                            ),
                            Expanded(
                              child: _list(context, profile, ex, today,
                                  left: twoColumnGap / 2),
                            ),
                          ],
                        )
                      : _list(context, profile, entries, today),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _list(
    BuildContext context,
    StudentProfile profile,
    List<_Entry> entries,
    DateKey today, {
    double left = 20,
    double right = 20,
  }) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    if (entries.isEmpty) {
      final exams = _filter == TaskFilter.exams;
      return EmptyState(
        title: exams ? l10n.examsEmpty : l10n.tasksEmpty,
        hint: exams ? l10n.examsEmptyHint : l10n.tasksEmptyHint,
        action: FilledButton(
          onPressed: exams ? _openExam : _openForm,
          child: Text(exams ? l10n.examsAdd : l10n.homeworkAdd),
        ),
      );
    }

    final groups = <DueGroup, List<_Entry>>{};
    for (final e in entries) {
      groups
          .putIfAbsent(dueGroupOf(e.date, today, done: e.done), () => [])
          .add(e);
    }
    final children = <Widget>[];
    for (final g in DueGroup.values) {
      var list = groups[g];
      if (list == null || list.isEmpty) continue;
      // Việc chưa xong: gần hạn trước. Đã xong: mới nhất trước.
      list.sort((a, b) => a.date.compareTo(b.date));
      if (g == DueGroup.done) {
        list = list.reversed.take(_doneLimit).toList();
      }
      children.add(
        GroupLabel(
          dueGroupTitle(l10n, g),
          color: g == DueGroup.overdue ? t.warning : null,
        ),
      );
      for (final e in list) {
        children.add(
          e.homework != null
              ? _homeworkCard(context, profile, e.homework!, today)
              : _examCard(context, profile, e.exam!, today),
        );
      }
    }
    return ListView(
      padding: EdgeInsets.fromLTRB(left, 0, right, Insets.xl),
      children: children,
    );
  }

  Widget _homeworkCard(
    BuildContext context,
    StudentProfile profile,
    Homework hw,
    DateKey today,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final done = hw.isDone;
    final overdue = hw.isOverdue(today);
    final Subject? subject = profile.subjectById(hw.subjectId);
    final detail = hw.detail;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(4, 6, 14, 6),
        border: BorderSide(
          color: overdue ? t.warning : t.separator,
          width: overdue ? 1.5 : 1,
        ),
        onTap: () => _openForm(initial: hw),
        child: Row(
          children: [
            // Vùng bấm riêng 44x44 để đánh dấu xong mà không mở biểu mẫu sửa.
            Semantics(
              button: true,
              checked: done,
              // Nhãn nói cả TÊN bài tập, không chỉ "Chưa làm" (F-38): nếu không,
              // VoiceOver đọc cùng một câu cho mọi nút tích trong danh sách.
              label: l10n.a11yItemState(
                hw.title,
                done ? l10n.homeworkDone : l10n.homeworkTodo,
              ),
              child: InkResponse(
                onTap: () => widget.controller.toggleHomework(hw.id),
                radius: 24,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    done ? Icons.check_circle : Icons.radio_button_unchecked,
                    size: 30,
                    color: done ? t.accent : t.secondaryLabel,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hw.title,
                      style: uiText(
                        17,
                        FontWeight.w700,
                        done ? t.secondaryLabel : t.label,
                      ).copyWith(
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: t.secondaryLabel,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        dueText(l10n, Fmt.of(context), hw.due, today),
                        if (subject != null) subject.name,
                      ].join(' · '),
                      style: uiText(
                        15,
                        FontWeight.w700,
                        overdue ? t.warning : t.secondaryLabel,
                      ),
                    ),
                    if (detail != null && detail.trim().isNotEmpty)
                      Text(
                        detail,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: uiText(15, FontWeight.w600, t.secondaryLabel),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: Insets.sm),
            SubjectTile(
              colorValue: subject?.colorValue,
              name: subject?.name,
              size: 36,
            ),
          ],
        ),
      ),
    );
  }

  Widget _examCard(
    BuildContext context,
    StudentProfile profile,
    Exam exam,
    DateKey today,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final subject = profile.subjectById(exam.subjectId);
    final scope = exam.scope;
    final when = [
      fmt.weekdayAndDate(exam.date),
      if (exam.start != null) fmt.time(exam.start!),
      if (exam.room != null && exam.room!.trim().isNotEmpty) exam.room!,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        // Màu riêng của bài kiểm tra (B8), không dùng chung vàng "đang học".
        color: t.exam,
        border: BorderSide(color: t.exam),
        onTap: () => _openExam(initial: exam),
        child: Row(
          children: [
            Icon(Icons.event, size: 28, color: t.onExam),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.examKind(exam.kind).toUpperCase(),
                    style: uiText(13, FontWeight.w900, t.onExam),
                  ),
                  Text(
                    subject?.name ?? l10n.examKind(exam.kind),
                    style: uiText(17, FontWeight.w800, t.label),
                  ),
                  Text(when, style: uiText(15, FontWeight.w700, t.onExam)),
                  if (scope != null && scope.trim().isNotEmpty)
                    Text(
                      l10n.tasksReview(scope),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: uiText(15, FontWeight.w600, t.secondaryLabel),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Insets.sm),
            SubjectTile(
              colorValue: subject?.colorValue,
              name: subject?.name,
              size: 36,
            ),
          ],
        ),
      ),
    );
  }
}
