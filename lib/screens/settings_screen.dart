import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import 'backup_screen.dart';
import 'export_screen.dart';
import 'periods_screen.dart';
import 'profiles_screen.dart';
import 'receive_screen.dart';
import 'reminders_screen.dart';
import 'school_year_screen.dart';
import 'share_screen.dart';
import 'theme_picker_screen.dart';
import 'week_cycle_screen.dart';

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

  void _go(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  static String _languageLabel(AppLocalizations l10n, String code) =>
      switch (code) {
        'vi' => l10n.settingsLanguageVi,
        'en' => l10n.settingsLanguageEn,
        _ => l10n.settingsLanguageSystem,
      };

  Future<void> _pickLanguage() async {
    final l10n = AppLocalizations.of(context);
    final current = _c.settings.languageCode ?? 'system';
    final picked = await showFormSheet<String>(
      context,
      title: l10n.settingsLanguage,
      builder: (sheetContext) => RowGroup(
        children: [
          for (final code in const ['system', 'vi', 'en'])
            AppRow(
              title: _languageLabel(l10n, code),
              trailing: code == current ? const Icon(Icons.check) : null,
              onTap: () => Navigator.of(sheetContext).pop(code),
            ),
        ],
      ),
    );
    if (picked == null) return;
    await _c.setLanguage(picked == 'system' ? null : picked);
  }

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
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final t = context.glass;
          final profile = _c.activeProfile;
          final lang = _c.settings.languageCode;

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              // --- Mức ứng dụng ---
              SectionHeader(
                l10n.settingsGeneral,
                subtitle: l10n.settingsGeneralHelp,
              ),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.settingsLanguage,
                    subtitle: _languageLabel(l10n, lang ?? 'system'),
                    leading: const Icon(Icons.language),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: _pickLanguage,
                  ),
                ],
              ),

              // --- Mức hồ sơ ---
              // Chưa có hồ sơ thì bỏ hẳn phần này, không hiện dòng chết.
              if (profile != null) ...[
                const SizedBox(height: Insets.lg),
                SectionHeader(
                  profile.displayName,
                  subtitle: l10n.settingsProfileSectionHelp,
                ),
                RowGroup(
                  children: [
                    AppRow(
                      title: l10n.settingsTheme,
                      subtitle: l10n.themeName(profile.settings.themeId),
                      leading: const Icon(Icons.palette_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _go(ThemePickerScreen(controller: _c)),
                    ),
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
                      trailing: Switch(
                        value: profile.settings.showEveningPart,
                        onChanged: (v) async {
                          await _toggleEvening(v);
                        },
                      ),
                    ),
                    AppRow(
                      title: l10n.settingsPeriods,
                      leading: const Icon(Icons.schedule_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _go(PeriodsScreen(controller: _c)),
                    ),
                    AppRow(
                      title: l10n.settingsWeekCycle,
                      subtitle: l10n.weekCycleMode(
                        profile.settings.weekCycle.mode,
                      ),
                      leading: const Icon(Icons.repeat_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _go(WeekCycleScreen(controller: _c)),
                    ),
                    AppRow(
                      title: l10n.settingsSchoolYear,
                      subtitle: profile.activeYear?.name,
                      leading: const Icon(Icons.event_note_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _go(SchoolYearScreen(controller: _c)),
                    ),
                    AppRow(
                      title: l10n.settingsReminders,
                      leading: const Icon(Icons.notifications_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _go(RemindersScreen(controller: _c)),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: Insets.lg),
              SectionHeader(l10n.profileManage),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.profileTitle,
                    subtitle: l10n.profileCount(_c.profiles.length),
                    leading: const Icon(Icons.people_outline),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _go(ProfilesScreen(controller: _c)),
                  ),
                ],
              ),

              const SizedBox(height: Insets.lg),
              SectionHeader(l10n.settingsData),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.shareTitle,
                    leading: const Icon(Icons.qr_code_2_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _go(ShareScreen(controller: _c)),
                  ),
                  AppRow(
                    title: l10n.receiveTitle,
                    leading: const Icon(Icons.download_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _go(ReceiveScreen(controller: _c)),
                  ),
                  AppRow(
                    title: l10n.backupTitle,
                    leading: const Icon(Icons.save_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _go(BackupScreen(controller: _c)),
                  ),
                  AppRow(
                    title: l10n.exportTitle,
                    leading: const Icon(Icons.picture_as_pdf_outlined),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _go(ExportScreen(controller: _c)),
                  ),
                ],
              ),

              const SizedBox(height: Insets.lg),
              SectionHeader(l10n.settingsAbout),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.settingsVersion('1.0.0'),
                    leading: const Icon(Icons.info_outline),
                  ),
                  AppRow(
                    title: l10n.settingsPrivacy,
                    subtitle: l10n.settingsPrivacyBody,
                    leading: const Icon(Icons.lock_outline),
                  ),
                  AppRow(
                    title: l10n.widgetTitle,
                    subtitle: l10n.widgetHelp,
                    leading: const Icon(Icons.widgets_outlined),
                  ),
                  AppRow(
                    title: l10n.aboutDeferredTitle,
                    subtitle: l10n.aboutDeferredBody,
                    leading: const Icon(Icons.pending_outlined),
                  ),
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
                        color: t.isDark
                            ? AppleColors.redDark
                            : AppleColors.redLight,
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
