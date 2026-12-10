import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../data/subject_catalog.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Màn hình môn học (BR-03).
///
/// Danh mục môn là của từng hồ sơ và người dùng sửa được hết: danh mục gợi ý
/// chỉ để bấm cho nhanh, không khóa cứng theo một chương trình nào.
class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final profile = controller.activeProfile;

        return Scaffold(
          appBar: ContentAppBar(
            title: Text(l10n.subjectsTitle),
            actions: profile == null
                ? null
                : [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: RoundButton(
                        icon: Icons.add,
                        tooltip: l10n.subjectsAdd,
                        onPressed: () => _openForm(context),
                        filled: true,
                      ),
                    ),
                  ],
          ),
          body: GlassBackdrop(
            child: SafeArea(
              top: false,
              // Chưa có hồ sơ thì vẫn vẽ được, không làm app văng.
              child: profile == null
                  ? EmptyState(
                      title: l10n.emptyNoData,
                      icon: Icons.menu_book_outlined,
                    )
                  : _body(context, profile),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, StudentProfile profile) {
    final l10n = AppLocalizations.of(context);
    final suggestions = _suggestionsFor(context, profile);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Insets.screen,
        Insets.screen,
        Insets.screen,
        Insets.xl,
      ),
      children: [
        _constrain(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (profile.subjects.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: Insets.lg),
                  child: EmptyState(
                    title: l10n.subjectsEmpty,
                    icon: Icons.menu_book_outlined,
                    action: FilledButton(
                      onPressed: () => _openForm(context),
                      child: Text(l10n.subjectsAdd),
                    ),
                  ),
                )
              else
                for (final s in profile.subjects)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Insets.sm),
                    child: _subjectCard(context, s),
                  ),
              if (suggestions.isNotEmpty) ...[
                const SizedBox(height: Insets.lg),
                SectionHeader(
                  l10n.subjectsSuggested(l10n.level(profile.level)),
                ),
                AppCard(
                  child: Wrap(
                    spacing: Insets.sm,
                    runSpacing: Insets.sm,
                    children: [
                      for (final s in suggestions)
                        ActionChip(
                          avatar: ColorDot(Color(s.colorValue)),
                          label: Text(l10n.suggestedSubject(s.key)),
                          onPressed: () => _addSuggested(context, s),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _subjectCard(BuildContext context, Subject subject) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final details = <String>[
      if (subject.teacher != null && subject.teacher!.isNotEmpty)
        subject.teacher!,
      if (subject.room != null && subject.room!.isNotEmpty) subject.room!,
    ];

    return AppCard(
      onTap: () => _openForm(context, subject: subject),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, right: Insets.md),
            child: ColorDot(Color(subject.colorValue), size: 12),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tên môn do người dùng nhập: hiện nguyên văn, không dịch.
                Text(subject.name, style: text.bodyLarge),
                if (subject.shortName != null && subject.shortName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subject.shortName!,
                      style: text.bodySmall?.copyWith(color: t.secondaryLabel),
                    ),
                  ),
                if (details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      details.join(' · '),
                      style: text.bodySmall?.copyWith(color: t.secondaryLabel),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: Insets.sm),
                  child: Text(
                    l10n.subjectsInUse(
                      controller.lessonsUsingSubject(subject.id),
                    ),
                    style: text.labelMedium?.copyWith(color: t.secondaryLabel),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.actionDelete,
            onPressed: () => _delete(context, subject),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }

  /// Môn gợi ý chưa có trong hồ sơ. So tên không phân biệt chữ hoa chữ thường
  /// để không thêm trùng khi người dùng đã tự nhập.
  List<SuggestedSubject> _suggestionsFor(
    BuildContext context,
    StudentProfile profile,
  ) {
    final l10n = AppLocalizations.of(context);
    final have = {
      for (final s in profile.subjects) s.name.trim().toLowerCase(),
    };
    return [
      for (final s in SubjectCatalog.forLevel(profile.level))
        if (!have.contains(l10n.suggestedSubject(s.key).trim().toLowerCase()))
          s,
    ];
  }

  Future<void> _addSuggested(
    BuildContext context,
    SuggestedSubject suggested,
  ) async {
    final l10n = AppLocalizations.of(context);
    await controller.addSubject(
      Subject.create(
        name: l10n.suggestedSubject(suggested.key),
        colorValue: suggested.colorValue,
      ),
    );
  }

  Future<void> _openForm(BuildContext context, {Subject? subject}) async {
    final l10n = AppLocalizations.of(context);
    await showFormSheet<void>(
      context,
      title: subject == null ? l10n.subjectsAdd : l10n.subjectsEdit,
      builder: (_) => _SubjectForm(controller: controller, subject: subject),
    );
  }

  Future<void> _delete(BuildContext context, Subject subject) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.subjectsDeleteTitle(subject.name),
      message: l10n.subjectsDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await controller.deleteSubject(subject.id);
  }

  /// iPad: giới hạn bề ngang cho dễ đọc.
  Widget _constrain(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}

/// Bảng màu nhận diện môn, lấy từ bảng màu hệ thống của iOS.
const List<Color> _palette = [
  AppleColors.blueLight,
  AppleColors.indigoLight,
  AppleColors.tealLight,
  AppleColors.mintLight,
  AppleColors.greenLight,
  AppleColors.yellowLight,
  AppleColors.orangeLight,
  AppleColors.redLight,
  AppleColors.pinkLight,
  AppleColors.purpleLight,
  AppleColors.brownLight,
];

/// Tên màu cho VoiceOver, theo đúng thứ tự của [_palette]. Là nhãn giao diện
/// nên có dịch; tên môn do người dùng nhập thì không dịch.
String _paletteName(AppLocalizations l10n, int index) => switch (index) {
  0 => l10n.subjectColorBlue,
  1 => l10n.subjectColorIndigo,
  2 => l10n.subjectColorTeal,
  3 => l10n.subjectColorMint,
  4 => l10n.subjectColorGreen,
  5 => l10n.subjectColorYellow,
  6 => l10n.subjectColorOrange,
  7 => l10n.subjectColorRed,
  8 => l10n.subjectColorPink,
  9 => l10n.subjectColorPurple,
  _ => l10n.subjectColorBrown,
};

/// Biểu mẫu thêm hoặc sửa một môn học.
class _SubjectForm extends StatefulWidget {
  const _SubjectForm({required this.controller, this.subject});

  final AppController controller;
  final Subject? subject;

  @override
  State<_SubjectForm> createState() => _SubjectFormState();
}

class _SubjectFormState extends State<_SubjectForm> {
  late final TextEditingController _name;
  late final TextEditingController _shortName;
  late final TextEditingController _teacher;
  late final TextEditingController _room;
  late int _color;

  /// Lỗi của ô tên, hiện ngay dưới ô (SnackBar bị bảng nhập che mất).
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final s = widget.subject;
    _name = TextEditingController(text: s?.name ?? '');
    _shortName = TextEditingController(text: s?.shortName ?? '');
    _teacher = TextEditingController(text: s?.teacher ?? '');
    _room = TextEditingController(text: s?.room ?? '');
    _color = s?.colorValue ?? SubjectCatalog.fallbackColor;
  }

  @override
  void dispose() {
    _name.dispose();
    _shortName.dispose();
    _teacher.dispose();
    _room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppField(
          controller: _name,
          label: l10n.subjectsName,
          error: _nameError,
          onChanged: (_) {
            if (_nameError != null) setState(() => _nameError = null);
          },
        ),
        AppField(
          controller: _shortName,
          label: l10n.subjectsShortName,
          help: l10n.subjectsShortNameHelp,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
          child: Text(l10n.subjectsColor, style: text.titleSmall),
        ),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (final (i, c) in _palette.indexed)
              Semantics(
                button: true,
                selected: c.toARGB32() == _color,
                label: _paletteName(l10n, i),
                // Chỉ đọc nhãn này, không đọc thêm dấu tích trang trí bên trong.
                excludeSemantics: true,
                onTap: () => setState(() => _color = c.toARGB32()),
                child: InkWell(
                  onTap: () => setState(() => _color = c.toARGB32()),
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    // Ô chọn màu không chứa chữ nên cỡ cố định 44pt là đúng vùng
                    // bấm tối thiểu của Apple.
                    width: Insets.minTouch,
                    height: Insets.minTouch,
                    child: Center(
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          color: c,
                          shape: CircleBorder(
                            side: BorderSide(
                              color: c.toARGB32() == _color
                                  ? t.label
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                        ),
                        child: SizedBox(
                          width: 30,
                          height: 30,
                          child: c.toARGB32() == _color
                              // Màu dấu tích phải đọc được trên chính ô màu môn
                              // (ô vàng với dấu tích hồng nhạt chỉ đạt khoảng
                              // 1,3:1), nên chỉnh theo màu ô, không dùng cứng.
                              ? Icon(
                                  Icons.check,
                                  size: 16,
                                  color: readableOn(t.onAccent, c, min: 3),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Insets.md),
        AppField(controller: _teacher, label: l10n.lessonTeacher),
        AppField(controller: _room, label: l10n.lessonRoom),
        const SizedBox(height: Insets.sm),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
      ],
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);

    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.errorRequiredField);
      return;
    }
    // Hai môn cùng tên thì không phân biệt được ở các bảng khác (F-11).
    final key = subjectNameKey(name);
    final dup = widget.controller.activeProfile?.subjects.where(
      (s) => s.id != widget.subject?.id && subjectNameKey(s.name) == key,
    );
    if (dup != null && dup.isNotEmpty) {
      setState(() => _nameError = l10n.subjectsDuplicateName(dup.first.name));
      return;
    }

    final short = _shortName.text.trim();
    final teacher = _teacher.text.trim();
    final room = _room.text.trim();
    final old = widget.subject;

    if (old == null) {
      await widget.controller.addSubject(
        Subject.create(
          name: name,
          colorValue: _color,
          shortName: short.isEmpty ? null : short,
          teacher: teacher.isEmpty ? null : teacher,
          room: room.isEmpty ? null : room,
        ),
      );
    } else {
      await widget.controller.updateSubject(
        old.copyWith(
          name: name,
          colorValue: _color,
          shortName: short.isEmpty ? null : short,
          teacher: teacher.isEmpty ? null : teacher,
          room: room.isEmpty ? null : room,
          clearShortName: short.isEmpty,
          clearTeacher: teacher.isEmpty,
          clearRoom: room.isEmpty,
        ),
      );
    }
    if (!mounted) return;
    navigator.pop();
  }
}

const _viFrom =
    'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
const _viTo =
    'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';

/// Khóa so tên môn: bỏ khoảng trắng thừa, không phân biệt hoa thường và dấu
/// tiếng Việt, để "toan " và "Toán" bị coi là trùng (F-11).
String subjectNameKey(String name) {
  final lower = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  final out = StringBuffer();
  for (final ch in lower.split('')) {
    final i = _viFrom.indexOf(ch);
    out.write(i < 0 ? ch : _viTo[i]);
  }
  return out.toString();
}
