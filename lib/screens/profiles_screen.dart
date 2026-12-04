import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/profile.dart';
import '../style/tokens.dart';
import '../widgets/avatar_editor.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/ui_kit.dart';

/// Quản lý hồ sơ học sinh (BR-01).
///
/// Một máy dùng chung cho nhiều học sinh (hai chị em, hoặc học sinh đổi cấp),
/// nên đổi hồ sơ phải nhanh và dữ liệu từng hồ sơ phải tách biệt (BRD 7.1).
class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  AppController get _c => widget.controller;

  Future<void> _addProfile() async {
    final l10n = AppLocalizations.of(context);
    final result = await showFormSheet<_ProfileDraft>(
      context,
      title: l10n.profileNew,
      builder: (_) => const _ProfileForm(),
    );
    if (result == null) return;
    await _c.addProfile(
      StudentProfile.create(
        displayName: result.name,
        level: StudentProfile.levelForGrade(result.grade),
        grade: result.grade,
        className: result.className,
        schoolName: result.schoolName,
      ),
    );
  }

  Future<void> _editProfile(StudentProfile profile) async {
    final l10n = AppLocalizations.of(context);
    // Sửa hồ sơ nào thì chỉ sửa hồ sơ đó; hồ sơ đang mở giữ nguyên (A-10).
    final result = await showFormSheet<_ProfileDraft>(
      context,
      title: l10n.actionEdit,
      builder: (_) => _ProfileForm(initial: profile, controller: _c),
    );
    if (result == null) return;
    await _c.updateProfile(
      profile.id,
      displayName: result.name,
      grade: result.grade,
      className: result.className,
      schoolName: result.schoolName,
    );
  }

  Future<void> _deleteProfile(StudentProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final isLast = _c.profiles.length <= 1;
    final ok = await confirmAction(
      context,
      title: l10n.profileDeleteTitle,
      message: isLast
          // Hồ sơ cuối cùng: nói rõ app sẽ về màn hình chào.
          ? '${l10n.profileDeleteBody(profile.displayName)}\n\n'
                '${l10n.profileDeleteLast}'
          : l10n.profileDeleteBody(profile.displayName),
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await _c.deleteProfile(profile.id);
    if (!mounted) return;
    // Hết hồ sơ thì màn hình này không còn gì để hiện.
    if (_c.profiles.isEmpty && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: ContentAppBar(
        title: Text(l10n.profileTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: RoundButton(
              icon: Icons.add,
              tooltip: l10n.profileNew,
              onPressed: _addProfile,
              filled: true,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final t = context.glass;
          final profiles = _c.profiles;
          final activeId = _c.activeProfile?.id;

          if (profiles.isEmpty) {
            return EmptyState(
              title: l10n.emptyNoData,
              hint: l10n.profileNameHelp,
              icon: Icons.people_outline,
              action: FilledButton(
                onPressed: _addProfile,
                child: Text(l10n.profileNew),
              ),
            );
          }

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              SectionHeader(l10n.profileCount(profiles.length)),
              RowGroup(
                children: [
                  for (final p in profiles)
                    AppRow(
                      title: p.displayName,
                      subtitle: [
                        l10n.gradeLabel(p.grade),
                        p.classLabel,
                        if (p.schoolName != null) p.schoolName!,
                      ].join(' · '),
                      leading: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            p.id == activeId
                                ? Icons.check_circle
                                : Icons.circle_outlined,
                            color: p.id == activeId
                                ? t.accent
                                : t.tertiaryLabel,
                          ),
                          const SizedBox(width: Insets.sm),
                          ProfileAvatar(
                            controller: _c,
                            profileId: p.id,
                            size: 40,
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: l10n.actionEdit,
                            onPressed: () => _editProfile(p),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            tooltip: l10n.actionDelete,
                            color: t.danger,
                            onPressed: () => _deleteProfile(p),
                          ),
                        ],
                      ),
                      // Bấm vào dòng là đổi sang hồ sơ đó.
                      onTap: p.id == activeId
                          ? null
                          : () async {
                              await _switchTo(p.id);
                            },
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(
                  left: Insets.xs,
                  right: Insets.xs,
                  top: Insets.sm,
                ),
                child: Text(
                  l10n.profileSwitch,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
                ),
              ),
              const SizedBox(height: Insets.lg),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.profileNew,
                    leading: Icon(Icons.add, color: t.accent),
                    onTap: _addProfile,
                  ),
                ],
              ),
              const SizedBox(height: Insets.xl),
            ],
          );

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

  Future<void> _switchTo(String id) async {
    await _c.switchProfile(id);
  }
}

/// Dữ liệu người dùng vừa nhập trong biểu mẫu hồ sơ.
class _ProfileDraft {
  const _ProfileDraft({
    required this.name,
    required this.grade,
    this.className,
    this.schoolName,
  });

  final String name;
  final int grade;
  final String? className;
  final String? schoolName;
}

/// Biểu mẫu thêm hoặc sửa hồ sơ, cùng các ô như màn hình chào mừng.
class _ProfileForm extends StatefulWidget {
  const _ProfileForm({this.initial, this.controller});

  final StudentProfile? initial;

  /// Cần khi sửa hồ sơ có sẵn, để đổi ảnh đại diện (BR-21). Hồ sơ đang tạo
  /// chưa có mã nên chưa đặt ảnh được: đặt sau khi tạo xong.
  final AppController? controller;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final TextEditingController _name;
  late final TextEditingController _className;
  late final TextEditingController _school;
  late int _grade;
  bool _nameMissing = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _name = TextEditingController(text: p?.displayName ?? '');
    _className = TextEditingController(text: p?.className ?? '');
    _school = TextEditingController(text: p?.schoolName ?? '');
    _grade = p?.grade ?? 10;
  }

  @override
  void dispose() {
    _name.dispose();
    _className.dispose();
    _school.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    final className = _className.text.trim();
    final school = _school.text.trim();
    Navigator.of(context).pop(
      _ProfileDraft(
        name: name,
        grade: _grade,
        className: className.isEmpty ? null : className,
        schoolName: school.isEmpty ? null : school,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;

    final editing = widget.initial;
    final controller = widget.controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (editing != null && controller != null)
          AvatarEditor(controller: controller, profileId: editing.id),
        AppField(
          controller: _name,
          label: l10n.profileName,
          hint: l10n.profileNameHint,
          help: _nameMissing ? null : l10n.profileNameHelp,
          error: _nameMissing ? l10n.profileEmptyName : null,
          onChanged: (_) {
            if (_nameMissing) setState(() => _nameMissing = false);
          },
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
          child: Text(
            l10n.profileGrade,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (var g = 1; g <= 12; g++)
              // Giống hệt màn hình chào mừng, để người dùng không phải học lại.
              ChoiceChip(
                label: Text(l10n.gradeLabel(g)),
                selected: g == _grade,
                onSelected: (_) => setState(() => _grade = g),
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: Insets.xs, left: 2),
          child: Text(
            '${l10n.profileLevel}: '
            '${l10n.level(StudentProfile.levelForGrade(_grade))}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
          ),
        ),
        const SizedBox(height: Insets.md),

        AppField(
          controller: _className,
          label: l10n.profileClassName,
          hint: l10n.profileClassNameHint,
        ),
        AppField(
          controller: _school,
          label: l10n.profileSchool,
          hint: l10n.profileSchoolHint,
        ),
        const SizedBox(height: Insets.sm),
        FilledButton(onPressed: _submit, child: Text(l10n.actionSave)),
        const SizedBox(height: Insets.md),
      ],
    );
  }
}
