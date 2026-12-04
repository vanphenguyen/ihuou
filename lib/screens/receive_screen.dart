import 'package:file_selector/file_selector.dart' show openFile;
import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/share_codec.dart';
import '../models/enums.dart';
import '../models/lesson.dart';
import '../services/store.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';

/// Nhận thời khóa biểu từ chuỗi mã hoặc từ file (BR-09).
///
/// Luồng cố định: đọc → xem trước → chọn hồ sơ và cách nhập → xác nhận → ghi.
/// Không bao giờ ghi dữ liệu trước khi người dùng bấm xác nhận
/// (BRD quy tắc 7.6).
class ReceiveScreen extends StatefulWidget {
  const ReceiveScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ReceiveScreen> createState() => _ReceiveScreenState();
}

class _ReceiveScreenState extends State<ReceiveScreen> {
  final TextEditingController _code = TextEditingController();

  /// Dữ liệu đã đọc được, chưa ghi vào đâu.
  SharedTimetable? _preview;

  /// Lỗi đọc, để hiện câu đã dịch. Null nghĩa là chưa có lỗi.
  String? _error;

  String? _targetProfileId;
  ImportMode _mode = ImportMode.merge;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _targetProfileId = widget.controller.activeProfile?.id;
    // Nút "Xem trước" bật/tắt theo ô nhập, nên phải vẽ lại khi người dùng dán.
    _code.addListener(_onCodeChanged);
  }

  void _onCodeChanged() => setState(() {});

  @override
  void dispose() {
    _code.removeListener(_onCodeChanged);
    _code.dispose();
    super.dispose();
  }

  void _decode(String raw) {
    final l10n = AppLocalizations.of(context);
    final shared = ShareCodec.decode(raw);
    setState(() {
      _preview = shared;
      // Codec đã kiểm tổng kiểm, nên null gộp cả trường hợp chép thiếu. Riêng mã
      // của bản iHuou MỚI HƠN (IHUOU2:...) thì không phải chép thiếu: người nhận
      // cần cập nhật app (F-29, BR-11).
      if (shared != null) {
        _error = null;
      } else if (ShareCodec.isFromNewerVersion(raw)) {
        _error = l10n.receiveErrorTooNew;
      } else {
        _error = l10n.receiveErrorNotReadable;
      }
    });
  }

  Future<void> _pickFile() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final picked = await openFile();
      if (picked == null) return;
      // Kiểm kích thước TRƯỚC khi đọc (xem AppStore.maxShareBytes).
      if (await picked.length() > AppStore.maxShareBytes) {
        if (!mounted) return;
        setState(() {
          _preview = null;
          _error = l10n.noticeImportTooBig;
        });
        return;
      }
      final raw = await picked.readAsString();
      if (!mounted) return;
      _code.text = raw.trim();
      _decode(raw);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _preview = null;
        _error = l10n.receiveErrorNotReadable;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    final shared = _preview;
    final profileId = _targetProfileId;
    if (shared == null || profileId == null) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // Thay toàn bộ lịch là mất dữ liệu đang có, nên phải hỏi lại
    // (BRD quy tắc 7.11).
    if (_mode == ImportMode.replace) {
      final ok = await confirmAction(
        context,
        title: l10n.receiveModeReplace,
        message: l10n.receiveModeReplaceHelp,
        confirmLabel: l10n.receiveConfirm,
        cancelLabel: l10n.actionCancel,
      );
      if (!ok) return;
    }

    setState(() => _busy = true);
    try {
      await widget.controller.importIntoProfile(
        profileId,
        (p) => shared.applyTo(p, _mode),
      );
      if (!mounted) return;
      setState(() {
        _preview = null;
        _error = null;
        _code.clear();
      });
      messenger.showSnackBar(SnackBar(content: Text(l10n.receiveDone)));
    } catch (_) {
      // Lưu lỗi thì nói rõ, không báo "đã xong" (A-24).
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.errorSomethingWrong)),
      );
    } finally {
      // Dù thành công hay lỗi, nút không được kẹt ở trạng thái đang xử lý.
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final shared = _preview;
    final profiles = widget.controller.profiles;

    final body = ListView(
      padding: const EdgeInsets.all(Insets.screen),
      children: [
        Text(l10n.receiveIntro, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: Insets.lg),

        AppField(
          controller: _code,
          label: l10n.receivePasteCode,
          hint: ShareCodec.prefix,
          maxLines: 4,
          textCapitalization: TextCapitalization.none,
        ),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            FilledButton.icon(
              onPressed: _busy || _code.text.trim().isEmpty
                  ? null
                  : () => _decode(_code.text),
              // Lúc chưa có mã: chữ phụ của theme trên nền thẻ, vẫn đọc được,
              // không trông như nút hỏng (L-18).
              style: FilledButton.styleFrom(
                disabledBackgroundColor: t.card,
                disabledForegroundColor: t.secondaryLabel,
                side: BorderSide(color: t.separator),
              ),
              icon: const Icon(Icons.search_outlined),
              label: Text(l10n.receivePreviewTitle),
            ),
            FilledButton.tonalIcon(
              onPressed: _busy ? null : _pickFile,
              icon: const Icon(Icons.folder_open_outlined),
              label: Text(l10n.receivePickFile),
            ),
          ],
        ),

        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.lg),
            child: AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: Insets.md),
                    child: Icon(
                      Icons.error_outline,
                      color: t.danger,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _error!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (shared != null) ...[
          const SizedBox(height: Insets.xl),
          SectionHeader(l10n.receivePreviewTitle),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    StatusPill(
                      l10n.receivePreviewLessons(shared.lessons.length),
                      color: t.accent,
                      icon: Icons.grid_view_outlined,
                    ),
                    StatusPill(
                      l10n.receivePreviewSubjects(shared.subjects.length),
                      color: t.accent,
                      icon: Icons.palette_outlined,
                    ),
                    // Người nhận phải biết mình sắp nhập tên giáo viên (BR-23).
                    if (shared.hasTeachers)
                      StatusPill(
                        l10n.receivePreviewTeachers,
                        color: t.accent,
                        icon: Icons.person_outline,
                      ),
                  ],
                ),
                const SizedBox(height: Insets.md),
                ..._summary(context, l10n, shared),
              ],
            ),
          ),

          const SizedBox(height: Insets.lg),
          SectionHeader(l10n.receiveIntoProfile),
          RadioGroup<String>(
            groupValue: _targetProfileId,
            onChanged: (v) => setState(() => _targetProfileId = v),
            child: RowGroup(
              children: [
                for (final p in profiles)
                  AppRow(
                    title: p.displayName,
                    subtitle: l10n.gradeLabel(p.grade),
                    leading: Radio<String>(value: p.id),
                    onTap: () => setState(() => _targetProfileId = p.id),
                  ),
              ],
            ),
          ),

          const SizedBox(height: Insets.lg),
          SectionHeader(l10n.receiveMode),
          RadioGroup<ImportMode>(
            groupValue: _mode,
            onChanged: (v) => setState(() => _mode = v ?? _mode),
            child: RowGroup(
              children: [
                for (final mode in ImportMode.values)
                  AppRow(
                    title: l10n.importMode(mode),
                    subtitle: mode == ImportMode.merge
                        ? l10n.receiveModeMergeHelp
                        : l10n.receiveModeReplaceHelp,
                    leading: Radio<ImportMode>(value: mode),
                    onTap: () => setState(() => _mode = mode),
                  ),
              ],
            ),
          ),

          const SizedBox(height: Insets.lg),
          FilledButton.icon(
            onPressed: _busy || _targetProfileId == null ? null : _confirm,
            icon: const Icon(Icons.download_outlined),
            label: Text(l10n.receiveConfirm),
          ),
        ],
        const SizedBox(height: Insets.xl),
      ],
    );

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.receiveTitle)),
      body: GlassBackdrop(child: _constrain(context, body)),
    );
  }

  /// Danh sách tiết nhận được, gom theo thứ để người dùng đọc được bằng mắt.
  List<Widget> _summary(
    BuildContext context,
    AppLocalizations l10n,
    SharedTimetable shared,
  ) {
    final t = context.glass;
    final byDay = <int, List<Lesson>>{};
    for (final lesson in shared.lessons) {
      byDay.putIfAbsent(lesson.weekday, () => []).add(lesson);
    }
    final days = byDay.keys.toList()..sort();

    String nameOf(String subjectId) {
      for (final s in shared.subjects) {
        if (s.id == subjectId) return s.name;
      }
      return '';
    }

    return [
      for (final day in days)
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.weekday(day),
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  (byDay[day]!
                        ..sort((a, b) {
                          final part = a.dayPart.index.compareTo(
                            b.dayPart.index,
                          );
                          if (part != 0) return part;
                          return a.periodIndex.compareTo(b.periodIndex);
                        }))
                      .map(
                        (x) =>
                            '${l10n.periodShort(x.periodIndex)} '
                            '${nameOf(x.subjectId)}',
                      )
                      .join(' · '),
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
                ),
              ),
            ],
          ),
        ),
    ];
  }
}

/// iPad: giữ nội dung trong khoảng 700pt và căn giữa cho dễ đọc.
Widget _constrain(BuildContext context, Widget child) {
  if (MediaQuery.of(context).size.width <= 700) return child;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );
}
