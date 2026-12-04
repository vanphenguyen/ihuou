import '../models/enums.dart';

/// Môn học gợi ý theo cấp học (BR-03).
///
/// Đây chỉ là **gợi ý** để người dùng bấm chọn cho nhanh. BRD nói rõ không
/// được khóa cứng danh mục môn theo một chương trình duy nhất, nên người dùng
/// luôn thêm, sửa, xóa môn được.
///
/// Mỗi môn có một khóa cố định (`key`). Tên hiển thị lấy từ file dịch theo
/// khóa này, nên không có chữ tiếng Việt hay tiếng Anh nào nằm trong code
/// (BRD 8.6).
class SuggestedSubject {
  const SuggestedSubject(this.key, this.colorValue);

  /// Khóa tra tên đã dịch. **Không đổi** sau khi phát hành.
  final String key;

  /// Màu nhận diện mặc định, lấy từ bảng màu hệ thống của iOS.
  final int colorValue;
}

/// Danh mục môn gợi ý cho từng cấp học.
abstract final class SubjectCatalog {
  /// Màu mặc định cho môn người dùng tự thêm.
  static const int fallbackColor = 0xFF00C3D0;

  static const List<SuggestedSubject> _primary = [
    SuggestedSubject('math', 0xFF0088FF),
    SuggestedSubject('vietnamese', 0xFFFF383C),
    SuggestedSubject('english', 0xFF6155F5),
    SuggestedSubject('nature_society', 0xFF34C759),
    SuggestedSubject('ethics', 0xFFFF8D28),
    SuggestedSubject('art', 0xFFCB30E0),
    SuggestedSubject('music', 0xFFFF2D55),
    SuggestedSubject('pe', 0xFF00C8B3),
    SuggestedSubject('experience', 0xFFFFCC00),
    SuggestedSubject('it', 0xFF00C3D0),
  ];

  static const List<SuggestedSubject> _secondary = [
    SuggestedSubject('math', 0xFF0088FF),
    SuggestedSubject('literature', 0xFFFF383C),
    SuggestedSubject('english', 0xFF6155F5),
    SuggestedSubject('physics', 0xFF00C0E8),
    SuggestedSubject('chemistry', 0xFF00C8B3),
    SuggestedSubject('biology', 0xFF34C759),
    SuggestedSubject('history', 0xFFAC7F5E),
    SuggestedSubject('geography', 0xFF00C3D0),
    SuggestedSubject('civics', 0xFFFF8D28),
    SuggestedSubject('technology', 0xFF8E8E93),
    SuggestedSubject('it', 0xFF0088FF),
    SuggestedSubject('art', 0xFFCB30E0),
    SuggestedSubject('music', 0xFFFF2D55),
    SuggestedSubject('pe', 0xFF30D158),
    SuggestedSubject('local_edu', 0xFFAC7F5E),
    SuggestedSubject('experience', 0xFFFFCC00),
    SuggestedSubject('flag_ceremony', 0xFFFF383C),
    SuggestedSubject('homeroom', 0xFF34C759),
  ];

  static const List<SuggestedSubject> _highSchool = [
    SuggestedSubject('math', 0xFF0088FF),
    SuggestedSubject('literature', 0xFFFF383C),
    SuggestedSubject('english', 0xFF6155F5),
    SuggestedSubject('physics', 0xFF00C0E8),
    SuggestedSubject('chemistry', 0xFF00C8B3),
    SuggestedSubject('biology', 0xFF34C759),
    SuggestedSubject('history', 0xFFAC7F5E),
    SuggestedSubject('geography', 0xFF00C3D0),
    SuggestedSubject('civics', 0xFFFF8D28),
    SuggestedSubject('it', 0xFF0091FF),
    SuggestedSubject('technology', 0xFF8E8E93),
    SuggestedSubject('pe', 0xFF30D158),
    SuggestedSubject('defence', 0xFF6C6C70),
    SuggestedSubject('local_edu', 0xFFAC7F5E),
    SuggestedSubject('experience', 0xFFFFCC00),
    SuggestedSubject('career', 0xFFCB30E0),
    // Không phải môn học nhưng có mặt trong thời khóa biểu thật của trường.
    SuggestedSubject('flag_ceremony', 0xFFFF383C),
    SuggestedSubject('homeroom', 0xFF34C759),
  ];

  static List<SuggestedSubject> forLevel(EducationLevel level) =>
      switch (level) {
        EducationLevel.primary => _primary,
        EducationLevel.secondary => _secondary,
        EducationLevel.highSchool => _highSchool,
      };

  /// Mọi khóa môn có trong danh mục, dùng để kiểm tra file dịch không thiếu
  /// khóa nào (xem test).
  static Set<String> get allKeys => {
    for (final list in [_primary, _secondary, _highSchool])
      for (final s in list) s.key,
  };
}
