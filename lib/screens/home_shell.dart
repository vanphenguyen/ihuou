import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import 'backup_screen.dart';
import 'events_screen.dart';
import 'exams_screen.dart';
import 'exceptions_screen.dart';
import 'export_screen.dart';
import 'homework_screen.dart';
import 'profiles_screen.dart';
import 'receive_screen.dart';
import 'settings_screen.dart';
import 'share_screen.dart';
import 'subjects_screen.dart';
import 'supplies_screen.dart';
import 'timetable_screen.dart';
import 'today_screen.dart';

/// Khung chính của app: bốn thẻ ở dưới.
///
/// Bốn việc hay làm nhất nằm ở thanh dưới (BRD 8.1: thao tác thường xuyên phải
/// dễ tới). Những mục ít dùng hơn nằm trong thẻ "Thêm".
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final c = widget.controller;

    final pages = [
      TodayScreen(controller: c),
      TimetableScreen(controller: c),
      HomeworkScreen(controller: c),
      _MoreTab(controller: c),
    ];

    return Scaffold(
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          // Giữ trạng thái từng thẻ để quay lại không bị mất chỗ đang xem.
          child: IndexedStack(index: _tab, children: pages),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: t.card,
        indicatorColor: t.accent.withValues(alpha: 0.16),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.today_outlined),
            selectedIcon: const Icon(Icons.today),
            label: l10n.tabToday,
          ),
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view),
            label: l10n.tabTimetable,
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_outlined),
            selectedIcon: const Icon(Icons.checklist),
            label: l10n.tabHomework,
          ),
          NavigationDestination(
            icon: const Icon(Icons.more_horiz_outlined),
            selectedIcon: const Icon(Icons.more_horiz),
            label: l10n.tabMore,
          ),
        ],
      ),
    );
  }
}

/// Thẻ "Thêm": danh sách các mục còn lại.
class _MoreTab extends StatelessWidget {
  const _MoreTab({required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = controller.activeProfile;

    void go(Widget screen) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => screen));
    }

    final body = ListView(
      padding: const EdgeInsets.all(Insets.screen),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.lg),
          child: Text(
            l10n.tabMore,
            style: Theme.of(context).textTheme.displayLarge,
          ),
        ),

        // Hồ sơ đang mở: bấm để đổi hồ sơ khác.
        if (profile != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.lg),
            child: AppCard(
              onTap: () => go(ProfilesScreen(controller: controller)),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            [
                              profile.classLabel,
                              if (profile.schoolName != null)
                                profile.schoolName!,
                            ].join(' · '),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),

        SectionHeader(l10n.tabTimetable),
        RowGroup(
          children: [
            AppRow(
              title: l10n.subjectsTitle,
              leading: const Icon(Icons.palette_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(SubjectsScreen(controller: controller)),
            ),
            AppRow(
              title: l10n.exceptionsTitle,
              leading: const Icon(Icons.event_busy_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(ExceptionsScreen(controller: controller)),
            ),
            AppRow(
              title: l10n.eventsTitle,
              leading: const Icon(Icons.sports_basketball_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(EventsScreen(controller: controller)),
            ),
          ],
        ),

        const SizedBox(height: Insets.lg),
        SectionHeader(l10n.homeworkTitle),
        RowGroup(
          children: [
            AppRow(
              title: l10n.examsTitle,
              leading: const Icon(Icons.fact_check_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(ExamsScreen(controller: controller)),
            ),
            AppRow(
              title: l10n.suppliesTitle,
              leading: const Icon(Icons.backpack_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(SuppliesScreen(controller: controller)),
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
              onTap: () => go(ShareScreen(controller: controller)),
            ),
            AppRow(
              title: l10n.receiveTitle,
              leading: const Icon(Icons.download_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(ReceiveScreen(controller: controller)),
            ),
            AppRow(
              title: l10n.exportTitle,
              leading: const Icon(Icons.picture_as_pdf_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(ExportScreen(controller: controller)),
            ),
            AppRow(
              title: l10n.backupTitle,
              leading: const Icon(Icons.save_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(BackupScreen(controller: controller)),
            ),
          ],
        ),

        const SizedBox(height: Insets.lg),
        RowGroup(
          children: [
            AppRow(
              title: l10n.settingsTitle,
              leading: const Icon(Icons.settings_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => go(SettingsScreen(controller: controller)),
            ),
          ],
        ),
        const SizedBox(height: Insets.xl),
      ],
    );

    // iPad: không để nội dung kéo dài hết màn hình rộng.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: body,
      ),
    );
  }
}
