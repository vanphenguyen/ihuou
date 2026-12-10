import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/period_slot.dart';
import '../style/themes.dart';
import 'app_localizations.dart';

/// Đổi các giá trị trong code thành chữ đã dịch.
///
/// Mọi chữ hiển thị đều lấy từ file `.arb` qua đây, nên trong code nghiệp vụ
/// không có câu tiếng Việt hay tiếng Anh nào (BRD 8.6).
extension Labels on AppLocalizations {
  String level(EducationLevel v) => switch (v) {
    EducationLevel.primary => levelPrimary,
    EducationLevel.secondary => levelSecondary,
    EducationLevel.highSchool => levelHighSchool,
  };

  String dayPart(DayPart v) => switch (v) {
    DayPart.morning => partMorning,
    DayPart.afternoon => partAfternoon,
    DayPart.evening => partEvening,
  };

  /// Tên thứ. [weekday] theo quy ước Dart: 1 = thứ Hai ... 7 = Chủ nhật.
  String weekday(int weekday) => switch (weekday) {
    DateTime.monday => weekdayMon,
    DateTime.tuesday => weekdayTue,
    DateTime.wednesday => weekdayWed,
    DateTime.thursday => weekdayThu,
    DateTime.friday => weekdayFri,
    DateTime.saturday => weekdaySat,
    _ => weekdaySun,
  };

  /// Tên thứ viết tắt, dùng cho dải chọn ngày và bảng lịch tuần.
  String weekdayShort(int weekday) => switch (weekday) {
    DateTime.monday => weekdayShortMon,
    DateTime.tuesday => weekdayShortTue,
    DateTime.wednesday => weekdayShortWed,
    DateTime.thursday => weekdayShortThu,
    DateTime.friday => weekdayShortFri,
    DateTime.saturday => weekdayShortSat,
    _ => weekdayShortSun,
  };

  String examKind(ExamKind v) => switch (v) {
    ExamKind.quiz => examKindQuiz,
    ExamKind.periodic => examKindPeriodic,
    ExamKind.midterm => examKindMidterm,
    ExamKind.finalTerm => examKindFinal,
    ExamKind.other => examKindOther,
  };

  String exceptionKind(ScheduleExceptionKind v) => switch (v) {
    ScheduleExceptionKind.dayOff => exceptionKindDayOff,
    ScheduleExceptionKind.partOff => exceptionKindPartOff,
    ScheduleExceptionKind.lessonOff => exceptionKindLessonOff,
    ScheduleExceptionKind.lessonChanged => exceptionKindLessonChanged,
    ScheduleExceptionKind.makeupLesson => exceptionKindMakeup,
  };

  String weekCycleMode(WeekCycleMode v) => switch (v) {
    WeekCycleMode.none => weekCycleNone,
    WeekCycleMode.abWeeks => weekCycleAb,
    WeekCycleMode.oddEven => weekCycleOddEven,
  };

  String weekPattern(WeekPattern v) => switch (v) {
    WeekPattern.every => weekPatternEvery,
    WeekPattern.weekA => weekPatternA,
    WeekPattern.weekB => weekPatternB,
  };

  String recurrence(RecurrenceMode v) => switch (v) {
    RecurrenceMode.once => eventsRepeatOnce,
    RecurrenceMode.weekly => eventsRepeatWeekly,
  };

  /// Tên theme đã dịch. Theme lạ thì trả tên theme mặc định, để giao diện
  /// không bao giờ hiện chuỗi rỗng (BR-20.4).
  /// Mã theme cũ (ocean, blossom...) được đổi sang theme mới trước khi lấy tên.
  String themeName(String id) => switch (ThemeCatalog.resolveId(id)) {
    ThemeCatalog.bloomId => themeBloom,
    ThemeCatalog.explorerId => themeExplorer,
    ThemeCatalog.pixelId => themePixel,
    _ => themeForest,
  };

  /// Mô tả ngắn của theme, hiện dưới tên ở màn Chọn theme. Chỉ theme mới có
  /// mô tả; theme cũ trả null để thẻ của chúng không đổi.
  String? themeNote(String id) => switch (ThemeCatalog.resolveId(id)) {
    ThemeCatalog.pixelId => themePixelNote,
    _ => null,
  };

  String themeGroup(ThemeGroup v) => switch (v) {
    ThemeGroup.calm => themeGroupCalm,
    ThemeGroup.playful => themeGroupPlayful,
    ThemeGroup.modern => themeGroupModern,
    ThemeGroup.nature => themeGroupNature,
  };

  /// Tên môn gợi ý, theo khóa trong [SubjectCatalog].
  ///
  /// Chỉ dùng cho danh mục **gợi ý**. Môn do người dùng tự nhập thì giữ nguyên
  /// chữ người dùng viết, không bao giờ dịch (BRD 2.3).
  String suggestedSubject(String key) => switch (key) {
    'math' => subjectMath,
    'vietnamese' => subjectVietnamese,
    'literature' => subjectLiterature,
    'english' => subjectEnglish,
    'physics' => subjectPhysics,
    'chemistry' => subjectChemistry,
    'biology' => subjectBiology,
    'history' => subjectHistory,
    'geography' => subjectGeography,
    'civics' => subjectCivics,
    'nature_society' => subjectNatureSociety,
    'ethics' => subjectEthics,
    'art' => subjectArt,
    'music' => subjectMusic,
    'pe' => subjectPe,
    'it' => subjectIt,
    'technology' => subjectTechnology,
    'defence' => subjectDefence,
    'local_edu' => subjectLocalEdu,
    'flag_ceremony' => subjectFlagCeremony,
    'homeroom' => subjectHomeroom,
    'experience' => subjectExperience,
    'career' => subjectCareer,
    _ => key,
  };

  /// Tên mẫu giờ học (BR-24).
  String periodTemplate(PeriodTemplate v) => switch (v) {
    PeriodTemplate.standard => periodTemplateStandard,
    PeriodTemplate.recess15After2 => periodTemplate15After2,
    PeriodTemplate.recess30After2 => periodTemplate30After2,
    PeriodTemplate.recess15After3 => periodTemplate15After3,
    PeriodTemplate.noLongRecess => periodTemplateNone,
  };

  String importMode(ImportMode v) => switch (v) {
    ImportMode.merge => receiveModeMerge,
    ImportMode.replace => receiveModeReplace,
  };
}

/// Định dạng ngày, giờ theo ngôn ngữ đang dùng.
///
/// Dùng `intl` với mã ngôn ngữ của app, nên tiếng Việt ra "29/11", tiếng Anh ra
/// "Nov 29" (BRD 8.6: định dạng ngày giờ theo locale).
class Fmt {
  Fmt(this.locale);

  factory Fmt.of(BuildContext context) =>
      Fmt(Localizations.localeOf(context).toLanguageTag());

  final String locale;

  /// Mẫu chuẩn của `intl` cho tiếng Việt viết tắt kiểu "Th 2, 30 thg 11",
  /// người Việt không viết như vậy. Tiếng Việt tự đặt mẫu số: "30/11".
  bool get _vi => locale.toLowerCase().startsWith('vi');

  /// Ngày và tháng, ví dụ 29/11 hoặc Nov 29.
  String dayMonth(DateKey d) =>
      (_vi ? DateFormat('d/M', locale) : DateFormat.MMMd(locale)).format(
        d.toDateTime(),
      );

  /// Ngày đầy đủ, ví dụ 29/11/2026 hoặc November 29, 2026.
  String fullDate(DateKey d) =>
      (_vi ? DateFormat('d/M/y', locale) : DateFormat.yMMMMd(locale)).format(
        d.toDateTime(),
      );

  /// Thứ và ngày, ví dụ Thứ Bảy, 29/11 hoặc Sat, Nov 29.
  String weekdayAndDate(DateKey d) =>
      (_vi ? DateFormat('EEEE, d/M', locale) : DateFormat.MMMEd(locale)).format(
        d.toDateTime(),
      );

  /// Giờ trong ngày. Tiếng Việt dùng 24 giờ, tiếng Anh dùng AM/PM.
  String time(MinuteOfDay m) {
    final dt = DateTime(2000, 1, 1, m.hour, m.minute);
    return DateFormat.jm(locale).format(dt);
  }

  /// Khoảng giờ của một tiết, ví dụ 07:00 – 07:45.
  String timeRange(MinuteOfDay from, MinuteOfDay to) =>
      '${time(from)} – ${time(to)}';

  /// Tên tháng và năm, dùng cho tiêu đề lịch.
  String monthYear(DateKey d) =>
      DateFormat.yMMMM(locale).format(d.toDateTime());
}
