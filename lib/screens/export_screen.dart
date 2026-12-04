import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/day_schedule.dart';
import '../logic/share_codec.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../services/temp_files.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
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

  Future<void> _exportPdf() async {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final profile = widget.controller.activeProfile;
    final engine = widget.controller.engine;
    if (profile == null || engine == null) return;

    final days = _days;
    final rows = _buildRows(l10n, fmt, profile, engine, days);
    final withQr = _includeQr && _qrUsable;

    setState(() => _busy = true);
    try {
      // Phông riêng vì phông mặc định của PDF không có dấu tiếng Việt.
      final base = pw.Font.ttf(
        await rootBundle.load('assets/fonts/Nunito-400.ttf'),
      );
      final bold = pw.Font.ttf(
        await rootBundle.load('assets/fonts/Nunito-700.ttf'),
      );

      final doc = pw.Document(
        theme: pw.ThemeData.withFont(base: base, bold: bold),
      );
      final header = days.length == 1
          ? fmt.weekdayAndDate(days.first)
          : l10n.timetableWeekOf(
              fmt.dayMonth(days.first),
              fmt.dayMonth(days.last),
            );

      doc.addPage(
        pw.Page(
          pageFormat: days.length == 1
              ? PdfPageFormat.a4
              : PdfPageFormat.a4.landscape,
          margin: const pw.EdgeInsets.all(24),
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                l10n.tabTimetable,
                style: pw.TextStyle(fontSize: 20, font: bold),
              ),
              pw.SizedBox(height: 4),
              // Chỉ ghi lớp, không ghi tên học sinh: bản in hay bị dán ở nơi
              // nhiều người thấy.
              pw.Text(
                '${profile.classLabel} · $header',
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 12),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
                columnWidths: {
                  0: const pw.IntrinsicColumnWidth(),
                  for (var i = 1; i <= days.length; i++)
                    i: const pw.FlexColumnWidth(),
                },
                children: [
                  pw.TableRow(
                    repeat: true,
                    decoration: const pw.BoxDecoration(
                      color: PdfColors.grey200,
                    ),
                    children: [
                      _pdfCell(l10n.lessonPeriod, font: bold),
                      for (final day in days)
                        _pdfCell(
                          days.length == 1
                              ? fmt.weekdayAndDate(day)
                              : '${l10n.weekdayShort(day.weekday)}\n'
                                    '${fmt.dayMonth(day)}',
                          font: bold,
                        ),
                    ],
                  ),
                  for (final row in rows)
                    pw.TableRow(
                      decoration: row.isPartHeader
                          ? const pw.BoxDecoration(color: PdfColors.grey100)
                          : null,
                      children: [
                        _pdfCell(row.label, font: row.isPartHeader ? bold : null),
                        for (final cell in row.cells) _pdfCell(cell.asText),
                      ],
                    ),
                ],
              ),
              if (withQr) ...[
                pw.SizedBox(height: 16),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: _payload,
                      drawText: false,
                      width: 96,
                      height: 96,
                    ),
                    pw.SizedBox(width: 12),
                    pw.Expanded(
                      child: pw.Text(
                        l10n.shareQrHelp,
                        style: const pw.TextStyle(fontSize: 9),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/ihuou-tkb-${DateKey.today().iso}.pdf');
      await file.writeAsBytes(await doc.save());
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

  pw.Widget _pdfCell(String text, {pw.Font? font}) => pw.Padding(
    padding: const pw.EdgeInsets.all(4),
    child: pw.Text(text, style: pw.TextStyle(fontSize: 9, font: font)),
  );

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
      final rows = _buildRows(l10n, fmt, profile, engine, days);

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
                  trailing: Switch(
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
              child: _Sheet(
                width: _sheetWidth,
                title: l10n.tabTimetable,
                subtitle: [
                  profile.classLabel,
                  days.length == 1
                      ? fmt.weekdayAndDate(days.first)
                      : l10n.timetableWeekOf(
                          fmt.dayMonth(days.first),
                          fmt.dayMonth(days.last),
                        ),
                ].join(' · '),
                days: days,
                rows: rows,
                qrData: _includeQr && _qrUsable ? _payload : null,
                qrHelp: l10n.shareQrHelp,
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
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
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

/// Một dòng của bảng xuất: hoặc tiêu đề buổi, hoặc một tiết.
class _ExportRow {
  const _ExportRow({
    required this.label,
    required this.cells,
    this.isPartHeader = false,
  });

  final String label;
  final List<_ExportCell> cells;
  final bool isPartHeader;
}

/// Một ô của bảng xuất.
class _ExportCell {
  const _ExportCell({
    this.subject = '',
    this.marker,
    this.cancelled = false,
    this.time,
  });

  final String subject;

  /// Nhãn trạng thái đã dịch: nghỉ, đã đổi, học bù.
  final String? marker;

  final bool cancelled;

  /// Giờ của tiết vào riêng ngày này. Chỉ có khi các ngày trong bảng khác giờ
  /// nhau (khung giờ theo thứ, theo mùa); cùng giờ thì giờ nằm ở cột đầu.
  final String? time;

  /// Chữ cho bản PDF: trạng thái ghi thành chữ chứ không dựa vào màu.
  String get asText {
    final lines = <String>[
      if (subject.isNotEmpty) subject,
      if (marker != null) '($marker)',
      if (time != null && subject.isNotEmpty) time!,
    ];
    return lines.join('\n');
  }
}

/// Dựng dữ liệu bảng dùng chung cho bản xem trước, bản PNG và bản PDF.
List<_ExportRow> _buildRows(
  AppLocalizations l10n,
  Fmt fmt,
  StudentProfile profile,
  ScheduleEngine engine,
  List<DateKey> days,
) {
  final resolved = [for (final day in days) engine.resolve(day)];
  final rows = <_ExportRow>[];

  for (final part in DayPart.values) {
    // Buổi tối chỉ hiện khi hồ sơ bật, để bảng không có dòng trống vô ích.
    if (part == DayPart.evening && !profile.settings.showEveningPart) continue;

    // Số tiết lấy từ MỌI khung giờ của hồ sơ và mọi tiết thật của các ngày được
    // xuất, không chỉ khung giờ đang dùng: thứ có khung giờ riêng nhiều tiết
    // hơn vẫn đủ tiết trong file (F25-01).
    final indices = <int>{
      ...profile.periodIndicesAnyDay(part),
      for (final d in resolved)
        for (final l in d.lessons)
          if (l.dayPart == part) l.periodIndex,
    }.toList()..sort();

    final partRows = <_ExportRow>[];
    for (final index in indices) {
      // Giờ của tiết này vào TỪNG ngày, theo khung giờ có hiệu lực ngày đó.
      final times = <String?>[
        for (final d in resolved)
          () {
            final slot = engine.slotFor(d.date, part, index);
            return slot == null ? null : fmt.timeRange(slot.start, slot.end);
          }(),
      ];
      final known = {for (final x in times) ?x};
      final hasLesson = resolved.any(
        (d) => d.lessons.any((l) => l.dayPart == part && l.periodIndex == index),
      );
      if (known.isEmpty && !hasLesson) continue;
      // Mọi ngày cùng giờ thì ghi giờ ở cột đầu như trước. Giờ khác nhau giữa
      // các ngày thì ghi giờ trong từng ô, để không ngày nào mang giờ sai.
      final uniform = known.length <= 1;

      final cells = <_ExportCell>[];
      for (var i = 0; i < resolved.length; i++) {
        final day = resolved[i];
        final time = uniform ? null : times[i];
        ResolvedLesson? found;
        for (final lesson in day.lessons) {
          if (lesson.dayPart == part && lesson.periodIndex == index) {
            found = lesson;
            break;
          }
        }
        if (found == null) {
          cells.add(_ExportCell(time: time));
          continue;
        }
        final marker = switch (found.status) {
          LessonStatus.cancelled => l10n.lessonStatusCancelled,
          LessonStatus.changed => l10n.lessonStatusChanged,
          LessonStatus.makeup => l10n.lessonStatusMakeup,
          LessonStatus.normal => null,
        };
        final subject = found.subject ?? found.originalSubject;
        cells.add(
          _ExportCell(
            subject: subject?.compactLabel ?? '',
            marker: marker,
            cancelled: found.isCancelled,
            time: time,
          ),
        );
      }
      partRows.add(
        _ExportRow(
          label: uniform && known.isNotEmpty
              ? '${l10n.periodShort(index)}\n${known.first}'
              : l10n.periodShort(index),
          cells: cells,
        ),
      );
    }
    if (partRows.isEmpty) continue;

    rows.add(
      _ExportRow(
        label: l10n.dayPart(part),
        cells: [for (var i = 0; i < days.length; i++) const _ExportCell()],
        isPartHeader: true,
      ),
    );
    rows.addAll(partRows);
  }

  return rows;
}

/// Tờ thời khóa biểu đem xuất, vẽ bằng widget thường để chụp được thành ảnh.
///
/// Nền đặc vì ảnh PNG không có nền phía sau để làm mờ.
class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.days,
    required this.rows,
    required this.qrHelp,
    this.qrData,
  });

  final double width;
  final String title;
  final String subtitle;
  final List<DateKey> days;
  final List<_ExportRow> rows;
  final String qrHelp;
  final String? qrData;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final data = qrData;

    return Container(
      width: width,
      color: t.card,
      padding: const EdgeInsets.all(Insets.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: Insets.md),
            child: Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: t.secondaryLabel),
            ),
          ),
          Table(
            border: TableBorder.all(color: t.separator, width: 0.5),
            columnWidths: {
              0: const IntrinsicColumnWidth(),
              for (var i = 1; i <= days.length; i++)
                i: const FlexColumnWidth(),
            },
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: t.accent.withValues(alpha: 0.12),
                ),
                children: [
                  _cell(context, l10n.lessonPeriod, bold: true),
                  for (final day in days)
                    _cell(
                      context,
                      days.length == 1
                          ? fmt.weekdayAndDate(day)
                          : '${l10n.weekdayShort(day.weekday)}\n'
                                '${fmt.dayMonth(day)}',
                      bold: true,
                    ),
                ],
              ),
              for (final row in rows)
                TableRow(
                  decoration: row.isPartHeader
                      ? BoxDecoration(color: t.separator.withValues(alpha: 0.2))
                      : null,
                  children: [
                    _cell(context, row.label, bold: row.isPartHeader),
                    for (final cell in row.cells) _cellBody(context, cell),
                  ],
                ),
            ],
          ),
          if (data != null)
            Padding(
              padding: const EdgeInsets.only(top: Insets.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Mã QR cần đen trên trắng mới quét được.
                  ColoredBox(
                    color: AppleColors.cardLight,
                    child: QrImageView(
                      data: data,
                      size: 96,
                      backgroundColor: AppleColors.cardLight,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppleColors.labelLight,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppleColors.labelLight,
                      ),
                    ),
                  ),
                  const SizedBox(width: Insets.md),
                  Expanded(
                    child: Text(
                      qrHelp,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, String text, {bool bold = false}) =>
      Padding(
        padding: const EdgeInsets.all(Insets.xs),
        child: Text(
          text,
          style: bold
              ? Theme.of(context).textTheme.labelMedium
              : Theme.of(context).textTheme.labelSmall,
        ),
      );

  Widget _cellBody(BuildContext context, _ExportCell cell) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.all(Insets.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cell.subject.isNotEmpty)
            Text(
              cell.subject,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                // Tiết nghỉ vẫn đọc được, chỉ nhạt hơn; chữ "Nghỉ" ở dưới mới
                // là tín hiệu chính (BRD 8.7).
                color: cell.cancelled ? t.secondaryLabel : t.label,
                decoration: cell.cancelled ? TextDecoration.lineThrough : null,
              ),
            ),
          if (cell.marker != null)
            Text(
              cell.marker!,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: t.secondaryLabel),
            ),
          if (cell.time != null && cell.subject.isNotEmpty)
            Text(
              cell.time!,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: t.secondaryLabel),
            ),
        ],
      ),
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
