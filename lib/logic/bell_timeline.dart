import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/period_slot.dart';

/// Tính giờ từng tiết, ra chơi, nghỉ trưa và giờ tan học của một khung giờ
/// (BR-25), đồng thời kiểm tra khung giờ có hợp lệ không.
///
/// Hàm thuần: không đọc giờ máy, không ghi gì, nên test được trọn vẹn. Không
/// bao giờ tự sửa dữ liệu: khung giờ sai thì trả về danh sách lỗi để giao diện
/// báo cho người dùng, còn các tiết vẫn được tính để xem trước.

/// Một tiết đã có giờ cụ thể. Giờ giữ dạng số phút (có thể vượt 23:59 khi khung
/// giờ sai), chuyển sang [MinuteOfDay] chỉ khi hợp lệ.
class BellSlot {
  const BellSlot({
    required this.part,
    required this.index,
    required this.startMin,
    required this.endMin,
  });

  final DayPart part;

  /// Số thứ tự trong buổi, bắt đầu từ 1.
  final int index;
  final int startMin;
  final int endMin;

  int get minutes => endMin - startMin;

  /// Giờ nằm trọn trong ngày (00:00 đến 23:59).
  bool get inDay => startMin >= 0 && endMin <= 24 * 60 - 1;

  MinuteOfDay get start => MinuteOfDay(startMin.clamp(0, 24 * 60 - 1));
  MinuteOfDay get end => MinuteOfDay(endMin.clamp(0, 24 * 60 - 1));
}

/// Loại khoảng nghỉ giữa hai tiết hoặc hai buổi.
enum BellGapKind {
  /// Chuyển tiết (nghỉ ngắn).
  transition,

  /// Ra chơi.
  recess,

  /// Nghỉ giữa buổi sáng và buổi chiều (nghỉ trưa).
  lunch,

  /// Nghỉ giữa hai buổi khác (chiều và tối).
  sessionBreak,

  /// Truy bài ngay trước tiết đầu của buổi. Không phải tiết học: không xếp môn,
  /// không có lời nhắc tiết.
  prep,
}

class BellGap {
  const BellGap({
    required this.kind,
    required this.part,
    required this.afterIndex,
    required this.startMin,
    required this.endMin,
  });

  final BellGapKind kind;

  /// Buổi chứa khoảng nghỉ (với nghỉ trưa là buổi đứng trước).
  final DayPart part;

  /// Khoảng nghỉ nằm sau tiết số mấy của buổi [part].
  final int afterIndex;
  final int startMin;
  final int endMin;

  int get minutes => endMin - startMin;
}

/// Loại lỗi của khung giờ.
enum BellIssueKind {
  /// Hai tiết liền nhau chồng giờ.
  overlap,

  /// Tiết bắt đầu trước 00:00 hoặc kết thúc sau 23:59.
  outOfDay,

  /// Buổi sau bắt đầu trước khi buổi trước kết thúc.
  sessionOverlap,

  /// Khung giờ không có buổi nào.
  empty,

  /// Tiết có thời lượng không dương (0 hoặc âm), hoặc khoảng nghỉ âm.
  invalidLength,

  /// Truy bài bắt đầu trước 00:00.
  prepOutOfDay,
}

class BellIssue {
  const BellIssue(this.kind, {this.part, this.index = 0});

  final BellIssueKind kind;
  final DayPart? part;

  /// Tiết gặp lỗi (bắt đầu từ 1), 0 nếu lỗi của cả buổi hoặc cả khung giờ.
  final int index;

  @override
  bool operator ==(Object other) =>
      other is BellIssue &&
      other.kind == kind &&
      other.part == part &&
      other.index == index;

  @override
  int get hashCode => Object.hash(kind, part, index);

  @override
  String toString() => 'BellIssue($kind, $part, $index)';
}

/// Kết quả tính giờ của một khung giờ.
class BellTimeline {
  const BellTimeline({
    required this.slots,
    required this.gaps,
    required this.issues,
  });

  /// Mọi tiết, theo thứ tự buổi rồi số tiết.
  final List<BellSlot> slots;

  /// Mọi khoảng nghỉ (chuyển tiết, ra chơi, nghỉ trưa) lớn hơn 0 phút.
  final List<BellGap> gaps;
  final List<BellIssue> issues;

  bool get isValid => issues.isEmpty;

  List<BellSlot> slotsOf(DayPart part) => [
    for (final s in slots)
      if (s.part == part) s,
  ];

  /// Giờ tan học: giờ kết thúc của tiết cuối cùng trong ngày, hoặc null nếu
  /// khung giờ không có tiết nào.
  MinuteOfDay? get dayEnd {
    if (slots.isEmpty) return null;
    var last = slots.first;
    for (final s in slots) {
      if (s.endMin > last.endMin) last = s;
    }
    return last.end;
  }

  /// Giờ vào học của tiết đầu tiên trong ngày.
  MinuteOfDay? get dayStart {
    if (slots.isEmpty) return null;
    var first = slots.first;
    for (final s in slots) {
      if (s.startMin < first.startMin) first = s;
    }
    return first.start;
  }

  /// Giờ kết thúc buổi [part], hoặc null nếu không có buổi đó.
  MinuteOfDay? endOf(DayPart part) {
    final of = slotsOf(part);
    return of.isEmpty ? null : of.last.end;
  }

  /// Truy bài của buổi [part], hoặc null nếu buổi đó không có truy bài.
  BellGap? prepOf(DayPart part) {
    for (final g in gaps) {
      if (g.kind == BellGapKind.prep && g.part == part) return g;
    }
    return null;
  }

  /// Nghỉ trưa (từ cuối buổi sáng đến đầu truy bài, hoặc đầu tiết 1, buổi
  /// chiều), hoặc null.
  BellGap? get lunch {
    for (final g in gaps) {
      if (g.kind == BellGapKind.lunch) return g;
    }
    return null;
  }

  /// Các tiết dưới dạng [PeriodSlot] để mọi màn hình cũ dùng được. Chỉ lấy tiết
  /// nằm trọn trong ngày.
  List<PeriodSlot> toPeriodSlots() => [
    for (final s in slots)
      if (s.inDay && s.endMin > s.startMin)
        PeriodSlot(
          index: s.index,
          dayPart: s.part,
          start: MinuteOfDay(s.startMin),
          end: MinuteOfDay(s.endMin),
        ),
  ];
}
