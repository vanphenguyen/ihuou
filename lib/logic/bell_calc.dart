import '../models/bell_schedule.dart';
import '../models/enums.dart';
import 'bell_timeline.dart';

/// Tính [BellTimeline] từ một [BellSchedule] (BR-25).
///
/// Quy tắc tính:
///  - tiết đầu của buổi bắt đầu đúng giờ vào buổi;
///  - tiết sau bắt đầu ngay sau khoảng nghỉ của tiết trước;
///  - tiết có giờ bắt đầu sửa tay ([BellPeriod.startAt]) thì bắt đầu đúng giờ
///    đó, và các tiết sau không sửa tay tính tiếp từ giờ kết thúc của nó;
///  - khoảng giữa hai tiết là khoảng nghỉ THỰC (giờ bắt đầu tiết sau trừ giờ kết
///    thúc tiết trước), được gọi là "ra chơi" nếu tiết trước đánh dấu ra chơi,
///    ngược lại là "chuyển tiết";
///  - khoảng giữa buổi sáng và buổi chiều là nghỉ trưa.
///
/// Không tự sửa số liệu: chồng lấn hay vượt ngày chỉ được báo trong
/// [BellTimeline.issues].
abstract final class BellCalc {
  static BellTimeline timeline(BellSchedule schedule) {
    final slots = <BellSlot>[];
    final gaps = <BellGap>[];
    final issues = <BellIssue>[];

    if (schedule.sessions.isEmpty) {
      return const BellTimeline(
        slots: [],
        gaps: [],
        issues: [BellIssue(BellIssueKind.empty)],
      );
    }

    final sessions = [...schedule.sessions]
      ..sort((a, b) => a.part.index.compareTo(b.part.index));

    BellSlot? previousSessionLast;
    DayPart? previousPart;

    for (final session in sessions) {
      var cursor = session.start.minutes;
      BellSlot? prev;
      BellPeriod? prevPeriod;

      // Truy bài: khoảng ngay trước giờ vào tiết 1, không phải tiết học.
      if (session.prepMinutes > 0) {
        final prepStart = session.prepStartMin;
        if (prepStart < 0) {
          issues.add(
            BellIssue(BellIssueKind.prepOutOfDay, part: session.part),
          );
        }
        gaps.add(
          BellGap(
            kind: BellGapKind.prep,
            part: session.part,
            afterIndex: 0,
            startMin: prepStart,
            endMin: session.start.minutes,
          ),
        );
      }

      for (var i = 0; i < session.periods.length; i++) {
        final period = session.periods[i];
        final start = period.startAt?.minutes ?? cursor;
        final end = start + period.minutes;
        final slot = BellSlot(
          part: session.part,
          index: i + 1,
          startMin: start,
          endMin: end,
        );
        slots.add(slot);

        if (period.minutes <= 0 || period.gapAfter < 0) {
          issues.add(
            BellIssue(
              BellIssueKind.invalidLength,
              part: session.part,
              index: i + 1,
            ),
          );
        }
        if (!slot.inDay) {
          issues.add(
            BellIssue(
              BellIssueKind.outOfDay,
              part: session.part,
              index: i + 1,
            ),
          );
        }

        if (prev != null) {
          if (start < prev.endMin) {
            issues.add(
              BellIssue(
                BellIssueKind.overlap,
                part: session.part,
                index: i + 1,
              ),
            );
          } else if (start > prev.endMin) {
            gaps.add(
              BellGap(
                kind: (prevPeriod?.recess ?? false)
                    ? BellGapKind.recess
                    : BellGapKind.transition,
                part: session.part,
                afterIndex: prev.index,
                startMin: prev.endMin,
                endMin: start,
              ),
            );
          }
        }

        cursor = end + (period.gapAfter > 0 ? period.gapAfter : 0);
        prev = slot;
        prevPeriod = period;
      }

      // Khoảng giữa buổi này và buổi trước. Buổi có truy bài thì khoảng nghỉ
      // kết thúc lúc bắt đầu truy bài, không phải lúc vào tiết 1.
      final firstSlot = slots.where((s) => s.part == session.part).firstOrNull;
      final first = firstSlot == null
          ? null
          : (session.prepMinutes > 0 && session.prepStartMin < firstSlot.startMin
                ? BellSlot(
                    part: firstSlot.part,
                    index: firstSlot.index,
                    startMin: session.prepStartMin,
                    endMin: firstSlot.endMin,
                  )
                : firstSlot);
      if (previousSessionLast != null && first != null) {
        if (first.startMin < previousSessionLast.endMin) {
          issues.add(
            BellIssue(
              BellIssueKind.sessionOverlap,
              part: session.part,
              index: 1,
            ),
          );
        } else if (first.startMin > previousSessionLast.endMin) {
          gaps.add(
            BellGap(
              kind: previousPart == DayPart.morning &&
                      session.part == DayPart.afternoon
                  ? BellGapKind.lunch
                  : BellGapKind.sessionBreak,
              part: previousPart!,
              afterIndex: previousSessionLast.index,
              startMin: previousSessionLast.endMin,
              endMin: first.startMin,
            ),
          );
        }
      }
      previousSessionLast = prev;
      previousPart = session.part;
    }

    return BellTimeline(slots: slots, gaps: gaps, issues: issues);
  }
}
