import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Màn hình Cài đặt (BR-13).
///
/// Chia hai phần rõ ràng: phần "Chung" áp dụng cho cả máy, phần dưới chỉ đổi
/// cài đặt của hồ sơ đang mở. BRD BR-13 bắt buộc phân biệt hai mức này, vì một
/// máy có nhiều hồ sơ và mỗi hồ sơ giữ giao diện, khung giờ riêng.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  AppController get _c => widget.controller;

  Future<void> _pickFirstWeekday(int current) async {
    final l10n = AppLocalizations.of(context);
    // Chỉ hai lựa chọn: ở Việt Nam tuần bắt đầu thứ Hai, nhưng lịch kiểu Mỹ
    // bắt đầu Chủ nhật.
    final picked = await showFormSheet<int>(
      context,
      title: l10n.settingsFirstWeekday,
      builder: (sheetContext) => RowGroup(
        children: [
          for (final day in const [DateTime.monday, DateTime.sunday])
            AppRow(
              title: l10n.weekday(day),
              trailing: day == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(sheetContext).pop(day),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await _c.setFirstWeekday(picked);
  }

  Future<void> _toggleEvening(bool show) async {
    await _c.setShowEvening(show);
  }

  Future<void> _resetSettings() async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.settingsResetTitle,
      message: l10n.settingsResetBody,
      confirmLabel: l10n.settingsReset,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await _c.resetProfileSettings();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final t = context.glass;
          final profile = _c.activeProfile;

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              // Giao diện, ngôn ngữ, nhắc nhở, khung giờ, năm học, hồ sơ và
              // dữ liệu nằm ở thẻ Khác. Ở đây chỉ còn các lựa chọn hiển thị
              // nhỏ, để mỗi chức năng có đúng một chỗ (báo cáo A-23).
              if (profile != null) ...[
                SectionHeader(
                  profile.displayName,
                  subtitle: l10n.settingsProfileSectionHelp,
                ),
                RowGroup(
                  children: [
                    AppRow(
                      title: l10n.settingsFirstWeekday,
                      subtitle: l10n.weekday(profile.settings.firstWeekday),
                      leading: const Icon(Icons.calendar_view_week),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          _pickFirstWeekday(profile.settings.firstWeekday),
                    ),
                    AppRow(
                      title: l10n.settingsShowEvening,
                      subtitle: l10n.settingsShowEveningHelp,
                      leading: const Icon(Icons.nightlight_outlined),
                      trailing: Switch.adaptive(
                        value: profile.settings.showEveningPart,
                        onChanged: (v) async {
                          await _toggleEvening(v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.lg),
              ],

              SectionHeader(l10n.settingsAbout),
              RowGroup(
                children: [
                  // Dòng "Phiên bản 1.0.0" đã bỏ: số đó viết cứng, không khớp
                  // bản thật (báo cáo A-16).
                  AppRow(
                    title: l10n.settingsPrivacy,
                    subtitle: l10n.settingsPrivacyBody,
                    leading: const Icon(Icons.lock_outline),
                  ),
                  // Hướng dẫn widget và dòng "Chưa có trong bản này" đã bỏ:
                  // widget chưa gắn vào Xcode, và Apple từ chối app nói tới
                  // tính năng chưa có (điều 2.1, 2.3). Bật lại khi có widget.
                ],
              ),

              // Khôi phục mặc định nằm cuối cùng, chỉ có nghĩa khi đang mở một
              // hồ sơ.
              if (profile != null) ...[
                const SizedBox(height: Insets.lg),
                RowGroup(
                  children: [
                    AppRow(
                      title: l10n.settingsReset,
                      leading: Icon(
                        Icons.restart_alt_outlined,
                        color: t.danger,
                      ),
                      onTap: _resetSettings,
                    ),
                  ],
                ),
              ],
              const SizedBox(height: Insets.xl),
            ],
          );

          // iPad: chữ dài hết màn hình rộng rất khó đọc.
          if (MediaQuery.of(context).size.width <= 700) return body;
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: body,
            ),
          );
        },
      ),
    );
  }
}
