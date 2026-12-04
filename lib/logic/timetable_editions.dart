import '../models/date_key.dart';
import '../models/lesson.dart';
import '../models/profile.dart';

/// Tình trạng của một đợt thời khóa biểu so với hôm nay (BR-22).
enum EditionStatus {
  /// Đang có hiệu lực hôm nay.
  inUse,

  /// Ngày bắt đầu còn ở phía sau.
  upcoming,

  /// Đã bị đợt mới hơn thay thế.
  past,
}

/// Các đợt thời khóa biểu của một hồ sơ (BR-22).
///
/// Trường hay đổi thời khóa biểu giữa năm ("áp dụng từ ngày ..."). Mỗi đợt có
/// một ngày bắt đầu. Đợt đầu tiên không có ngày (`null`, nghĩa là áp dụng từ
/// đầu): mọi dữ liệu cũ, chưa biết tới đợt, đều nằm ở đây.
///
/// Một ngày dùng đợt có ngày bắt đầu lớn nhất mà không sau ngày đó. Trước mọi
/// đợt thì dùng đợt đầu. Mỗi tiết thuộc đúng một đợt qua `Lesson.effectiveFrom`.
abstract final class TimetableEditions {
  /// Ngày bắt đầu của mọi đợt có ngày, từ cũ tới mới, không trùng.
  ///
  /// Là hợp của danh sách đợt đã khai báo (đợt có thể chưa có tiết) và ngày
  /// của các tiết. Nhờ vậy tiết nào cũng có đợt, kể cả khi danh sách khai báo
  /// bị thiếu.
  static List<DateKey> starts(StudentProfile profile) {
    final set = <DateKey>{
      ...profile.editions,
      for (final l in profile.lessons)
        if (l.effectiveFrom != null) l.effectiveFrom!,
    };
    return set.toList()..sort((a, b) => a.compareTo(b));
  }

  /// Mọi đợt gồm cả đợt đầu (`null`), từ cũ tới mới.
  static List<DateKey?> all(StudentProfile profile) => [
    null,
    ...starts(profile),
  ];

  /// Đợt có hiệu lực vào [day]: `null` là đợt đầu.
  static DateKey? activeOn(StudentProfile profile, DateKey day) {
    DateKey? best;
    for (final start in starts(profile)) {
      if (start.isAfter(day)) break;
      best = start;
    }
    return best;
  }

  /// Các tiết thuộc một đợt.
  static List<Lesson> lessonsOf(StudentProfile profile, DateKey? edition) => [
    for (final l in profile.lessons)
      if (l.effectiveFrom == edition) l,
  ];

  /// Các tiết có hiệu lực vào [day].
  static List<Lesson> lessonsOn(StudentProfile profile, DateKey day) =>
      lessonsOf(profile, activeOn(profile, day));

  /// Đã có một đợt bắt đầu đúng ngày [date] chưa.
  static bool isStart(StudentProfile profile, DateKey date) =>
      starts(profile).contains(date);

  /// Đợt [edition] đang dùng, sắp dùng hay đã qua so với [today].
  static EditionStatus statusOf(
    StudentProfile profile,
    DateKey? edition,
    DateKey today,
  ) {
    if (edition == activeOn(profile, today)) return EditionStatus.inUse;
    if (edition != null && edition.isAfter(today)) return EditionStatus.upcoming;
    return EditionStatus.past;
  }
}
