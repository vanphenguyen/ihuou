import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/export_table.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../style/mascot.dart';
import '../style/tokens.dart';

/// Tờ thời khóa biểu đem xuất, vẽ bằng widget thường để chụp được thành ảnh.
///
/// Bố cục theo ảnh mẫu của chủ dự án: tiêu đề lớn, mỗi buổi một bảng bo góc có
/// nhãn riêng, ô môn có màu nhạt theo môn. Màu chỉ là dấu phụ: ô luôn ghi tên
/// môn và trạng thái bằng chữ (BRD 8.7). Tờ không bao giờ có ảnh đại diện
/// (BR-21): góc phải luôn là linh vật của theme.
class ExportSheet extends StatelessWidget {
  const ExportSheet({
    super.key,
    required this.width,
    required this.title,
    required this.subtitle,
    required this.days,
    required this.rows,
  });

  final double width;
  final String title;
  final String subtitle;
  final List<DateKey> days;
  final List<ExportRow> rows;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    // Gom các dòng thành từng buổi: [tiêu đề buổi, các tiết...].
    final sections = <List<ExportRow>>[];
    for (final row in rows) {
      if (row.isPartHeader) {
        sections.add([row]);
      } else if (sections.isNotEmpty) {
        sections.last.add(row);
      }
    }

    // Pixel Pop: tờ kiểu khối riêng. Ba theme cũ đi tiếp đường vẽ cũ.
    if (t.square) return _blockSheet(context, sections);

    return Container(
      width: width,
      padding: const EdgeInsets.all(Insets.lg),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.alphaBlend(t.accent.withValues(alpha: 0.20), t.card),
            t.card,
            Color.alphaBlend(t.accent.withValues(alpha: 0.10), t.card),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _header(context, text, t),
          const SizedBox(height: Insets.lg),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: Insets.lg),
            _section(context, sections[i]),
          ],
        ],
      ),
    );
  }

  Widget _header(BuildContext context, TextTheme text, GlassTokens t) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.auto_awesome, size: 18, color: t.accent),
                  const SizedBox(width: Insets.xs),
                  Flexible(
                    child: Text(
                      title.toUpperCase(),
                      style: text.headlineSmall?.copyWith(
                        color: t.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: Insets.md,
                  vertical: Insets.xs + 2,
                ),
                decoration: ShapeDecoration(
                  color: t.card,
                  shape: StadiumBorder(
                    side: BorderSide(color: t.accent, width: 1.5),
                  ),
                ),
                child: Text(
                  subtitle,
                  style: text.labelLarge?.copyWith(color: t.label),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: Insets.md),
        // Luôn là linh vật của theme, không bao giờ là ảnh đại diện (BR-21).
        const Mascot(MascotPose.backpack, size: 72),
      ],
    );
  }

  Widget _section(BuildContext context, List<ExportRow> section) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final head = section.first;
    final lessons = section.skip(1).toList();
    final icon = switch (head.part) {
      DayPart.morning => Icons.wb_sunny_rounded,
      DayPart.afternoon => Icons.wb_twilight_rounded,
      _ => Icons.nightlight_round,
    };
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final line = BorderSide(
      color: t.accent.withValues(alpha: 0.35),
      width: 0.8,
    );
    final m = _Metrics.of(
      context,
      width: width,
      columns: days.length,
      rows: lessons,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: Insets.md,
            vertical: Insets.xs + 2,
          ),
          decoration: ShapeDecoration(
            color: t.accent,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: t.onAccent),
              const SizedBox(width: Insets.xs + 2),
              Text(
                head.label,
                style: text.labelLarge?.copyWith(
                  color: t.onAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Insets.sm),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: ShapeDecoration(
            color: t.card,
            shape: RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(Radii.card),
              side: BorderSide(color: t.accent, width: 1.5),
            ),
          ),
          child: Table(
            border: TableBorder(horizontalInside: line, verticalInside: line),
            columnWidths: {
              0: FixedColumnWidth(m.firstColumn),
              for (var i = 1; i <= days.length; i++) i: const FlexColumnWidth(),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                decoration: BoxDecoration(
                  color: t.accent.withValues(alpha: 0.18),
                ),
                children: [
                  _head(context, l10n.lessonPeriod, m),
                  for (final day in days)
                    _head(
                      context,
                      exportDayHead(l10n, fmt, day, single: days.length == 1),
                      m,
                    ),
                ],
              ),
              for (final row in lessons)
                TableRow(
                  children: [
                    _periodCell(context, row.label),
                    for (final cell in row.cells) _lessonCell(context, cell, m),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Tờ kiểu khối của Pixel Pop: nền kem, góc vuông, khung bảng và nhãn buổi
  /// viền dày có bóng đặc, ô viền mảnh, ô môn là khối màu ĐẶC (màu người dùng
  /// chọn, không đổi) với chữ đen hoặc trắng tự chọn cho đủ 4,5:1. Góc phải
  /// luôn là linh vật của theme, không bao giờ là ảnh đại diện (BR-21).
  Widget _blockSheet(BuildContext context, List<List<ExportRow>> sections) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    return Container(
      width: width,
      padding: const EdgeInsets.all(Insets.lg),
      color: t.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.toUpperCase(),
                      style: text.headlineSmall?.copyWith(
                        color: t.label,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: Insets.sm),
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: t.card,
                        shape: t.box(0, side: t.thin(t.label)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Insets.sm + 2,
                          vertical: Insets.xs,
                        ),
                        child: Text(
                          subtitle,
                          style: text.labelLarge?.copyWith(color: t.label),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.md),
              // Luôn là linh vật của theme (BR-21), trong khung trắng viền dày.
              Container(
                width: 76,
                height: 76,
                padding: const EdgeInsets.all(4),
                decoration: ShapeDecoration(
                  color: t.card,
                  shape: t.box(0, raised: true),
                ),
                child: const Mascot(MascotPose.backpack, size: 64),
              ),
              const SizedBox(width: 4),
            ],
          ),
          const SizedBox(height: Insets.lg),
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: Insets.lg),
            _blockSection(context, sections[i]),
          ],
        ],
      ),
    );
  }

  Widget _blockSection(BuildContext context, List<ExportRow> section) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final head = section.first;
    final lessons = section.skip(1).toList();
    final periodStyle = t.pixelLabel(
      text.labelLarge!.copyWith(color: t.label),
      size: 14,
    );
    final m = _Metrics.of(
      context,
      width: width,
      columns: days.length,
      rows: lessons,
      border: 2 * (t.shape.strongBorderWidth ?? 2.5) + t.shape.shadowOffset,
      periodStyle: periodStyle,
    );
    final line = t.thin(t.label);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nhãn buổi: khối vàng viền dày có bóng đặc, chữ pixel viết hoa.
        DecoratedBox(
          decoration: ShapeDecoration(
            color: t.blockFill,
            shape: t.box(0, raised: true),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.md,
              vertical: Insets.xs,
            ),
            child: Text(
              head.label.toUpperCase(),
              style: t.pixelLabel(
                text.labelLarge!.copyWith(color: t.onBlockFill),
              ),
            ),
          ),
        ),
        const SizedBox(height: Insets.md),
        Padding(
          // Chừa chỗ cho dải bóng bên phải và bên dưới khung bảng.
          padding: EdgeInsets.only(
            right: t.shape.shadowOffset,
            bottom: t.shape.shadowOffset,
          ),
          child: Container(
            decoration: ShapeDecoration(
              color: t.card,
              shape: t.box(0, raised: true),
            ),
            child: Table(
              border: TableBorder(horizontalInside: line, verticalInside: line),
              columnWidths: {
                0: FixedColumnWidth(m.firstColumn),
                for (var i = 1; i <= days.length; i++)
                  i: const FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: t.background,
                    border: Border(bottom: line),
                  ),
                  children: [
                    _blockHead(context, l10n.lessonPeriod, m),
                    for (final day in days)
                      _blockHead(
                        context,
                        exportDayHead(l10n, fmt, day, single: days.length == 1),
                        m,
                      ),
                  ],
                ),
                for (final row in lessons)
                  TableRow(
                    children: [
                      _blockPeriod(context, row.label, periodStyle),
                      for (final cell in row.cells)
                        _blockCell(context, cell, m),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Tiêu đề cột kiểu khối: chữ pixel viết hoa ("THỨ HAI"). Vẫn qua [_fit]
  /// để chữ tiếng Anh dài không bị bẻ giữa từ.
  Widget _blockHead(BuildContext context, String label, _Metrics m) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.all(Insets.sm),
      child: _fit(
        context,
        label.toUpperCase(),
        t.pixelLabel(
          Theme.of(context).textTheme.labelLarge!.copyWith(color: t.label),
          size: 14,
        ),
        m,
      ),
    );
  }

  /// Cột đầu kiểu khối: "TIẾT N" chữ pixel, rồi giờ bắt đầu và kết thúc.
  Widget _blockPeriod(BuildContext context, String label, TextStyle style) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final parts = label.split('\n');
    return Padding(
      padding: const EdgeInsets.all(Insets.sm),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(parts.first.toUpperCase(), style: style),
          if (parts.length > 1)
            Text(
              parts.skip(1).join('\n'),
              textAlign: TextAlign.center,
              style: text.labelSmall?.copyWith(color: t.secondaryLabel),
            ),
        ],
      ),
    );
  }

  /// Ô tiết kiểu khối. Tiết học: khối màu môn đặc, chữ [inkOnColor]. Tiết
  /// nghỉ: nền thẻ, chữ gạch ngang, để khác hẳn tiết học thật.
  TableCell _blockCell(BuildContext context, ExportCell cell, _Metrics m) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final Widget inner;
    if (cell.isEmpty) {
      inner = Container(
        key: const ValueKey('export-cell'),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(Insets.sm),
        child: Text(
          '–',
          textAlign: TextAlign.center,
          style: text.labelMedium?.copyWith(color: t.tertiaryLabel),
        ),
      );
    } else {
      final solid = !cell.cancelled && cell.colorValue != null;
      final fill = solid ? Color(cell.colorValue!).withAlpha(255) : t.card;
      final ink = solid ? inkOnColor(fill) : t.label;
      final ink2 = solid ? ink : t.secondaryLabel;
      final small = text.labelSmall?.copyWith(color: ink2);
      inner = Container(
        key: const ValueKey('export-cell'),
        alignment: Alignment.center,
        color: fill,
        padding: const EdgeInsets.all(Insets.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _fit(
              context,
              cell.subject,
              text.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: cell.cancelled ? t.secondaryLabel : ink,
                decoration: cell.cancelled ? TextDecoration.lineThrough : null,
              ),
              m,
            ),
            if (cell.teacher != null) _fit(context, cell.teacher!, small, m),
            if (cell.marker != null)
              _fit(
                context,
                cell.marker!.toUpperCase(),
                t.pixelLabel(text.labelSmall!.copyWith(color: ink), size: 13),
                m,
              ),
            if (cell.time != null) _fit(context, cell.time!, small, m),
          ],
        ),
      );
    }
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
      child: inner,
    );
  }

  /// Chữ không bao giờ bị bẻ giữa từ: từ dài nhất không vừa bề ngang ô thì thu
  /// nhỏ cả đoạn cho vừa (tối thiểu 55%). Không dùng LayoutBuilder vì bảng cần
  /// đo kích thước tự nhiên của ô; bề ngang chữ đã được tính sẵn ở [_Metrics].
  Widget _fit(
    BuildContext context,
    String text,
    TextStyle? style,
    _Metrics m, {
    TextAlign align = TextAlign.center,
  }) {
    final base = style ?? const TextStyle();
    final scaler = MediaQuery.textScalerOf(context);
    var longest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      if (word.isEmpty) continue;
      longest = math.max(longest, _measure(word, base, scaler));
    }
    var scale = 1.0;
    if (longest > m.textWidth && longest > 0) {
      scale = math.max(0.55, m.textWidth / longest);
    }
    // Thu nhỏ cả cỡ chữ lẫn khoảng cách giữa các chữ. Khoảng cách chữ
    // (letterSpacing) tính bằng px và không đổi theo cỡ chữ, nên nếu giữ nguyên
    // thì từ đã thu nhỏ vẫn rộng hơn ô một chút. Đã đo ở theme mặc định: chữ
    // nhỏ (labelSmall) có khoảng cách 0,5; "Cancelled" ở chữ x1,3 lấn 0,496 px
    // ra ngoài ô nên bị bẻ thành 2 dòng thật (cao 32 thay vì 16). Kiểu pixel
    // cũng đặt khoảng cách 0,5 (`pixelLabel`). Chỉ đổi khi từ phải thu nhỏ
    // (scale khác 1); chữ vừa ô thì giữ nguyên như cũ.
    final spacing = base.letterSpacing;
    return Text(
      text,
      textAlign: align,
      style: scale == 1
          ? base
          : base.copyWith(
              fontSize: (base.fontSize ?? 14) * scale,
              letterSpacing: spacing == null ? null : spacing * scale,
            ),
    );
  }

  Widget _head(BuildContext context, String label, _Metrics m) => Padding(
    padding: const EdgeInsets.all(Insets.sm),
    child: _fit(
      context,
      label,
      Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: context.glass.label, fontWeight: FontWeight.w800),
      m,
    ),
  );

  /// Cột đầu: dòng đầu là "Tiết N", các dòng sau (nếu có) là giờ bắt đầu và
  /// giờ kết thúc, mỗi giờ một dòng.
  Widget _periodCell(BuildContext context, String label) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final parts = label.split('\n');
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.sm,
        vertical: Insets.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            parts.first,
            style: text.labelLarge?.copyWith(
              color: t.accent,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (parts.length > 1)
            Text(
              parts.skip(1).join('\n'),
              textAlign: TextAlign.center,
              style: text.labelSmall?.copyWith(color: t.secondaryLabel),
            ),
        ],
      ),
    );
  }

  /// Ô tiết. `intrinsicHeight`: ô cao bằng ô cao nhất trong hàng, nên màu nền
  /// phủ kín hàng, không so le. Chữ trong ô căn giữa.
  TableCell _lessonCell(BuildContext context, ExportCell cell, _Metrics m) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final Widget inner;
    if (cell.isEmpty) {
      inner = Container(
        key: const ValueKey('export-cell'),
        alignment: Alignment.center,
        padding: const EdgeInsets.all(Insets.sm),
        child: Text(
          '–',
          textAlign: TextAlign.center,
          style: text.labelMedium?.copyWith(color: t.tertiaryLabel),
        ),
      );
    } else {
      final tint = cell.colorValue == null ? t.accent : Color(cell.colorValue!);
      final dim = cell.cancelled;
      final small = text.labelSmall?.copyWith(color: t.secondaryLabel);
      inner = Container(
        key: const ValueKey('export-cell'),
        alignment: Alignment.center,
        color: tint.withValues(alpha: dim ? 0.06 : 0.20),
        padding: const EdgeInsets.all(Insets.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _fit(
              context,
              cell.subject,
              text.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: dim ? t.secondaryLabel : t.label,
                decoration: dim ? TextDecoration.lineThrough : null,
              ),
              m,
            ),
            if (cell.teacher != null) _fit(context, cell.teacher!, small, m),
            if (cell.marker != null)
              _fit(
                context,
                cell.marker!,
                text.labelSmall?.copyWith(
                  color: t.label,
                  fontWeight: FontWeight.w700,
                ),
                m,
              ),
            if (cell.time != null) _fit(context, cell.time!, small, m),
          ],
        ),
      );
    }
    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.intrinsicHeight,
      child: inner,
    );
  }
}

double _measure(String s, TextStyle style, TextScaler scaler) {
  final tp = TextPainter(
    text: TextSpan(text: s, style: style),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
  )..layout();
  return tp.width;
}

/// Kích thước cột, tính trước từ bề ngang tờ và nội dung cột đầu.
class _Metrics {
  const _Metrics({required this.firstColumn, required this.textWidth});

  /// Bề ngang cột "Tiết" (cố định, để cột ngày chia đều phần còn lại).
  final double firstColumn;

  /// Bề ngang chữ tối đa trong một ô ngày.
  final double textWidth;

  static const double _sheetPad = Insets.lg;
  static const double _tableBorder = 3; // viền 1,5 mỗi bên
  static const double _cellPad = Insets.sm;

  static _Metrics of(
    BuildContext context, {
    required double width,
    required int columns,
    required List<ExportRow> rows,
    // Kiểu khối (Pixel Pop): viền bảng dày hơn và nhãn "TIẾT N" dùng phông
    // pixel. Mặc định giữ đúng số đo cũ của ba theme cũ.
    double border = _tableBorder,
    TextStyle? periodStyle,
  }) {
    final text = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final big = (text.labelLarge ?? const TextStyle()).copyWith(
      fontWeight: FontWeight.w800,
    );
    final head = periodStyle ?? big;
    final small = text.labelSmall ?? const TextStyle();

    // Kiểu khối vẽ nhãn viết hoa, nên đo đúng chữ viết hoa. Theme cũ: đo như
    // trước (periodStyle null).
    String shown(String s) => periodStyle == null ? s : s.toUpperCase();
    var first = _measure(
      shown(AppLocalizations.of(context).lessonPeriod),
      head,
      scaler,
    );
    for (final row in rows) {
      if (row.isPartHeader) continue;
      final parts = row.label.split('\n');
      first = math.max(first, _measure(shown(parts.first), head, scaler));
      for (final line in parts.skip(1)) {
        first = math.max(first, _measure(line, small, scaler));
      }
    }
    first = math.min(first + 2 * _cellPad + 2, width * 0.3);

    final inner = width - 2 * _sheetPad - border;
    final cell = (inner - first) / columns;
    return _Metrics(
      firstColumn: first,
      textWidth: math.max(20, cell - 2 * _cellPad - 1),
    );
  }
}
