import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/ids.dart';
import '../models/period_slot.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Năm học và học kỳ (BR-14).
///
/// Mỗi năm học là một bản ghi riêng, nên mở năm mới không hề chạm vào dữ liệu
/// năm cũ (BRD quy tắc 7.3).
class SchoolYearScreen extends StatefulWidget {
  const SchoolYearScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SchoolYearScreen> createState() => _SchoolYearScreenState();
}

class _SchoolYearScreenState extends State<SchoolYearScreen> {
  AppController get _c => widget.controller;

  Future<void> _addYear() async {
    final l10n = AppLocalizations.of(context);
    final draft = await showFormSheet<_RangeDraft>(
      context,
      title: l10n.yearAdd,
      builder: (_) =>
          _RangeForm(nameLabel: l10n.yearName, nameHint: l10n.yearNameHint),
    );
    if (draft == null) return;
    await _c.addYear(
      SchoolYear(
        id: IdGen.next(),
        name: draft.name,
        start: draft.start,
        end: draft.end,
      ),
    );
  }

  Future<void> _editYear(SchoolYear year) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showFormSheet<_RangeDraft>(
      context,
      title: l10n.actionEdit,
      builder: (_) => _RangeForm(
        nameLabel: l10n.yearName,
        nameHint: l10n.yearNameHint,
        initialName: year.name,
        initialStart: year.start,
        initialEnd: year.end,
      ),
    );
    if (draft == null) return;
    await _c.updateYear(
      year.copyWith(name: draft.name, start: draft.start, end: draft.end),
    );
  }

  Future<void> _deleteYear(SchoolYear year) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.yearDeleteTitle,
      message: l10n.yearDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await _c.deleteYear(year.id);
  }

  Future<void> _addTerm(SchoolYear year) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showFormSheet<_RangeDraft>(
      context,
      title: l10n.yearTermAdd,
      builder: (_) => _RangeForm(
        nameLabel: l10n.yearTermName,
        nameHint: l10n.yearTermNameHint,
        // Học kỳ mặc định nằm trong khoảng của năm học.
        initialStart: year.start,
        initialEnd: year.end,
        minDate: year.start,
        maxDate: year.end,
      ),
    );
    if (draft == null) return;
    await _c.updateYear(
      year.copyWith(
        terms: [
          ...year.terms,
          Term(
            id: IdGen.next(),
            name: draft.name,
            start: draft.start,
            end: draft.end,
          ),
        ],
      ),
    );
  }

  Future<void> _editTerm(SchoolYear year, Term term) async {
    final l10n = AppLocalizations.of(context);
    final draft = await showFormSheet<_RangeDraft>(
      context,
      title: l10n.actionEdit,
      builder: (_) => _RangeForm(
        nameLabel: l10n.yearTermName,
        nameHint: l10n.yearTermNameHint,
        initialName: term.name,
        initialStart: term.start,
        initialEnd: term.end,
        minDate: year.start,
        maxDate: year.end,
      ),
    );
    if (draft == null) return;
    await _c.updateYear(
      year.copyWith(
        terms: [
          for (final t in year.terms)
            if (t.id == term.id)
              Term(
                id: t.id,
                name: draft.name,
                start: draft.start,
                end: draft.end,
              )
            else
              t,
        ],
      ),
    );
  }

  Future<void> _deleteTerm(SchoolYear year, Term term) async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.yearTermDeleteTitle,
      message: l10n.yearTermDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await _c.updateYear(
      year.copyWith(terms: year.terms.where((t) => t.id != term.id).toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: ContentAppBar(
        title: Text(l10n.yearTitle),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: RoundButton(
              icon: Icons.add,
              tooltip: l10n.yearAdd,
              onPressed: _addYear,
              filled: true,
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _c,
        builder: (context, _) {
          final t = context.glass;
          final fmt = Fmt.of(context);
          final profile = _c.activeProfile;
          if (profile == null) {
            return EmptyState(
              title: l10n.emptyNoData,
              icon: Icons.event_note_outlined,
            );
          }

          final years = [...profile.years]
            ..sort((a, b) => b.start.compareTo(a.start));
          if (years.isEmpty) {
            return EmptyState(
              title: l10n.yearEmpty,
              hint: l10n.yearEmptyHint,
              icon: Icons.event_note_outlined,
              action: FilledButton(
                onPressed: _addYear,
                child: Text(l10n.yearAdd),
              ),
            );
          }

          final activeId = profile.activeYearId;

          final body = ListView(
            padding: const EdgeInsets.all(Insets.screen),
            children: [
              for (final year in years) ...[
                SectionHeader(
                  year.name,
                  subtitle:
                      '${fmt.dayMonth(year.start)} – '
                      '${fmt.fullDate(year.end)}',
                  // Nhãn trạng thái, không bấm được: không dùng màu nhấn (màu
                  // nhấn chỉ dành cho thứ bấm được). Dùng màu chữ trên nền nhấn
                  // nhẹ, giống nhãn "Học bù" ở màn Trang chủ.
                  trailing: year.id == activeId
                      ? StatusPill(l10n.yearActive, color: t.onHighlight)
                      : null,
                ),
                RowGroup(
                  children: [
                    if (year.id != activeId)
                      AppRow(
                        title: l10n.yearSetActive,
                        leading: Icon(
                          Icons.radio_button_unchecked,
                          color: t.tertiaryLabel,
                        ),
                        onTap: () async {
                          await _c.setActiveYear(year.id);
                        },
                      ),
                    AppRow(
                      title: l10n.actionEdit,
                      leading: const Icon(Icons.edit_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _editYear(year),
                    ),

                    // Học kỳ của năm này.
                    for (final term in year.terms)
                      AppRow(
                        title: term.name.isEmpty ? l10n.yearTerms : term.name,
                        subtitle:
                            '${fmt.dayMonth(term.start)} – '
                            '${fmt.dayMonth(term.end)}',
                        leading: const Icon(Icons.flag_outlined),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: l10n.actionDelete,
                          color: t.danger,
                          onPressed: () => _deleteTerm(year, term),
                        ),
                        onTap: () => _editTerm(year, term),
                      ),
                    if (year.terms.isEmpty)
                      AppRow(
                        title: l10n.yearTerms,
                        subtitle: l10n.yearTermEmpty,
                        leading: const Icon(Icons.flag_outlined),
                      ),
                    AppRow(
                      title: l10n.yearTermAdd,
                      leading: Icon(Icons.add, color: t.accent),
                      onTap: () => _addTerm(year),
                    ),

                    AppRow(
                      title: l10n.actionDelete,
                      leading: Icon(Icons.delete_outline, color: t.danger),
                      onTap: () => _deleteYear(year),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.lg),
              ],
              const SizedBox(height: Insets.lg),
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
}

/// Tên + khoảng ngày vừa nhập, dùng chung cho năm học và học kỳ.
class _RangeDraft {
  const _RangeDraft({
    required this.name,
    required this.start,
    required this.end,
  });

  final String name;
  final DateKey start;
  final DateKey end;
}

/// Biểu mẫu nhập tên, ngày bắt đầu và ngày kết thúc.
class _RangeForm extends StatefulWidget {
  const _RangeForm({
    required this.nameLabel,
    required this.nameHint,
    this.initialName,
    this.initialStart,
    this.initialEnd,
    this.minDate,
    this.maxDate,
  });

  final String nameLabel;
  final String nameHint;
  final String? initialName;
  final DateKey? initialStart;
  final DateKey? initialEnd;

  /// Khoảng của năm học chứa học kỳ này. Null với chính năm học.
  final DateKey? minDate;
  final DateKey? maxDate;

  @override
  State<_RangeForm> createState() => _RangeFormState();
}

class _RangeFormState extends State<_RangeForm> {
  late final TextEditingController _name;
  late DateKey _start;
  late DateKey _end;
  bool _nameMissing = false;
  bool _rangeInvalid = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initialName ?? '');
    final today = DateKey.today();
    // Năm học ở Việt Nam thường bắt đầu đầu tháng 9 và kết thúc cuối tháng 5.
    _start = widget.initialStart ?? DateKey(today.year, 9, 5);
    _end = widget.initialEnd ?? DateKey(today.year + 1, 5, 31);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pick({required bool isStart}) async {
    final today = DateKey.today();
    final initial = isStart ? _start : _end;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toDateTime(),
      firstDate: DateTime(today.year - 10),
      lastDate: DateTime(today.year + 10, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final value = DateKey.fromDateTime(picked);
      if (isStart) {
        _start = value;
      } else {
        _end = value;
      }
      _rangeInvalid = _end.isBefore(_start);
    });
  }

  /// Học kỳ phải nằm trong khoảng của năm học (nếu có giới hạn).
  bool get _outside {
    final min = widget.minDate;
    final max = widget.maxDate;
    if (min == null || max == null) return false;
    return _start.isBefore(min) || max.isBefore(_end);
  }

  void _submit() {
    final name = _name.text.trim();
    final invalid = _end.isBefore(_start);
    if (name.isEmpty || invalid || _outside) {
      setState(() {
        _nameMissing = name.isEmpty;
        _rangeInvalid = invalid;
      });
      return;
    }
    Navigator.of(context)
        .pop(_RangeDraft(name: name, start: _start, end: _end));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final errorColor = t.danger;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: _name,
          label: widget.nameLabel,
          hint: widget.nameHint,
          error: _nameMissing ? l10n.errorRequiredField : null,
          onChanged: (_) {
            if (_nameMissing) setState(() => _nameMissing = false);
          },
        ),
        RowGroup(
          children: [
            AppRow(
              title: l10n.yearStart,
              subtitle: fmt.fullDate(_start),
              leading: const Icon(Icons.event_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pick(isStart: true),
            ),
            AppRow(
              title: l10n.yearEnd,
              subtitle: fmt.fullDate(_end),
              leading: const Icon(Icons.event_available_outlined),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pick(isStart: false),
            ),
          ],
        ),
        if (_rangeInvalid)
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm, left: 2),
            child: Text(
              l10n.yearEndBeforeStart,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: errorColor),
            ),
          ),
        if (!_rangeInvalid && _outside)
          FieldError(
            l10n.yearTermOutsideYear(
              fmt.fullDate(widget.minDate!),
              fmt.fullDate(widget.maxDate!),
            ),
          ),
        const SizedBox(height: Insets.lg),
        FilledButton(onPressed: _submit, child: Text(l10n.actionSave)),
        const SizedBox(height: Insets.md),
      ],
    );
  }
}
