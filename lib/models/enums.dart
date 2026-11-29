/// Các kiểu liệt kê dùng chung cho toàn bộ dữ liệu nghiệp vụ.
///
/// QUAN TRỌNG: dữ liệu lưu trên máy và trong file sao lưu ghi các giá trị này
/// **theo tên** (`name`), không theo thứ tự, nên đổi thứ tự không làm hỏng dữ
/// liệu cũ. Nhưng **không được đổi tên** một giá trị đã phát hành, vì file sao
/// lưu và mã chia sẻ của bản cũ sẽ không đọc được nữa. Thêm loại mới thì thêm
/// vào cuối và cập nhật `fromName` tương ứng.
///
/// Không viết chữ hiển thị ở đây: mọi nhãn lấy từ l10n (BRD 2.3, 8.6).
library;

/// Cấp học (BR-01). Dùng để gợi ý danh mục môn học và khung tiết.
enum EducationLevel {
  primary, // Tiểu học, lớp 1-5
  secondary, // THCS, lớp 6-9
  highSchool, // THPT, lớp 10-12
}

/// Buổi học trong ngày (BR-02, BR-13).
enum DayPart { morning, afternoon, evening }

/// Cách xác định chu kỳ tuần (BR-15).
enum WeekCycleMode {
  /// Mọi tuần dùng cùng một mẫu lịch.
  none,

  /// Luân phiên tuần A và tuần B, tính từ `cycleAnchor`.
  abWeeks,

  /// Theo tuần chẵn/lẻ của năm, tính theo ISO week number.
  oddEven,
}

/// Mẫu lịch mà một tiết học thuộc về (BR-15).
enum WeekPattern {
  /// Áp dụng cho mọi tuần.
  every,

  /// Chỉ tuần A, hoặc tuần lẻ.
  weekA,

  /// Chỉ tuần B, hoặc tuần chẵn.
  weekB,
}

/// Loại thay đổi lịch (BR-04, BR-16).
///
/// Mỗi ngoại lệ phải có phạm vi áp dụng rõ ràng và không được sửa mẫu lịch gốc
/// (BRD quy tắc 7.4).
enum ScheduleExceptionKind {
  /// Nghỉ cả ngày.
  dayOff,

  /// Nghỉ một buổi.
  partOff,

  /// Nghỉ một tiết.
  lessonOff,

  /// Đổi môn/giáo viên/phòng của một tiết.
  lessonChanged,

  /// Thêm một tiết học bù.
  makeupLesson,
}

/// Trạng thái bài tập (BR-05). Tối thiểu hai trạng thái theo BRD.
enum HomeworkState { todo, done }

/// Loại bài kiểm tra (BR-06).
enum ExamKind { quiz, periodic, midterm, finalTerm, other }

/// Cách lặp của hoạt động cá nhân (BR-17).
enum RecurrenceMode { once, weekly }

/// Mức độ ưu tiên khi nhập dữ liệu trùng (BR-09, BR-19).
enum ImportMode {
  /// Giữ dữ liệu đang có, chỉ thêm những gì chưa có.
  merge,

  /// Thay toàn bộ dữ liệu của hồ sơ đích.
  replace,
}

/// Đọc một giá trị enum theo tên, trả về [fallback] nếu không nhận ra.
///
/// Dùng cho mọi chỗ đọc JSON: dữ liệu cũ hoặc dữ liệu hỏng không được làm app
/// văng (BRD 8.3, quy tắc 7.12).
T enumFromName<T extends Enum>(
  List<T> values,
  Object? name,
  T fallback,
) {
  if (name is! String) return fallback;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// Đọc enum theo tên nhưng cho phép null (dùng cho trường không bắt buộc).
T? enumFromNameOrNull<T extends Enum>(List<T> values, Object? name) {
  if (name is! String) return null;
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}
