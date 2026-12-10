import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/ui_kit.dart';
import 'backup_screen.dart';
import 'editions_screen.dart';
import 'events_screen.dart';
import 'exceptions_screen.dart';
import 'export_screen.dart';
import 'periods_screen.dart';
import 'profiles_screen.dart';
import 'receive_screen.dart';
import 'reminders_screen.dart';
import 'school_year_screen.dart';
import 'settings_screen.dart';
import 'share_screen.dart';
import 'subjects_screen.dart';
import 'supplies_screen.dart';
import 'theme_picker_screen.dart';
import 'week_cycle_screen.dart';

/// Thẻ "Khác" (bản mẫu tool/mockup/mock_more.dart).
///
/// Mỗi chức năng chỉ có một lối vào, nằm ở đây. Màn hình Cài đặt chỉ còn các
/// lựa chọn hiển thị nhỏ, không lặp lại các dòng dưới đây (báo cáo A-23).
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => _build(context),
  );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = controller.activeProfile;
    final c = controller;

    void go(Widget screen) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => screen));

    String? cycleValue() {
      if (profile == null) return null;
      if (profile.settings.weekCycle.mode == WeekCycleMode.none) {
        return l10n.weekCycleNone;
      }
      return switch (c.engine?.patternOn(DateKey.today())) {
        WeekPattern.weekA => l10n.weekCycleNowA,
        WeekPattern.weekB => l10n.weekCycleNowB,
        _ => l10n.weekCycleMode(profile.settings.weekCycle.mode),
      };
    }

    final r = profile?.settings.reminders;
    final remindersOn =
        r != null &&
        (r.nextLesson ||
            r.tomorrowSchedule ||
            r.homeworkDue ||
            r.exams ||
            r.scheduleChanges);

    final left = <Widget>[
      if (profile != null) _profileCard(context),
      if (profile != null) ...[
        GroupLabel(l10n.moreStudy),
        _group(context, [
          _row(
            context,
            Icons.menu_book_outlined,
            l10n.subjectsTitle,
            onTap: () => go(SubjectsScreen(controller: c)),
          ),
          _row(
            context,
            Icons.school_outlined,
            l10n.settingsSchoolYear,
            value: profile.activeYear?.name,
            onTap: () => go(SchoolYearScreen(controller: c)),
          ),
          _row(
            context,
            Icons.event_note_outlined,
            l10n.editionsTitle,
            onTap: () => go(EditionsScreen(controller: c)),
          ),
          _row(
            context,
            Icons.schedule_outlined,
            l10n.settingsPeriods,
            onTap: () => go(PeriodsScreen(controller: c)),
          ),
          _row(
            context,
            Icons.view_week_outlined,
            l10n.settingsWeekCycle,
            value: cycleValue(),
            onTap: () => go(WeekCycleScreen(controller: c)),
          ),
          _row(
            context,
            Icons.beach_access_outlined,
            l10n.exceptionsTitle,
            onTap: () => go(ExceptionsScreen(controller: c)),
          ),
          _row(
            context,
            Icons.event_outlined,
            l10n.eventsTitle,
            onTap: () => go(EventsScreen(controller: c)),
          ),
          _row(
            context,
            Icons.backpack_outlined,
            l10n.suppliesTitle,
            onTap: () => go(SuppliesScreen(controller: c)),
          ),
        ]),
      ],
    ];
    final right = <Widget>[
      if (profile != null) ...[
        GroupLabel(l10n.moreShareData),
        _group(context, [
          _row(
            context,
            Icons.ios_share,
            l10n.shareTitle,
            onTap: () => go(ShareScreen(controller: c)),
          ),
          _row(
            context,
            Icons.download_outlined,
            l10n.receiveTitle,
            onTap: () => go(ReceiveScreen(controller: c)),
          ),
          _row(
            context,
            Icons.picture_as_pdf_outlined,
            l10n.exportTitle,
            onTap: () => go(ExportScreen(controller: c)),
          ),
          _row(
            context,
            Icons.cloud_upload_outlined,
            l10n.backupTitle,
            onTap: () => go(BackupScreen(controller: c)),
          ),
        ]),
      ],
      GroupLabel(l10n.settingsTitle),
      _group(context, [
        if (profile != null)
          _row(
            context,
            Icons.palette_outlined,
            l10n.settingsTheme,
            value: l10n.themeName(profile.settings.themeId),
            onTap: () => go(ThemePickerScreen(controller: c)),
          ),
        _row(
          context,
          Icons.translate,
          l10n.settingsLanguage,
          value: languageLabel(l10n, c.settings.languageCode ?? 'system'),
          onTap: () => pickLanguage(context, c),
        ),
        if (profile != null)
          _row(
            context,
            Icons.notifications_outlined,
            l10n.settingsReminders,
            value: remindersOn ? l10n.statusOn : l10n.statusOff,
            onTap: () => go(RemindersScreen(controller: c)),
          ),
        _row(
          context,
          Icons.tune,
          l10n.moreOtherSettings,
          onTap: () => go(SettingsScreen(controller: c)),
        ),
      ]),
    ];

    return LayoutBuilder(
      builder: (context, box) {
        // iPad ngang: 2 cột, đầu trang chạy ngang cả 2 cột (L-14).
        if (box.maxWidth >= wideLayoutMin) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: twoColumnMaxWidth * 2 + twoColumnGap + 40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageHeader(l10n.navMore),
                  Expanded(
                    child: TwoColumnScroll(
                      left: left,
                      right: right,
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, Insets.xl),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: contentMaxWidth),
            child: ListView(
              padding: const EdgeInsets.only(bottom: Insets.xl),
              children: [
                PageHeader(l10n.navMore),
                for (final w in [...left, ...right])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: w,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _profileCard(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final p = controller.activeProfile!;
    final who = [
      p.classLabel,
      if (p.schoolName != null) p.schoolName!,
    ].where((s) => s.trim().isNotEmpty).join(' · ');
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProfilesScreen(controller: controller),
        ),
      ),
      child: Row(
        children: [
          ProfileAvatar(controller: controller, profileId: p.id, size: 60),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.displayName,
                  style: uiText(19, FontWeight.w800, t.label),
                ),
                if (who.isNotEmpty)
                  Text(
                    who,
                    style: uiText(15, FontWeight.w600, t.secondaryLabel),
                  ),
                const SizedBox(height: 6),
                Text(
                  l10n.moreProfileActions,
                  style: uiText(15, FontWeight.w800, t.accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _group(BuildContext context, List<Widget> rows) {
    final t = context.glass;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.only(left: 50),
                child: Divider(height: 1, thickness: 1, color: t.separator),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    IconData icon,
    String label, {
    String? value,
    required VoidCallback onTap,
  }) {
    final t = context.glass;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                // Theme cũ: đúng squircle như trước. Pixel Pop: khối vuông
                // viền mảnh màu mực.
                decoration: ShapeDecoration(
                  color: t.highlight,
                  shape: t.box(
                    Radii.chip,
                    side: t.square
                        ? t.thin(const Color(0xFF111111))
                        : BorderSide.none,
                  ),
                ),
                child: Icon(icon, size: 20, color: t.onHighlight),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: Insets.sm,
                  children: [
                    Text(label, style: uiText(17, FontWeight.w700, t.label)),
                    if (value != null)
                      Text(
                        value,
                        style: uiText(15, FontWeight.w600, t.secondaryLabel),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right, size: 22, color: t.secondaryLabel),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tên hiển thị của lựa chọn ngôn ngữ.
String languageLabel(AppLocalizations l10n, String code) => switch (code) {
  'vi' => l10n.settingsLanguageVi,
  'en' => l10n.settingsLanguageEn,
  _ => l10n.settingsLanguageSystem,
};

/// Bảng chọn ngôn ngữ. Không đổi dữ liệu người dùng đã nhập.
Future<void> pickLanguage(BuildContext context, AppController c) async {
  final l10n = AppLocalizations.of(context);
  final current = c.settings.languageCode ?? 'system';
  final picked = await showFormSheet<String>(
    context,
    title: l10n.settingsLanguage,
    builder: (sheet) => RowGroup(
      children: [
        for (final code in const ['system', 'vi', 'en'])
          AppRow(
            title: languageLabel(l10n, code),
            trailing: code == current
                ? Icon(Icons.check, color: sheet.glass.accent)
                : null,
            onTap: () => Navigator.of(sheet).pop(code),
          ),
      ],
    ),
  );
  if (picked == null) return;
  await c.setLanguage(picked == 'system' ? null : picked);
}
