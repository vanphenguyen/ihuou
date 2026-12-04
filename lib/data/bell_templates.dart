import '../models/bell_schedule.dart';
import '../models/date_key.dart';
import '../models/enums.dart';

/// Miền của một mẫu khung giờ (BR-25).
enum BellRegion { north, central, south }

/// Mùa của một mẫu. [none] là mẫu không phân mùa (miền Trung, miền Nam).
enum BellSeason { summer, winter, none }

/// Một mẫu khung giờ học có sẵn.
///
/// Mẫu là DỮ LIỆU KHỞI TẠO, bất biến, không ghi xuống máy và không sửa được.
/// Người dùng chọn mẫu thì ứng dụng tạo BẢN SAO ([toSchedule]) lưu trong hồ sơ;
/// sửa mẫu là sửa bản sao đó (BR-25, quy tắc 2).
///
/// Giờ là MẪU THAM KHẢO, không phải quy định (BR-25, mục 25.0): không đặt tên
/// hay mô tả nào nói đây là giờ chính thức.
///
/// Mã [id] không đổi sau khi phát hành, vì bản sao ghi nhớ mẫu gốc.
class BellTemplate {
  const BellTemplate({
    required this.id,
    required this.region,
    required this.season,
    required this.level,
    required this.morningStart,
    required this.afternoonStart,
    required this.periodMinutes,
    this.morningCount = 4,
    this.afternoonCount = 3,
    this.transitionMinutes = 5,
    this.recessAfter = 2,
    this.recessMinutes = 20,
  });

  final String id;
  final BellRegion region;
  final BellSeason season;
  final EducationLevel level;

  /// Giờ vào học tiết đầu buổi sáng và buổi chiều.
  final MinuteOfDay morningStart;
  final MinuteOfDay afternoonStart;

  /// Thời lượng mỗi tiết (phút): 35 tiểu học, 45 THCS và THPT.
  final int periodMinutes;

  final int morningCount;
  final int afternoonCount;

  /// Chuyển tiết giữa hai tiết liền nhau (phút).
  final int transitionMinutes;

  /// Ra chơi lớn sau tiết số mấy của mỗi buổi, và dài bao nhiêu phút.
  final int recessAfter;
  final int recessMinutes;

  /// Dựng khung giờ (bản sao) từ mẫu. [scheduleId] và [name] do chỗ gọi cấp.
  BellSchedule toSchedule({required String scheduleId, required String name}) =>
      BellSchedule(
        id: scheduleId,
        name: name,
        templateId: id,
        sessions: [
          _session(DayPart.morning, morningStart, morningCount),
          _session(DayPart.afternoon, afternoonStart, afternoonCount),
        ],
      );

  BellSession _session(DayPart part, MinuteOfDay start, int count) {
    return BellSession(
      part: part,
      start: start,
      periods: [
        for (var i = 1; i <= count; i++)
          BellPeriod(
            minutes: periodMinutes,
            // Tiết cuối buổi không có khoảng nghỉ phía sau.
            gapAfter: i == count
                ? 0
                : (i == recessAfter ? recessMinutes : transitionMinutes),
            recess: i == recessAfter && i != count,
          ),
      ],
    );
  }
}

/// 12 mẫu khung giờ mặc định (BR-25, mục 25.9).
abstract final class BellTemplates {
  static const MinuteOfDay _north1330 = MinuteOfDay(13 * 60 + 30);
  static const MinuteOfDay _central1300 = MinuteOfDay(13 * 60);

  /// Miền Bắc mùa hè: sáng 07:30 (tiểu học) hoặc 07:15, chiều 13:30.
  /// Miền Bắc mùa đông: buổi sáng muộn hơn đúng 30 phút, buổi chiều giữ nguyên
  /// (KHÔNG dịch giờ chiều).
  /// Miền Trung: sáng 07:00, chiều 13:00.
  /// Miền Nam: giống miền Bắc mùa hè, chỉ là cấu hình tham khảo.
  static const List<BellTemplate> all = [
    // 1-3. Miền Bắc mùa hè.
    BellTemplate(
      id: 'north-summer-primary',
      region: BellRegion.north,
      season: BellSeason.summer,
      level: EducationLevel.primary,
      morningStart: MinuteOfDay(7 * 60 + 30),
      afternoonStart: _north1330,
      periodMinutes: 35,
    ),
    BellTemplate(
      id: 'north-summer-secondary',
      region: BellRegion.north,
      season: BellSeason.summer,
      level: EducationLevel.secondary,
      morningStart: MinuteOfDay(7 * 60 + 15),
      afternoonStart: _north1330,
      periodMinutes: 45,
    ),
    BellTemplate(
      id: 'north-summer-high',
      region: BellRegion.north,
      season: BellSeason.summer,
      level: EducationLevel.highSchool,
      morningStart: MinuteOfDay(7 * 60 + 15),
      afternoonStart: _north1330,
      periodMinutes: 45,
    ),
    // 4-6. Miền Bắc mùa đông: buổi sáng muộn hơn 30 phút.
    BellTemplate(
      id: 'north-winter-primary',
      region: BellRegion.north,
      season: BellSeason.winter,
      level: EducationLevel.primary,
      morningStart: MinuteOfDay(8 * 60),
      afternoonStart: _north1330,
      periodMinutes: 35,
    ),
    BellTemplate(
      id: 'north-winter-secondary',
      region: BellRegion.north,
      season: BellSeason.winter,
      level: EducationLevel.secondary,
      morningStart: MinuteOfDay(7 * 60 + 45),
      afternoonStart: _north1330,
      periodMinutes: 45,
    ),
    BellTemplate(
      id: 'north-winter-high',
      region: BellRegion.north,
      season: BellSeason.winter,
      level: EducationLevel.highSchool,
      morningStart: MinuteOfDay(7 * 60 + 45),
      afternoonStart: _north1330,
      periodMinutes: 45,
    ),
    // 7-9. Miền Trung: không phân mùa.
    BellTemplate(
      id: 'central-primary',
      region: BellRegion.central,
      season: BellSeason.none,
      level: EducationLevel.primary,
      morningStart: MinuteOfDay(7 * 60),
      afternoonStart: _central1300,
      periodMinutes: 35,
    ),
    BellTemplate(
      id: 'central-secondary',
      region: BellRegion.central,
      season: BellSeason.none,
      level: EducationLevel.secondary,
      morningStart: MinuteOfDay(7 * 60),
      afternoonStart: _central1300,
      periodMinutes: 45,
    ),
    BellTemplate(
      id: 'central-high',
      region: BellRegion.central,
      season: BellSeason.none,
      level: EducationLevel.highSchool,
      morningStart: MinuteOfDay(7 * 60),
      afternoonStart: _central1300,
      periodMinutes: 45,
    ),
    // 10-12. Miền Nam: giờ giống miền Bắc mùa hè, không phân mùa.
    BellTemplate(
      id: 'south-primary',
      region: BellRegion.south,
      season: BellSeason.none,
      level: EducationLevel.primary,
      morningStart: MinuteOfDay(7 * 60 + 30),
      afternoonStart: _north1330,
      periodMinutes: 35,
    ),
    BellTemplate(
      id: 'south-secondary',
      region: BellRegion.south,
      season: BellSeason.none,
      level: EducationLevel.secondary,
      morningStart: MinuteOfDay(7 * 60 + 15),
      afternoonStart: _north1330,
      periodMinutes: 45,
    ),
    BellTemplate(
      id: 'south-high',
      region: BellRegion.south,
      season: BellSeason.none,
      level: EducationLevel.highSchool,
      morningStart: MinuteOfDay(7 * 60 + 15),
      afternoonStart: _north1330,
      periodMinutes: 45,
    ),
  ];

  /// Mẫu theo mã, hoặc null nếu không có.
  static BellTemplate? byId(String? id) {
    if (id == null) return null;
    for (final t in all) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Các mẫu khớp bộ lọc. Bỏ qua một tiêu chí (null) thì không lọc theo nó:
  /// người dùng được bỏ qua miền và mùa (BR-25, mục 25.4).
  static List<BellTemplate> filter({
    EducationLevel? level,
    BellRegion? region,
    BellSeason? season,
  }) => [
    for (final t in all)
      if ((level == null || t.level == level) &&
          (region == null || t.region == region) &&
          (season == null || t.season == season))
        t,
  ];
}
