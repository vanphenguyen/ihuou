import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/profile.dart';
import '../models/subject.dart';
import '../models/tasks.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Màn hình Sách vở cần mang (BR-18).
///
/// Dấu "đã chuẩn bị" gắn với từng ngày nên sang ngày mới là tự bỏ. Màn hình
/// phải nói rõ điều đó, nếu không học sinh tưởng đã xong vĩnh viễn.
class SuppliesScreen extends StatefulWidget {
  const SuppliesScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<SuppliesScreen> createState() => _SuppliesScreenState();
}

class _SuppliesScreenState extends State<SuppliesScreen> {
  DateKey _day = DateKey.today();

  void _openForm({SupplyItem? initial}) {
    final l10n = AppLocalizations.of(context);
    showFormSheet<void>(
      context,
      title: initial == null ? l10n.suppliesAdd : l10n.suppliesEdit,
      builder: (_) =>
          _SupplyForm(controller: widget.controller, initial: initial),
    );
  }

  Future<void> _suggest() async {
    final l10n = AppLocalizations.of(context);
    // Gợi ý, không phải khẳng định: hỏi trước rồi mới thêm (BR-18).
    final ok = await confirmAction(
      context,
      title: l10n.suppliesSuggest,
      message: l10n.suppliesSuggestBody,
      confirmLabel: l10n.actionAdd,
      cancelLabel: l10n.actionCancel,
      destructive: false,
    );
    if (!ok) return;
    await widget.controller.addSuggestedSupplies();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final profile = widget.controller.activeProfile;

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.suppliesTitle),
            actions: profile == null
                ? null
                : [
                    IconButton(
                      tooltip: l10n.suppliesSuggest,
                      onPressed: _suggest,
                      icon: const Icon(Icons.auto_awesome),
                    ),
                    IconButton(
                      tooltip: l10n.suppliesAdd,
                      onPressed: _openForm,
                      icon: const Icon(Icons.add),
                    ),
                  ],
          ),
          body: GlassBackdrop(
            child: SafeArea(
              top: false,
              // Chưa có hồ sơ thì vẫn vẽ được, không làm app văng.
              child: _body(context, profile),
            ),
          ),
        );
      },
    );
  }

  Widget _body(BuildContext context, StudentProfile? profile) {
    final l10n = AppLocalizations.of(context);
    if (profile == null) {
      return EmptyState(
        title: l10n.emptyNoData,
        hint: l10n.profileNeedOneHint,
        icon: Icons.person_outline,
      );
    }
    if (profile.supplies.isEmpty) {
      return _constrain(
        context,
        EmptyState(
          title: l10n.suppliesEmpty,
          hint: l10n.suppliesEmptyHint,
          icon: Icons.backpack,
          action: Column(
            children: [
              FilledButton(
                onPressed: _openForm,
                child: Text(l10n.suppliesAdd),
              ),
              Padding(
                padding: const EdgeInsets.only(top: Insets.sm),
                child: TextButton(
                  onPressed: _suggest,
                  child: Text(l10n.suppliesSuggest),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final forDay = widget.controller.suppliesFor(_day);
    final packed = forDay.where((s) => s.isPackedOn(_day)).length;
    final all = [...profile.supplies]..sort(_byBinding);

    return _constrain(
      context,
      Column(
        children: [
          // Lớp kính đặt ngoài danh sách cuộn: trong ListView thì mỗi dòng
          // thành một lần sao chép nền và app giật.
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.screen,
              Insets.sm,
              Insets.screen,
              0,
            ),
            child: _DayPicker(
              day: _day,
              onChange: (d) => setState(() => _day = d),
              packed: packed,
              total: forDay.length,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                Insets.md,
                Insets.screen,
                Insets.xl,
              ),
              children: [
                SectionHeader(l10n.todayBringToday),
                if (forDay.isEmpty)
                  AppCard(
                    child: Text(
                      l10n.todayNothingToBring,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                else
                  for (final item in forDay)
                    _PackRow(
                      item: item,
                      subject: profile.subjectById(item.subjectId),
                      packed: item.isPackedOn(_day),
                      onToggle: () async {
                        await widget.controller.toggleSupplyPacked(
                          item.id,
                          _day,
                        );
                      },
                      onTap: () => _openForm(initial: item),
                    ),
                Padding(
                  padding: const EdgeInsets.only(top: Insets.lg),
                  child: SectionHeader(
                    l10n.suppliesAllItems,
                    subtitle: l10n.suppliesBindingHint,
                  ),
                ),
                for (final item in all)
                  _ItemRow(
                    item: item,
                    subject: profile.subjectById(item.subjectId),
                    onTap: () => _openForm(initial: item),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Đồ gắn với môn xếp trước, rồi đến đồ theo thứ, cuối cùng là đồ mang hằng
/// ngày — đi từ cụ thể tới chung.
int _byBinding(SupplyItem a, SupplyItem b) {
  int rank(SupplyItem s) {
    if (s.subjectId != null && s.subjectId!.isNotEmpty) return 0;
    if (s.weekday != null) return 1;
    return 2;
  }

  final byRank = rank(a).compareTo(rank(b));
  if (byRank != 0) return byRank;
  final byDay = (a.weekday ?? 0).compareTo(b.weekday ?? 0);
  if (byDay != 0) return byDay;
  return a.name.compareTo(b.name);
}

/// Chọn ngày muốn xem, mặc định hôm nay.
class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.day,
    required this.onChange,
    required this.packed,
    required this.total,
  });

  final DateKey day;
  final ValueChanged<DateKey> onChange;
  final int packed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final today = DateKey.today();

    return GlassSurface(
      radius: Radii.panel,
      padding: const EdgeInsets.all(Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onChange(day.addDays(-1)),
                tooltip: l10n.actionPreviousDay,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                // Bấm vào ngày để nhảy xa, mũi tên để đi từng ngày.
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: day.toDateTime(),
                      firstDate: DateTime(today.year - 2),
                      lastDate: DateTime(today.year + 3, 12, 31),
                    );
                    if (picked != null) {
                      onChange(DateKey.fromDateTime(picked));
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: Insets.minTouch,
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.weekday(day.weekday),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          fmt.fullDate(day),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onChange(day.addDays(1)),
                tooltip: l10n.actionNextDay,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          if (day != today)
            Padding(
              padding: const EdgeInsets.only(top: Insets.xs),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  onPressed: () => onChange(today),
                  child: Text(l10n.actionToday),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: Text(
              l10n.suppliesPackedCount(packed, total),
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: Insets.xs),
            child: Text(
              l10n.suppliesPackedResetsDaily,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
            ),
          ),
        ],
      ),
    );
  }
}

/// Một dòng trong danh sách cần mang của ngày đã chọn, có ô tích.
class _PackRow extends StatelessWidget {
  const _PackRow({
    required this.item,
    required this.subject,
    required this.packed,
    required this.onToggle,
    required this.onTap,
  });

  final SupplyItem item;
  final Subject? subject;
  final bool packed;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final green = t.isDark ? AppleColors.greenDark : AppleColors.greenLight;
    final quantity = item.quantity;
    final subjectName = subject?.name;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: AppCard(
        padding: const EdgeInsets.fromLTRB(
          Insets.sm,
          Insets.sm,
          Insets.screen,
          Insets.md,
        ),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              button: true,
              checked: packed,
              label: l10n.suppliesPacked,
              child: InkWell(
                onTap: onToggle,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: Insets.minTouch,
                  height: Insets.minTouch,
                  child: Center(
                    child: Icon(
                      packed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 26,
                      color: packed ? green : t.secondaryLabel,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: Insets.md, left: Insets.xs),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: text.bodyLarge?.copyWith(
                        color: packed ? t.secondaryLabel : t.label,
                        decoration: packed ? TextDecoration.lineThrough : null,
                        decorationColor: t.secondaryLabel,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.sm),
                      child: Wrap(
                        spacing: Insets.sm,
                        runSpacing: Insets.xs,
                        children: [
                          // Trạng thái luôn có chữ kèm theo, không chỉ màu.
                          if (packed)
                            StatusPill(
                              l10n.suppliesPacked,
                              color: green,
                              icon: Icons.check,
                            ),
                          if (quantity != null && quantity.isNotEmpty)
                            StatusPill(
                              quantity,
                              color: t.secondaryLabel,
                              icon: Icons.numbers,
                            ),
                          if (subjectName != null)
                            StatusPill(
                              subjectName,
                              color: Color(subject!.colorValue),
                              icon: Icons.menu_book,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Một dòng trong danh sách đầy đủ, kèm cách gắn của đồ dùng.
class _ItemRow extends StatelessWidget {
  const _ItemRow({
    required this.item,
    required this.subject,
    required this.onTap,
  });

  final SupplyItem item;
  final Subject? subject;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final subjectName = subject?.name;
    final weekday = item.weekday;
    final date = item.date;
    final quantity = item.quantity;

    final binding = <Widget>[
      if (subjectName != null)
        StatusPill(
          l10n.suppliesBoundSubject(subjectName),
          color: Color(subject!.colorValue),
          icon: Icons.menu_book,
        ),
      if (weekday != null)
        StatusPill(
          l10n.suppliesBoundDay(l10n.weekday(weekday)),
          color: t.secondaryLabel,
          icon: Icons.calendar_view_week,
        ),
      if (date != null)
        StatusPill(
          fmt.weekdayAndDate(date),
          color: t.secondaryLabel,
          icon: Icons.today,
        ),
      if (quantity != null && quantity.isNotEmpty)
        StatusPill(
          quantity,
          color: t.secondaryLabel,
          icon: Icons.numbers,
        ),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm),
      child: AppCard(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.name, style: Theme.of(context).textTheme.bodyLarge),
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Wrap(
                spacing: Insets.sm,
                runSpacing: Insets.xs,
                children: binding.isEmpty
                    ? [
                        StatusPill(
                          l10n.suppliesEveryDay,
                          color: t.accent,
                          icon: Icons.all_inclusive,
                        ),
                      ]
                    : binding,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Biểu mẫu thêm hoặc sửa đồ dùng.
class _SupplyForm extends StatefulWidget {
  const _SupplyForm({required this.controller, this.initial});

  final AppController controller;
  final SupplyItem? initial;

  @override
  State<_SupplyForm> createState() => _SupplyFormState();
}

class _SupplyFormState extends State<_SupplyForm> {
  late final TextEditingController _name;
  late final TextEditingController _quantity;
  String? _subjectId;
  int? _weekday;
  String? _error;

  @override
  void initState() {
    super.initState();
    final old = widget.initial;
    _name = TextEditingController(text: old?.name ?? '');
    _quantity = TextEditingController(text: old?.quantity ?? '');
    _subjectId = old?.subjectId;
    _weekday = old?.weekday;
  }

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.errorRequiredField);
      return;
    }
    final quantity = _quantity.text.trim();
    final old = widget.initial;
    if (old == null) {
      await widget.controller.addSupply(
        SupplyItem.create(
          name: name,
          subjectId: _subjectId,
          weekday: _weekday,
          quantity: quantity.isEmpty ? null : quantity,
        ),
      );
    } else {
      // Dựng lại cả bản ghi thay vì copyWith: copyWith không có cờ xóa số
      // lượng, nên bỏ trống ô số lượng sẽ không lưu được.
      await widget.controller.updateSupply(
        SupplyItem(
          id: old.id,
          name: name,
          subjectId: _subjectId,
          weekday: _weekday,
          date: old.date,
          quantity: quantity.isEmpty ? null : quantity,
          note: old.note,
          packedOn: old.packedOn,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final old = widget.initial;
    if (old == null) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.suppliesDeleteTitle,
      message: l10n.suppliesDeleteBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.deleteSupply(old.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = widget.controller.activeProfile;
    final subjects = profile?.subjects ?? const <Subject>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppField(
          controller: _name,
          label: l10n.suppliesName,
          hint: l10n.suppliesNameHint,
        ),
        AppField(controller: _quantity, label: l10n.suppliesQuantity),
        _ChoiceWrap<String?>(
          label: l10n.suppliesForSubject,
          help: subjects.isEmpty ? l10n.lessonNoSubjectYet : null,
          options: [null, ...subjects.map((s) => s.id)],
          selected: _subjectId,
          labelOf: (id) => id == null
              ? l10n.valueNotSet
              : (profile?.subjectById(id)?.name ?? l10n.subjectNone),
          colorOf: (id) {
            final s = id == null ? null : profile?.subjectById(id);
            return s == null ? null : Color(s.colorValue);
          },
          onPick: (id) => setState(() => _subjectId = id),
        ),
        _ChoiceWrap<int?>(
          label: l10n.suppliesForDay,
          help: l10n.suppliesEveryDayHint,
          options: const [null, 1, 2, 3, 4, 5, 6, 7],
          selected: _weekday,
          labelOf: (v) => v == null ? l10n.suppliesEveryDay : l10n.weekdayShort(v),
          onPick: (v) => setState(() => _weekday = v),
        ),
        if (_error != null) _ErrorText(_error!),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.actionCancel),
                ),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                child: FilledButton(
                  onPressed: _save,
                  child: Text(l10n.actionSave),
                ),
              ),
            ],
          ),
        ),
        if (widget.initial != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.xs),
            child: TextButton(
              onPressed: _delete,
              style: TextButton.styleFrom(
                foregroundColor: context.glass.isDark
                    ? AppleColors.redDark
                    : AppleColors.redLight,
              ),
              child: Text(l10n.actionDelete),
            ),
          ),
      ],
    );
  }
}

/// Giới hạn bề ngang trên iPad.
Widget _constrain(BuildContext context, Widget child) {
  if (MediaQuery.of(context).size.width <= 700) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}

/// Nhãn chọn được, cao tối thiểu 44 nhưng vẫn giãn theo cỡ chữ.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final dot = dotColor;
    return Material(
      color: selected ? t.accent : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: StadiumBorder(
        side: BorderSide(color: selected ? t.accent : t.separator, width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: Insets.minTouch,
            minWidth: Insets.minTouch,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.md,
              vertical: Insets.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (dot != null)
                  Padding(
                    padding: const EdgeInsets.only(right: Insets.sm),
                    child: ColorDot(dot),
                  ),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: selected ? t.onAccent : t.label,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Một nhóm lựa chọn dạng nhãn bấm.
class _ChoiceWrap<T> extends StatelessWidget {
  const _ChoiceWrap({
    required this.label,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onPick,
    this.colorOf,
    this.help,
  });

  final String label;
  final List<T> options;
  final String Function(T) labelOf;
  final T? selected;
  final ValueChanged<T> onPick;
  final Color? Function(T)? colorOf;
  final String? help;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final helpText = help;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final o in options)
                _Chip(
                  label: labelOf(o),
                  selected: o == selected,
                  dotColor: colorOf?.call(o),
                  onTap: () => onPick(o),
                ),
            ],
          ),
          if (helpText != null)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm, left: 2),
              child: Text(
                helpText,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lời nhắc khi biểu mẫu còn thiếu thông tin.
class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final red = t.isDark ? AppleColors.redDark : AppleColors.redLight;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 16, color: red),
          const SizedBox(width: Insets.xs),
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: red),
            ),
          ),
        ],
      ),
    );
  }
}
