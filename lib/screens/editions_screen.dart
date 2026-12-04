import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/timetable_editions.dart';
import '../models/date_key.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Các đợt thời khóa biểu của hồ sơ (BR-22).
///
/// Trường hay đổi thời khóa biểu giữa năm và ghi "áp dụng từ ngày ...". Màn
/// này cho thêm một đợt mới có ngày bắt đầu, đổi ngày, hoặc xóa đợt. Các tuần
/// trước ngày đổi vẫn giữ lịch cũ, nên xem lại tuần cũ không bị sai.
class EditionsScreen extends StatefulWidget {
  const EditionsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<EditionsScreen> createState() => _EditionsScreenState();
}

class _EditionsScreenState extends State<EditionsScreen> {
  AppController get _c => widget.controller;

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final draft = await showFormSheet<_AddDraft>(
      context,
      title: l10n.editionAdd,
      builder: (_) => _AddEditionForm(controller: _c),
    );
    if (draft == null) return;
    await _c.addEdition(draft.start, copyCurrent: draft.copyCurrent);
  }

  Future<void> _changeDate(DateKey from) async {
    final l10n = AppLocalizations.of(context);
    final to = await showFormSheet<DateKey>(
      context,
      title: l10n.editionChangeDate,
      builder: (_) => _MoveEditionForm(controller: _c, from: from),
    );
    if (to == null) return;
    await _c.moveEdition(from, to);
  }

  Future<void> _delete(DateKey start) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.editionDeleteTitle,
      message: l10n.editionDeleteBody(_c.lessonsInEdition(start)),
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await _c.deleteEdition(start);
  }

  /// Bảng chọn việc cho một đợt có ngày. Đợt đầu không đổi ngày hay xóa được
  /// nên không mở bảng này.
  Future<void> _openActions(DateKey start) async {
    final l10n = AppLocalizations.of(context);
    final action = await showFormSheet<String>(
      context,
      title: l10n.editionFromDate(Fmt.of(context).fullDate(start)),
      builder: (sheet) => RowGroup(
        children: [
          AppRow(
            title: l10n.editionChangeDate,
            leading: const Icon(Icons.event_outlined),
            onTap: () => Navigator.of(sheet).pop('move'),
          ),
          AppRow(
            title: l10n.editionDelete,
            leading: Icon(Icons.delete_outline, color: sheet.glass.danger),
            onTap: () => Navigator.of(sheet).pop('delete'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'move') await _changeDate(start);
    if (action == 'delete') await _delete(start);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: ContentAppBar(
        title: Text(l10n.editionsTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: RoundButton(
              icon: Icons.add,
              tooltip: l10n.editionAdd,
              onPressed: _add,
              filled: true,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final profile = _c.activeProfile;
          if (profile == null) {
            return EmptyState(
              title: l10n.emptyNoData,
              icon: Icons.event_note_outlined,
            );
          }
          final t = context.glass;
          final fmt = Fmt.of(context);
          final today = DateKey.today();
          // Mới nhất ở trên; đợt đầu (không có ngày) ở cuối danh sách.
          final editions = TimetableEditions.all(profile).reversed.toList();

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: Insets.xs,
                  right: Insets.xs,
                  bottom: Insets.lg,
                ),
                child: Text(
                  l10n.editionsIntro,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: t.secondaryLabel),
                ),
              ),
              RowGroup(
                children: [
                  for (final start in editions)
                    AppRow(
                      title: start == null
                          ? l10n.editionFromStart
                          : l10n.editionFromDate(fmt.fullDate(start)),
                      subtitle: l10n.editionLessonCount(
                        _c.lessonsInEdition(start),
                      ),
                      trailing: _status(
                        context,
                        TimetableEditions.statusOf(profile, start, today),
                      ),
                      // Đợt đầu không đổi ngày hay xóa được.
                      onTap: start == null ? null : () => _openActions(start),
                    ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              RowGroup(
                children: [
                  AppRow(
                    title: l10n.editionAdd,
                    leading: Icon(Icons.add, color: t.accent),
                    onTap: _add,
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

  /// Nhãn trạng thái luôn có chữ, màu chỉ là dấu hiệu phụ (BRD 8.7).
  Widget _status(BuildContext context, EditionStatus status) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    return switch (status) {
      EditionStatus.inUse => StatusPill(
        l10n.editionInUse,
        color: t.accent,
        icon: Icons.check_circle_outline,
      ),
      EditionStatus.upcoming => StatusPill(
        l10n.editionUpcoming,
        color: t.warning,
        icon: Icons.schedule_outlined,
      ),
      EditionStatus.past => StatusPill(
        l10n.editionPast,
        color: t.secondaryLabel,
      ),
    };
  }
}

/// Kết quả biểu mẫu thêm đợt.
class _AddDraft {
  const _AddDraft({required this.start, required this.copyCurrent});

  final DateKey start;
  final bool copyCurrent;
}

/// Chọn một ngày bắt đầu áp dụng. Cho chọn rộng vài năm: học sinh có thể nhập
/// lại thời khóa biểu của đợt đã qua.
Future<DateKey?> _pickStartDate(BuildContext context, DateKey initial) async {
  final today = DateKey.today();
  final picked = await showDatePicker(
    context: context,
    initialDate: initial.toDateTime(),
    firstDate: DateTime(today.year - 3),
    lastDate: DateTime(today.year + 3, 12, 31),
  );
  if (picked == null) return null;
  return DateKey.fromDateTime(picked);
}

/// Dòng bấm để chọn ngày, hiện ngày đã chọn.
class _DateRow extends StatelessWidget {
  const _DateRow({required this.label, required this.date, required this.onTap});

  final String label;
  final DateKey date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.xs, left: 2),
          child: Text(label, style: Theme.of(context).textTheme.titleSmall),
        ),
        OutlinedButton.icon(
          onPressed: onTap,
          icon: const Icon(Icons.event_outlined),
          label: Text(Fmt.of(context).fullDate(date)),
          style: OutlinedButton.styleFrom(
            foregroundColor: t.label,
            minimumSize: const Size(0, Insets.minTouch),
            side: BorderSide(color: t.separator),
          ),
        ),
      ],
    );
  }
}

/// Biểu mẫu thêm một đợt thời khóa biểu mới.
class _AddEditionForm extends StatefulWidget {
  const _AddEditionForm({required this.controller});

  final AppController controller;

  @override
  State<_AddEditionForm> createState() => _AddEditionFormState();
}

class _AddEditionFormState extends State<_AddEditionForm> {
  late DateKey _start = _suggest();
  bool _copyCurrent = true;
  String? _error;

  /// Gợi ý thứ Hai kế tiếp chưa có đợt nào bắt đầu: trường thường đổi thời
  /// khóa biểu vào đầu tuần.
  DateKey _suggest() {
    final profile = widget.controller.activeProfile;
    final today = DateKey.today();
    var d = today.addDays(8 - today.weekday);
    if (profile == null) return d;
    while (TimetableEditions.isStart(profile, d)) {
      d = d.addDays(7);
    }
    return d;
  }

  Future<void> _pick() async {
    final picked = await _pickStartDate(context, _start);
    if (picked == null || !mounted) return;
    setState(() {
      _start = picked;
      _error = null;
    });
  }

  void _save() {
    final profile = widget.controller.activeProfile;
    if (profile != null && TimetableEditions.isStart(profile, _start)) {
      setState(() => _error = AppLocalizations.of(context).editionDateTaken);
      return;
    }
    Navigator.of(context).pop(
      _AddDraft(start: _start, copyCurrent: _copyCurrent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _DateRow(label: l10n.editionStartDate, date: _start, onTap: _pick),
        if (_error != null) FieldError(_error!) else
          const SizedBox(height: Insets.md),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            ChoiceChip(
              selected: _copyCurrent,
              onSelected: (_) => setState(() => _copyCurrent = true),
              label: Text(l10n.editionCopyCurrent),
            ),
            ChoiceChip(
              selected: !_copyCurrent,
              onSelected: (_) => setState(() => _copyCurrent = false),
              label: Text(l10n.editionStartEmpty),
            ),
          ],
        ),
        const SizedBox(height: Insets.lg),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
      ],
    );
  }
}

/// Biểu mẫu đổi ngày bắt đầu của một đợt.
class _MoveEditionForm extends StatefulWidget {
  const _MoveEditionForm({required this.controller, required this.from});

  final AppController controller;
  final DateKey from;

  @override
  State<_MoveEditionForm> createState() => _MoveEditionFormState();
}

class _MoveEditionFormState extends State<_MoveEditionForm> {
  late DateKey _date = widget.from;
  String? _error;

  Future<void> _pick() async {
    final picked = await _pickStartDate(context, _date);
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _error = null;
    });
  }

  void _save() {
    final profile = widget.controller.activeProfile;
    if (_date != widget.from &&
        profile != null &&
        TimetableEditions.isStart(profile, _date)) {
      setState(() => _error = AppLocalizations.of(context).editionDateTaken);
      return;
    }
    Navigator.of(context).pop(_date);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _DateRow(label: l10n.editionStartDate, date: _date, onTap: _pick),
        if (_error != null) FieldError(_error!) else
          const SizedBox(height: Insets.md),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
      ],
    );
  }
}
