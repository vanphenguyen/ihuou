import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/settings.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Chu kỳ tuần: mọi tuần giống nhau, tuần A/B, hay tuần chẵn/lẻ (BR-15).
///
/// Người dùng chọn thử rồi mới lưu, nên màn hình giữ bản nháp riêng: chọn tuần
/// A/B mà chưa có mốc thì chặn lưu, vì một chu kỳ không mốc sẽ im lặng hiện sai
/// tuần (BRD 7.5).
class WeekCycleScreen extends StatefulWidget {
  const WeekCycleScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<WeekCycleScreen> createState() => _WeekCycleScreenState();
}

class _WeekCycleScreenState extends State<WeekCycleScreen> {
  WeekCycleMode? _mode;
  DateKey? _anchor;

  /// Giá trị lúc mở màn hình, để biết người dùng đã đổi gì chưa (A-22).
  WeekCycleMode? _savedMode;
  DateKey? _savedAnchor;

  /// Lỗi hiện ngay dưới dòng "Mốc tuần A", không dùng SnackBar.
  String? _anchorError;

  AppController get _c => widget.controller;

  bool get _dirty {
    final mode = _mode ?? WeekCycleMode.none;
    final anchor = mode == WeekCycleMode.abWeeks ? _anchor : null;
    final savedAnchor =
        _savedMode == WeekCycleMode.abWeeks ? _savedAnchor : null;
    return mode != _savedMode || anchor != savedAnchor;
  }

  @override
  void initState() {
    super.initState();
    final cycle = _c.activeProfile?.settings.weekCycle;
    _mode = cycle?.mode ?? WeekCycleMode.none;
    _anchor = cycle?.cycleAnchor;
    _savedMode = _mode;
    _savedAnchor = _anchor;
  }

  /// Bấm quay lại khi còn thay đổi chưa lưu thì hỏi trước.
  Future<void> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.unsavedTitle,
      message: l10n.unsavedBody,
      confirmLabel: l10n.actionDiscard,
      cancelLabel: l10n.unsavedKeepEditing,
    );
    if (!ok || !mounted) return;
    setState(() {
      _mode = _savedMode;
      _anchor = _savedAnchor;
    });
    Navigator.of(context).pop();
  }

  Future<void> _pickAnchor() async {
    final today = DateKey.today();
    final initial = _anchor ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.toDateTime(),
      // Mốc có thể nằm ở năm học trước, nên cho chọn rộng vài năm.
      firstDate: DateTime(today.year - 3),
      lastDate: DateTime(today.year + 3, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _anchor = DateKey.fromDateTime(picked);
      _anchorError = null;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final mode = _mode ?? WeekCycleMode.none;
    if (mode == WeekCycleMode.abWeeks && _anchor == null) {
      setState(() => _anchorError = l10n.weekCycleNeedsAnchor);
      return;
    }
    // Đánh dấu đã lưu trước khi đóng, để PopScope không hỏi lại.
    setState(() {
      _savedMode = mode;
      _savedAnchor = _anchor;
    });
    await _c.setWeekCycle(
      WeekCycle(
        mode: mode,
        // Chỉ chế độ tuần A/B dùng mốc; chế độ khác giữ mốc cũng vô nghĩa.
        cycleAnchor: mode == WeekCycleMode.abWeeks ? _anchor : null,
      ),
    );
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: _scaffold(context, l10n),
    );
  }

  Widget _scaffold(BuildContext context, AppLocalizations l10n) {
    return Scaffold(
      appBar: ContentAppBar(
        title: Text(l10n.weekCycleTitle),
        actions: [
          TextButton(onPressed: _save, child: Text(l10n.actionSave)),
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
              icon: Icons.repeat_outlined,
            );
          }

          final mode = _mode ?? WeekCycleMode.none;
          // Xem trước theo bản nháp, để người dùng thấy ngay tuần này ra A hay
          // B trước khi lưu.
          final draft = WeekCycle(
            mode: mode,
            cycleAnchor: mode == WeekCycleMode.abWeeks ? _anchor : null,
          );
          final pattern = draft.patternOn(
            DateKey.today(),
            firstWeekday: profile.settings.firstWeekday,
          );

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
                  l10n.weekCycleHelp,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: t.secondaryLabel),
                ),
              ),

              RowGroup(
                children: [
                  for (final m in WeekCycleMode.values)
                    AppRow(
                      title: l10n.weekCycleMode(m),
                      trailing: m == mode
                          ? Icon(Icons.check, color: t.accent)
                          : null,
                      onTap: () => setState(() {
                        _mode = m;
                        _anchorError = null;
                      }),
                    ),
                ],
              ),

              // Mốc tuần A chỉ có nghĩa với chế độ tuần A/B.
              if (mode == WeekCycleMode.abWeeks) ...[
                const SizedBox(height: Insets.lg),
                SectionHeader(l10n.weekCycleAnchor),
                RowGroup(
                  children: [
                    AppRow(
                      title: l10n.weekCycleAnchor,
                      subtitle: _anchor == null
                          ? l10n.weekCycleNeedsAnchor
                          : fmt.fullDate(_anchor!),
                      leading: const Icon(Icons.event_outlined),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickAnchor,
                    ),
                  ],
                ),
                if (_anchorError != null) FieldError(_anchorError!),
                Padding(
                  padding: const EdgeInsets.only(
                    left: Insets.xs,
                    right: Insets.xs,
                    top: Insets.sm,
                  ),
                  child: Text(
                    l10n.weekCycleAnchorHelp,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
                  ),
                ),
              ],

              if (pattern != WeekPattern.every) ...[
                const SizedBox(height: Insets.lg),
                RowGroup(
                  children: [
                    AppRow(
                      title: pattern == WeekPattern.weekA
                          ? l10n.weekCycleNowA
                          : l10n.weekCycleNowB,
                      leading: Icon(Icons.today_outlined, color: t.accent),
                    ),
                  ],
                ),
              ],

              // Chỉ một nút Lưu, ở góc trên (A-22).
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
}
