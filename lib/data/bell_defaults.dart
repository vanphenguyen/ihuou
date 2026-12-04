import '../logic/bell_calc.dart';
import '../models/bell_config.dart';
import '../models/bell_schedule.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/period_slot.dart';

/// Khung giờ mặc định của hồ sơ THCS và THPT mới (BR-25, mục 25.11).
///
/// Giờ do chủ dự án đưa ngày 03/12/2026 (giờ học của trường chủ dự án). Đây là
/// giá trị mặc định để người dùng sửa, KHÔNG phải quy định.
///
///   Sáng: truy bài 7:00-7:15, tiết 1 7:15-8:00, ra chơi 5 phút, tiết 2
///   8:05-8:50, ra chơi giữa buổi 15 phút, tiết 3 9:05-9:50, ra chơi 5 phút,
///   tiết 4 9:55-10:40, ra chơi 5 phút, tiết 5 10:45-11:30.
///   Chiều: truy bài 14:00-14:15, tiết 1 14:15-15:00, ra chơi 5 phút, tiết 2
///   15:05-15:50, ra chơi 10 phút, tiết 3 16:00-16:45.
///
/// Mọi khoảng nghỉ đều là "ra chơi", đúng như chủ dự án gọi.
///
/// Tiểu học không dùng khung này (tiết 45 phút không hợp với tiểu học) và giữ
/// khung cũ [PeriodSlot.defaultsFor] với tiết 35 phút.
///
/// Tên lưu là chuỗi rỗng, để giao diện hiện nhãn "Khung giờ mặc định" theo
/// ngôn ngữ của máy. Người dùng đặt tên thì tên đó không dịch.
abstract final class BellDefaults {
  /// Mã của khung giờ mặc định trong mỗi hồ sơ. Không đổi sau khi phát hành.
  static const String scheduleId = 'default-bell';

  static const BellSchedule schedule = BellSchedule(
    id: scheduleId,
    name: '',
    sessions: [
      BellSession(
        part: DayPart.morning,
        start: MinuteOfDay(7 * 60 + 15),
        prepMinutes: 15,
        periods: [
          BellPeriod(minutes: 45, gapAfter: 5, recess: true),
          BellPeriod(minutes: 45, gapAfter: 15, recess: true),
          BellPeriod(minutes: 45, gapAfter: 5, recess: true),
          BellPeriod(minutes: 45, gapAfter: 5, recess: true),
          BellPeriod(minutes: 45),
        ],
      ),
      BellSession(
        part: DayPart.afternoon,
        start: MinuteOfDay(14 * 60 + 15),
        prepMinutes: 15,
        periods: [
          BellPeriod(minutes: 45, gapAfter: 5, recess: true),
          BellPeriod(minutes: 45, gapAfter: 10, recess: true),
          BellPeriod(minutes: 45),
        ],
      ),
    ],
  );

  /// Cấp học nào dùng khung giờ mặc định này.
  static bool appliesTo(EducationLevel level) =>
      level != EducationLevel.primary;

  /// Cấu hình khung giờ của hồ sơ mới theo cấp học. Tiểu học: rỗng (khung cũ).
  static BellConfig configFor(EducationLevel level) => appliesTo(level)
      ? const BellConfig(schedules: [schedule], activeId: scheduleId)
      : BellConfig.empty;

  /// Giờ từng tiết của hồ sơ mới, để các màn hình dùng `periods` thấy đúng giờ.
  static List<PeriodSlot> periodsFor(EducationLevel level) => appliesTo(level)
      ? BellCalc.timeline(schedule).toPeriodSlots()
      : PeriodSlot.defaultsFor(level);
}
