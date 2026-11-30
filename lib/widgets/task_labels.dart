import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';

/// Chữ mô tả hạn nộp, dùng chung cho Trang chủ và Việc cần làm.
///
/// Quá hạn và gần hạn nói bằng chữ ("Quá hạn 2 ngày", "Hạn ngày mai"), không
/// chỉ bằng màu (BRD 8.7).
String dueText(AppLocalizations l10n, Fmt fmt, DateKey due, DateKey today) {
  final days = due.daysSince(today);
  if (days < 0) return l10n.homeworkOverdueByDays(-days);
  return switch (days) {
    0 => l10n.homeworkDueToday,
    1 => l10n.homeworkDueTomorrow,
    < 7 => l10n.tasksDue(fmt.weekdayAndDate(due)),
    _ => l10n.tasksDue(fmt.dayMonth(due)),
  };
}

/// Nhóm của một việc theo hạn, theo thứ tự hiện trên màn hình.
enum DueGroup { overdue, soon, thisWeek, later, done }

DueGroup dueGroupOf(DateKey due, DateKey today, {required bool done}) {
  if (done) return DueGroup.done;
  final days = due.daysSince(today);
  if (days < 0) return DueGroup.overdue;
  if (days <= 1) return DueGroup.soon;
  if (days < 7) return DueGroup.thisWeek;
  return DueGroup.later;
}

String dueGroupTitle(AppLocalizations l10n, DueGroup g) => switch (g) {
  DueGroup.overdue => l10n.homeworkOverdue,
  DueGroup.soon => l10n.tasksGroupSoon,
  DueGroup.thisWeek => l10n.tasksGroupThisWeek,
  DueGroup.later => l10n.tasksGroupLater,
  DueGroup.done => l10n.homeworkFilterDone,
};
