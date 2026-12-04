import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/bell_timeline.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../style/tokens.dart';

/// Bản xem trước toàn bộ ngày học của một khung giờ (BR-25): từng tiết,
/// chuyển tiết, ra chơi, nghỉ trưa và giờ tan học.
///
/// Mỗi loại dòng có icon VÀ chữ riêng, không phân biệt chỉ bằng màu (BRD 8.7).
/// Không đặt chiều cao cố định cho chỗ có chữ: chữ to thì dòng cao theo.
class BellPreview extends StatelessWidget {
  const BellPreview({super.key, required this.timeline});

  final BellTimeline timeline;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;

    // Gộp tiết và khoảng nghỉ theo thứ tự giờ.
    final entries = <_Entry>[
      for (final s in timeline.slots)
        _Entry(s.startMin, _Kind.period, slot: s),
      for (final g in timeline.gaps) _Entry(g.startMin, _Kind.gap, gap: g),
    ]..sort((a, b) {
        final byTime = a.at.compareTo(b.at);
        if (byTime != 0) return byTime;
        // Cùng giờ: khoảng nghỉ đứng trước tiết (hiếm, chỉ khi giờ sai).
        return a.kind == _Kind.gap ? -1 : 1;
      });

    final rows = <Widget>[];
    DayPart? lastPart;
    for (final e in entries) {
      final part = e.slot?.part ?? e.gap!.part;
      // Tiêu đề buổi đứng trước dòng đầu tiên của buổi đó: truy bài (nếu có)
      // hoặc tiết 1. Nghỉ trưa mang buổi đứng trước nên không mở buổi mới.
      final opensPart =
          e.kind == _Kind.period || e.gap!.kind == BellGapKind.prep;
      if (opensPart && part != lastPart) {
        lastPart = part;
        rows.add(
          Padding(
            padding: const EdgeInsets.only(
              left: Insets.screen,
              right: Insets.screen,
              top: Insets.md,
              bottom: Insets.xs,
            ),
            child: Text(
              l10n.dayPart(part),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: t.secondaryLabel,
              ),
            ),
          ),
        );
      }
      rows.add(_row(context, l10n, fmt, e));
    }

    final end = timeline.dayEnd;
    if (end != null) {
      rows.add(
        _line(
          context,
          icon: Icons.flag_outlined,
          iconColor: t.accent,
          text: l10n.bellDayEnd(fmt.time(end)),
          bold: true,
        ),
      );
    }

    return Semantics(
      container: true,
      label: l10n.bellPreview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: rows,
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppLocalizations l10n,
    Fmt fmt,
    _Entry e,
  ) {
    final t = context.glass;
    if (e.kind == _Kind.period) {
      final s = e.slot!;
      return _line(
        context,
        icon: Icons.menu_book_outlined,
        iconColor: t.accent,
        text: '${l10n.periodLabel(s.index)}  ${fmt.time(s.start)} - ${fmt.time(s.end)}',
        trailing: l10n.bellMinutes(s.minutes),
        bold: true,
      );
    }
    final g = e.gap!;
    final String text;
    final IconData icon;
    switch (g.kind) {
      case BellGapKind.recess:
        text = l10n.bellRecessMinutes(g.minutes);
        icon = Icons.local_cafe_outlined;
      case BellGapKind.transition:
        text = l10n.bellTransition(g.minutes);
        icon = Icons.swap_vert;
      case BellGapKind.lunch:
        text = l10n.bellLunch(
          fmt.time(MinuteOfDay(g.startMin.clamp(0, 24 * 60 - 1))),
          fmt.time(MinuteOfDay(g.endMin.clamp(0, 24 * 60 - 1))),
        );
        icon = Icons.restaurant_outlined;
      case BellGapKind.sessionBreak:
        text = l10n.bellMinutes(g.minutes);
        icon = Icons.pause_circle_outline;
      case BellGapKind.prep:
        text = l10n.bellPrepRange(
          fmt.time(MinuteOfDay(g.startMin.clamp(0, 24 * 60 - 1))),
          fmt.time(MinuteOfDay(g.endMin.clamp(0, 24 * 60 - 1))),
        );
        icon = Icons.event_note_outlined;
    }
    return _line(
      context,
      icon: icon,
      iconColor: t.secondaryLabel,
      text: text,
      muted: true,
    );
  }

  Widget _line(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String text,
    String? trailing,
    bool bold = false,
    bool muted = false,
  }) {
    final t = context.glass;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: muted ? t.secondaryLabel : t.label,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.screen,
        vertical: Insets.xs,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: Insets.md),
          Expanded(child: Text(text, style: style)),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(left: Insets.sm),
              child: Text(
                trailing,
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

enum _Kind { period, gap }

class _Entry {
  const _Entry(this.at, this.kind, {this.slot, this.gap});

  final int at;
  final _Kind kind;
  final BellSlot? slot;
  final BellGap? gap;
}
