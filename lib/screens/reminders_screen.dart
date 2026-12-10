import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/settings.dart';
import '../services/notifications.dart';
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

  /// Gửi một thông báo hiện ngay và một thông báo hẹn sau 1 phút.
  ///
  /// Nhắc thông báo chỉ kiểm được trên iPhone thật, và người dùng không thể
  /// chờ tới tối mới biết lời nhắc có chạy hay không. Nút này cho biết trong
  /// một phút.
  Future<void> _sendTest(BuildContext context, AppLocalizations l10n) async {
    final result = await controller.sendTestNotification();
    if (!context.mounted) return;
    final message = switch (result) {
      TestNotificationResult.sent => l10n.remindersTestSent,
      TestNotificationResult.denied => l10n.remindersTestDenied,
      TestNotificationResult.unavailable => l10n.remindersTestUnavailable,
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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

              // Máy có nhiều hồ sơ (phụ huynh tạo cho các con): lời nhắc gửi
              // cho tất cả, mỗi hồ sơ theo cài đặt riêng. Nói rõ để người dùng
              // không nghĩ chỉ hồ sơ đang mở mới được nhắc.
              if (controller.profiles.length > 1) ...[
                AppCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: Insets.md),
                        child: Icon(Icons.people_outline, color: t.accent),
                      ),
                      Expanded(
                        child: Text(
                          l10n.remindersAllProfilesNote(
                            controller.profiles.length,
                            profile.displayName,
                          ),
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Insets.lg),
              ],

              // Nhắc trước mỗi tiết.
              SectionHeader(l10n.remindersNextLesson),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersNextLesson,
                    subtitle: l10n.remindersNextLessonHelp,
                    trailing: Switch.adaptive(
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
                            onTap: () =>
                                _save(r.copyWith(nextLessonMinutesBefore: m)),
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
                    trailing: Switch.adaptive(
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
                    trailing: Switch.adaptive(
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
                    trailing: Switch.adaptive(
                      value: r.exams,
                      onChanged: (v) =>
                          _toggle(r.copyWith(exams: v), turnOn: v),
                    ),
                    onTap: () =>
                        _toggle(r.copyWith(exams: !r.exams), turnOn: !r.exams),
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
                    trailing: Switch.adaptive(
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

              // Đang bật nhắc mà iPhone chưa cho phép thông báo (đã từ chối, hoặc
              // chưa từng được hỏi) thì không có lời nhắc nào tới. Trạng thái này
              // được đọc lúc mở app và mỗi lần app quay lại từ nền (A2), nên cả
              // người dùng bản cũ cũng thấy khung này. Không hiện khi máy không
              // đọc được quyền (web, test): lúc đó giá trị là null.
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
              const SizedBox(height: Insets.lg),

              // Lần đặt nhắc gần nhất bị lỗi (A3): một dòng nhỏ để lần sau tìm
              // được nguyên nhân trên máy thật. Không hiện khi mọi thứ trót lọt.
              if (controller.reminderIssue != null) ...[
                _IssueLine(text: _issueText(l10n, controller.reminderIssue!)),
                const SizedBox(height: Insets.lg),
              ],

              // Âm nhắc: âm vui nhộn của iHuou hay âm mặc định của iPhone.
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersSoundTitle,
                    subtitle: l10n.remindersSoundHelp,
                    leading: const Icon(Icons.music_note_outlined),
                    trailing: Switch.adaptive(
                      value: controller.customReminderSound,
                      onChanged: controller.setCustomReminderSound,
                    ),
                    onTap: () => controller.setCustomReminderSound(
                      !controller.customReminderSound,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),

              // Thử thông báo ngay trên máy này.
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.remindersTestButton,
                    subtitle: l10n.remindersTestHelp,
                    leading: const Icon(Icons.notifications_active_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _sendTest(context, l10n),
                  ),
                ],
              ),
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

/// Chữ cho dòng lỗi đặt nhắc (A3). `total` bằng 0 nghĩa là lỗi xảy ra trước khi
/// đặt được lời nhắc nào (khai báo plugin, hủy lời nhắc cũ), không phải lỗi của
/// từng lời nhắc.
String _issueText(AppLocalizations l10n, ReminderIssue issue) => issue.total > 0
    ? l10n.remindersIssueSome(issue.failed, issue.total, issue.message)
    : l10n.remindersIssueSetup(issue.message);

/// Một dòng nhỏ báo lần đặt nhắc gần nhất bị lỗi. Chữ chọn và chép được, để
/// người dùng gửi lại nguyên văn thông điệp lỗi khi nhờ người làm code xem.
class _IssueLine extends StatelessWidget {
  const _IssueLine({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2, right: Insets.sm),
            child: Icon(Icons.error_outline, size: 16, color: t.warning),
          ),
          Expanded(
            child: SelectableText(
              text,
              style: Theme.of(context).textTheme.bodySmall,
            ),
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
