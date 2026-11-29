import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/profile.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Màn hình chào mừng lần đầu mở app (BRD 6.1).
///
/// Chỉ có hai đường đi: tạo hồ sơ thật, hoặc xem thử bằng dữ liệu mẫu. Không
/// hỏi gì thêm ở bước này để người dùng vào được app ngay.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    // iPad: chữ kéo dài hết bề ngang rất khó đọc, nên bó nội dung lại.
    final wide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      body: GlassBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: wide ? 700 : double.infinity,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Insets.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: Insets.lg),
                    const _BrandMark(),
                    const SizedBox(height: Insets.lg),
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: text.displayLarge,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.xs),
                      child: Text(
                        l10n.appTagline,
                        textAlign: TextAlign.center,
                        style: text.titleMedium?.copyWith(
                          color: t.secondaryLabel,
                        ),
                      ),
                    ),
                    const SizedBox(height: Insets.xl),
                    // Mặt kính duy nhất của màn hình: mỗi lớp kính tốn một lần
                    // sao chép nền.
                    GlassSurface(
                      radius: Radii.panel,
                      padding: const EdgeInsets.all(Insets.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.welcomeTitle,
                            style: text.headlineSmall,
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: Insets.sm),
                            child: Text(
                              l10n.welcomeBody,
                              style: text.bodyMedium?.copyWith(
                                color: t.secondaryLabel,
                              ),
                            ),
                          ),
                          const SizedBox(height: Insets.lg),
                          FilledButton.icon(
                            onPressed: () => _createProfile(context),
                            icon: const Icon(Icons.person_add),
                            label: Text(l10n.welcomeCreateProfile),
                          ),
                          const SizedBox(height: Insets.sm),
                          OutlinedButton.icon(
                            onPressed: () async {
                              await controller.loadSample();
                            },
                            icon: const Icon(Icons.auto_stories),
                            label: Text(l10n.welcomeTrySample),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: t.accent,
                              minimumSize: const Size(0, Insets.minTouch),
                              side: BorderSide(color: t.separator),
                              shape: const RoundedSuperellipseBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(Radii.control),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(top: Insets.md),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                    right: Insets.sm,
                                    top: 2,
                                  ),
                                  child: Icon(
                                    Icons.info_outline,
                                    size: 16,
                                    color: t.tertiaryLabel,
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    l10n.welcomeSampleNote,
                                    style: text.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Insets.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Mở biểu mẫu tạo hồ sơ rồi lưu hồ sơ mới.
  ///
  /// Biểu mẫu chỉ trả về dữ liệu đã nhập, việc ghi dữ liệu làm ở đây để không
  /// dùng `context` sau khi `await`.
  Future<void> _createProfile(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showFormSheet<_ProfileDraft>(
      context,
      title: l10n.profileNew,
      builder: (context) => const _ProfileForm(),
    );
    if (draft == null) return;
    await controller.addProfile(
      StudentProfile.create(
        displayName: draft.name,
        level: StudentProfile.levelForGrade(draft.grade),
        grade: draft.grade,
        className: draft.className,
        schoolName: draft.schoolName,
      ),
    );
  }
}

/// Dấu hiệu thương hiệu: ô squircle màu nhấn với biểu tượng trường học.
class _BrandMark extends StatelessWidget {
  // Không nhận `key`: widget riêng tư này chỉ dựng một lần, truyền key vào
  // cũng không dùng tới nên `flutter analyze` báo tham số thừa.
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Center(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: t.accent,
          shape: const RoundedSuperellipseBorder(
            borderRadius: BorderRadius.all(Radius.circular(Radii.panel)),
          ),
          shadows: [
            BoxShadow(
              color: t.accent.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Icon(Icons.school, size: 48, color: t.onAccent),
        ),
      ),
    );
  }
}

/// Dữ liệu người dùng vừa nhập trong biểu mẫu tạo hồ sơ.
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

/// Biểu mẫu tạo hồ sơ: tên gọi, khối lớp, tên lớp, trường.
///
/// BR-01 không bắt buộc tên thật, nên ô tên có chú thích nói rõ điều đó.
class _ProfileForm extends StatefulWidget {
  // Xem ghi chú ở [_BrandMark] về việc không nhận `key`.
  const _ProfileForm();

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _className = TextEditingController();
  final TextEditingController _school = TextEditingController();

  // Phần lớn học sinh dùng app này đang học cấp ba, nên mở sẵn lớp 10.
  int _grade = 10;
  String? _error;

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
      setState(() => _error = AppLocalizations.of(context).profileEmptyName);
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
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: _name,
          label: l10n.profileName,
          hint: l10n.profileNameHint,
          help: l10n.profileNameHelp,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.md, left: 2),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: Insets.xs),
                  child: Icon(
                    Icons.error_outline,
                    size: 16,
                    color: t.isDark ? AppleColors.redDark : AppleColors.redLight,
                  ),
                ),
                Expanded(
                  child: Text(
                    _error!,
                    style: text.bodySmall?.copyWith(
                      color: t.isDark
                          ? AppleColors.redDark
                          : AppleColors.redLight,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
          child: Text(l10n.profileGrade, style: text.titleSmall),
        ),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (var g = 1; g <= 12; g++)
              ChoiceChip(
                label: Text(l10n.gradeLabel(g)),
                selected: _grade == g,
                onSelected: (_) => setState(() => _grade = g),
                // Giữ vùng bấm đủ 44pt kể cả khi theme đổi mặc định.
                materialTapTargetSize: MaterialTapTargetSize.padded,
              ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, left: 2),
          child: Text(
            '${l10n.profileLevel}: '
            '${l10n.level(StudentProfile.levelForGrade(_grade))}',
            style: text.bodySmall,
          ),
        ),
        const SizedBox(height: Insets.lg),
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
        FilledButton(
          onPressed: _submit,
          child: Text(l10n.actionSave),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        const SizedBox(height: Insets.sm),
      ],
    );
  }
}
