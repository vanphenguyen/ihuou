// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appName => 'iHuou';

  @override
  String get appTagline => 'Thời khóa biểu, bài tập, lịch kiểm tra';

  @override
  String get actionSave => 'Lưu';

  @override
  String get actionCancel => 'Hủy';

  @override
  String get formDiscardTitle => 'Bỏ thay đổi?';

  @override
  String get formDiscardMessage => 'Chữ bạn vừa nhập sẽ không được lưu.';

  @override
  String get formDiscardConfirm => 'Bỏ';

  @override
  String get formKeepEditing => 'Tiếp tục sửa';

  @override
  String get actionDelete => 'Xóa';

  @override
  String get actionEdit => 'Sửa';

  @override
  String get actionAdd => 'Thêm';

  @override
  String get actionConfirm => 'Đồng ý';

  @override
  String get actionCopy => 'Sao chép';

  @override
  String get actionShare => 'Chia sẻ';

  @override
  String get actionCopied => 'Đã sao chép';

  @override
  String get actionToday => 'Hôm nay';

  @override
  String get tabTimetable => 'Thời khóa biểu';

  @override
  String get welcomeTitle => 'Chào bạn';

  @override
  String get welcomeBody =>
      'iHuou giúp bạn giữ thời khóa biểu, bài tập và lịch kiểm tra ở cùng một chỗ. Mọi thứ nằm trên máy của bạn, không cần tài khoản, không cần mạng.';

  @override
  String get welcomeCreateProfile => 'Tạo hồ sơ của tôi';

  @override
  String get welcomeTrySample => 'Xem thử bằng dữ liệu mẫu';

  @override
  String get welcomeSampleNote =>
      'Dữ liệu mẫu là hồ sơ giả lập để bạn xem trước giao diện. Bạn xóa được bất cứ lúc nào.';

  @override
  String get profileTitle => 'Hồ sơ học sinh';

  @override
  String get profileNew => 'Hồ sơ mới';

  @override
  String get profileName => 'Tên gọi';

  @override
  String get profileNameHint => 'Tên thường gọi là được';

  @override
  String get profileNameHelp =>
      'Không cần ghi tên thật. Tên này chỉ hiện trên máy của bạn.';

  @override
  String get profileGrade => 'Lớp';

  @override
  String get profileClassName => 'Tên lớp';

  @override
  String get profileClassNameHint => 'Ví dụ: 10I';

  @override
  String get profileSchool => 'Trường';

  @override
  String get profileSchoolHint => 'Ví dụ: THPT Triệu Quang Phục';

  @override
  String get profileLevel => 'Cấp học';

  @override
  String get profileSwitch => 'Đổi hồ sơ';

  @override
  String get profileManage => 'Quản lý hồ sơ';

  @override
  String get profileEmptyName => 'Bạn chưa nhập tên gọi.';

  @override
  String get profileDeleteTitle => 'Xóa hồ sơ này?';

  @override
  String profileDeleteBody(String name) {
    return 'Xóa hồ sơ $name là xóa luôn thời khóa biểu, bài tập, lịch kiểm tra và mọi dữ liệu khác của hồ sơ đó. Việc này không lấy lại được.';
  }

  @override
  String get profileDeleteLast =>
      'Đây là hồ sơ duy nhất. Xóa xong app sẽ trở về màn hình chào.';

  @override
  String profileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hồ sơ',
    );
    return '$_temp0';
  }

  @override
  String get levelPrimary => 'Tiểu học';

  @override
  String get levelSecondary => 'THCS';

  @override
  String get levelHighSchool => 'THPT';

  @override
  String gradeLabel(int grade) {
    return 'Lớp $grade';
  }

  @override
  String get weekdayMon => 'Thứ Hai';

  @override
  String get weekdayTue => 'Thứ Ba';

  @override
  String get weekdayWed => 'Thứ Tư';

  @override
  String get weekdayThu => 'Thứ Năm';

  @override
  String get weekdayFri => 'Thứ Sáu';

  @override
  String get weekdaySat => 'Thứ Bảy';

  @override
  String get weekdaySun => 'Chủ nhật';

  @override
  String get weekdayShortMon => 'T2';

  @override
  String get weekdayShortTue => 'T3';

  @override
  String get weekdayShortWed => 'T4';

  @override
  String get weekdayShortThu => 'T5';

  @override
  String get weekdayShortFri => 'T6';

  @override
  String get weekdayShortSat => 'T7';

  @override
  String get weekdayShortSun => 'CN';

  @override
  String get partMorning => 'Buổi sáng';

  @override
  String get partAfternoon => 'Buổi chiều';

  @override
  String get partEvening => 'Buổi tối';

  @override
  String periodLabel(int index) {
    return 'Tiết $index';
  }

  @override
  String periodShort(int index) {
    return 'Tiết $index';
  }

  @override
  String get todayGreeting => 'Lịch hôm nay';

  @override
  String get todayNoSchool => 'Hôm nay không có tiết nào.';

  @override
  String get todayDayOff => 'Hôm nay nghỉ học';

  @override
  String todayLessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tiết',
      zero: 'Không có tiết',
    );
    return '$_temp0';
  }

  @override
  String get todayDueSoon => 'Sắp đến hạn';

  @override
  String get todayBringToday => 'Hôm nay cần mang';

  @override
  String get todayNothingToBring => 'Không có gì phải mang thêm.';

  @override
  String get todayAllDone => 'Xong hết bài rồi.';

  @override
  String get timetableWeekView => 'Tuần';

  @override
  String get timetableDayView => 'Ngày';

  @override
  String get timetableEmpty => 'Chưa có tiết nào trong tuần này.';

  @override
  String get timetableEmptyHint =>
      'Bấm Thêm tiết để xếp lịch, hoặc vào Khác > Nhận thời khóa biểu để dùng lịch bạn bè gửi.';

  @override
  String get timetableAddLesson => 'Thêm tiết';

  @override
  String get timetableEditLesson => 'Sửa tiết học';

  @override
  String get timetableFreePeriod => 'Tiết trống';

  @override
  String timetableWeekOf(String start, String end) {
    return 'Tuần $start – $end';
  }

  @override
  String get timetableThisWeek => 'Tuần này';

  @override
  String get timetableNextWeek => 'Tuần sau';

  @override
  String get timetablePrevWeek => 'Tuần trước';

  @override
  String get timetableCopyDay => 'Chép lịch sang ngày khác';

  @override
  String timetableCopiedDay(String day) {
    return 'Đã chép lịch ngày $day.';
  }

  @override
  String get timetableSlotTaken =>
      'Tiết này đã có môn khác. Chọn tiết khác hoặc xóa môn cũ trước.';

  @override
  String get lessonSubject => 'Môn học';

  @override
  String get lessonTeacher => 'Giáo viên';

  @override
  String get lessonRoom => 'Phòng học';

  @override
  String get lessonNote => 'Ghi chú';

  @override
  String get lessonWeekday => 'Thứ';

  @override
  String get lessonPart => 'Buổi';

  @override
  String get lessonPeriod => 'Tiết';

  @override
  String get lessonPickSubject => 'Chọn môn học';

  @override
  String get lessonNoSubjectYet =>
      'Bạn chưa có môn học nào. Thêm môn trước đã.';

  @override
  String get lessonStatusChanged => 'Đã đổi';

  @override
  String get lessonStatusCancelled => 'Nghỉ';

  @override
  String get lessonStatusMakeup => 'Học bù';

  @override
  String lessonChangedFrom(String subject) {
    return 'Lịch gốc: $subject';
  }

  @override
  String get subjectsTitle => 'Môn học';

  @override
  String get subjectsAdd => 'Thêm môn';

  @override
  String get subjectsEdit => 'Sửa môn học';

  @override
  String get subjectsName => 'Tên môn';

  @override
  String get subjectsShortName => 'Tên viết tắt';

  @override
  String get subjectsShortNameHelp =>
      'Dùng cho ô lịch hẹp, ví dụ Lý, Văn, GDTC. Để trống thì ô lịch hiện tên đầy đủ.';

  @override
  String get subjectsColor => 'Màu nhận diện';

  @override
  String get subjectColorBlue => 'Xanh dương';

  @override
  String get subjectColorIndigo => 'Chàm';

  @override
  String get subjectColorTeal => 'Xanh lơ';

  @override
  String get subjectColorMint => 'Bạc hà';

  @override
  String get subjectColorGreen => 'Xanh lá';

  @override
  String get subjectColorYellow => 'Vàng';

  @override
  String get subjectColorOrange => 'Cam';

  @override
  String get subjectColorRed => 'Đỏ';

  @override
  String get subjectColorPink => 'Hồng';

  @override
  String get subjectColorPurple => 'Tím';

  @override
  String get subjectColorBrown => 'Nâu';

  @override
  String subjectsSuggested(String level) {
    return 'Môn thường học ở $level';
  }

  @override
  String get subjectsEmpty => 'Chưa có môn học nào.';

  @override
  String subjectsDeleteTitle(String name) {
    return 'Xóa môn $name?';
  }

  @override
  String get subjectsDeleteBody =>
      'Các tiết của môn này trên thời khóa biểu cũng bị xóa. Bài tập của môn vẫn còn, nhưng sẽ ghi là \"Chưa có môn\".';

  @override
  String subjectsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Đang có $count tiết',
      zero: 'Chưa xếp vào tiết nào',
    );
    return '$_temp0';
  }

  @override
  String get subjectMath => 'Toán';

  @override
  String get subjectVietnamese => 'Tiếng Việt';

  @override
  String get subjectLiterature => 'Ngữ văn';

  @override
  String get subjectEnglish => 'Tiếng Anh';

  @override
  String get subjectPhysics => 'Vật lí';

  @override
  String get subjectChemistry => 'Hóa học';

  @override
  String get subjectBiology => 'Sinh học';

  @override
  String get subjectHistory => 'Lịch sử';

  @override
  String get subjectGeography => 'Địa lí';

  @override
  String get subjectCivics => 'Giáo dục công dân';

  @override
  String get subjectNatureSociety => 'Tự nhiên và Xã hội';

  @override
  String get subjectEthics => 'Đạo đức';

  @override
  String get subjectArt => 'Mĩ thuật';

  @override
  String get subjectMusic => 'Âm nhạc';

  @override
  String get subjectPe => 'Giáo dục thể chất';

  @override
  String get subjectIt => 'Tin học';

  @override
  String get subjectTechnology => 'Công nghệ';

  @override
  String get subjectDefence => 'Giáo dục quốc phòng và an ninh';

  @override
  String get subjectExperience => 'Hoạt động trải nghiệm';

  @override
  String get subjectCareer => 'Hướng nghiệp';

  @override
  String get homeworkTitle => 'Bài tập';

  @override
  String get homeworkAdd => 'Thêm bài tập';

  @override
  String get homeworkEdit => 'Sửa bài tập';

  @override
  String get homeworkWhat => 'Phải làm gì';

  @override
  String get homeworkWhatHint => 'Ví dụ: Làm bài 3 trang 47';

  @override
  String get homeworkDetail => 'Ghi thêm';

  @override
  String get homeworkDue => 'Hạn nộp';

  @override
  String get homeworkAssigned => 'Ngày giao';

  @override
  String get homeworkDone => 'Đã làm xong';

  @override
  String get homeworkTodo => 'Chưa làm';

  @override
  String get homeworkOverdue => 'Quá hạn';

  @override
  String get homeworkDueToday => 'Hạn hôm nay';

  @override
  String get homeworkDueTomorrow => 'Hạn ngày mai';

  @override
  String homeworkDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Còn $days ngày',
    );
    return '$_temp0';
  }

  @override
  String homeworkOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Quá hạn $days ngày',
    );
    return '$_temp0';
  }

  @override
  String get homeworkFilterAll => 'Tất cả';

  @override
  String get homeworkFilterDone => 'Đã xong';

  @override
  String get examsTitle => 'Kiểm tra';

  @override
  String get examsAdd => 'Thêm lịch kiểm tra';

  @override
  String get examsEdit => 'Sửa lịch kiểm tra';

  @override
  String get examsKind => 'Loại bài';

  @override
  String get examsDate => 'Ngày kiểm tra';

  @override
  String get examsTime => 'Giờ bắt đầu';

  @override
  String get examsRoom => 'Phòng thi';

  @override
  String get examsScope => 'Nội dung ôn';

  @override
  String get examsScopeHint => 'Ví dụ: Chương 1 và chương 2';

  @override
  String get examsEmpty => 'Chưa có lịch kiểm tra nào.';

  @override
  String get examsEmptyHint => 'Ghi lịch kiểm tra để app nhắc bạn ôn trước.';

  @override
  String get examsPast => 'Đã qua';

  @override
  String get examsUpcoming => 'Sắp tới';

  @override
  String examsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Còn $days ngày',
      one: 'Ngày mai',
      zero: 'Hôm nay',
    );
    return '$_temp0';
  }

  @override
  String get examKindQuiz => 'Kiểm tra 15 phút';

  @override
  String get examKindPeriodic => 'Kiểm tra 1 tiết';

  @override
  String get examKindMidterm => 'Kiểm tra giữa kỳ';

  @override
  String get examKindFinal => 'Kiểm tra cuối kỳ';

  @override
  String get examKindOther => 'Khác';

  @override
  String get exceptionsTitle => 'Thay đổi lịch';

  @override
  String get exceptionsAdd => 'Thêm thay đổi';

  @override
  String get exceptionsEmpty => 'Chưa khai báo thay đổi nào.';

  @override
  String get exceptionsEmptyHint =>
      'Dùng mục này khi trường cho nghỉ, đổi tiết hoặc xếp học bù. Thời khóa biểu gốc vẫn được giữ nguyên.';

  @override
  String get exceptionsKind => 'Loại thay đổi';

  @override
  String get exceptionsFrom => 'Từ ngày';

  @override
  String get exceptionsTo => 'Đến ngày';

  @override
  String get exceptionsToHelp => 'Để trống nếu chỉ áp dụng một ngày.';

  @override
  String get exceptionsReason => 'Lý do';

  @override
  String get exceptionsReasonHint => 'Ví dụ: Nghỉ lễ, trường họp';

  @override
  String get exceptionsNewSubject => 'Môn học thay thế';

  @override
  String get exceptionKindDayOff => 'Nghỉ cả ngày';

  @override
  String get exceptionKindPartOff => 'Nghỉ một buổi';

  @override
  String get exceptionKindLessonOff => 'Nghỉ một tiết';

  @override
  String get exceptionKindLessonChanged => 'Đổi tiết';

  @override
  String get exceptionKindMakeup => 'Học bù';

  @override
  String exceptionsAppliesOneDay(String date) {
    return 'Ngày $date';
  }

  @override
  String exceptionsAppliesRange(String from, String to) {
    return 'Từ $from đến $to';
  }

  @override
  String get eventsTitle => 'Lịch riêng';

  @override
  String get eventsAdd => 'Thêm hoạt động';

  @override
  String get eventsEdit => 'Sửa hoạt động';

  @override
  String get eventsName => 'Tên hoạt động';

  @override
  String get eventsNameHint => 'Ví dụ: Học thêm Toán, Bóng rổ';

  @override
  String get eventsPlace => 'Địa điểm';

  @override
  String get eventsStart => 'Bắt đầu';

  @override
  String get eventsEnd => 'Kết thúc';

  @override
  String get eventsRepeat => 'Lặp lại';

  @override
  String get eventsRepeatOnce => 'Một lần';

  @override
  String get eventsRepeatWeekly => 'Hằng tuần';

  @override
  String get eventsEmpty => 'Chưa có hoạt động nào.';

  @override
  String get eventsEmptyHint =>
      'Ghi lịch học thêm, câu lạc bộ hay sinh hoạt gia đình vào đây. Chúng hiện cùng lịch học nhưng không nằm trong thời khóa biểu.';

  @override
  String get eventsEndBeforeStart => 'Giờ kết thúc phải sau giờ bắt đầu.';

  @override
  String get suppliesTitle => 'Sách vở cần mang';

  @override
  String get suppliesAdd => 'Thêm đồ dùng';

  @override
  String get suppliesEdit => 'Sửa đồ dùng';

  @override
  String get suppliesName => 'Tên đồ dùng';

  @override
  String get suppliesNameHint => 'Ví dụ: Sách Toán, thước kẻ';

  @override
  String get suppliesQuantity => 'Số lượng';

  @override
  String get suppliesForSubject => 'Dùng cho môn';

  @override
  String get suppliesForDay => 'Cần vào thứ';

  @override
  String get suppliesEveryDay => 'Ngày nào cũng mang';

  @override
  String get suppliesPacked => 'Đã chuẩn bị';

  @override
  String get suppliesEmpty => 'Chưa có gì trong danh sách.';

  @override
  String get suppliesEmptyHint =>
      'Ghi những thứ hay quên vào đây, app nhắc theo từng ngày học.';

  @override
  String get suppliesSuggest => 'Gợi ý theo thời khóa biểu';

  @override
  String get suppliesSuggestBody =>
      'App có thể tạo sẵn danh sách sách vở theo các môn học trong tuần. Bạn sửa lại được sau.';

  @override
  String suppliesPackedCount(int done, int total) {
    return 'Đã chuẩn bị $done/$total';
  }

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLanguageSystem => 'Theo máy';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTheme => 'Giao diện';

  @override
  String get settingsThemePick => 'Chọn giao diện';

  @override
  String get settingsFirstWeekday => 'Ngày đầu tuần';

  @override
  String get settingsShowEvening => 'Hiện buổi tối';

  @override
  String get settingsShowEveningHelp =>
      'Bật nếu bạn có tiết học hoặc hoạt động buổi tối.';

  @override
  String get settingsPeriods => 'Khung giờ các tiết';

  @override
  String get settingsPeriodsHelp =>
      'Mỗi trường một khung giờ khác nhau. Sửa cho đúng trường của bạn.';

  @override
  String get settingsWeekCycle => 'Chu kỳ tuần';

  @override
  String get settingsSchoolYear => 'Năm học';

  @override
  String get settingsReminders => 'Nhắc nhở';

  @override
  String get settingsAbout => 'Về iHuou';

  @override
  String get settingsPrivacy => 'Quyền riêng tư';

  @override
  String get settingsPrivacyBody =>
      'iHuou không thu thập dữ liệu, không có tài khoản và không gửi gì ra ngoài. Mọi thứ bạn nhập chỉ nằm trên máy này.';

  @override
  String get settingsResetTitle => 'Khôi phục cài đặt mặc định?';

  @override
  String get settingsResetBody =>
      'Các lựa chọn hiển thị, nhắc nhở và khung giờ trở về như ban đầu. Mọi khung giờ bạn đã tạo hoặc sửa trong \"Khung giờ theo trường\" sẽ bị xóa, kể cả mốc đổi mùa và khung giờ theo thứ. Thời khóa biểu, bài tập và lịch kiểm tra vẫn còn.';

  @override
  String get settingsReset => 'Khôi phục cài đặt mặc định';

  @override
  String get themeGroupCalm => 'Nhẹ nhàng';

  @override
  String get themeGroupPlayful => 'Tươi vui';

  @override
  String get themeGroupModern => 'Hiện đại';

  @override
  String get themeGroupNature => 'Thiên nhiên';

  @override
  String get themePreview => 'Xem trước';

  @override
  String get themeApplied => 'Đã đổi giao diện.';

  @override
  String get themeSavedPerProfile => 'Mỗi hồ sơ giữ giao diện riêng.';

  @override
  String get weekCycleTitle => 'Chu kỳ tuần';

  @override
  String get weekCycleNone => 'Mọi tuần giống nhau';

  @override
  String get weekCycleAb => 'Tuần A và tuần B';

  @override
  String get weekCycleOddEven => 'Tuần chẵn và tuần lẻ';

  @override
  String get weekCycleHelp =>
      'Chọn mục này nếu trường bạn xếp lịch hai tuần khác nhau rồi lặp lại.';

  @override
  String get weekCycleAnchor => 'Tuần A bắt đầu từ';

  @override
  String get weekCycleAnchorHelp =>
      'Chọn một ngày trong tuần được tính là tuần A. Các tuần sau tự tính theo mốc này.';

  @override
  String get weekCycleNeedsAnchor => 'Bạn cần chọn mốc tuần A trước.';

  @override
  String get weekPatternEvery => 'Mọi tuần';

  @override
  String get weekPatternA => 'Tuần A';

  @override
  String get weekPatternB => 'Tuần B';

  @override
  String get weekCycleNowA => 'Tuần này là tuần A';

  @override
  String get weekCycleNowB => 'Tuần này là tuần B';

  @override
  String get yearTitle => 'Năm học';

  @override
  String get yearAdd => 'Thêm năm học';

  @override
  String get yearName => 'Tên năm học';

  @override
  String get yearNameHint => 'Ví dụ: 2026-2027';

  @override
  String get yearStart => 'Bắt đầu';

  @override
  String get yearEnd => 'Kết thúc';

  @override
  String get yearTerms => 'Học kỳ';

  @override
  String get yearTermAdd => 'Thêm học kỳ';

  @override
  String get yearTermName => 'Tên học kỳ';

  @override
  String get yearTermNameHint => 'Ví dụ: Học kỳ I';

  @override
  String get yearActive => 'Đang dùng';

  @override
  String get yearSetActive => 'Dùng năm học này';

  @override
  String get yearEmpty => 'Chưa khai báo năm học nào.';

  @override
  String get yearEmptyHint =>
      'Khai báo năm học để sau này xem lại dữ liệu các năm trước.';

  @override
  String get yearEndBeforeStart => 'Ngày kết thúc phải sau ngày bắt đầu.';

  @override
  String get remindersTitle => 'Nhắc nhở';

  @override
  String get remindersNextLesson => 'Nhắc trước mỗi tiết';

  @override
  String get remindersNextLessonHelp =>
      'Mục này nhắc nhiều lần trong ngày. Phần lớn mọi người để tắt.';

  @override
  String get remindersTomorrow => 'Nhắc lịch học ngày mai';

  @override
  String get remindersHomework => 'Nhắc bài tập đến hạn';

  @override
  String get remindersExams => 'Nhắc lịch kiểm tra';

  @override
  String get remindersChanges => 'Nhắc khi lịch thay đổi';

  @override
  String remindersMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Trước $minutes phút',
    );
    return '$_temp0';
  }

  @override
  String remindersDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Trước $days ngày',
      one: 'Trước 1 ngày',
      zero: 'Đúng ngày',
    );
    return '$_temp0';
  }

  @override
  String remindersAtTime(String time) {
    return 'Nhắc lúc $time';
  }

  @override
  String get remindersPermissionTitle => 'Cho phép thông báo';

  @override
  String get remindersPermissionBody =>
      'iHuou cần quyền thông báo để nhắc bạn. Lời nhắc được tạo ngay trên máy, không gửi gì ra ngoài.';

  @override
  String get remindersPermissionDenied =>
      'Bạn đã tắt thông báo cho iHuou. Mở Cài đặt của máy để bật lại.';

  @override
  String get remindersOpenSettings => 'Mở Cài đặt';

  @override
  String get shareTitle => 'Chia sẻ thời khóa biểu';

  @override
  String get shareIntro => 'Gửi thời khóa biểu cho bạn bè hoặc sang máy khác.';

  @override
  String get shareByCode => 'Chuỗi mã';

  @override
  String get shareByFile => 'File';

  @override
  String get shareQrHelp =>
      'Người nhận mở iHuou, vào Khác > Nhận thời khóa biểu rồi dán mã chia sẻ.';

  @override
  String get shareCodeHelp =>
      'Sao chép chuỗi này rồi gửi qua tin nhắn. Người nhận dán vào Khác > Nhận thời khóa biểu.';

  @override
  String get shareFileHelp =>
      'Gửi file qua AirDrop, Zalo, email hay bất cứ cách nào bạn muốn.';

  @override
  String get shareNothingToShare =>
      'Thời khóa biểu còn trống, chưa có gì để chia sẻ.';

  @override
  String get sharePrivacyNote =>
      'Bản chia sẻ không mang tên học sinh, tên trường, ghi chú riêng hay ảnh đại diện. Tên giáo viên chỉ được gửi khi bạn bật công tắc bên dưới.';

  @override
  String get receiveTitle => 'Nhận thời khóa biểu';

  @override
  String get receiveIntro =>
      'Dán chuỗi mã hoặc chọn file người khác gửi cho bạn. App cho xem trước, bạn đồng ý thì mới nhập.';

  @override
  String get receivePasteCode => 'Dán chuỗi mã';

  @override
  String get receivePickFile => 'Chọn file';

  @override
  String get receivePreviewTitle => 'Xem trước';

  @override
  String receivePreviewLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tiết học',
    );
    return '$_temp0';
  }

  @override
  String receivePreviewSubjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count môn học',
    );
    return '$_temp0';
  }

  @override
  String get receiveIntoProfile => 'Nhập vào hồ sơ';

  @override
  String get receiveMode => 'Cách nhập';

  @override
  String get receiveModeMerge => 'Thêm vào lịch đang có';

  @override
  String get receiveModeMergeHelp =>
      'Giữ nguyên các tiết hiện tại, chỉ thêm tiết chưa có.';

  @override
  String get receiveModeReplace => 'Thay toàn bộ lịch';

  @override
  String get receiveModeReplaceHelp =>
      'Xóa thời khóa biểu đang có của hồ sơ này rồi dùng lịch mới.';

  @override
  String get receiveConfirm => 'Nhập dữ liệu';

  @override
  String get receiveDone => 'Đã nhập xong.';

  @override
  String get receiveErrorNotReadable =>
      'Không đọc được nội dung này. Có thể chuỗi mã bị thiếu một đoạn khi chép.';

  @override
  String get receiveErrorEmpty => 'Nội dung này không có thời khóa biểu nào.';

  @override
  String get receiveErrorTooNew =>
      'Nội dung này được tạo bằng bản iHuou mới hơn. Hãy cập nhật app rồi thử lại.';

  @override
  String get backupTitle => 'Sao lưu và khôi phục';

  @override
  String get backupIntro =>
      'Bản sao lưu chứa toàn bộ dữ liệu của mọi hồ sơ: thời khóa biểu, bài tập, lịch kiểm tra, lịch riêng, sách vở và cài đặt.';

  @override
  String get backupExport => 'Lưu bản sao ra file';

  @override
  String get backupImport => 'Khôi phục từ file';

  @override
  String get backupExportDone => 'Đã tạo file sao lưu.';

  @override
  String get backupWarning =>
      'Bản sao lưu có đầy đủ thông tin bạn đã nhập, kể cả tên và tên trường. Giữ file ở nơi riêng tư, đừng gửi cho người lạ.';

  @override
  String get backupNoCloudNote =>
      'iHuou không có máy chủ nên không tự sao lưu được. Bạn tự giữ file này.';

  @override
  String get backupRestoreTitle => 'Khôi phục dữ liệu?';

  @override
  String get backupRestoreBody =>
      'Toàn bộ dữ liệu đang có trên máy, của mọi hồ sơ, sẽ bị thay bằng dữ liệu trong file. Việc này không hoàn tác được.';

  @override
  String get backupRestoreDone => 'Đã khôi phục dữ liệu.';

  @override
  String backupProfilesInFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'File này có $count hồ sơ',
    );
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Xuất và in';

  @override
  String get exportIntro =>
      'Tạo ảnh hoặc file PDF thời khóa biểu để xem khi không có mạng, gửi cho người khác hoặc in ra dán ở góc học tập.';

  @override
  String get exportImage => 'Lưu thành ảnh';

  @override
  String get exportPdf => 'Lưu thành PDF';

  @override
  String get exportRangeDay => 'Một ngày';

  @override
  String get exportRangeWeek => 'Cả tuần';

  @override
  String get exportIncludeQr => 'Kèm mã QR chia sẻ';

  @override
  String get exportDone => 'Đã tạo file.';

  @override
  String get exportFailed => 'Không tạo được file. Thử lại một lần nữa.';

  @override
  String get emptyNoData => 'Chưa có gì ở đây.';

  @override
  String get errorSomethingWrong => 'Có lỗi xảy ra. Thử lại một lần nữa.';

  @override
  String get errorRequiredField => 'Chỗ này không được để trống.';

  @override
  String get validationPickSubject => 'Bạn chưa chọn môn học.';

  @override
  String get validationPickDate => 'Bạn chưa chọn ngày.';

  @override
  String get sampleStudentName => 'Hoàng Thu Hương';

  @override
  String get sampleClassName => '10I';

  @override
  String get sampleSchoolName => 'THPT Triệu Quang Phục';

  @override
  String get settingsProfileSectionHelp =>
      'Chỉ áp dụng cho hồ sơ đang mở. Hồ sơ khác giữ lựa chọn riêng.';

  @override
  String get periodsAdd => 'Thêm tiết vào buổi này';

  @override
  String periodsDeleteTitle(int index) {
    return 'Xóa tiết $index?';
  }

  @override
  String get yearDeleteTitle => 'Xóa năm học này?';

  @override
  String get yearDeleteBody =>
      'Chỉ năm học này và các học kỳ của nó bị xóa. Thời khóa biểu, bài tập và lịch kiểm tra bạn đã ghi vẫn còn nguyên.';

  @override
  String get yearTermDeleteTitle => 'Xóa học kỳ này?';

  @override
  String get yearTermDeleteBody =>
      'Học kỳ bị xóa khỏi năm học. Dữ liệu học tập trong khoảng thời gian đó vẫn còn.';

  @override
  String get yearTermEmpty => 'Chưa chia học kỳ.';

  @override
  String get valueNotSet => 'Chưa chọn';

  @override
  String get subjectNone => 'Chưa có môn';

  @override
  String get profileNeedOneHint => 'Bạn cần tạo hồ sơ học sinh trước đã.';

  @override
  String get actionPreviousDay => 'Ngày trước';

  @override
  String get actionNextDay => 'Ngày sau';

  @override
  String get validationPickWeekday => 'Bạn chưa chọn thứ.';

  @override
  String get lessonWeekPattern => 'Áp dụng cho tuần';

  @override
  String get timetableDayOff => 'Được nghỉ';

  @override
  String get timetableDeleteLessonTitle => 'Xóa tiết này?';

  @override
  String get timetableDeleteLessonBody =>
      'Tiết này bị xóa khỏi thời khóa biểu hằng tuần. Bài tập và lịch kiểm tra của môn đó vẫn còn.';

  @override
  String get timetableCopyFrom => 'Chép từ thứ';

  @override
  String get timetableCopyTo => 'Chép sang thứ';

  @override
  String timetableCopyConfirmTitle(String day) {
    return 'Chép lịch sang $day?';
  }

  @override
  String get timetableCopyConfirmBody =>
      'Các tiết đang có trong ngày đó sẽ bị thay bằng các tiết vừa chép.';

  @override
  String get timetableCopyEmptySource =>
      'Ngày bạn chọn chưa có tiết nào để chép. Hãy chọn ngày khác.';

  @override
  String get homeworkDeleteTitle => 'Xóa bài tập này?';

  @override
  String get homeworkDeleteBody =>
      'Bài tập bị xóa khỏi danh sách và không còn được nhắc.';

  @override
  String get examsDeleteTitle => 'Xóa bài kiểm tra này?';

  @override
  String get examsDeleteBody =>
      'Bài kiểm tra bị xóa khỏi danh sách và không còn được nhắc.';

  @override
  String get remindersUseDefault => 'Theo cài đặt chung';

  @override
  String get eventsDate => 'Ngày';

  @override
  String get eventsDeleteTitle => 'Xóa hoạt động này?';

  @override
  String get eventsDeleteBody =>
      'Hoạt động bị xóa khỏi lịch riêng. Thời khóa biểu ở trường không thay đổi.';

  @override
  String get exceptionsDeleteTitle => 'Bỏ thay đổi này?';

  @override
  String get exceptionsDeleteBody =>
      'Ngày đó sẽ trở lại đúng thời khóa biểu hằng tuần.';

  @override
  String get suppliesAllItems => 'Tất cả đồ dùng';

  @override
  String get suppliesBindingHint => 'Để trống nếu ngày nào cũng cần mang.';

  @override
  String get suppliesEveryDayHint => 'Cần mang hằng ngày';

  @override
  String suppliesBoundSubject(String subject) {
    return 'Theo môn $subject';
  }

  @override
  String suppliesBoundDay(String day) {
    return 'Cần vào $day';
  }

  @override
  String get suppliesPackedResetsDaily =>
      'Dấu \"Đã chuẩn bị\" tự bỏ khi sang ngày mới.';

  @override
  String get suppliesDeleteTitle => 'Xóa đồ dùng này?';

  @override
  String get suppliesDeleteBody => 'Đồ dùng bị xóa khỏi danh sách cần mang.';

  @override
  String notifLessonTitle(String subject) {
    return 'Sắp tới tiết $subject';
  }

  @override
  String notifLessonBody(int period, String time) {
    return 'Tiết $period bắt đầu lúc $time.';
  }

  @override
  String get notifTomorrowTitle => 'Lịch học ngày mai';

  @override
  String notifTomorrowBody(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mai có $count tiết, bắt đầu lúc $time.',
      one: 'Mai có 1 tiết, bắt đầu lúc $time.',
    );
    return '$_temp0';
  }

  @override
  String get notifHomeworkTitle => 'Bài tập sắp đến hạn';

  @override
  String notifHomeworkBody(String subject, String title) {
    return '$subject: $title';
  }

  @override
  String notifExamTitle(String subject) {
    return 'Sắp kiểm tra $subject';
  }

  @override
  String get notifExamBody => 'Nhớ ôn bài trước nhé.';

  @override
  String get notifChangeTitle => 'Mai lịch học có thay đổi';

  @override
  String get notifChangeBody => 'Mở iHuou xem lại cho chắc.';

  @override
  String get navHome => 'Trang chủ';

  @override
  String get navSchedule => 'Lịch học';

  @override
  String get navTasks => 'Việc cần làm';

  @override
  String get navMore => 'Khác';

  @override
  String get themeForest => 'Khu rừng nhỏ';

  @override
  String get themeBloom => 'Vườn hoa xinh';

  @override
  String get themeExplorer => 'Nhà thám hiểm';

  @override
  String get themePixel => 'Pixel Pop';

  @override
  String get themePixelNote =>
      'Góc vuông, viền đậm, chữ pixel như trò chơi điện tử xưa.';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get themeInUse => 'Đang dùng';

  @override
  String get homeHello => 'Xin chào!';

  @override
  String homeLessonsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hôm nay có $count tiết',
      zero: 'Hôm nay không có tiết',
    );
    return '$_temp0';
  }

  @override
  String homeLessonsOnDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Có $count tiết',
      zero: 'Không có tiết nào',
    );
    return '$_temp0';
  }

  @override
  String homeNextAt(String subject, String time) {
    return 'Tiếp theo: $subject lúc $time';
  }

  @override
  String get homeDoneForToday => 'Hôm nay học xong rồi!';

  @override
  String get homeSeeWeek => 'Xem tuần';

  @override
  String get homeSeeAll => 'Tất cả việc';

  @override
  String get lessonNow => 'Đang học';

  @override
  String get tasksGroupSoon => 'Hôm nay và ngày mai';

  @override
  String get tasksGroupThisWeek => 'Tuần này';

  @override
  String get tasksGroupLater => 'Sau này';

  @override
  String get tasksEmpty => 'Chưa có việc nào cần làm.';

  @override
  String get tasksEmptyHint =>
      'Ghi bài tập hoặc lịch kiểm tra vào đây để khỏi quên.';

  @override
  String tasksDue(String when) {
    return 'Hạn: $when';
  }

  @override
  String tasksReview(String scope) {
    return 'Ôn: $scope';
  }

  @override
  String timetableBreak(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Ra chơi $minutes phút',
    );
    return '$_temp0';
  }

  @override
  String timetableWeekNumber(int week) {
    return 'Tuần $week';
  }

  @override
  String get timetablePrevDay => 'Ngày trước';

  @override
  String get timetableNextDay => 'Ngày sau';

  @override
  String get moreStudy => 'Học tập';

  @override
  String get moreShareData => 'Chia sẻ và dữ liệu';

  @override
  String get moreProfileActions => 'Đổi hồ sơ · Thêm hồ sơ';

  @override
  String get moreOtherSettings => 'Cài đặt khác';

  @override
  String get statusOn => 'Đang bật';

  @override
  String get statusOff => 'Đang tắt';

  @override
  String get actionDiscard => 'Bỏ thay đổi';

  @override
  String get unsavedTitle => 'Chưa lưu thay đổi';

  @override
  String get unsavedBody =>
      'Bạn vừa chọn lại nhưng chưa bấm Lưu. Thoát ra thì lựa chọn mới sẽ mất.';

  @override
  String get unsavedKeepEditing => 'Ở lại';

  @override
  String get exceptionsEdit => 'Sửa thay đổi lịch';

  @override
  String periodsDeleteAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Có $count tiết học đang xếp vào tiết này. Các tiết đó vẫn còn trong thời khóa biểu nhưng sẽ không còn giờ học.',
      zero: 'Chưa có tiết học nào xếp vào tiết này, xóa không ảnh hưởng thời khóa biểu.',
    );
    return '$_temp0';
  }

  @override
  String timetableSlotTakenBy(String subject) {
    return 'Tiết này đã có môn $subject. Chọn tiết khác hoặc xóa tiết $subject trước.';
  }

  @override
  String periodsOverlap(String period, String range) {
    return 'Giờ này trùng với $period ($range).';
  }

  @override
  String get homeworkAssignedAfterDue =>
      'Ngày giao phải trước hoặc trùng hạn nộp.';

  @override
  String yearTermOutsideYear(String start, String end) {
    return 'Học kỳ phải nằm trong năm học ($start – $end).';
  }

  @override
  String exceptionsMakeupSlotTaken(String subject) {
    return 'Tiết này đã có môn $subject. Hãy dùng Đổi tiết hoặc chọn tiết trống.';
  }

  @override
  String get exceptionsLessonOffEmpty =>
      'Tiết này không có môn nào trong những ngày đã chọn.';

  @override
  String subjectsDuplicateName(String name) {
    return 'Đã có môn $name. Hãy đặt tên khác.';
  }

  @override
  String get avatarTitle => 'Ảnh đại diện';

  @override
  String get avatarChoose => 'Chọn ảnh';

  @override
  String get avatarChange => 'Đổi ảnh';

  @override
  String get avatarRemove => 'Xóa ảnh';

  @override
  String get avatarRemoveTitle => 'Xóa ảnh đại diện?';

  @override
  String get avatarRemoveBody =>
      'Hồ sơ sẽ dùng lại hình linh vật mặc định. Ảnh trên máy này sẽ bị xóa.';

  @override
  String get avatarHelp =>
      'Ảnh chỉ lưu trên máy này. iHuou không xin quyền xem thư viện ảnh: app chỉ nhận đúng một ảnh bạn chọn.';

  @override
  String get avatarCropTitle => 'Cắt ảnh';

  @override
  String get avatarCropHint =>
      'Kéo để di chuyển ảnh, chụm hai ngón để phóng to.';

  @override
  String get avatarShapeCircle => 'Tròn';

  @override
  String get avatarShapeSquare => 'Vuông';

  @override
  String get avatarZoom => 'Phóng to';

  @override
  String get avatarPickFailed => 'Không mở được ảnh này. Hãy chọn ảnh khác.';

  @override
  String get avatarSaveFailed => 'Không lưu được ảnh đại diện.';

  @override
  String get backupIncludeAvatars => 'Kèm ảnh đại diện';

  @override
  String get backupIncludeAvatarsHelp =>
      'Ảnh nằm ngay trong file sao lưu. Đừng gửi file này cho người khác.';

  @override
  String get subjectLocalEdu => 'Giáo dục địa phương';

  @override
  String get subjectFlagCeremony => 'Chào cờ';

  @override
  String get subjectHomeroom => 'Sinh hoạt lớp';

  @override
  String get editionsTitle => 'Đợt thời khóa biểu';

  @override
  String get editionsIntro =>
      'Trường thường đổi thời khóa biểu vài lần trong năm. Mỗi đợt có một ngày bắt đầu áp dụng, các tuần trước đó vẫn giữ lịch cũ.';

  @override
  String editionFromDate(String date) {
    return 'Áp dụng từ $date';
  }

  @override
  String get editionFromStart => 'Áp dụng từ đầu';

  @override
  String editionLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tiết',
      zero: 'Chưa có tiết nào',
    );
    return '$_temp0';
  }

  @override
  String get editionInUse => 'Đang dùng';

  @override
  String get editionUpcoming => 'Sắp áp dụng';

  @override
  String get editionPast => 'Đã qua';

  @override
  String get editionAdd => 'Thêm đợt mới';

  @override
  String get editionStartDate => 'Ngày bắt đầu áp dụng';

  @override
  String get editionCopyCurrent => 'Chép từ thời khóa biểu đang dùng';

  @override
  String get editionStartEmpty => 'Bắt đầu với bảng trống';

  @override
  String get editionChangeDate => 'Đổi ngày áp dụng';

  @override
  String get editionDelete => 'Xóa đợt này';

  @override
  String get editionDeleteTitle => 'Xóa đợt thời khóa biểu?';

  @override
  String editionDeleteBody(int count) {
    return 'Đợt này có $count tiết và sẽ bị xóa. Các ngày thuộc đợt này sẽ dùng đợt đứng trước nó.';
  }

  @override
  String get editionDateTaken =>
      'Đã có một đợt bắt đầu từ ngày này. Hãy chọn ngày khác.';

  @override
  String timetableStartsOn(String date) {
    return 'Thời khóa biểu bắt đầu áp dụng từ $date.';
  }

  @override
  String get lessonTeacherSuggest => 'Giáo viên thường dạy môn này';

  @override
  String get lessonTeacherHint => 'Ví dụ: P.Anh hoặc cô Lan';

  @override
  String get shareIncludeTeachers => 'Kèm tên giáo viên';

  @override
  String get shareIncludeTeachersHelp =>
      'Cả lớp thường chung thầy cô nên gửi kèm rất tiện. Tên giáo viên là thông tin của người khác nên mặc định tắt.';

  @override
  String get periodTemplatesTitle => 'Kiểu ra chơi';

  @override
  String get periodTemplatesHelp =>
      'Đổi chỗ và độ dài ra chơi theo kiểu hay gặp ở trường, giữ giờ vào học và số tiết. Đây chỉ là gợi ý từ một khảo sát nhỏ, không phải quy định. Bạn vẫn sửa được từng tiết.';

  @override
  String get periodTemplateStandard =>
      'Mặc định: ra chơi 20 phút buổi sáng, 15 phút buổi chiều, sau tiết 2';

  @override
  String get periodTemplate15After2 => 'Ra chơi 15 phút sau tiết 2';

  @override
  String get periodTemplate30After2 => 'Ra chơi 30 phút sau tiết 2';

  @override
  String get periodTemplate15After3 => 'Ra chơi 15 phút sau tiết 3';

  @override
  String get periodTemplateNone =>
      'Không ra chơi lớn, chỉ nghỉ 5 phút giữa các tiết';

  @override
  String get periodTemplateConfirmTitle => 'Áp kiểu ra chơi này?';

  @override
  String periodTemplateConfirmBody(String name) {
    return 'Giờ của các tiết buổi sáng và buổi chiều sẽ được tính lại theo kiểu \"$name\". Tiết học đã xếp không bị ảnh hưởng.';
  }

  @override
  String get periodTemplateApplied => 'Đã áp kiểu ra chơi';

  @override
  String get receivePreviewTeachers => 'Có kèm tên giáo viên';

  @override
  String get noticeSaveFailed =>
      'Chưa lưu được thay đổi vừa rồi. Máy có thể đã hết chỗ trống. Hãy thử lại.';

  @override
  String get noticeDataRecovered =>
      'Không đọc được dữ liệu đã lưu nên app mở với dữ liệu trống. Bản gốc vẫn được giữ lại trong máy. Đừng xóa app trước khi hỏi người hỗ trợ.';

  @override
  String get noticeBellDropped =>
      'Một khung giờ bị lỗi nên đã bỏ. Kiểm tra lại Khung giờ theo trường.';

  @override
  String get noticeAcknowledge => 'Đã hiểu';

  @override
  String get noticeImportTooBig =>
      'File này quá lớn so với một bản sao lưu hay một thời khóa biểu của iHuou nên không được đọc. Có thể bạn chọn nhầm file.';

  @override
  String notifTitleForProfile(String name, String title) {
    return '$name · $title';
  }

  @override
  String get notifTestTitle => 'Thông báo thử của iHuou';

  @override
  String get notifTestNow =>
      'Thông báo này hiện ngay. Thấy nó nghĩa là app gửi được thông báo.';

  @override
  String get notifTestLater =>
      'Thông báo hẹn giờ, đến sau 1 phút. Thấy nó nghĩa là lời nhắc xếp giờ cũng chạy.';

  @override
  String get remindersTestButton => 'Gửi thông báo thử';

  @override
  String get remindersTestHelp =>
      'Gửi một thông báo hiện ngay và một thông báo hẹn sau 1 phút. Hãy vuốt về màn hình chính để thấy cái thứ hai.';

  @override
  String get remindersTestSent =>
      'Đã gửi. Thông báo thứ hai sẽ đến sau 1 phút.';

  @override
  String get remindersTestDenied =>
      'iPhone chưa cho phép thông báo. Hãy bật trong Cài đặt rồi thử lại.';

  @override
  String get remindersTestUnavailable =>
      'Máy này không gửi được thông báo (ví dụ khi chạy trên trình duyệt web).';

  @override
  String get remindersSoundTitle => 'Âm nhắc vui nhộn của iHuou';

  @override
  String get remindersSoundHelp =>
      'Bật: lời nhắc kêu tiếng chuông vui của iHuou. Tắt: dùng âm mặc định của iPhone. Máy đang bật chế độ im lặng hoặc Tập trung thì không kêu.';

  @override
  String remindersAllProfilesNote(int count, String name) {
    return 'Lời nhắc được gửi cho cả $count hồ sơ trên máy này. Mỗi hồ sơ dùng cài đặt nhắc riêng và thông báo ghi tên hồ sơ. Bạn đang sửa cài đặt của hồ sơ $name.';
  }

  @override
  String remindersIssueSome(int failed, int total, String message) {
    return 'Lần đặt nhắc gần nhất lỗi: $failed/$total lời nhắc không đặt được. Lỗi: $message';
  }

  @override
  String remindersIssueSetup(String message) {
    return 'Không đặt được lời nhắc. Lỗi: $message';
  }

  @override
  String homeNowUntil(String subject, String time) {
    return 'Đang học: $subject, đến $time';
  }

  @override
  String get timetableWeekScrollHint => 'Vuốt ngang để xem các ngày còn lại';

  @override
  String get timetableCopyDayShort => 'Chép ngày';

  @override
  String get examsAddShort => 'Lịch thi';

  @override
  String get shareCopyCode => 'Sao chép mã';

  @override
  String get shareShowFullCode => 'Xem toàn bộ mã';

  @override
  String get shareHideFullCode => 'Thu gọn';

  @override
  String get themeFollowsSystem =>
      'Hai ô Sáng và Tối chỉ để xem trước. App tự sáng hay tối theo cài đặt của iPhone.';

  @override
  String get themeDefaultTag => 'Mặc định';

  @override
  String a11yItemState(String name, String state) {
    return '$name, $state';
  }

  @override
  String get bellTitle => 'Khung giờ theo trường';

  @override
  String get bellMenuHelp => 'Mẫu theo cấp học, miền và mùa, đổi mùa theo ngày';

  @override
  String get bellIntro =>
      'Chọn một khung giờ gần với trường của bạn rồi sửa cho khớp. Giờ trong các mẫu chỉ để tham khảo, không phải quy định.';

  @override
  String get bellNone =>
      'Chưa dùng khung giờ theo trường. App đang dùng giờ trong mục Khung giờ các tiết.';

  @override
  String get bellPickTemplate => 'Chọn mẫu theo cấp, miền, mùa';

  @override
  String get bellTemplateNote =>
      'Giờ chỉ là mẫu tham khảo. Bạn sửa được toàn bộ.';

  @override
  String get bellLevel => 'Cấp học';

  @override
  String get bellRegion => 'Miền';

  @override
  String get bellSeason => 'Mùa';

  @override
  String get bellAny => 'Không chọn';

  @override
  String get bellRegionNorth => 'Miền Bắc';

  @override
  String get bellRegionCentral => 'Miền Trung';

  @override
  String get bellRegionSouth => 'Miền Nam';

  @override
  String get bellSeasonSummer => 'Mùa hè';

  @override
  String get bellSeasonWinter => 'Mùa đông';

  @override
  String get bellSeasonNone => 'Không phân mùa';

  @override
  String get bellNoTemplate => 'Không có mẫu nào khớp. Thử bỏ bớt lựa chọn.';

  @override
  String get bellUseTemplate => 'Dùng mẫu này';

  @override
  String get bellCustomize => 'Tùy chỉnh';

  @override
  String get bellPreview => 'Xem trước';

  @override
  String get bellApplied => 'Đã áp khung giờ.';

  @override
  String bellLessonsLoseTime(int count) {
    return 'Khung giờ này không có giờ cho $count tiết học đã xếp. Các tiết đó vẫn còn, nhưng chưa có giờ cho tới khi bạn thêm tiết.';
  }

  @override
  String get bellYourSchedules => 'Khung giờ của bạn';

  @override
  String get bellActive => 'Đang dùng';

  @override
  String get bellSetActive => 'Dùng khung giờ này';

  @override
  String get bellEdit => 'Sửa';

  @override
  String get bellDuplicate => 'Nhân bản';

  @override
  String bellCopyName(String name) {
    return '$name (bản sao)';
  }

  @override
  String get bellDelete => 'Xóa';

  @override
  String bellDeleteTitle(String name) {
    return 'Xóa \"$name\"?';
  }

  @override
  String bellDeleteBody(int count) {
    return 'Khung giờ này đang được dùng ở $count chỗ (mốc đổi mùa hoặc thứ riêng). Các chỗ đó sẽ được gỡ. Tiết học không bị ảnh hưởng.';
  }

  @override
  String get bellDeleteSimple => 'Tiết học không bị ảnh hưởng.';

  @override
  String bellMinutes(int n) {
    return '$n phút';
  }

  @override
  String bellTransition(int n) {
    return 'Chuyển tiết $n phút';
  }

  @override
  String bellRecessMinutes(int n) {
    return 'Ra chơi $n phút';
  }

  @override
  String bellLunch(String start, String end) {
    return 'Nghỉ trưa $start đến $end';
  }

  @override
  String bellDayEnd(String time) {
    return 'Tan học lúc $time';
  }

  @override
  String get bellName => 'Tên khung giờ';

  @override
  String get bellStart => 'Giờ vào học';

  @override
  String get bellPeriodLength => 'Thời lượng tiết';

  @override
  String get bellGapAfter => 'Nghỉ sau tiết';

  @override
  String get bellGapKindRecess => 'Ra chơi';

  @override
  String get bellGapKindTransition => 'Chuyển tiết';

  @override
  String get bellAddPeriod => 'Thêm tiết';

  @override
  String bellMaxPeriods(int max) {
    return 'Mỗi buổi có tối đa $max tiết.';
  }

  @override
  String get bellRemovePeriod => 'Xóa tiết';

  @override
  String bellAddSession(String part) {
    return 'Thêm buổi $part';
  }

  @override
  String get bellRemoveSession => 'Bỏ buổi này';

  @override
  String get bellSetFirstStart => 'Chọn giờ vào học';

  @override
  String get bellIssuesTitle => 'Cần sửa trước khi lưu';

  @override
  String bellIssueOverlap(String part, int n) {
    return '$part, tiết $n chồng giờ với tiết trước.';
  }

  @override
  String bellIssueOutOfDay(String part, int n) {
    return '$part, tiết $n nằm ngoài ngày (từ 00:00 đến 23:59).';
  }

  @override
  String bellIssueInvalidLength(String part, int n) {
    return '$part, tiết $n có thời lượng không hợp lệ.';
  }

  @override
  String bellIssueSessionOverlap(String part) {
    return '$part bắt đầu trước khi buổi trước kết thúc.';
  }

  @override
  String get bellIssueEmpty => 'Cần ít nhất một buổi có tiết.';

  @override
  String bellIssuePrepOutOfDay(String part) {
    return '$part: truy bài bắt đầu trước 00:00.';
  }

  @override
  String get bellPrepTitle => 'Truy bài';

  @override
  String get bellPrepNone => 'Không có truy bài';

  @override
  String get bellPrepField => 'Số phút truy bài (0 là không có)';

  @override
  String bellPrepRange(String start, String end) {
    return 'Truy bài $start đến $end';
  }

  @override
  String get bellDefaultName => 'Khung giờ mặc định';

  @override
  String get bellPeriodStart => 'Giờ bắt đầu';

  @override
  String bellPeriodStartAuto(String time) {
    return 'Tự tính theo tiết trước: $time';
  }

  @override
  String bellPeriodStartManual(String time) {
    return 'Sửa tay: $time';
  }

  @override
  String get bellPeriodStartReset => 'Tính lại tự động';

  @override
  String bellNumberRange(int min, int max) {
    return 'Nhập số nguyên từ $min đến $max.';
  }

  @override
  String bellChangeLoseTime(int count) {
    return 'Sau thay đổi này, $count tiết học trong 7 ngày tới sẽ không có giờ: không hiện ở Trang chủ và không được nhắc. Tiết học không bị xóa; thêm lại tiết vào khung giờ thì giờ trở lại.';
  }

  @override
  String get bellChangeTitle => 'Một số tiết sẽ mất giờ';

  @override
  String get bellSeasonSection => 'Đổi mùa';

  @override
  String get bellSeasonAuto => 'Tự đổi theo ngày';

  @override
  String get bellSeasonAutoHelp =>
      'Bật thì app dùng khung giờ của mốc gần nhất đã qua. App không dùng vị trí của máy.';

  @override
  String get bellRuleAdd => 'Thêm mốc đổi mùa';

  @override
  String bellRuleLine(int day, int month, String name) {
    return 'Từ $day/$month: $name';
  }

  @override
  String get bellRuleDelete => 'Xóa mốc';

  @override
  String get bellRuleNeedSchedule => 'Cần có ít nhất một khung giờ để đặt mốc.';

  @override
  String get bellWeekdaySection => 'Theo thứ';

  @override
  String get bellWeekdayHelp =>
      'Thứ nào có giờ khác thì chọn khung giờ riêng cho thứ đó.';

  @override
  String get bellWeekdayFollow => 'Theo cấu hình chung';

  @override
  String get bellOpenFromPeriods =>
      'Khung giờ theo trường: mẫu theo miền và mùa';

  @override
  String get bellOldPeriodsNote =>
      'Hồ sơ này dùng Khung giờ theo trường, nên mục Kiểu ra chơi được ẩn. Giờ dưới đây chỉ để xem. Sửa giờ và ra chơi trong màn sửa khung giờ.';
}
