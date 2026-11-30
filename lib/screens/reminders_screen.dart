import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/settings.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Chọn và lưu cài đặt nhắc nhở của hồ sơ đang mở (BR-07).
///
/// Màn hình này CHỈ sửa dữ liệu. Việc xếp giờ thông báo thật nằm ở phần dịch
/// vụ nhắc nhở, nên ở đây không gọi tới gói thông báo nào.
class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key, required this.controller});

  final AppController controller;

  /// Mức nhắc trước cho tiết học. Dưới 5 phút thì chạy tới lớp cũng không kịp.
  static const List<int> _minuteChoices = [5, 10, 15, 30];

  /// Số ngày nhắc trước cho bài tập và kiểm tra.
  static const List<int> _dayChoices = [0, 1, 2, 3, 4, 5, 6, 7];

  Future<void> _save(ReminderSettings next) => controller.setReminders(next);

  /// Bật hoặc tắt một loại nhắc.
  ///
  /// Khi bật thì xin quyền thông báo trước (A-01). iOS chỉ hiện hộp thoại ở
  /// lần đầu; những lần sau hệ thống trả lại kết quả cũ, nên gọi lại vẫn an
  /// toàn và giúp biết người dùng đã bật lại trong Cài đặt hay chưa.
  Future<void> _toggle(ReminderSettings next, {required bool turnOn}) async {
    await _save(next);
    if (turnOn) await controller.requestNotificationPermission();
  }

  /// Mở trang Cài đặt của iHuou trong máy để bật lại thông báo.
  Future<void> _openAppSettings() async {
    try {
      await launchUrl(Uri.parse('app-settings:'));
    } catch (_) {
      // Máy không mở được (web, test): không có gì để làm thêm.
    }
  }

  /// Chọn giờ nhắc trong ngày.
  Future<void> _pickTime(
    BuildContext context, {
    required MinuteOfDay current,
    required ReminderSettings Function(MinuteOfDay) apply,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null) return;
    await _save(apply(MinuteOfDay.of(picked.hour, picked.minute)));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final fmt = Fmt.of(context);
        final t = context.glass;
        final profile = controller.activeProfile;

        final Widget body;
        if (profile == null) {
          body = EmptyState(
            title: l10n.emptyNoData,
            hint: l10n.remindersPermissionBody,
            icon: Icons.notifications_none_outlined,
          );
        } else {
          final r = profile.settings.reminders;

          body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              // Nói rõ lời nhắc sinh ngay trên máy, để không ai nghĩ app gửi
              // dữ liệu đi đâu (BRD quy tắc 7.9).
              AppCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: Insets.md),
                      child: Icon(Icons.phone_iphone_outlined, color: t.accent),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.remindersPermissionTitle,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              l10n.remindersPermissionBody,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Insets.lg),

              // Nhắc trước mỗi tiết.
              SectionHeader(l10n.remindersNextLesson),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersNextLesson,
                    subtitle: l10n.remindersNextLessonHelp,
                    trailing: Switch(
                      value: r.nextLesson,
                      onChanged: (v) =>
                          _toggle(r.copyWith(nextLesson: v), turnOn: v),
                    ),
                    onTap: () => _toggle(
                      r.copyWith(nextLesson: !r.nextLesson),
                      turnOn: !r.nextLesson,
                    ),
                  ),
                  if (r.nextLesson)
                    _ChoiceRow(
                      label: l10n.remindersMinutesBefore(
                        r.nextLessonMinutesBefore,
                      ),
                      options: [
                        for (final m in _minuteChoices)
                          _Choice(
                            label: l10n.remindersMinutesBefore(m),
                            selected: r.nextLessonMinutesBefore == m,
                            onTap: () => _save(
                              r.copyWith(nextLessonMinutesBefore: m),
                            ),
                          ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: Insets.lg),

              // Nhắc lịch học ngày mai.
              SectionHeader(l10n.remindersTomorrow),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersTomorrow,
                    trailing: Switch(
                      value: r.tomorrowSchedule,
                      onChanged: (v) =>
                          _toggle(r.copyWith(tomorrowSchedule: v), turnOn: v),
                    ),
                    onTap: () => _toggle(
                      r.copyWith(tomorrowSchedule: !r.tomorrowSchedule),
                      turnOn: !r.tomorrowSchedule,
                    ),
                  ),
                  if (r.tomorrowSchedule)
                    AppRow(
                      title: l10n.remindersAtTime(fmt.time(r.tomorrowAt)),
                      leading: const Icon(Icons.schedule_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickTime(
                        context,
                        current: r.tomorrowAt,
                        apply: (m) => r.copyWith(tomorrowAt: m),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: Insets.lg),

              // Nhắc bài tập đến hạn.
              SectionHeader(l10n.remindersHomework),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersHomework,
                    trailing: Switch(
                      value: r.homeworkDue,
                      onChanged: (v) =>
                          _toggle(r.copyWith(homeworkDue: v), turnOn: v),
                    ),
                    onTap: () => _toggle(
                      r.copyWith(homeworkDue: !r.homeworkDue),
                      turnOn: !r.homeworkDue,
                    ),
                  ),
                  if (r.homeworkDue) ...[
                    _ChoiceRow(
                      label: l10n.remindersDaysBefore(r.homeworkDaysBefore),
                      options: [
                        for (final d in _dayChoices)
                          _Choice(
                            label: l10n.remindersDaysBefore(d),
                            selected: r.homeworkDaysBefore == d,
                            onTap: () =>
                                _save(r.copyWith(homeworkDaysBefore: d)),
                          ),
                      ],
                    ),
                    AppRow(
                      title: l10n.remindersAtTime(fmt.time(r.homeworkAt)),
                      leading: const Icon(Icons.schedule_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _pickTime(
                        context,
                        current: r.homeworkAt,
                        apply: (m) => r.copyWith(homeworkAt: m),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: Insets.lg),

              // Nhắc lịch kiểm tra.
              SectionHeader(l10n.remindersExams),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersExams,
                    trailing: Switch(
                      value: r.exams,
                      onChanged: (v) =>
                          _toggle(r.copyWith(exams: v), turnOn: v),
                    ),
                    onTap: () => _toggle(
                      r.copyWith(exams: !r.exams),
                      turnOn: !r.exams,
                    ),
                  ),
                  if (r.exams)
                    _ChoiceRow(
                      label: l10n.remindersDaysBefore(r.examDaysBefore),
                      options: [
                        for (final d in _dayChoices)
                          _Choice(
                            label: l10n.remindersDaysBefore(d),
                            selected: r.examDaysBefore == d,
                            onTap: () => _save(r.copyWith(examDaysBefore: d)),
                          ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: Insets.lg),

              // Nhắc khi lịch thay đổi.
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersChanges,
                    trailing: Switch(
                      value: r.scheduleChanges,
                      onChanged: (v) =>
                          _toggle(r.copyWith(scheduleChanges: v), turnOn: v),
                    ),
                    onTap: () => _toggle(
                      r.copyWith(scheduleChanges: !r.scheduleChanges),
                      turnOn: !r.scheduleChanges,
                    ),
                  ),
                ],
              ),

              // Người dùng tắt thông báo ở iOS thì không có lời nhắc nào tới,
              // dù bật hết ở đây. Chỉ hiện khi iOS thật sự trả lời "từ chối",
              // không hiện khi chưa hỏi hoặc máy không hỏi được (A-01).
              if (r.anyEnabled &&
                  controller.notificationPermission == false) ...[
                const SizedBox(height: Insets.lg),
                RowGroup(
                  children: [
                    AppRow(
                      title: l10n.remindersPermissionTitle,
                      subtitle: l10n.remindersPermissionDenied,
                      leading: Icon(
                        Icons.notifications_off_outlined,
                        color: t.warning,
                      ),
                      trailing: TextButton.icon(
                        onPressed: _openAppSettings,
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(l10n.remindersOpenSettings),
                      ),
                      onTap: _openAppSettings,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Insets.xl),
            ],
          );
        }

        return Scaffold(
          appBar: ContentAppBar(title: Text(l10n.remindersTitle)),
          body: GlassBackdrop(child: _constrain(context, body)),
        );
      },
    );
  }
}

/// Một lựa chọn trong dải chip.
class _Choice {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// Dòng chọn mức nhắc trước, cuộn ngang khi chữ to.
///
/// Dùng [Wrap] chứ không đặt chiều cao cố định: ở cỡ chữ lớn nhất của iOS các
/// chip phải xuống dòng được.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({required this.label, required this.options});

  final String label;
  final List<_Choice> options;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.screen,
        vertical: Insets.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: Insets.sm),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final option in options)
                ChoiceChip(
                  label: Text(option.label),
                  selected: option.selected,
                  showCheckmark: false,
                  onSelected: (_) => option.onTap(),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// iPad: giữ nội dung trong khoảng 700pt và căn giữa cho dễ đọc.
Widget _constrain(BuildContext context, Widget child) {
  if (MediaQuery.of(context).size.width <= 700) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}
