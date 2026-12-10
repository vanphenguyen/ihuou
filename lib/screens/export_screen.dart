import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/export_table.dart';
import '../logic/share_codec.dart';
import '../models/date_key.dart';
import '../services/export_pdf.dart';
import '../services/temp_files.dart';
import '../style/glass.dart';
import '../style/themes.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/export_sheet.dart';
import '../widgets/layout.dart';

/// Phạm vi thời khóa biểu đem xuất.
enum _Range { day, week }

/// Xuất thời khóa biểu ra ảnh hoặc PDF để xem và in (BR-12).
///
/// Bản xuất vẽ từ [ScheduleEngine] nên tiết nghỉ, tiết đổi và tiết học bù hiện
/// đúng như trên lịch. Trạng thái ghi bằng chữ, không chỉ bằng màu (BRD 8.7).
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  /// Khóa của vùng vẽ dùng để chụp ảnh. Chụp đúng cái người dùng đang xem.
  final GlobalKey _previewKey = GlobalKey();

  _Range _range = _Range.week;
  bool _includeQr = false;
  bool _busy = false;

  /// Chuỗi chia sẻ, mã hóa một lần. Rỗng khi chưa có tiết nào.
  String _payload = '';

  /// Bề ngang cố định của bản xuất, để ảnh PNG luôn ra cùng một cỡ.
  ///
  /// Chỉ cố định bề NGANG; chiều cao vẫn tự giãn theo cỡ chữ của người dùng.
  static const double _sheetWidth = 640;

  /// Bản một ngày chỉ có một cột nên hẹp lại thành khổ dọc, đỡ thừa bề ngang.
  static const double _daySheetWidth = 380;

  @override
  void initState() {
    super.initState();
    final profile = widget.controller.activeProfile;
    if (profile != null && profile.lessons.isNotEmpty) {
      _payload = ShareCodec.encode(profile);
    }
  }

  /// Mã QR tạm tắt: app chưa có máy quét, người nhận quét bằng camera iPhone
  /// chỉ thấy một chuỗi chữ. Bật lại bằng điều kiện dưới khi đã có phần quét:
  /// `_payload.isNotEmpty && _payload.length <= ShareCodec.qrSafeLimit`.
  bool get _qrUsable => false;

  List<DateKey> get _days {
    final profile = widget.controller.activeProfile;
    final today = DateKey.today();
    if (_range == _Range.day) return [today];
    final start = today.startOfWeek(
      firstWeekday: profile?.settings.firstWeekday ?? DateTime.monday,
    );
    return List.generate(7, (i) => start.addDays(i));
  }

  /// Mở bảng chia sẻ. Trả true chỉ khi người dùng thật sự gửi/lưu file đi
  /// (A-24): bấm hủy thì không báo "đã xuất".
  Future<bool> _shareFile(File file) async {
    final size = MediaQuery.of(context).size;
    final subject = AppLocalizations.of(context).exportTitle;
    try {
      // iPad cần điểm mở cho bảng chia sẻ của iOS.
      final result = await Share.shareXFiles(
        [XFile(file.path)],
        subject: subject,
        sharePositionOrigin: Rect.fromCenter(
          center: Offset(size.width / 2, size.height / 2),
          width: 1,
          height: 1,
        ),
      );
      return result.status == ShareResultStatus.success;
    } finally {
      // Ảnh hoặc PDF thời khóa biểu không được nằm lại trong thư mục tạm sau
      // khi bảng chia sẻ đóng, dù người dùng gửi đi hay bấm hủy (F-19).
      await deleteTempFile(file);
    }
  }

  Future<void> _exportImage() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _busy = true);
    try {
      final previewContext = _previewKey.currentContext;
      if (previewContext == null) throw StateError('no preview');
      // Vùng vẽ bị cuộn ra khỏi màn hình thì không chụp được, nên đưa nó vào
      // khung hình rồi chờ vẽ xong một lượt.
      await Scrollable.ensureVisible(previewContext, duration: Duration.zero);
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;

      final boundary =
          _previewKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) throw StateError('no boundary');
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (bytes == null) throw StateError('no bytes');

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ihuou-tkb-${DateKey.today().iso}.png');
      await file.writeAsBytes(bytes.buffer.asUint8List());
      if (!mounted) return;
      if (await _shareFile(file)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportDone)));
      }
    } catch (_) {
      // Ghi file lỗi thì chỉ báo một câu, không làm app văng (BRD 8.3).
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _header(AppLocalizations l10n, Fmt fmt, List<DateKey> days) =>
      days.length == 1
      ? fmt.weekdayAndDate(days.first)
      : l10n.timetableWeekOf(fmt.dayMonth(days.first), fmt.dayMonth(days.last));

  Future<void> _exportPdf() async {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final profile = widget.controller.activeProfile;
    final engine = widget.controller.engine;
    if (profile == null || engine == null) return;
    final ink = exportInkFor(profile.settings.themeId);

    final days = _days;
    final rows = buildExportRows(l10n, fmt, profile, engine, days);
    final withQr = _includeQr && _qrUsable;
    final dayHeads = [
      for (final day in days)
        exportDayHead(l10n, fmt, day, single: days.length == 1),
    ];

    setState(() => _busy = true);
    try {
      // Phông riêng vì phông mặc định của PDF không có dấu tiếng Việt.
      final base = pw.Font.ttf(
        await rootBundle.load('assets/fonts/Nunito-400.ttf'),
      );
      final bold = pw.Font.ttf(
        await rootBundle.load('assets/fonts/Nunito-700.ttf'),
      );
      // Kiểu khối (Pixel Pop): thêm phông pixel có đủ dấu tiếng Việt và ảnh
      // linh vật của theme cho góc tờ. Không bao giờ dùng ảnh đại diện (BR-21).
      pw.Font? label;
      Uint8List? corner;
      if (ink.block) {
        label = pw.Font.ttf(
          await rootBundle.load('assets/fonts/Tiny5-Regular.ttf'),
        );
        final set = ThemeCatalog.byId(profile.settings.themeId).mascotSet;
        try {
          final data = await rootBundle.load(
            MascotArt.path(set, MascotPose.backpack),
          );
          corner = data.buffer.asUint8List();
        } catch (_) {
          // Thiếu ảnh linh vật thì in không có ảnh, không báo lỗi.
          corner = null;
        }
      }
      final bytes = await buildTimetablePdf(
        base: base,
        bold: bold,
        title: l10n.tabTimetable,
        // Chỉ ghi lớp, không ghi tên học sinh: bản in hay bị dán ở nơi nhiều
        // người thấy.
        subtitle: '${profile.classLabel} · ${_header(l10n, fmt, days)}',
        periodHeader: l10n.lessonPeriod,
        dayHeads: dayHeads,
        rows: rows,
        // Giấy luôn trắng: dùng bảng màu Sáng của theme, dù máy ở chế độ Tối.
        accentArgb: ink.accent.toARGB32(),
        onAccentArgb: ink.onAccent.toARGB32(),
        landscape: days.length > 1,
        qrData: withQr ? _payload : null,
        qrHelp: withQr ? l10n.shareQrHelp : null,
        // Theme cũ: block = false, các tham số dưới đây bị bỏ qua.
        block: ink.block,
        partFillArgb: ink.partFill?.toARGB32(),
        onPartFillArgb: ink.onPartFill?.toARGB32(),
        paperArgb: ink.paper?.toARGB32(),
        labelFont: label,
        cornerImage: corner,
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ihuou-tkb-${DateKey.today().iso}.pdf');
      await file.writeAsBytes(bytes);
      if (!mounted) return;
      if (await _shareFile(file)) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.exportDone)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final profile = widget.controller.activeProfile;
    final engine = widget.controller.engine;

    final Widget body;
    if (profile == null || engine == null) {
      body = EmptyState(
        title: l10n.emptyNoData,
        hint: l10n.timetableEmptyHint,
        icon: Icons.picture_as_pdf_outlined,
      );
    } else {
      final days = _days;
      final rows = buildExportRows(l10n, fmt, profile, engine, days);

      body = ListView(
        padding: const EdgeInsets.all(Insets.screen),
        children: [
          Text(l10n.exportIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: Insets.lg),

          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final range in _Range.values)
                ChoiceChip(
                  label: Text(
                    range == _Range.day
                        ? l10n.exportRangeDay
                        : l10n.exportRangeWeek,
                  ),
                  selected: _range == range,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _range = range),
                ),
            ],
          ),

          if (_qrUsable)
            RowGroup(
              children: [
                AppRow(
                  title: l10n.exportIncludeQr,
                  subtitle: l10n.shareQrHelp,
                  trailing: Switch.adaptive(
                    value: _includeQr,
                    onChanged: (v) => setState(() => _includeQr = v),
                  ),
                  onTap: () => setState(() => _includeQr = !_includeQr),
                ),
              ],
            ),

          const SizedBox(height: Insets.lg),
          SectionHeader(l10n.themePreview),

          // Chụp ảnh đúng vùng này, nên người dùng thấy trước cái sẽ nhận được.
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: RepaintBoundary(
              key: _previewKey,
              // Tờ để in và gửi người khác nên luôn nền sáng, dù máy ở chế độ
              // Tối (màu nhấn bản Tối quá nhạt trên nền trắng).
              child: Theme(
                data: buildAppTheme(
                  ThemeCatalog.byId(profile.settings.themeId),
                  dark: false,
                ),
                child: ExportSheet(
                  width: days.length == 1 ? _daySheetWidth : _sheetWidth,
                  title: l10n.tabTimetable,
                  subtitle:
                      '${profile.classLabel} · ${_header(l10n, fmt, days)}',
                  days: days,
                  rows: rows,
                ),
              ),
            ),
          ),

          const SizedBox(height: Insets.lg),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              FilledButton.icon(
                onPressed: _busy ? null : _exportPdf,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text(l10n.exportPdf),
              ),
              FilledButton.tonalIcon(
                onPressed: _busy ? null : _exportImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(l10n.exportImage),
              ),
            ],
          ),
          const SizedBox(height: Insets.md),
          Text(
            l10n.settingsPrivacyBody,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: t.secondaryLabel),
          ),
          const SizedBox(height: Insets.xl),
        ],
      );
    }

    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.exportTitle)),
      body: GlassBackdrop(child: _constrain(context, body)),
    );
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
