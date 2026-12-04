import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/bell_calc.dart';
import '../logic/bell_timeline.dart';
import '../models/bell_schedule.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/bell_preview.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Sửa một khung giờ (BR-25, mục 25.5).
///
/// Mọi thay đổi nằm trong bản nháp; chỉ khi bấm Lưu mới ghi vào hồ sơ. Bản xem
/// trước tính lại ngay sau mỗi thay đổi. Khung giờ chưa hợp lệ thì hiện từng lỗi
/// bằng chữ và KHÔNG cho lưu: ứng dụng không tự sửa số liệu của người dùng.
class BellEditScreen extends StatefulWidget {
  const BellEditScreen({
    super.key,
    required this.controller,
    required this.scheduleId,
    this.initial,
    this.makeActiveOnSave = false,
  });

  final AppController controller;
  final String scheduleId;

  /// Bản nháp ban đầu khi khung giờ chưa nằm trong hồ sơ, ví dụ bản sao của
  /// một mẫu ở nút "Tùy chỉnh" (F25-09). Chỉ ghi vào hồ sơ khi bấm Lưu.
  final BellSchedule? initial;

  /// Lưu xong thì cho khung giờ này thành khung giờ đang dùng.
  final bool makeActiveOnSave;

  @override
  State<BellEditScreen> createState() => _BellEditScreenState();
}

class _BellEditScreenState extends State<BellEditScreen> {
  late BellSchedule _draft;
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    final found = widget.controller.activeProfile?.bell.scheduleById(
      widget.scheduleId,
    );
    _draft =
        found ??
        widget.initial ??
        BellSchedule(id: widget.scheduleId, name: '', sessions: const []);
    _name = TextEditingController(text: _draft.name);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  BellTimeline get _timeline => BellCalc.timeline(_draft);

  /// Thay một buổi trong bản nháp, giữ thứ tự sáng, chiều, tối.
  void _setSession(BellSession session) {
    final list = [
      for (final s in _draft.sessions)
        if (s.part != session.part) s,
      session,
    ]..sort((a, b) => a.part.index.compareTo(b.part.index));
    setState(() => _draft = _draft.copyWith(sessions: list));
  }

  void _removeSession(DayPart part) => setState(() {
    _draft = _draft.copyWith(
      sessions: [
        for (final s in _draft.sessions)
          if (s.part != part) s,
      ],
    );
  });

  /// Thêm một buổi mới với một tiết, bắt đầu sau buổi trước (hoặc 7:00).
  void _addSession(DayPart part) {
    final timeline = _timeline;
    final last = timeline.dayEnd;
    final start = switch (part) {
      DayPart.morning => const MinuteOfDay(7 * 60),
      DayPart.afternoon => const MinuteOfDay(13 * 60 + 30),
      DayPart.evening => const MinuteOfDay(18 * 60),
    };
    final from = last != null && last.minutes < start.minutes ? start : start;
    _setSession(
      BellSession(
        part: part,
        start: from,
        periods: const [BellPeriod(minutes: 45)],
      ),
    );
  }

  Future<MinuteOfDay?> _askTime(MinuteOfDay initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
      helpText: AppLocalizations.of(context).bellSetFirstStart,
    );
    if (picked == null) return null;
    return MinuteOfDay.of(picked.hour, picked.minute);
  }

  Future<void> _editStart(BellSession session) async {
    final time = await _askTime(session.start);
    if (time == null) return;
    _setSession(session.copyWith(start: time));
  }

  /// Hỏi số phút truy bài của buổi. Truy bài nằm ngay trước tiết 1, nên đổi số
  /// phút không làm dịch giờ của tiết nào. Số không đọc được hoặc ngoài
  /// 0..120 thì báo lỗi ngay dưới ô và giữ hộp mở, không đoán (F25-11).
  Future<void> _editPrep(BellSession session) async {
    final l10n = AppLocalizations.of(context);
    final field = TextEditingController(text: '${session.prepMinutes}');
    String? error;
    final value = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(l10n.bellPrepTitle),
          content: TextField(
            controller: field,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: l10n.bellPrepField,
              errorText: error,
              errorMaxLines: 3,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.actionCancel),
            ),
            TextButton(
              onPressed: () {
                final n = _parseIn(field.text, 0, BellSession.maxPrepMinutes);
                if (n == null) {
                  setLocal(
                    () => error = l10n.bellNumberRange(
                      0,
                      BellSession.maxPrepMinutes,
                    ),
                  );
                  return;
                }
                Navigator.of(ctx).pop(n);
              },
              child: Text(l10n.actionConfirm),
            ),
          ],
        ),
      ),
    );
    field.dispose();
    if (value == null) return;
    _setSession(session.copyWith(prepMinutes: value));
  }

  /// Số phút dài nhất của một tiết hay một khoảng nghỉ: cùng hằng số với lúc
  /// đọc dữ liệu (`BellPeriod.fromJson`, F25-06).
  static const int _maxMinutes = BellPeriod.maxMinutes;

  /// Đọc một số nguyên trong khoảng [min]..[max]. Sai thì trả null để báo lỗi,
  /// không đoán và không kẹp (F25-11).
  static int? _parseIn(String raw, int min, int max) {
    final n = int.tryParse(raw.trim());
    if (n == null || n < min || n > max) return null;
    return n;
  }

  /// Hỏi thời lượng, khoảng nghỉ sau tiết, loại nghỉ và giờ bắt đầu của một
  /// tiết (BR-25, 25.5). Giờ bắt đầu mặc định tự tính theo tiết trước
  /// ([autoStart]); sửa tay thì các tiết sau không sửa tay tự dịch theo
  /// (F25-02). Số sai thì báo ngay dưới ô và giữ hộp mở (F25-11).
  Future<BellPeriod?> _askPeriod(
    BellPeriod p, {
    required bool isLast,
    required MinuteOfDay autoStart,
  }) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final length = TextEditingController(text: '${p.minutes}');
    final gap = TextEditingController(text: '${p.gapAfter}');
    var recess = p.recess;
    var startAt = p.startAt;
    String? lengthError;
    String? gapError;
    return showDialog<BellPeriod>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) {
          void submit() {
            final n = _parseIn(length.text, 1, _maxMinutes);
            final g = isLast ? 0 : _parseIn(gap.text, 0, _maxMinutes);
            setLocal(() {
              lengthError = n == null
                  ? l10n.bellNumberRange(1, _maxMinutes)
                  : null;
              gapError = g == null ? l10n.bellNumberRange(0, _maxMinutes) : null;
            });
            if (n == null || g == null) return;
            Navigator.of(ctx).pop(
              BellPeriod(
                minutes: n,
                gapAfter: g,
                recess: !isLast && recess,
                startAt: startAt,
              ),
            );
          }

          return AlertDialog(
            title: Text(l10n.bellEdit),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.bellPeriodStart),
                    subtitle: Text(
                      startAt == null
                          ? l10n.bellPeriodStartAuto(fmt.time(autoStart))
                          : l10n.bellPeriodStartManual(fmt.time(startAt!)),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      final picked = await _askTime(startAt ?? autoStart);
                      if (picked != null) setLocal(() => startAt = picked);
                    },
                  ),
                  if (startAt != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: () => setLocal(() => startAt = null),
                        child: Text(l10n.bellPeriodStartReset),
                      ),
                    ),
                  const SizedBox(height: Insets.sm),
                  TextField(
                    controller: length,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: l10n.bellPeriodLength,
                      errorText: lengthError,
                      errorMaxLines: 3,
                    ),
                  ),
                  if (!isLast) ...[
                    const SizedBox(height: Insets.md),
                    TextField(
                      controller: gap,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.bellGapAfter,
                        errorText: gapError,
                        errorMaxLines: 3,
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.bellGapKindRecess),
                      value: recess,
                      onChanged: (v) => setLocal(() => recess = v),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n.actionCancel),
              ),
              TextButton(
                onPressed: submit,
                child: Text(l10n.actionConfirm),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Giờ bắt đầu tự tính của tiết [i] (như khi không sửa tay giờ của nó).
  MinuteOfDay _autoStartOf(BellSession session, int i) {
    final list = [...session.periods]
      ..[i] = session.periods[i].copyWith(clearStartAt: true);
    final probe = _draft.copyWith(
      sessions: [
        for (final s in _draft.sessions)
          s.part == session.part ? s.copyWith(periods: list) : s,
      ],
    );
    final slots = BellCalc.timeline(probe).slotsOf(session.part);
    return i < slots.length ? slots[i].start : session.start;
  }

  Future<void> _editPeriod(BellSession session, int i) async {
    final next = await _askPeriod(
      session.periods[i],
      isLast: i == session.periods.length - 1,
      autoStart: _autoStartOf(session, i),
    );
    if (next == null) return;
    final list = [...session.periods]..[i] = next;
    _setSession(session.copyWith(periods: list));
  }

  void _addPeriod(BellSession session) {
    // Nút đã tắt khi đủ số tiết; chặn thêm một lần nữa ở đây cho chắc.
    if (session.periods.length >= BellSession.maxPeriods) return;
    final list = [...session.periods];
    // Tiết cuối cũ giờ có tiết sau: cho nó nghỉ 5 phút nếu chưa có.
    if (list.isNotEmpty && list.last.gapAfter == 0) {
      list[list.length - 1] = list.last.copyWith(gapAfter: 5);
    }
    list.add(const BellPeriod(minutes: 45));
    _setSession(session.copyWith(periods: list));
  }

  void _removePeriod(BellSession session, int i) {
    if (session.periods.length <= 1) {
      _removeSession(session.part);
      return;
    }
    final list = [...session.periods]..removeAt(i);
    _setSession(session.copyWith(periods: list));
  }

  /// Câu báo lỗi bằng chữ cho từng loại lỗi của khung giờ.
  String _issueText(AppLocalizations l10n, BellIssue issue) {
    final part = issue.part == null ? '' : l10n.dayPart(issue.part!);
    return switch (issue.kind) {
      BellIssueKind.overlap => l10n.bellIssueOverlap(part, issue.index),
      BellIssueKind.outOfDay => l10n.bellIssueOutOfDay(part, issue.index),
      BellIssueKind.invalidLength => l10n.bellIssueInvalidLength(
        part,
        issue.index,
      ),
      BellIssueKind.sessionOverlap => l10n.bellIssueSessionOverlap(part),
      BellIssueKind.empty => l10n.bellIssueEmpty,
      BellIssueKind.prepOutOfDay => l10n.bellIssuePrepOutOfDay(part),
    };
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final draft = _draft.copyWith(name: name.isEmpty ? _draft.name : name);
    // Chưa hợp lệ thì không lưu; các lỗi đang hiện sẵn trên màn hình.
    if (!BellCalc.timeline(draft).isValid) return;
    // Tiết học đang có giờ mà sau khi lưu sẽ mất giờ (bớt tiết, bỏ buổi) thì
    // hỏi trước: các tiết đó biến khỏi Trang chủ và nhắc nhở (F25-05).
    final c = widget.controller;
    final lost = c.lessonsLosingTime(
      c.bellAfterSave(draft, makeActive: widget.makeActiveOnSave),
    );
    if (lost > 0) {
      final l10n = AppLocalizations.of(context);
      final ok = await confirmAction(
        context,
        title: l10n.bellChangeTitle,
        message: l10n.bellChangeLoseTime(lost),
        confirmLabel: l10n.actionSave,
        cancelLabel: l10n.actionCancel,
        destructive: false,
      );
      if (!ok || !mounted) return;
    }
    final navigator = Navigator.of(context);
    await c.saveBellSchedule(draft, makeActive: widget.makeActiveOnSave);
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final timeline = _timeline;
    final missing = [
      for (final p in DayPart.values)
        if (_draft.session(p) == null) p,
    ];

    final body = ListView(
      padding: const EdgeInsets.all(Insets.screen),
      children: [
        AppField(controller: _name, label: l10n.bellName),
        const SizedBox(height: Insets.lg),
        for (final session in _draft.sessions) ...[
          ..._sessionSection(context, l10n, session),
          const SizedBox(height: Insets.lg),
        ],
        if (missing.isNotEmpty)
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final part in missing)
                OutlinedButton.icon(
                  onPressed: () => _addSession(part),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.bellAddSession(l10n.dayPart(part))),
                ),
            ],
          ),
        const SizedBox(height: Insets.lg),
        // Lỗi hiện bằng chữ, từng dòng, ngay trên bản xem trước (BR-25, 25.5).
        if (!timeline.isValid) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.error_outline, color: t.danger),
                    const SizedBox(width: Insets.sm),
                    Expanded(
                      child: Text(
                        l10n.bellIssuesTitle,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: t.danger,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Insets.xs),
                for (final issue in timeline.issues)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.xs),
                    child: Text(_issueText(l10n, issue)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Insets.lg),
        ],
        SectionHeader(l10n.bellPreview),
        RowGroup(
          children: [
            BellPreview(timeline: timeline),
            const SizedBox(height: Insets.md),
          ],
        ),
        const SizedBox(height: Insets.lg),
        FilledButton(
          // Chưa hợp lệ thì nút bị tắt: không bao giờ lưu khung giờ sai.
          onPressed: timeline.isValid ? _save : null,
          child: Text(l10n.actionSave),
        ),
        const SizedBox(height: Insets.xl),
      ],
    );

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.bellEdit)),
      body: GlassBackdrop(child: body),
    );
  }

  /// Một buổi: tiêu đề, giờ vào học, từng tiết (bấm để sửa) và nút thêm tiết.
  List<Widget> _sessionSection(
    BuildContext context,
    AppLocalizations l10n,
    BellSession session,
  ) {
    final t = context.glass;
    final fmt = Fmt.of(context);
    final slots = _timeline.slotsOf(session.part);
    return [
      SectionHeader(
        l10n.dayPart(session.part),
        trailing: TextButton(
          onPressed: () => _removeSession(session.part),
          child: Text(l10n.bellRemoveSession),
        ),
      ),
      RowGroup(
        children: [
          AppRow(
            title: l10n.bellStart,
            subtitle: fmt.time(session.start),
            leading: Icon(Icons.schedule_outlined, color: t.accent),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editStart(session),
          ),
          AppRow(
            title: l10n.bellPrepTitle,
            subtitle: session.prepMinutes > 0
                ? l10n.bellPrepRange(
                    fmt.time(
                      MinuteOfDay(
                        session.prepStartMin.clamp(0, 24 * 60 - 1),
                      ),
                    ),
                    fmt.time(session.start),
                  )
                : l10n.bellPrepNone,
            leading: Icon(Icons.event_note_outlined, color: t.accent),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _editPrep(session),
          ),
          for (var i = 0; i < session.periods.length; i++)
            AppRow(
              title: l10n.periodLabel(i + 1),
              subtitle: i < slots.length
                  ? [
                      '${fmt.time(slots[i].start)} - ${fmt.time(slots[i].end)}',
                      l10n.bellMinutes(session.periods[i].minutes),
                      if (i < session.periods.length - 1 &&
                          session.periods[i].gapAfter > 0)
                        session.periods[i].recess
                            ? l10n.bellRecessMinutes(session.periods[i].gapAfter)
                            : l10n.bellTransition(session.periods[i].gapAfter),
                    ].join(' · ')
                  : null,
              onTap: () => _editPeriod(session, i),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                tooltip: l10n.bellRemovePeriod,
                color: t.danger,
                onPressed: () => _removePeriod(session, i),
              ),
            ),
          // Đủ số tiết tối đa thì tắt nút và nói lý do bằng chữ (F25-06): lưu
          // quá giới hạn thì lần mở app sau sẽ bỏ cả khung giờ.
          if (session.periods.length >= BellSession.maxPeriods)
            AppRow(
              title: l10n.bellAddPeriod,
              subtitle: l10n.bellMaxPeriods(BellSession.maxPeriods),
              leading: Icon(Icons.add, color: t.tertiaryLabel),
            )
          else
            AppRow(
              title: l10n.bellAddPeriod,
              leading: Icon(Icons.add, color: t.accent),
              onTap: () => _addPeriod(session),
            ),
        ],
      ),
    ];
  }
}
