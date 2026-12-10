import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('vi'),
  ];

  /// No description provided for @appName.
  ///
  /// In vi, this message translates to:
  /// **'iHuou'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In vi, this message translates to:
  /// **'Thời khóa biểu, bài tập, lịch kiểm tra'**
  String get appTagline;

  /// No description provided for @actionSave.
  ///
  /// In vi, this message translates to:
  /// **'Lưu'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In vi, this message translates to:
  /// **'Hủy'**
  String get actionCancel;

  /// No description provided for @formDiscardTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi?'**
  String get formDiscardTitle;

  /// No description provided for @formDiscardMessage.
  ///
  /// In vi, this message translates to:
  /// **'Chữ bạn vừa nhập sẽ không được lưu.'**
  String get formDiscardMessage;

  /// No description provided for @formDiscardConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ'**
  String get formDiscardConfirm;

  /// No description provided for @formKeepEditing.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp tục sửa'**
  String get formKeepEditing;

  /// No description provided for @actionDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get actionEdit;

  /// No description provided for @actionAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm'**
  String get actionAdd;

  /// No description provided for @actionConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Đồng ý'**
  String get actionConfirm;

  /// No description provided for @actionCopy.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép'**
  String get actionCopy;

  /// No description provided for @actionShare.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ'**
  String get actionShare;

  /// No description provided for @actionCopied.
  ///
  /// In vi, this message translates to:
  /// **'Đã sao chép'**
  String get actionCopied;

  /// No description provided for @actionToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay'**
  String get actionToday;

  /// No description provided for @tabTimetable.
  ///
  /// In vi, this message translates to:
  /// **'Thời khóa biểu'**
  String get tabTimetable;

  /// No description provided for @welcomeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chào bạn'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In vi, this message translates to:
  /// **'iHuou giúp bạn giữ thời khóa biểu, bài tập và lịch kiểm tra ở cùng một chỗ. Mọi thứ nằm trên máy của bạn, không cần tài khoản, không cần mạng.'**
  String get welcomeBody;

  /// No description provided for @welcomeCreateProfile.
  ///
  /// In vi, this message translates to:
  /// **'Tạo hồ sơ của tôi'**
  String get welcomeCreateProfile;

  /// No description provided for @welcomeTrySample.
  ///
  /// In vi, this message translates to:
  /// **'Xem thử bằng dữ liệu mẫu'**
  String get welcomeTrySample;

  /// No description provided for @welcomeSampleNote.
  ///
  /// In vi, this message translates to:
  /// **'Dữ liệu mẫu là hồ sơ giả lập để bạn xem trước giao diện. Bạn xóa được bất cứ lúc nào.'**
  String get welcomeSampleNote;

  /// No description provided for @profileTitle.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ học sinh'**
  String get profileTitle;

  /// No description provided for @profileNew.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ mới'**
  String get profileNew;

  /// No description provided for @profileName.
  ///
  /// In vi, this message translates to:
  /// **'Tên gọi'**
  String get profileName;

  /// No description provided for @profileNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Tên thường gọi là được'**
  String get profileNameHint;

  /// No description provided for @profileNameHelp.
  ///
  /// In vi, this message translates to:
  /// **'Không cần ghi tên thật. Tên này chỉ hiện trên máy của bạn.'**
  String get profileNameHelp;

  /// No description provided for @profileGrade.
  ///
  /// In vi, this message translates to:
  /// **'Lớp'**
  String get profileGrade;

  /// No description provided for @profileClassName.
  ///
  /// In vi, this message translates to:
  /// **'Tên lớp'**
  String get profileClassName;

  /// No description provided for @profileClassNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: 10I'**
  String get profileClassNameHint;

  /// No description provided for @profileSchool.
  ///
  /// In vi, this message translates to:
  /// **'Trường'**
  String get profileSchool;

  /// No description provided for @profileSchoolHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: THPT Triệu Quang Phục'**
  String get profileSchoolHint;

  /// No description provided for @profileLevel.
  ///
  /// In vi, this message translates to:
  /// **'Cấp học'**
  String get profileLevel;

  /// No description provided for @profileSwitch.
  ///
  /// In vi, this message translates to:
  /// **'Đổi hồ sơ'**
  String get profileSwitch;

  /// No description provided for @profileManage.
  ///
  /// In vi, this message translates to:
  /// **'Quản lý hồ sơ'**
  String get profileManage;

  /// No description provided for @profileEmptyName.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa nhập tên gọi.'**
  String get profileEmptyName;

  /// No description provided for @profileDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hồ sơ này?'**
  String get profileDeleteTitle;

  /// No description provided for @profileDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hồ sơ {name} là xóa luôn thời khóa biểu, bài tập, lịch kiểm tra và mọi dữ liệu khác của hồ sơ đó. Việc này không lấy lại được.'**
  String profileDeleteBody(String name);

  /// No description provided for @profileDeleteLast.
  ///
  /// In vi, this message translates to:
  /// **'Đây là hồ sơ duy nhất. Xóa xong app sẽ trở về màn hình chào.'**
  String get profileDeleteLast;

  /// No description provided for @profileCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{{count} hồ sơ}}'**
  String profileCount(int count);

  /// No description provided for @levelPrimary.
  ///
  /// In vi, this message translates to:
  /// **'Tiểu học'**
  String get levelPrimary;

  /// No description provided for @levelSecondary.
  ///
  /// In vi, this message translates to:
  /// **'THCS'**
  String get levelSecondary;

  /// No description provided for @levelHighSchool.
  ///
  /// In vi, this message translates to:
  /// **'THPT'**
  String get levelHighSchool;

  /// No description provided for @gradeLabel.
  ///
  /// In vi, this message translates to:
  /// **'Lớp {grade}'**
  String gradeLabel(int grade);

  /// No description provided for @weekdayMon.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Hai'**
  String get weekdayMon;

  /// No description provided for @weekdayTue.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Ba'**
  String get weekdayTue;

  /// No description provided for @weekdayWed.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Tư'**
  String get weekdayWed;

  /// No description provided for @weekdayThu.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Năm'**
  String get weekdayThu;

  /// No description provided for @weekdayFri.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Sáu'**
  String get weekdayFri;

  /// No description provided for @weekdaySat.
  ///
  /// In vi, this message translates to:
  /// **'Thứ Bảy'**
  String get weekdaySat;

  /// No description provided for @weekdaySun.
  ///
  /// In vi, this message translates to:
  /// **'Chủ nhật'**
  String get weekdaySun;

  /// No description provided for @weekdayShortMon.
  ///
  /// In vi, this message translates to:
  /// **'T2'**
  String get weekdayShortMon;

  /// No description provided for @weekdayShortTue.
  ///
  /// In vi, this message translates to:
  /// **'T3'**
  String get weekdayShortTue;

  /// No description provided for @weekdayShortWed.
  ///
  /// In vi, this message translates to:
  /// **'T4'**
  String get weekdayShortWed;

  /// No description provided for @weekdayShortThu.
  ///
  /// In vi, this message translates to:
  /// **'T5'**
  String get weekdayShortThu;

  /// No description provided for @weekdayShortFri.
  ///
  /// In vi, this message translates to:
  /// **'T6'**
  String get weekdayShortFri;

  /// No description provided for @weekdayShortSat.
  ///
  /// In vi, this message translates to:
  /// **'T7'**
  String get weekdayShortSat;

  /// No description provided for @weekdayShortSun.
  ///
  /// In vi, this message translates to:
  /// **'CN'**
  String get weekdayShortSun;

  /// No description provided for @partMorning.
  ///
  /// In vi, this message translates to:
  /// **'Buổi sáng'**
  String get partMorning;

  /// No description provided for @partAfternoon.
  ///
  /// In vi, this message translates to:
  /// **'Buổi chiều'**
  String get partAfternoon;

  /// No description provided for @partEvening.
  ///
  /// In vi, this message translates to:
  /// **'Buổi tối'**
  String get partEvening;

  /// No description provided for @periodLabel.
  ///
  /// In vi, this message translates to:
  /// **'Tiết {index}'**
  String periodLabel(int index);

  /// No description provided for @periodShort.
  ///
  /// In vi, this message translates to:
  /// **'Tiết {index}'**
  String periodShort(int index);

  /// No description provided for @todayGreeting.
  ///
  /// In vi, this message translates to:
  /// **'Lịch hôm nay'**
  String get todayGreeting;

  /// No description provided for @todayNoSchool.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay không có tiết nào.'**
  String get todayNoSchool;

  /// No description provided for @todayDayOff.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay nghỉ học'**
  String get todayDayOff;

  /// No description provided for @todayLessonsCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Không có tiết} other{{count} tiết}}'**
  String todayLessonsCount(int count);

  /// No description provided for @todayDueSoon.
  ///
  /// In vi, this message translates to:
  /// **'Sắp đến hạn'**
  String get todayDueSoon;

  /// No description provided for @todayBringToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay cần mang'**
  String get todayBringToday;

  /// No description provided for @todayNothingToBring.
  ///
  /// In vi, this message translates to:
  /// **'Không có gì phải mang thêm.'**
  String get todayNothingToBring;

  /// No description provided for @todayAllDone.
  ///
  /// In vi, this message translates to:
  /// **'Xong hết bài rồi.'**
  String get todayAllDone;

  /// No description provided for @timetableWeekView.
  ///
  /// In vi, this message translates to:
  /// **'Tuần'**
  String get timetableWeekView;

  /// No description provided for @timetableDayView.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get timetableDayView;

  /// No description provided for @timetableEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có tiết nào trong tuần này.'**
  String get timetableEmpty;

  /// No description provided for @timetableEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Bấm Thêm tiết để xếp lịch, hoặc vào Khác > Nhận thời khóa biểu để dùng lịch bạn bè gửi.'**
  String get timetableEmptyHint;

  /// No description provided for @timetableAddLesson.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiết'**
  String get timetableAddLesson;

  /// No description provided for @timetableEditLesson.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tiết học'**
  String get timetableEditLesson;

  /// No description provided for @timetableFreePeriod.
  ///
  /// In vi, this message translates to:
  /// **'Tiết trống'**
  String get timetableFreePeriod;

  /// No description provided for @timetableWeekOf.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {start} – {end}'**
  String timetableWeekOf(String start, String end);

  /// No description provided for @timetableThisWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này'**
  String get timetableThisWeek;

  /// No description provided for @timetableNextWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần sau'**
  String get timetableNextWeek;

  /// No description provided for @timetablePrevWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần trước'**
  String get timetablePrevWeek;

  /// No description provided for @timetableCopyDay.
  ///
  /// In vi, this message translates to:
  /// **'Chép lịch sang ngày khác'**
  String get timetableCopyDay;

  /// No description provided for @timetableCopiedDay.
  ///
  /// In vi, this message translates to:
  /// **'Đã chép lịch ngày {day}.'**
  String timetableCopiedDay(String day);

  /// No description provided for @timetableSlotTaken.
  ///
  /// In vi, this message translates to:
  /// **'Tiết này đã có môn khác. Chọn tiết khác hoặc xóa môn cũ trước.'**
  String get timetableSlotTaken;

  /// No description provided for @lessonSubject.
  ///
  /// In vi, this message translates to:
  /// **'Môn học'**
  String get lessonSubject;

  /// No description provided for @lessonTeacher.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên'**
  String get lessonTeacher;

  /// No description provided for @lessonRoom.
  ///
  /// In vi, this message translates to:
  /// **'Phòng học'**
  String get lessonRoom;

  /// No description provided for @lessonNote.
  ///
  /// In vi, this message translates to:
  /// **'Ghi chú'**
  String get lessonNote;

  /// No description provided for @lessonWeekday.
  ///
  /// In vi, this message translates to:
  /// **'Thứ'**
  String get lessonWeekday;

  /// No description provided for @lessonPart.
  ///
  /// In vi, this message translates to:
  /// **'Buổi'**
  String get lessonPart;

  /// No description provided for @lessonPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Tiết'**
  String get lessonPeriod;

  /// No description provided for @lessonPickSubject.
  ///
  /// In vi, this message translates to:
  /// **'Chọn môn học'**
  String get lessonPickSubject;

  /// No description provided for @lessonNoSubjectYet.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa có môn học nào. Thêm môn trước đã.'**
  String get lessonNoSubjectYet;

  /// No description provided for @lessonStatusChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi'**
  String get lessonStatusChanged;

  /// No description provided for @lessonStatusCancelled.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ'**
  String get lessonStatusCancelled;

  /// No description provided for @lessonStatusMakeup.
  ///
  /// In vi, this message translates to:
  /// **'Học bù'**
  String get lessonStatusMakeup;

  /// No description provided for @lessonChangedFrom.
  ///
  /// In vi, this message translates to:
  /// **'Lịch gốc: {subject}'**
  String lessonChangedFrom(String subject);

  /// No description provided for @subjectsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Môn học'**
  String get subjectsTitle;

  /// No description provided for @subjectsAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm môn'**
  String get subjectsAdd;

  /// No description provided for @subjectsEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa môn học'**
  String get subjectsEdit;

  /// No description provided for @subjectsName.
  ///
  /// In vi, this message translates to:
  /// **'Tên môn'**
  String get subjectsName;

  /// No description provided for @subjectsShortName.
  ///
  /// In vi, this message translates to:
  /// **'Tên viết tắt'**
  String get subjectsShortName;

  /// No description provided for @subjectsShortNameHelp.
  ///
  /// In vi, this message translates to:
  /// **'Dùng cho ô lịch hẹp, ví dụ Lý, Văn, GDTC. Để trống thì ô lịch hiện tên đầy đủ.'**
  String get subjectsShortNameHelp;

  /// No description provided for @subjectsColor.
  ///
  /// In vi, this message translates to:
  /// **'Màu nhận diện'**
  String get subjectsColor;

  /// No description provided for @subjectColorBlue.
  ///
  /// In vi, this message translates to:
  /// **'Xanh dương'**
  String get subjectColorBlue;

  /// No description provided for @subjectColorIndigo.
  ///
  /// In vi, this message translates to:
  /// **'Chàm'**
  String get subjectColorIndigo;

  /// No description provided for @subjectColorTeal.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lơ'**
  String get subjectColorTeal;

  /// No description provided for @subjectColorMint.
  ///
  /// In vi, this message translates to:
  /// **'Bạc hà'**
  String get subjectColorMint;

  /// No description provided for @subjectColorGreen.
  ///
  /// In vi, this message translates to:
  /// **'Xanh lá'**
  String get subjectColorGreen;

  /// No description provided for @subjectColorYellow.
  ///
  /// In vi, this message translates to:
  /// **'Vàng'**
  String get subjectColorYellow;

  /// No description provided for @subjectColorOrange.
  ///
  /// In vi, this message translates to:
  /// **'Cam'**
  String get subjectColorOrange;

  /// No description provided for @subjectColorRed.
  ///
  /// In vi, this message translates to:
  /// **'Đỏ'**
  String get subjectColorRed;

  /// No description provided for @subjectColorPink.
  ///
  /// In vi, this message translates to:
  /// **'Hồng'**
  String get subjectColorPink;

  /// No description provided for @subjectColorPurple.
  ///
  /// In vi, this message translates to:
  /// **'Tím'**
  String get subjectColorPurple;

  /// No description provided for @subjectColorBrown.
  ///
  /// In vi, this message translates to:
  /// **'Nâu'**
  String get subjectColorBrown;

  /// No description provided for @subjectsSuggested.
  ///
  /// In vi, this message translates to:
  /// **'Môn thường học ở {level}'**
  String subjectsSuggested(String level);

  /// No description provided for @subjectsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có môn học nào.'**
  String get subjectsEmpty;

  /// No description provided for @subjectsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa môn {name}?'**
  String subjectsDeleteTitle(String name);

  /// No description provided for @subjectsDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Các tiết của môn này trên thời khóa biểu cũng bị xóa. Bài tập của môn vẫn còn, nhưng sẽ ghi là \"Chưa có môn\".'**
  String get subjectsDeleteBody;

  /// No description provided for @subjectsInUse.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa xếp vào tiết nào} other{Đang có {count} tiết}}'**
  String subjectsInUse(int count);

  /// No description provided for @subjectMath.
  ///
  /// In vi, this message translates to:
  /// **'Toán'**
  String get subjectMath;

  /// No description provided for @subjectVietnamese.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get subjectVietnamese;

  /// No description provided for @subjectLiterature.
  ///
  /// In vi, this message translates to:
  /// **'Ngữ văn'**
  String get subjectLiterature;

  /// No description provided for @subjectEnglish.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Anh'**
  String get subjectEnglish;

  /// No description provided for @subjectPhysics.
  ///
  /// In vi, this message translates to:
  /// **'Vật lí'**
  String get subjectPhysics;

  /// No description provided for @subjectChemistry.
  ///
  /// In vi, this message translates to:
  /// **'Hóa học'**
  String get subjectChemistry;

  /// No description provided for @subjectBiology.
  ///
  /// In vi, this message translates to:
  /// **'Sinh học'**
  String get subjectBiology;

  /// No description provided for @subjectHistory.
  ///
  /// In vi, this message translates to:
  /// **'Lịch sử'**
  String get subjectHistory;

  /// No description provided for @subjectGeography.
  ///
  /// In vi, this message translates to:
  /// **'Địa lí'**
  String get subjectGeography;

  /// No description provided for @subjectCivics.
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục công dân'**
  String get subjectCivics;

  /// No description provided for @subjectNatureSociety.
  ///
  /// In vi, this message translates to:
  /// **'Tự nhiên và Xã hội'**
  String get subjectNatureSociety;

  /// No description provided for @subjectEthics.
  ///
  /// In vi, this message translates to:
  /// **'Đạo đức'**
  String get subjectEthics;

  /// No description provided for @subjectArt.
  ///
  /// In vi, this message translates to:
  /// **'Mĩ thuật'**
  String get subjectArt;

  /// No description provided for @subjectMusic.
  ///
  /// In vi, this message translates to:
  /// **'Âm nhạc'**
  String get subjectMusic;

  /// No description provided for @subjectPe.
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục thể chất'**
  String get subjectPe;

  /// No description provided for @subjectIt.
  ///
  /// In vi, this message translates to:
  /// **'Tin học'**
  String get subjectIt;

  /// No description provided for @subjectTechnology.
  ///
  /// In vi, this message translates to:
  /// **'Công nghệ'**
  String get subjectTechnology;

  /// No description provided for @subjectDefence.
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục quốc phòng và an ninh'**
  String get subjectDefence;

  /// No description provided for @subjectExperience.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động trải nghiệm'**
  String get subjectExperience;

  /// No description provided for @subjectCareer.
  ///
  /// In vi, this message translates to:
  /// **'Hướng nghiệp'**
  String get subjectCareer;

  /// No description provided for @homeworkTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bài tập'**
  String get homeworkTitle;

  /// No description provided for @homeworkAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm bài tập'**
  String get homeworkAdd;

  /// No description provided for @homeworkEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa bài tập'**
  String get homeworkEdit;

  /// No description provided for @homeworkWhat.
  ///
  /// In vi, this message translates to:
  /// **'Phải làm gì'**
  String get homeworkWhat;

  /// No description provided for @homeworkWhatHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Làm bài 3 trang 47'**
  String get homeworkWhatHint;

  /// No description provided for @homeworkDetail.
  ///
  /// In vi, this message translates to:
  /// **'Ghi thêm'**
  String get homeworkDetail;

  /// No description provided for @homeworkDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn nộp'**
  String get homeworkDue;

  /// No description provided for @homeworkAssigned.
  ///
  /// In vi, this message translates to:
  /// **'Ngày giao'**
  String get homeworkAssigned;

  /// No description provided for @homeworkDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã làm xong'**
  String get homeworkDone;

  /// No description provided for @homeworkTodo.
  ///
  /// In vi, this message translates to:
  /// **'Chưa làm'**
  String get homeworkTodo;

  /// No description provided for @homeworkOverdue.
  ///
  /// In vi, this message translates to:
  /// **'Quá hạn'**
  String get homeworkOverdue;

  /// No description provided for @homeworkDueToday.
  ///
  /// In vi, this message translates to:
  /// **'Hạn hôm nay'**
  String get homeworkDueToday;

  /// No description provided for @homeworkDueTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Hạn ngày mai'**
  String get homeworkDueTomorrow;

  /// No description provided for @homeworkDueInDays.
  ///
  /// In vi, this message translates to:
  /// **'{days, plural, other{Còn {days} ngày}}'**
  String homeworkDueInDays(int days);

  /// No description provided for @homeworkOverdueByDays.
  ///
  /// In vi, this message translates to:
  /// **'{days, plural, other{Quá hạn {days} ngày}}'**
  String homeworkOverdueByDays(int days);

  /// No description provided for @homeworkFilterAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả'**
  String get homeworkFilterAll;

  /// No description provided for @homeworkFilterDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã xong'**
  String get homeworkFilterDone;

  /// No description provided for @examsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra'**
  String get examsTitle;

  /// No description provided for @examsAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm lịch kiểm tra'**
  String get examsAdd;

  /// No description provided for @examsEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa lịch kiểm tra'**
  String get examsEdit;

  /// No description provided for @examsKind.
  ///
  /// In vi, this message translates to:
  /// **'Loại bài'**
  String get examsKind;

  /// No description provided for @examsDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kiểm tra'**
  String get examsDate;

  /// No description provided for @examsTime.
  ///
  /// In vi, this message translates to:
  /// **'Giờ bắt đầu'**
  String get examsTime;

  /// No description provided for @examsRoom.
  ///
  /// In vi, this message translates to:
  /// **'Phòng thi'**
  String get examsRoom;

  /// No description provided for @examsScope.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung ôn'**
  String get examsScope;

  /// No description provided for @examsScopeHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Chương 1 và chương 2'**
  String get examsScopeHint;

  /// No description provided for @examsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có lịch kiểm tra nào.'**
  String get examsEmpty;

  /// No description provided for @examsEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lịch kiểm tra để app nhắc bạn ôn trước.'**
  String get examsEmptyHint;

  /// No description provided for @examsPast.
  ///
  /// In vi, this message translates to:
  /// **'Đã qua'**
  String get examsPast;

  /// No description provided for @examsUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới'**
  String get examsUpcoming;

  /// No description provided for @examsInDays.
  ///
  /// In vi, this message translates to:
  /// **'{days, plural, =0{Hôm nay} =1{Ngày mai} other{Còn {days} ngày}}'**
  String examsInDays(int days);

  /// No description provided for @examKindQuiz.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra 15 phút'**
  String get examKindQuiz;

  /// No description provided for @examKindPeriodic.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra 1 tiết'**
  String get examKindPeriodic;

  /// No description provided for @examKindMidterm.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra giữa kỳ'**
  String get examKindMidterm;

  /// No description provided for @examKindFinal.
  ///
  /// In vi, this message translates to:
  /// **'Kiểm tra cuối kỳ'**
  String get examKindFinal;

  /// No description provided for @examKindOther.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get examKindOther;

  /// No description provided for @exceptionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thay đổi lịch'**
  String get exceptionsTitle;

  /// No description provided for @exceptionsAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm thay đổi'**
  String get exceptionsAdd;

  /// No description provided for @exceptionsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khai báo thay đổi nào.'**
  String get exceptionsEmpty;

  /// No description provided for @exceptionsEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mục này khi trường cho nghỉ, đổi tiết hoặc xếp học bù. Thời khóa biểu gốc vẫn được giữ nguyên.'**
  String get exceptionsEmptyHint;

  /// No description provided for @exceptionsKind.
  ///
  /// In vi, this message translates to:
  /// **'Loại thay đổi'**
  String get exceptionsKind;

  /// No description provided for @exceptionsFrom.
  ///
  /// In vi, this message translates to:
  /// **'Từ ngày'**
  String get exceptionsFrom;

  /// No description provided for @exceptionsTo.
  ///
  /// In vi, this message translates to:
  /// **'Đến ngày'**
  String get exceptionsTo;

  /// No description provided for @exceptionsToHelp.
  ///
  /// In vi, this message translates to:
  /// **'Để trống nếu chỉ áp dụng một ngày.'**
  String get exceptionsToHelp;

  /// No description provided for @exceptionsReason.
  ///
  /// In vi, this message translates to:
  /// **'Lý do'**
  String get exceptionsReason;

  /// No description provided for @exceptionsReasonHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Nghỉ lễ, trường họp'**
  String get exceptionsReasonHint;

  /// No description provided for @exceptionsNewSubject.
  ///
  /// In vi, this message translates to:
  /// **'Môn học thay thế'**
  String get exceptionsNewSubject;

  /// No description provided for @exceptionKindDayOff.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ cả ngày'**
  String get exceptionKindDayOff;

  /// No description provided for @exceptionKindPartOff.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ một buổi'**
  String get exceptionKindPartOff;

  /// No description provided for @exceptionKindLessonOff.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ một tiết'**
  String get exceptionKindLessonOff;

  /// No description provided for @exceptionKindLessonChanged.
  ///
  /// In vi, this message translates to:
  /// **'Đổi tiết'**
  String get exceptionKindLessonChanged;

  /// No description provided for @exceptionKindMakeup.
  ///
  /// In vi, this message translates to:
  /// **'Học bù'**
  String get exceptionKindMakeup;

  /// No description provided for @exceptionsAppliesOneDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày {date}'**
  String exceptionsAppliesOneDay(String date);

  /// No description provided for @exceptionsAppliesRange.
  ///
  /// In vi, this message translates to:
  /// **'Từ {from} đến {to}'**
  String exceptionsAppliesRange(String from, String to);

  /// No description provided for @eventsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch riêng'**
  String get eventsTitle;

  /// No description provided for @eventsAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm hoạt động'**
  String get eventsAdd;

  /// No description provided for @eventsEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa hoạt động'**
  String get eventsEdit;

  /// No description provided for @eventsName.
  ///
  /// In vi, this message translates to:
  /// **'Tên hoạt động'**
  String get eventsName;

  /// No description provided for @eventsNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Học thêm Toán, Bóng rổ'**
  String get eventsNameHint;

  /// No description provided for @eventsPlace.
  ///
  /// In vi, this message translates to:
  /// **'Địa điểm'**
  String get eventsPlace;

  /// No description provided for @eventsStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get eventsStart;

  /// No description provided for @eventsEnd.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get eventsEnd;

  /// No description provided for @eventsRepeat.
  ///
  /// In vi, this message translates to:
  /// **'Lặp lại'**
  String get eventsRepeat;

  /// No description provided for @eventsRepeatOnce.
  ///
  /// In vi, this message translates to:
  /// **'Một lần'**
  String get eventsRepeatOnce;

  /// No description provided for @eventsRepeatWeekly.
  ///
  /// In vi, this message translates to:
  /// **'Hằng tuần'**
  String get eventsRepeatWeekly;

  /// No description provided for @eventsEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có hoạt động nào.'**
  String get eventsEmpty;

  /// No description provided for @eventsEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi lịch học thêm, câu lạc bộ hay sinh hoạt gia đình vào đây. Chúng hiện cùng lịch học nhưng không nằm trong thời khóa biểu.'**
  String get eventsEmptyHint;

  /// No description provided for @eventsEndBeforeStart.
  ///
  /// In vi, this message translates to:
  /// **'Giờ kết thúc phải sau giờ bắt đầu.'**
  String get eventsEndBeforeStart;

  /// No description provided for @suppliesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sách vở cần mang'**
  String get suppliesTitle;

  /// No description provided for @suppliesAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đồ dùng'**
  String get suppliesAdd;

  /// No description provided for @suppliesEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa đồ dùng'**
  String get suppliesEdit;

  /// No description provided for @suppliesName.
  ///
  /// In vi, this message translates to:
  /// **'Tên đồ dùng'**
  String get suppliesName;

  /// No description provided for @suppliesNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Sách Toán, thước kẻ'**
  String get suppliesNameHint;

  /// No description provided for @suppliesQuantity.
  ///
  /// In vi, this message translates to:
  /// **'Số lượng'**
  String get suppliesQuantity;

  /// No description provided for @suppliesForSubject.
  ///
  /// In vi, this message translates to:
  /// **'Dùng cho môn'**
  String get suppliesForSubject;

  /// No description provided for @suppliesForDay.
  ///
  /// In vi, this message translates to:
  /// **'Cần vào thứ'**
  String get suppliesForDay;

  /// No description provided for @suppliesEveryDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày nào cũng mang'**
  String get suppliesEveryDay;

  /// No description provided for @suppliesPacked.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuẩn bị'**
  String get suppliesPacked;

  /// No description provided for @suppliesEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì trong danh sách.'**
  String get suppliesEmpty;

  /// No description provided for @suppliesEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi những thứ hay quên vào đây, app nhắc theo từng ngày học.'**
  String get suppliesEmptyHint;

  /// No description provided for @suppliesSuggest.
  ///
  /// In vi, this message translates to:
  /// **'Gợi ý theo thời khóa biểu'**
  String get suppliesSuggest;

  /// No description provided for @suppliesSuggestBody.
  ///
  /// In vi, this message translates to:
  /// **'App có thể tạo sẵn danh sách sách vở theo các môn học trong tuần. Bạn sửa lại được sau.'**
  String get suppliesSuggestBody;

  /// No description provided for @suppliesPackedCount.
  ///
  /// In vi, this message translates to:
  /// **'Đã chuẩn bị {done}/{total}'**
  String suppliesPackedCount(int done, int total);

  /// No description provided for @settingsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In vi, this message translates to:
  /// **'Ngôn ngữ'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In vi, this message translates to:
  /// **'Theo máy'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageVi.
  ///
  /// In vi, this message translates to:
  /// **'Tiếng Việt'**
  String get settingsLanguageVi;

  /// No description provided for @settingsLanguageEn.
  ///
  /// In vi, this message translates to:
  /// **'English'**
  String get settingsLanguageEn;

  /// No description provided for @settingsTheme.
  ///
  /// In vi, this message translates to:
  /// **'Giao diện'**
  String get settingsTheme;

  /// No description provided for @settingsThemePick.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giao diện'**
  String get settingsThemePick;

  /// No description provided for @settingsFirstWeekday.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đầu tuần'**
  String get settingsFirstWeekday;

  /// No description provided for @settingsShowEvening.
  ///
  /// In vi, this message translates to:
  /// **'Hiện buổi tối'**
  String get settingsShowEvening;

  /// No description provided for @settingsShowEveningHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bật nếu bạn có tiết học hoặc hoạt động buổi tối.'**
  String get settingsShowEveningHelp;

  /// No description provided for @settingsPeriods.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ các tiết'**
  String get settingsPeriods;

  /// No description provided for @settingsPeriodsHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi trường một khung giờ khác nhau. Sửa cho đúng trường của bạn.'**
  String get settingsPeriodsHelp;

  /// No description provided for @settingsWeekCycle.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ tuần'**
  String get settingsWeekCycle;

  /// No description provided for @settingsSchoolYear.
  ///
  /// In vi, this message translates to:
  /// **'Năm học'**
  String get settingsSchoolYear;

  /// No description provided for @settingsReminders.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get settingsReminders;

  /// No description provided for @settingsAbout.
  ///
  /// In vi, this message translates to:
  /// **'Về iHuou'**
  String get settingsAbout;

  /// No description provided for @settingsPrivacy.
  ///
  /// In vi, this message translates to:
  /// **'Quyền riêng tư'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In vi, this message translates to:
  /// **'iHuou không thu thập dữ liệu, không có tài khoản và không gửi gì ra ngoài. Mọi thứ bạn nhập chỉ nằm trên máy này.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsResetTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục cài đặt mặc định?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetBody.
  ///
  /// In vi, this message translates to:
  /// **'Các lựa chọn hiển thị, nhắc nhở và khung giờ trở về như ban đầu. Mọi khung giờ bạn đã tạo hoặc sửa trong \"Khung giờ theo trường\" sẽ bị xóa, kể cả mốc đổi mùa và khung giờ theo thứ. Thời khóa biểu, bài tập và lịch kiểm tra vẫn còn.'**
  String get settingsResetBody;

  /// No description provided for @settingsReset.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục cài đặt mặc định'**
  String get settingsReset;

  /// No description provided for @themeGroupCalm.
  ///
  /// In vi, this message translates to:
  /// **'Nhẹ nhàng'**
  String get themeGroupCalm;

  /// No description provided for @themeGroupPlayful.
  ///
  /// In vi, this message translates to:
  /// **'Tươi vui'**
  String get themeGroupPlayful;

  /// No description provided for @themeGroupModern.
  ///
  /// In vi, this message translates to:
  /// **'Hiện đại'**
  String get themeGroupModern;

  /// No description provided for @themeGroupNature.
  ///
  /// In vi, this message translates to:
  /// **'Thiên nhiên'**
  String get themeGroupNature;

  /// No description provided for @themePreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get themePreview;

  /// No description provided for @themeApplied.
  ///
  /// In vi, this message translates to:
  /// **'Đã đổi giao diện.'**
  String get themeApplied;

  /// No description provided for @themeSavedPerProfile.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi hồ sơ giữ giao diện riêng.'**
  String get themeSavedPerProfile;

  /// No description provided for @weekCycleTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chu kỳ tuần'**
  String get weekCycleTitle;

  /// No description provided for @weekCycleNone.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tuần giống nhau'**
  String get weekCycleNone;

  /// No description provided for @weekCycleAb.
  ///
  /// In vi, this message translates to:
  /// **'Tuần A và tuần B'**
  String get weekCycleAb;

  /// No description provided for @weekCycleOddEven.
  ///
  /// In vi, this message translates to:
  /// **'Tuần chẵn và tuần lẻ'**
  String get weekCycleOddEven;

  /// No description provided for @weekCycleHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mục này nếu trường bạn xếp lịch hai tuần khác nhau rồi lặp lại.'**
  String get weekCycleHelp;

  /// No description provided for @weekCycleAnchor.
  ///
  /// In vi, this message translates to:
  /// **'Tuần A bắt đầu từ'**
  String get weekCycleAnchor;

  /// No description provided for @weekCycleAnchorHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một ngày trong tuần được tính là tuần A. Các tuần sau tự tính theo mốc này.'**
  String get weekCycleAnchorHelp;

  /// No description provided for @weekCycleNeedsAnchor.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần chọn mốc tuần A trước.'**
  String get weekCycleNeedsAnchor;

  /// No description provided for @weekPatternEvery.
  ///
  /// In vi, this message translates to:
  /// **'Mọi tuần'**
  String get weekPatternEvery;

  /// No description provided for @weekPatternA.
  ///
  /// In vi, this message translates to:
  /// **'Tuần A'**
  String get weekPatternA;

  /// No description provided for @weekPatternB.
  ///
  /// In vi, this message translates to:
  /// **'Tuần B'**
  String get weekPatternB;

  /// No description provided for @weekCycleNowA.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này là tuần A'**
  String get weekCycleNowA;

  /// No description provided for @weekCycleNowB.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này là tuần B'**
  String get weekCycleNowB;

  /// No description provided for @yearTitle.
  ///
  /// In vi, this message translates to:
  /// **'Năm học'**
  String get yearTitle;

  /// No description provided for @yearAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm năm học'**
  String get yearAdd;

  /// No description provided for @yearName.
  ///
  /// In vi, this message translates to:
  /// **'Tên năm học'**
  String get yearName;

  /// No description provided for @yearNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: 2026-2027'**
  String get yearNameHint;

  /// No description provided for @yearStart.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu'**
  String get yearStart;

  /// No description provided for @yearEnd.
  ///
  /// In vi, this message translates to:
  /// **'Kết thúc'**
  String get yearEnd;

  /// No description provided for @yearTerms.
  ///
  /// In vi, this message translates to:
  /// **'Học kỳ'**
  String get yearTerms;

  /// No description provided for @yearTermAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm học kỳ'**
  String get yearTermAdd;

  /// No description provided for @yearTermName.
  ///
  /// In vi, this message translates to:
  /// **'Tên học kỳ'**
  String get yearTermName;

  /// No description provided for @yearTermNameHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: Học kỳ I'**
  String get yearTermNameHint;

  /// No description provided for @yearActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get yearActive;

  /// No description provided for @yearSetActive.
  ///
  /// In vi, this message translates to:
  /// **'Dùng năm học này'**
  String get yearSetActive;

  /// No description provided for @yearEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa khai báo năm học nào.'**
  String get yearEmpty;

  /// No description provided for @yearEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Khai báo năm học để sau này xem lại dữ liệu các năm trước.'**
  String get yearEmptyHint;

  /// No description provided for @yearEndBeforeStart.
  ///
  /// In vi, this message translates to:
  /// **'Ngày kết thúc phải sau ngày bắt đầu.'**
  String get yearEndBeforeStart;

  /// No description provided for @remindersTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc nhở'**
  String get remindersTitle;

  /// No description provided for @remindersNextLesson.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc trước mỗi tiết'**
  String get remindersNextLesson;

  /// No description provided for @remindersNextLessonHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mục này nhắc nhiều lần trong ngày. Phần lớn mọi người để tắt.'**
  String get remindersNextLessonHelp;

  /// No description provided for @remindersTomorrow.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lịch học ngày mai'**
  String get remindersTomorrow;

  /// No description provided for @remindersHomework.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc bài tập đến hạn'**
  String get remindersHomework;

  /// No description provided for @remindersExams.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lịch kiểm tra'**
  String get remindersExams;

  /// No description provided for @remindersChanges.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc khi lịch thay đổi'**
  String get remindersChanges;

  /// No description provided for @remindersMinutesBefore.
  ///
  /// In vi, this message translates to:
  /// **'{minutes, plural, other{Trước {minutes} phút}}'**
  String remindersMinutesBefore(int minutes);

  /// No description provided for @remindersDaysBefore.
  ///
  /// In vi, this message translates to:
  /// **'{days, plural, =0{Đúng ngày} =1{Trước 1 ngày} other{Trước {days} ngày}}'**
  String remindersDaysBefore(int days);

  /// No description provided for @remindersAtTime.
  ///
  /// In vi, this message translates to:
  /// **'Nhắc lúc {time}'**
  String remindersAtTime(String time);

  /// No description provided for @remindersPermissionTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cho phép thông báo'**
  String get remindersPermissionTitle;

  /// No description provided for @remindersPermissionBody.
  ///
  /// In vi, this message translates to:
  /// **'iHuou cần quyền thông báo để nhắc bạn. Lời nhắc được tạo ngay trên máy, không gửi gì ra ngoài.'**
  String get remindersPermissionBody;

  /// No description provided for @remindersPermissionDenied.
  ///
  /// In vi, this message translates to:
  /// **'Bạn đã tắt thông báo cho iHuou. Mở Cài đặt của máy để bật lại.'**
  String get remindersPermissionDenied;

  /// No description provided for @remindersOpenSettings.
  ///
  /// In vi, this message translates to:
  /// **'Mở Cài đặt'**
  String get remindersOpenSettings;

  /// No description provided for @shareTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ thời khóa biểu'**
  String get shareTitle;

  /// No description provided for @shareIntro.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thời khóa biểu cho bạn bè hoặc sang máy khác.'**
  String get shareIntro;

  /// No description provided for @shareByCode.
  ///
  /// In vi, this message translates to:
  /// **'Chuỗi mã'**
  String get shareByCode;

  /// No description provided for @shareByFile.
  ///
  /// In vi, this message translates to:
  /// **'File'**
  String get shareByFile;

  /// No description provided for @shareQrHelp.
  ///
  /// In vi, this message translates to:
  /// **'Người nhận mở iHuou, vào Khác > Nhận thời khóa biểu rồi dán mã chia sẻ.'**
  String get shareQrHelp;

  /// No description provided for @shareCodeHelp.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép chuỗi này rồi gửi qua tin nhắn. Người nhận dán vào Khác > Nhận thời khóa biểu.'**
  String get shareCodeHelp;

  /// No description provided for @shareFileHelp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi file qua AirDrop, Zalo, email hay bất cứ cách nào bạn muốn.'**
  String get shareFileHelp;

  /// No description provided for @shareNothingToShare.
  ///
  /// In vi, this message translates to:
  /// **'Thời khóa biểu còn trống, chưa có gì để chia sẻ.'**
  String get shareNothingToShare;

  /// No description provided for @sharePrivacyNote.
  ///
  /// In vi, this message translates to:
  /// **'Bản chia sẻ không mang tên học sinh, tên trường, ghi chú riêng hay ảnh đại diện. Tên giáo viên chỉ được gửi khi bạn bật công tắc bên dưới.'**
  String get sharePrivacyNote;

  /// No description provided for @receiveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Nhận thời khóa biểu'**
  String get receiveTitle;

  /// No description provided for @receiveIntro.
  ///
  /// In vi, this message translates to:
  /// **'Dán chuỗi mã hoặc chọn file người khác gửi cho bạn. App cho xem trước, bạn đồng ý thì mới nhập.'**
  String get receiveIntro;

  /// No description provided for @receivePasteCode.
  ///
  /// In vi, this message translates to:
  /// **'Dán chuỗi mã'**
  String get receivePasteCode;

  /// No description provided for @receivePickFile.
  ///
  /// In vi, this message translates to:
  /// **'Chọn file'**
  String get receivePickFile;

  /// No description provided for @receivePreviewTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get receivePreviewTitle;

  /// No description provided for @receivePreviewLessons.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{{count} tiết học}}'**
  String receivePreviewLessons(int count);

  /// No description provided for @receivePreviewSubjects.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{{count} môn học}}'**
  String receivePreviewSubjects(int count);

  /// No description provided for @receiveIntoProfile.
  ///
  /// In vi, this message translates to:
  /// **'Nhập vào hồ sơ'**
  String get receiveIntoProfile;

  /// No description provided for @receiveMode.
  ///
  /// In vi, this message translates to:
  /// **'Cách nhập'**
  String get receiveMode;

  /// No description provided for @receiveModeMerge.
  ///
  /// In vi, this message translates to:
  /// **'Thêm vào lịch đang có'**
  String get receiveModeMerge;

  /// No description provided for @receiveModeMergeHelp.
  ///
  /// In vi, this message translates to:
  /// **'Giữ nguyên các tiết hiện tại, chỉ thêm tiết chưa có.'**
  String get receiveModeMergeHelp;

  /// No description provided for @receiveModeReplace.
  ///
  /// In vi, this message translates to:
  /// **'Thay toàn bộ lịch'**
  String get receiveModeReplace;

  /// No description provided for @receiveModeReplaceHelp.
  ///
  /// In vi, this message translates to:
  /// **'Xóa thời khóa biểu đang có của hồ sơ này rồi dùng lịch mới.'**
  String get receiveModeReplaceHelp;

  /// No description provided for @receiveConfirm.
  ///
  /// In vi, this message translates to:
  /// **'Nhập dữ liệu'**
  String get receiveConfirm;

  /// No description provided for @receiveDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã nhập xong.'**
  String get receiveDone;

  /// No description provided for @receiveErrorNotReadable.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được nội dung này. Có thể chuỗi mã bị thiếu một đoạn khi chép.'**
  String get receiveErrorNotReadable;

  /// No description provided for @receiveErrorEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung này không có thời khóa biểu nào.'**
  String get receiveErrorEmpty;

  /// No description provided for @receiveErrorTooNew.
  ///
  /// In vi, this message translates to:
  /// **'Nội dung này được tạo bằng bản iHuou mới hơn. Hãy cập nhật app rồi thử lại.'**
  String get receiveErrorTooNew;

  /// No description provided for @backupTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sao lưu và khôi phục'**
  String get backupTitle;

  /// No description provided for @backupIntro.
  ///
  /// In vi, this message translates to:
  /// **'Bản sao lưu chứa toàn bộ dữ liệu của mọi hồ sơ: thời khóa biểu, bài tập, lịch kiểm tra, lịch riêng, sách vở và cài đặt.'**
  String get backupIntro;

  /// No description provided for @backupExport.
  ///
  /// In vi, this message translates to:
  /// **'Lưu bản sao ra file'**
  String get backupExport;

  /// No description provided for @backupImport.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục từ file'**
  String get backupImport;

  /// No description provided for @backupExportDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo file sao lưu.'**
  String get backupExportDone;

  /// No description provided for @backupWarning.
  ///
  /// In vi, this message translates to:
  /// **'Bản sao lưu có đầy đủ thông tin bạn đã nhập, kể cả tên và tên trường. Giữ file ở nơi riêng tư, đừng gửi cho người lạ.'**
  String get backupWarning;

  /// No description provided for @backupNoCloudNote.
  ///
  /// In vi, this message translates to:
  /// **'iHuou không có máy chủ nên không tự sao lưu được. Bạn tự giữ file này.'**
  String get backupNoCloudNote;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khôi phục dữ liệu?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreBody.
  ///
  /// In vi, this message translates to:
  /// **'Toàn bộ dữ liệu đang có trên máy, của mọi hồ sơ, sẽ bị thay bằng dữ liệu trong file. Việc này không hoàn tác được.'**
  String get backupRestoreBody;

  /// No description provided for @backupRestoreDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã khôi phục dữ liệu.'**
  String get backupRestoreDone;

  /// No description provided for @backupProfilesInFile.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, other{File này có {count} hồ sơ}}'**
  String backupProfilesInFile(int count);

  /// No description provided for @exportTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xuất và in'**
  String get exportTitle;

  /// No description provided for @exportIntro.
  ///
  /// In vi, this message translates to:
  /// **'Tạo ảnh hoặc file PDF thời khóa biểu để xem khi không có mạng, gửi cho người khác hoặc in ra dán ở góc học tập.'**
  String get exportIntro;

  /// No description provided for @exportImage.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thành ảnh'**
  String get exportImage;

  /// No description provided for @exportPdf.
  ///
  /// In vi, this message translates to:
  /// **'Lưu thành PDF'**
  String get exportPdf;

  /// No description provided for @exportRangeDay.
  ///
  /// In vi, this message translates to:
  /// **'Một ngày'**
  String get exportRangeDay;

  /// No description provided for @exportRangeWeek.
  ///
  /// In vi, this message translates to:
  /// **'Cả tuần'**
  String get exportRangeWeek;

  /// No description provided for @exportIncludeQr.
  ///
  /// In vi, this message translates to:
  /// **'Kèm mã QR chia sẻ'**
  String get exportIncludeQr;

  /// No description provided for @exportDone.
  ///
  /// In vi, this message translates to:
  /// **'Đã tạo file.'**
  String get exportDone;

  /// No description provided for @exportFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không tạo được file. Thử lại một lần nữa.'**
  String get exportFailed;

  /// No description provided for @emptyNoData.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có gì ở đây.'**
  String get emptyNoData;

  /// No description provided for @errorSomethingWrong.
  ///
  /// In vi, this message translates to:
  /// **'Có lỗi xảy ra. Thử lại một lần nữa.'**
  String get errorSomethingWrong;

  /// No description provided for @errorRequiredField.
  ///
  /// In vi, this message translates to:
  /// **'Chỗ này không được để trống.'**
  String get errorRequiredField;

  /// No description provided for @validationPickSubject.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa chọn môn học.'**
  String get validationPickSubject;

  /// No description provided for @validationPickDate.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa chọn ngày.'**
  String get validationPickDate;

  /// No description provided for @sampleStudentName.
  ///
  /// In vi, this message translates to:
  /// **'Hoàng Thu Hương'**
  String get sampleStudentName;

  /// No description provided for @sampleClassName.
  ///
  /// In vi, this message translates to:
  /// **'10I'**
  String get sampleClassName;

  /// No description provided for @sampleSchoolName.
  ///
  /// In vi, this message translates to:
  /// **'THPT Triệu Quang Phục'**
  String get sampleSchoolName;

  /// No description provided for @settingsProfileSectionHelp.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ áp dụng cho hồ sơ đang mở. Hồ sơ khác giữ lựa chọn riêng.'**
  String get settingsProfileSectionHelp;

  /// No description provided for @periodsAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiết vào buổi này'**
  String get periodsAdd;

  /// No description provided for @periodsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tiết {index}?'**
  String periodsDeleteTitle(int index);

  /// No description provided for @yearDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa năm học này?'**
  String get yearDeleteTitle;

  /// No description provided for @yearDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Chỉ năm học này và các học kỳ của nó bị xóa. Thời khóa biểu, bài tập và lịch kiểm tra bạn đã ghi vẫn còn nguyên.'**
  String get yearDeleteBody;

  /// No description provided for @yearTermDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa học kỳ này?'**
  String get yearTermDeleteTitle;

  /// No description provided for @yearTermDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Học kỳ bị xóa khỏi năm học. Dữ liệu học tập trong khoảng thời gian đó vẫn còn.'**
  String get yearTermDeleteBody;

  /// No description provided for @yearTermEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chia học kỳ.'**
  String get yearTermEmpty;

  /// No description provided for @valueNotSet.
  ///
  /// In vi, this message translates to:
  /// **'Chưa chọn'**
  String get valueNotSet;

  /// No description provided for @subjectNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có môn'**
  String get subjectNone;

  /// No description provided for @profileNeedOneHint.
  ///
  /// In vi, this message translates to:
  /// **'Bạn cần tạo hồ sơ học sinh trước đã.'**
  String get profileNeedOneHint;

  /// No description provided for @actionPreviousDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trước'**
  String get actionPreviousDay;

  /// No description provided for @actionNextDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sau'**
  String get actionNextDay;

  /// No description provided for @validationPickWeekday.
  ///
  /// In vi, this message translates to:
  /// **'Bạn chưa chọn thứ.'**
  String get validationPickWeekday;

  /// No description provided for @lessonWeekPattern.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng cho tuần'**
  String get lessonWeekPattern;

  /// No description provided for @timetableDayOff.
  ///
  /// In vi, this message translates to:
  /// **'Được nghỉ'**
  String get timetableDayOff;

  /// No description provided for @timetableDeleteLessonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tiết này?'**
  String get timetableDeleteLessonTitle;

  /// No description provided for @timetableDeleteLessonBody.
  ///
  /// In vi, this message translates to:
  /// **'Tiết này bị xóa khỏi thời khóa biểu hằng tuần. Bài tập và lịch kiểm tra của môn đó vẫn còn.'**
  String get timetableDeleteLessonBody;

  /// No description provided for @timetableCopyFrom.
  ///
  /// In vi, this message translates to:
  /// **'Chép từ thứ'**
  String get timetableCopyFrom;

  /// No description provided for @timetableCopyTo.
  ///
  /// In vi, this message translates to:
  /// **'Chép sang thứ'**
  String get timetableCopyTo;

  /// No description provided for @timetableCopyConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chép lịch sang {day}?'**
  String timetableCopyConfirmTitle(String day);

  /// No description provided for @timetableCopyConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Các tiết đang có trong ngày đó sẽ bị thay bằng các tiết vừa chép.'**
  String get timetableCopyConfirmBody;

  /// No description provided for @timetableCopyEmptySource.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bạn chọn chưa có tiết nào để chép. Hãy chọn ngày khác.'**
  String get timetableCopyEmptySource;

  /// No description provided for @homeworkDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bài tập này?'**
  String get homeworkDeleteTitle;

  /// No description provided for @homeworkDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Bài tập bị xóa khỏi danh sách và không còn được nhắc.'**
  String get homeworkDeleteBody;

  /// No description provided for @examsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa bài kiểm tra này?'**
  String get examsDeleteTitle;

  /// No description provided for @examsDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Bài kiểm tra bị xóa khỏi danh sách và không còn được nhắc.'**
  String get examsDeleteBody;

  /// No description provided for @remindersUseDefault.
  ///
  /// In vi, this message translates to:
  /// **'Theo cài đặt chung'**
  String get remindersUseDefault;

  /// No description provided for @eventsDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày'**
  String get eventsDate;

  /// No description provided for @eventsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa hoạt động này?'**
  String get eventsDeleteTitle;

  /// No description provided for @eventsDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Hoạt động bị xóa khỏi lịch riêng. Thời khóa biểu ở trường không thay đổi.'**
  String get eventsDeleteBody;

  /// No description provided for @exceptionsDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi này?'**
  String get exceptionsDeleteTitle;

  /// No description provided for @exceptionsDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Ngày đó sẽ trở lại đúng thời khóa biểu hằng tuần.'**
  String get exceptionsDeleteBody;

  /// No description provided for @suppliesAllItems.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả đồ dùng'**
  String get suppliesAllItems;

  /// No description provided for @suppliesBindingHint.
  ///
  /// In vi, this message translates to:
  /// **'Để trống nếu ngày nào cũng cần mang.'**
  String get suppliesBindingHint;

  /// No description provided for @suppliesEveryDayHint.
  ///
  /// In vi, this message translates to:
  /// **'Cần mang hằng ngày'**
  String get suppliesEveryDayHint;

  /// No description provided for @suppliesBoundSubject.
  ///
  /// In vi, this message translates to:
  /// **'Theo môn {subject}'**
  String suppliesBoundSubject(String subject);

  /// No description provided for @suppliesBoundDay.
  ///
  /// In vi, this message translates to:
  /// **'Cần vào {day}'**
  String suppliesBoundDay(String day);

  /// No description provided for @suppliesPackedResetsDaily.
  ///
  /// In vi, this message translates to:
  /// **'Dấu \"Đã chuẩn bị\" tự bỏ khi sang ngày mới.'**
  String get suppliesPackedResetsDaily;

  /// No description provided for @suppliesDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa đồ dùng này?'**
  String get suppliesDeleteTitle;

  /// No description provided for @suppliesDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Đồ dùng bị xóa khỏi danh sách cần mang.'**
  String get suppliesDeleteBody;

  /// No description provided for @notifLessonTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sắp tới tiết {subject}'**
  String notifLessonTitle(String subject);

  /// No description provided for @notifLessonBody.
  ///
  /// In vi, this message translates to:
  /// **'Tiết {period} bắt đầu lúc {time}.'**
  String notifLessonBody(int period, String time);

  /// No description provided for @notifTomorrowTitle.
  ///
  /// In vi, this message translates to:
  /// **'Lịch học ngày mai'**
  String get notifTomorrowTitle;

  /// No description provided for @notifTomorrowBody.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =1{Mai có 1 tiết, bắt đầu lúc {time}.} other{Mai có {count} tiết, bắt đầu lúc {time}.}}'**
  String notifTomorrowBody(int count, String time);

  /// No description provided for @notifHomeworkTitle.
  ///
  /// In vi, this message translates to:
  /// **'Bài tập sắp đến hạn'**
  String get notifHomeworkTitle;

  /// No description provided for @notifHomeworkBody.
  ///
  /// In vi, this message translates to:
  /// **'{subject}: {title}'**
  String notifHomeworkBody(String subject, String title);

  /// No description provided for @notifExamTitle.
  ///
  /// In vi, this message translates to:
  /// **'Sắp kiểm tra {subject}'**
  String notifExamTitle(String subject);

  /// No description provided for @notifExamBody.
  ///
  /// In vi, this message translates to:
  /// **'Nhớ ôn bài trước nhé.'**
  String get notifExamBody;

  /// No description provided for @notifChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Mai lịch học có thay đổi'**
  String get notifChangeTitle;

  /// No description provided for @notifChangeBody.
  ///
  /// In vi, this message translates to:
  /// **'Mở iHuou xem lại cho chắc.'**
  String get notifChangeBody;

  /// No description provided for @navHome.
  ///
  /// In vi, this message translates to:
  /// **'Trang chủ'**
  String get navHome;

  /// No description provided for @navSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Lịch học'**
  String get navSchedule;

  /// No description provided for @navTasks.
  ///
  /// In vi, this message translates to:
  /// **'Việc cần làm'**
  String get navTasks;

  /// No description provided for @navMore.
  ///
  /// In vi, this message translates to:
  /// **'Khác'**
  String get navMore;

  /// No description provided for @themeForest.
  ///
  /// In vi, this message translates to:
  /// **'Khu rừng nhỏ'**
  String get themeForest;

  /// No description provided for @themeBloom.
  ///
  /// In vi, this message translates to:
  /// **'Vườn hoa xinh'**
  String get themeBloom;

  /// No description provided for @themeExplorer.
  ///
  /// In vi, this message translates to:
  /// **'Nhà thám hiểm'**
  String get themeExplorer;

  /// No description provided for @themePixel.
  ///
  /// In vi, this message translates to:
  /// **'Pixel Pop'**
  String get themePixel;

  /// No description provided for @themePixelNote.
  ///
  /// In vi, this message translates to:
  /// **'Góc vuông, viền đậm, chữ pixel như trò chơi điện tử xưa.'**
  String get themePixelNote;

  /// No description provided for @themeLight.
  ///
  /// In vi, this message translates to:
  /// **'Sáng'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In vi, this message translates to:
  /// **'Tối'**
  String get themeDark;

  /// No description provided for @themeInUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get themeInUse;

  /// No description provided for @homeHello.
  ///
  /// In vi, this message translates to:
  /// **'Xin chào!'**
  String get homeHello;

  /// No description provided for @homeLessonsToday.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Hôm nay không có tiết} other{Hôm nay có {count} tiết}}'**
  String homeLessonsToday(int count);

  /// No description provided for @homeLessonsOnDay.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Không có tiết nào} other{Có {count} tiết}}'**
  String homeLessonsOnDay(int count);

  /// No description provided for @homeNextAt.
  ///
  /// In vi, this message translates to:
  /// **'Tiếp theo: {subject} lúc {time}'**
  String homeNextAt(String subject, String time);

  /// No description provided for @homeDoneForToday.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay học xong rồi!'**
  String get homeDoneForToday;

  /// No description provided for @homeSeeWeek.
  ///
  /// In vi, this message translates to:
  /// **'Xem tuần'**
  String get homeSeeWeek;

  /// No description provided for @homeSeeAll.
  ///
  /// In vi, this message translates to:
  /// **'Tất cả việc'**
  String get homeSeeAll;

  /// No description provided for @lessonNow.
  ///
  /// In vi, this message translates to:
  /// **'Đang học'**
  String get lessonNow;

  /// No description provided for @tasksGroupSoon.
  ///
  /// In vi, this message translates to:
  /// **'Hôm nay và ngày mai'**
  String get tasksGroupSoon;

  /// No description provided for @tasksGroupThisWeek.
  ///
  /// In vi, this message translates to:
  /// **'Tuần này'**
  String get tasksGroupThisWeek;

  /// No description provided for @tasksGroupLater.
  ///
  /// In vi, this message translates to:
  /// **'Sau này'**
  String get tasksGroupLater;

  /// No description provided for @tasksEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Chưa có việc nào cần làm.'**
  String get tasksEmpty;

  /// No description provided for @tasksEmptyHint.
  ///
  /// In vi, this message translates to:
  /// **'Ghi bài tập hoặc lịch kiểm tra vào đây để khỏi quên.'**
  String get tasksEmptyHint;

  /// No description provided for @tasksDue.
  ///
  /// In vi, this message translates to:
  /// **'Hạn: {when}'**
  String tasksDue(String when);

  /// No description provided for @tasksReview.
  ///
  /// In vi, this message translates to:
  /// **'Ôn: {scope}'**
  String tasksReview(String scope);

  /// No description provided for @timetableBreak.
  ///
  /// In vi, this message translates to:
  /// **'{minutes, plural, other{Ra chơi {minutes} phút}}'**
  String timetableBreak(int minutes);

  /// No description provided for @timetableWeekNumber.
  ///
  /// In vi, this message translates to:
  /// **'Tuần {week}'**
  String timetableWeekNumber(int week);

  /// No description provided for @timetablePrevDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày trước'**
  String get timetablePrevDay;

  /// No description provided for @timetableNextDay.
  ///
  /// In vi, this message translates to:
  /// **'Ngày sau'**
  String get timetableNextDay;

  /// No description provided for @moreStudy.
  ///
  /// In vi, this message translates to:
  /// **'Học tập'**
  String get moreStudy;

  /// No description provided for @moreShareData.
  ///
  /// In vi, this message translates to:
  /// **'Chia sẻ và dữ liệu'**
  String get moreShareData;

  /// No description provided for @moreProfileActions.
  ///
  /// In vi, this message translates to:
  /// **'Đổi hồ sơ · Thêm hồ sơ'**
  String get moreProfileActions;

  /// No description provided for @moreOtherSettings.
  ///
  /// In vi, this message translates to:
  /// **'Cài đặt khác'**
  String get moreOtherSettings;

  /// No description provided for @statusOn.
  ///
  /// In vi, this message translates to:
  /// **'Đang bật'**
  String get statusOn;

  /// No description provided for @statusOff.
  ///
  /// In vi, this message translates to:
  /// **'Đang tắt'**
  String get statusOff;

  /// No description provided for @actionDiscard.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ thay đổi'**
  String get actionDiscard;

  /// No description provided for @unsavedTitle.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu thay đổi'**
  String get unsavedTitle;

  /// No description provided for @unsavedBody.
  ///
  /// In vi, this message translates to:
  /// **'Bạn vừa chọn lại nhưng chưa bấm Lưu. Thoát ra thì lựa chọn mới sẽ mất.'**
  String get unsavedBody;

  /// No description provided for @unsavedKeepEditing.
  ///
  /// In vi, this message translates to:
  /// **'Ở lại'**
  String get unsavedKeepEditing;

  /// No description provided for @exceptionsEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa thay đổi lịch'**
  String get exceptionsEdit;

  /// No description provided for @periodsDeleteAffected.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có tiết học nào xếp vào tiết này, xóa không ảnh hưởng thời khóa biểu.} other{Có {count} tiết học đang xếp vào tiết này. Các tiết đó vẫn còn trong thời khóa biểu nhưng sẽ không còn giờ học.}}'**
  String periodsDeleteAffected(int count);

  /// No description provided for @timetableSlotTakenBy.
  ///
  /// In vi, this message translates to:
  /// **'Tiết này đã có môn {subject}. Chọn tiết khác hoặc xóa tiết {subject} trước.'**
  String timetableSlotTakenBy(String subject);

  /// No description provided for @periodsOverlap.
  ///
  /// In vi, this message translates to:
  /// **'Giờ này trùng với {period} ({range}).'**
  String periodsOverlap(String period, String range);

  /// No description provided for @homeworkAssignedAfterDue.
  ///
  /// In vi, this message translates to:
  /// **'Ngày giao phải trước hoặc trùng hạn nộp.'**
  String get homeworkAssignedAfterDue;

  /// No description provided for @yearTermOutsideYear.
  ///
  /// In vi, this message translates to:
  /// **'Học kỳ phải nằm trong năm học ({start} – {end}).'**
  String yearTermOutsideYear(String start, String end);

  /// No description provided for @exceptionsMakeupSlotTaken.
  ///
  /// In vi, this message translates to:
  /// **'Tiết này đã có môn {subject}. Hãy dùng Đổi tiết hoặc chọn tiết trống.'**
  String exceptionsMakeupSlotTaken(String subject);

  /// No description provided for @exceptionsLessonOffEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Tiết này không có môn nào trong những ngày đã chọn.'**
  String get exceptionsLessonOffEmpty;

  /// No description provided for @subjectsDuplicateName.
  ///
  /// In vi, this message translates to:
  /// **'Đã có môn {name}. Hãy đặt tên khác.'**
  String subjectsDuplicateName(String name);

  /// No description provided for @avatarTitle.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh đại diện'**
  String get avatarTitle;

  /// No description provided for @avatarChoose.
  ///
  /// In vi, this message translates to:
  /// **'Chọn ảnh'**
  String get avatarChoose;

  /// No description provided for @avatarChange.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ảnh'**
  String get avatarChange;

  /// No description provided for @avatarRemove.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh'**
  String get avatarRemove;

  /// No description provided for @avatarRemoveTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa ảnh đại diện?'**
  String get avatarRemoveTitle;

  /// No description provided for @avatarRemoveBody.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ sẽ dùng lại hình linh vật mặc định. Ảnh trên máy này sẽ bị xóa.'**
  String get avatarRemoveBody;

  /// No description provided for @avatarHelp.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh chỉ lưu trên máy này. iHuou không xin quyền xem thư viện ảnh: app chỉ nhận đúng một ảnh bạn chọn.'**
  String get avatarHelp;

  /// No description provided for @avatarCropTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cắt ảnh'**
  String get avatarCropTitle;

  /// No description provided for @avatarCropHint.
  ///
  /// In vi, this message translates to:
  /// **'Kéo để di chuyển ảnh, chụm hai ngón để phóng to.'**
  String get avatarCropHint;

  /// No description provided for @avatarShapeCircle.
  ///
  /// In vi, this message translates to:
  /// **'Tròn'**
  String get avatarShapeCircle;

  /// No description provided for @avatarShapeSquare.
  ///
  /// In vi, this message translates to:
  /// **'Vuông'**
  String get avatarShapeSquare;

  /// No description provided for @avatarZoom.
  ///
  /// In vi, this message translates to:
  /// **'Phóng to'**
  String get avatarZoom;

  /// No description provided for @avatarPickFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không mở được ảnh này. Hãy chọn ảnh khác.'**
  String get avatarPickFailed;

  /// No description provided for @avatarSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Không lưu được ảnh đại diện.'**
  String get avatarSaveFailed;

  /// No description provided for @backupIncludeAvatars.
  ///
  /// In vi, this message translates to:
  /// **'Kèm ảnh đại diện'**
  String get backupIncludeAvatars;

  /// No description provided for @backupIncludeAvatarsHelp.
  ///
  /// In vi, this message translates to:
  /// **'Ảnh nằm ngay trong file sao lưu. Đừng gửi file này cho người khác.'**
  String get backupIncludeAvatarsHelp;

  /// No description provided for @subjectLocalEdu.
  ///
  /// In vi, this message translates to:
  /// **'Giáo dục địa phương'**
  String get subjectLocalEdu;

  /// No description provided for @subjectFlagCeremony.
  ///
  /// In vi, this message translates to:
  /// **'Chào cờ'**
  String get subjectFlagCeremony;

  /// No description provided for @subjectHomeroom.
  ///
  /// In vi, this message translates to:
  /// **'Sinh hoạt lớp'**
  String get subjectHomeroom;

  /// No description provided for @editionsTitle.
  ///
  /// In vi, this message translates to:
  /// **'Đợt thời khóa biểu'**
  String get editionsTitle;

  /// No description provided for @editionsIntro.
  ///
  /// In vi, this message translates to:
  /// **'Trường thường đổi thời khóa biểu vài lần trong năm. Mỗi đợt có một ngày bắt đầu áp dụng, các tuần trước đó vẫn giữ lịch cũ.'**
  String get editionsIntro;

  /// No description provided for @editionFromDate.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng từ {date}'**
  String editionFromDate(String date);

  /// No description provided for @editionFromStart.
  ///
  /// In vi, this message translates to:
  /// **'Áp dụng từ đầu'**
  String get editionFromStart;

  /// No description provided for @editionLessonCount.
  ///
  /// In vi, this message translates to:
  /// **'{count, plural, =0{Chưa có tiết nào} other{{count} tiết}}'**
  String editionLessonCount(int count);

  /// No description provided for @editionInUse.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get editionInUse;

  /// No description provided for @editionUpcoming.
  ///
  /// In vi, this message translates to:
  /// **'Sắp áp dụng'**
  String get editionUpcoming;

  /// No description provided for @editionPast.
  ///
  /// In vi, this message translates to:
  /// **'Đã qua'**
  String get editionPast;

  /// No description provided for @editionAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm đợt mới'**
  String get editionAdd;

  /// No description provided for @editionStartDate.
  ///
  /// In vi, this message translates to:
  /// **'Ngày bắt đầu áp dụng'**
  String get editionStartDate;

  /// No description provided for @editionCopyCurrent.
  ///
  /// In vi, this message translates to:
  /// **'Chép từ thời khóa biểu đang dùng'**
  String get editionCopyCurrent;

  /// No description provided for @editionStartEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Bắt đầu với bảng trống'**
  String get editionStartEmpty;

  /// No description provided for @editionChangeDate.
  ///
  /// In vi, this message translates to:
  /// **'Đổi ngày áp dụng'**
  String get editionChangeDate;

  /// No description provided for @editionDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa đợt này'**
  String get editionDelete;

  /// No description provided for @editionDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa đợt thời khóa biểu?'**
  String get editionDeleteTitle;

  /// No description provided for @editionDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Đợt này có {count} tiết và sẽ bị xóa. Các ngày thuộc đợt này sẽ dùng đợt đứng trước nó.'**
  String editionDeleteBody(int count);

  /// No description provided for @editionDateTaken.
  ///
  /// In vi, this message translates to:
  /// **'Đã có một đợt bắt đầu từ ngày này. Hãy chọn ngày khác.'**
  String get editionDateTaken;

  /// No description provided for @timetableStartsOn.
  ///
  /// In vi, this message translates to:
  /// **'Thời khóa biểu bắt đầu áp dụng từ {date}.'**
  String timetableStartsOn(String date);

  /// No description provided for @lessonTeacherSuggest.
  ///
  /// In vi, this message translates to:
  /// **'Giáo viên thường dạy môn này'**
  String get lessonTeacherSuggest;

  /// No description provided for @lessonTeacherHint.
  ///
  /// In vi, this message translates to:
  /// **'Ví dụ: P.Anh hoặc cô Lan'**
  String get lessonTeacherHint;

  /// No description provided for @shareIncludeTeachers.
  ///
  /// In vi, this message translates to:
  /// **'Kèm tên giáo viên'**
  String get shareIncludeTeachers;

  /// No description provided for @shareIncludeTeachersHelp.
  ///
  /// In vi, this message translates to:
  /// **'Cả lớp thường chung thầy cô nên gửi kèm rất tiện. Tên giáo viên là thông tin của người khác nên mặc định tắt.'**
  String get shareIncludeTeachersHelp;

  /// No description provided for @periodTemplatesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Kiểu ra chơi'**
  String get periodTemplatesTitle;

  /// No description provided for @periodTemplatesHelp.
  ///
  /// In vi, this message translates to:
  /// **'Đổi chỗ và độ dài ra chơi theo kiểu hay gặp ở trường, giữ giờ vào học và số tiết. Đây chỉ là gợi ý từ một khảo sát nhỏ, không phải quy định. Bạn vẫn sửa được từng tiết.'**
  String get periodTemplatesHelp;

  /// No description provided for @periodTemplateStandard.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định: ra chơi 20 phút buổi sáng, 15 phút buổi chiều, sau tiết 2'**
  String get periodTemplateStandard;

  /// No description provided for @periodTemplate15After2.
  ///
  /// In vi, this message translates to:
  /// **'Ra chơi 15 phút sau tiết 2'**
  String get periodTemplate15After2;

  /// No description provided for @periodTemplate30After2.
  ///
  /// In vi, this message translates to:
  /// **'Ra chơi 30 phút sau tiết 2'**
  String get periodTemplate30After2;

  /// No description provided for @periodTemplate15After3.
  ///
  /// In vi, this message translates to:
  /// **'Ra chơi 15 phút sau tiết 3'**
  String get periodTemplate15After3;

  /// No description provided for @periodTemplateNone.
  ///
  /// In vi, this message translates to:
  /// **'Không ra chơi lớn, chỉ nghỉ 5 phút giữa các tiết'**
  String get periodTemplateNone;

  /// No description provided for @periodTemplateConfirmTitle.
  ///
  /// In vi, this message translates to:
  /// **'Áp kiểu ra chơi này?'**
  String get periodTemplateConfirmTitle;

  /// No description provided for @periodTemplateConfirmBody.
  ///
  /// In vi, this message translates to:
  /// **'Giờ của các tiết buổi sáng và buổi chiều sẽ được tính lại theo kiểu \"{name}\". Tiết học đã xếp không bị ảnh hưởng.'**
  String periodTemplateConfirmBody(String name);

  /// No description provided for @periodTemplateApplied.
  ///
  /// In vi, this message translates to:
  /// **'Đã áp kiểu ra chơi'**
  String get periodTemplateApplied;

  /// No description provided for @receivePreviewTeachers.
  ///
  /// In vi, this message translates to:
  /// **'Có kèm tên giáo viên'**
  String get receivePreviewTeachers;

  /// No description provided for @noticeSaveFailed.
  ///
  /// In vi, this message translates to:
  /// **'Chưa lưu được thay đổi vừa rồi. Máy có thể đã hết chỗ trống. Hãy thử lại.'**
  String get noticeSaveFailed;

  /// No description provided for @noticeDataRecovered.
  ///
  /// In vi, this message translates to:
  /// **'Không đọc được dữ liệu đã lưu nên app mở với dữ liệu trống. Bản gốc vẫn được giữ lại trong máy. Đừng xóa app trước khi hỏi người hỗ trợ.'**
  String get noticeDataRecovered;

  /// No description provided for @noticeBellDropped.
  ///
  /// In vi, this message translates to:
  /// **'Một khung giờ bị lỗi nên đã bỏ. Kiểm tra lại Khung giờ theo trường.'**
  String get noticeBellDropped;

  /// No description provided for @noticeAcknowledge.
  ///
  /// In vi, this message translates to:
  /// **'Đã hiểu'**
  String get noticeAcknowledge;

  /// No description provided for @noticeImportTooBig.
  ///
  /// In vi, this message translates to:
  /// **'File này quá lớn so với một bản sao lưu hay một thời khóa biểu của iHuou nên không được đọc. Có thể bạn chọn nhầm file.'**
  String get noticeImportTooBig;

  /// No description provided for @notifTitleForProfile.
  ///
  /// In vi, this message translates to:
  /// **'{name} · {title}'**
  String notifTitleForProfile(String name, String title);

  /// No description provided for @notifTestTitle.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo thử của iHuou'**
  String get notifTestTitle;

  /// No description provided for @notifTestNow.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo này hiện ngay. Thấy nó nghĩa là app gửi được thông báo.'**
  String get notifTestNow;

  /// No description provided for @notifTestLater.
  ///
  /// In vi, this message translates to:
  /// **'Thông báo hẹn giờ, đến sau 1 phút. Thấy nó nghĩa là lời nhắc xếp giờ cũng chạy.'**
  String get notifTestLater;

  /// No description provided for @remindersTestButton.
  ///
  /// In vi, this message translates to:
  /// **'Gửi thông báo thử'**
  String get remindersTestButton;

  /// No description provided for @remindersTestHelp.
  ///
  /// In vi, this message translates to:
  /// **'Gửi một thông báo hiện ngay và một thông báo hẹn sau 1 phút. Hãy vuốt về màn hình chính để thấy cái thứ hai.'**
  String get remindersTestHelp;

  /// No description provided for @remindersTestSent.
  ///
  /// In vi, this message translates to:
  /// **'Đã gửi. Thông báo thứ hai sẽ đến sau 1 phút.'**
  String get remindersTestSent;

  /// No description provided for @remindersTestDenied.
  ///
  /// In vi, this message translates to:
  /// **'iPhone chưa cho phép thông báo. Hãy bật trong Cài đặt rồi thử lại.'**
  String get remindersTestDenied;

  /// No description provided for @remindersTestUnavailable.
  ///
  /// In vi, this message translates to:
  /// **'Máy này không gửi được thông báo (ví dụ khi chạy trên trình duyệt web).'**
  String get remindersTestUnavailable;

  /// No description provided for @remindersSoundTitle.
  ///
  /// In vi, this message translates to:
  /// **'Âm nhắc vui nhộn của iHuou'**
  String get remindersSoundTitle;

  /// No description provided for @remindersSoundHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bật: lời nhắc kêu tiếng chuông vui của iHuou. Tắt: dùng âm mặc định của iPhone. Máy đang bật chế độ im lặng hoặc Tập trung thì không kêu.'**
  String get remindersSoundHelp;

  /// No description provided for @remindersAllProfilesNote.
  ///
  /// In vi, this message translates to:
  /// **'Lời nhắc được gửi cho cả {count} hồ sơ trên máy này. Mỗi hồ sơ dùng cài đặt nhắc riêng và thông báo ghi tên hồ sơ. Bạn đang sửa cài đặt của hồ sơ {name}.'**
  String remindersAllProfilesNote(int count, String name);

  /// No description provided for @remindersIssueSome.
  ///
  /// In vi, this message translates to:
  /// **'Lần đặt nhắc gần nhất lỗi: {failed}/{total} lời nhắc không đặt được. Lỗi: {message}'**
  String remindersIssueSome(int failed, int total, String message);

  /// No description provided for @remindersIssueSetup.
  ///
  /// In vi, this message translates to:
  /// **'Không đặt được lời nhắc. Lỗi: {message}'**
  String remindersIssueSetup(String message);

  /// No description provided for @homeNowUntil.
  ///
  /// In vi, this message translates to:
  /// **'Đang học: {subject}, đến {time}'**
  String homeNowUntil(String subject, String time);

  /// No description provided for @timetableWeekScrollHint.
  ///
  /// In vi, this message translates to:
  /// **'Vuốt ngang để xem các ngày còn lại'**
  String get timetableWeekScrollHint;

  /// No description provided for @timetableCopyDayShort.
  ///
  /// In vi, this message translates to:
  /// **'Chép ngày'**
  String get timetableCopyDayShort;

  /// No description provided for @examsAddShort.
  ///
  /// In vi, this message translates to:
  /// **'Lịch thi'**
  String get examsAddShort;

  /// No description provided for @shareCopyCode.
  ///
  /// In vi, this message translates to:
  /// **'Sao chép mã'**
  String get shareCopyCode;

  /// No description provided for @shareShowFullCode.
  ///
  /// In vi, this message translates to:
  /// **'Xem toàn bộ mã'**
  String get shareShowFullCode;

  /// No description provided for @shareHideFullCode.
  ///
  /// In vi, this message translates to:
  /// **'Thu gọn'**
  String get shareHideFullCode;

  /// No description provided for @themeFollowsSystem.
  ///
  /// In vi, this message translates to:
  /// **'Hai ô Sáng và Tối chỉ để xem trước. App tự sáng hay tối theo cài đặt của iPhone.'**
  String get themeFollowsSystem;

  /// No description provided for @themeDefaultTag.
  ///
  /// In vi, this message translates to:
  /// **'Mặc định'**
  String get themeDefaultTag;

  /// No description provided for @a11yItemState.
  ///
  /// In vi, this message translates to:
  /// **'{name}, {state}'**
  String a11yItemState(String name, String state);

  /// No description provided for @bellTitle.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ theo trường'**
  String get bellTitle;

  /// No description provided for @bellMenuHelp.
  ///
  /// In vi, this message translates to:
  /// **'Mẫu theo cấp học, miền và mùa, đổi mùa theo ngày'**
  String get bellMenuHelp;

  /// No description provided for @bellIntro.
  ///
  /// In vi, this message translates to:
  /// **'Chọn một khung giờ gần với trường của bạn rồi sửa cho khớp. Giờ trong các mẫu chỉ để tham khảo, không phải quy định.'**
  String get bellIntro;

  /// No description provided for @bellNone.
  ///
  /// In vi, this message translates to:
  /// **'Chưa dùng khung giờ theo trường. App đang dùng giờ trong mục Khung giờ các tiết.'**
  String get bellNone;

  /// No description provided for @bellPickTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Chọn mẫu theo cấp, miền, mùa'**
  String get bellPickTemplate;

  /// No description provided for @bellTemplateNote.
  ///
  /// In vi, this message translates to:
  /// **'Giờ chỉ là mẫu tham khảo. Bạn sửa được toàn bộ.'**
  String get bellTemplateNote;

  /// No description provided for @bellLevel.
  ///
  /// In vi, this message translates to:
  /// **'Cấp học'**
  String get bellLevel;

  /// No description provided for @bellRegion.
  ///
  /// In vi, this message translates to:
  /// **'Miền'**
  String get bellRegion;

  /// No description provided for @bellSeason.
  ///
  /// In vi, this message translates to:
  /// **'Mùa'**
  String get bellSeason;

  /// No description provided for @bellAny.
  ///
  /// In vi, this message translates to:
  /// **'Không chọn'**
  String get bellAny;

  /// No description provided for @bellRegionNorth.
  ///
  /// In vi, this message translates to:
  /// **'Miền Bắc'**
  String get bellRegionNorth;

  /// No description provided for @bellRegionCentral.
  ///
  /// In vi, this message translates to:
  /// **'Miền Trung'**
  String get bellRegionCentral;

  /// No description provided for @bellRegionSouth.
  ///
  /// In vi, this message translates to:
  /// **'Miền Nam'**
  String get bellRegionSouth;

  /// No description provided for @bellSeasonSummer.
  ///
  /// In vi, this message translates to:
  /// **'Mùa hè'**
  String get bellSeasonSummer;

  /// No description provided for @bellSeasonWinter.
  ///
  /// In vi, this message translates to:
  /// **'Mùa đông'**
  String get bellSeasonWinter;

  /// No description provided for @bellSeasonNone.
  ///
  /// In vi, this message translates to:
  /// **'Không phân mùa'**
  String get bellSeasonNone;

  /// No description provided for @bellNoTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Không có mẫu nào khớp. Thử bỏ bớt lựa chọn.'**
  String get bellNoTemplate;

  /// No description provided for @bellUseTemplate.
  ///
  /// In vi, this message translates to:
  /// **'Dùng mẫu này'**
  String get bellUseTemplate;

  /// No description provided for @bellCustomize.
  ///
  /// In vi, this message translates to:
  /// **'Tùy chỉnh'**
  String get bellCustomize;

  /// No description provided for @bellPreview.
  ///
  /// In vi, this message translates to:
  /// **'Xem trước'**
  String get bellPreview;

  /// No description provided for @bellApplied.
  ///
  /// In vi, this message translates to:
  /// **'Đã áp khung giờ.'**
  String get bellApplied;

  /// No description provided for @bellLessonsLoseTime.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ này không có giờ cho {count} tiết học đã xếp. Các tiết đó vẫn còn, nhưng chưa có giờ cho tới khi bạn thêm tiết.'**
  String bellLessonsLoseTime(int count);

  /// No description provided for @bellYourSchedules.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ của bạn'**
  String get bellYourSchedules;

  /// No description provided for @bellActive.
  ///
  /// In vi, this message translates to:
  /// **'Đang dùng'**
  String get bellActive;

  /// No description provided for @bellSetActive.
  ///
  /// In vi, this message translates to:
  /// **'Dùng khung giờ này'**
  String get bellSetActive;

  /// No description provided for @bellEdit.
  ///
  /// In vi, this message translates to:
  /// **'Sửa'**
  String get bellEdit;

  /// No description provided for @bellDuplicate.
  ///
  /// In vi, this message translates to:
  /// **'Nhân bản'**
  String get bellDuplicate;

  /// No description provided for @bellCopyName.
  ///
  /// In vi, this message translates to:
  /// **'{name} (bản sao)'**
  String bellCopyName(String name);

  /// No description provided for @bellDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa'**
  String get bellDelete;

  /// No description provided for @bellDeleteTitle.
  ///
  /// In vi, this message translates to:
  /// **'Xóa \"{name}\"?'**
  String bellDeleteTitle(String name);

  /// No description provided for @bellDeleteBody.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ này đang được dùng ở {count} chỗ (mốc đổi mùa hoặc thứ riêng). Các chỗ đó sẽ được gỡ. Tiết học không bị ảnh hưởng.'**
  String bellDeleteBody(int count);

  /// No description provided for @bellDeleteSimple.
  ///
  /// In vi, this message translates to:
  /// **'Tiết học không bị ảnh hưởng.'**
  String get bellDeleteSimple;

  /// No description provided for @bellMinutes.
  ///
  /// In vi, this message translates to:
  /// **'{n} phút'**
  String bellMinutes(int n);

  /// No description provided for @bellTransition.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển tiết {n} phút'**
  String bellTransition(int n);

  /// No description provided for @bellRecessMinutes.
  ///
  /// In vi, this message translates to:
  /// **'Ra chơi {n} phút'**
  String bellRecessMinutes(int n);

  /// No description provided for @bellLunch.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ trưa {start} đến {end}'**
  String bellLunch(String start, String end);

  /// No description provided for @bellDayEnd.
  ///
  /// In vi, this message translates to:
  /// **'Tan học lúc {time}'**
  String bellDayEnd(String time);

  /// No description provided for @bellName.
  ///
  /// In vi, this message translates to:
  /// **'Tên khung giờ'**
  String get bellName;

  /// No description provided for @bellStart.
  ///
  /// In vi, this message translates to:
  /// **'Giờ vào học'**
  String get bellStart;

  /// No description provided for @bellPeriodLength.
  ///
  /// In vi, this message translates to:
  /// **'Thời lượng tiết'**
  String get bellPeriodLength;

  /// No description provided for @bellGapAfter.
  ///
  /// In vi, this message translates to:
  /// **'Nghỉ sau tiết'**
  String get bellGapAfter;

  /// No description provided for @bellGapKindRecess.
  ///
  /// In vi, this message translates to:
  /// **'Ra chơi'**
  String get bellGapKindRecess;

  /// No description provided for @bellGapKindTransition.
  ///
  /// In vi, this message translates to:
  /// **'Chuyển tiết'**
  String get bellGapKindTransition;

  /// No description provided for @bellAddPeriod.
  ///
  /// In vi, this message translates to:
  /// **'Thêm tiết'**
  String get bellAddPeriod;

  /// No description provided for @bellMaxPeriods.
  ///
  /// In vi, this message translates to:
  /// **'Mỗi buổi có tối đa {max} tiết.'**
  String bellMaxPeriods(int max);

  /// No description provided for @bellRemovePeriod.
  ///
  /// In vi, this message translates to:
  /// **'Xóa tiết'**
  String get bellRemovePeriod;

  /// No description provided for @bellAddSession.
  ///
  /// In vi, this message translates to:
  /// **'Thêm buổi {part}'**
  String bellAddSession(String part);

  /// No description provided for @bellRemoveSession.
  ///
  /// In vi, this message translates to:
  /// **'Bỏ buổi này'**
  String get bellRemoveSession;

  /// No description provided for @bellSetFirstStart.
  ///
  /// In vi, this message translates to:
  /// **'Chọn giờ vào học'**
  String get bellSetFirstStart;

  /// No description provided for @bellIssuesTitle.
  ///
  /// In vi, this message translates to:
  /// **'Cần sửa trước khi lưu'**
  String get bellIssuesTitle;

  /// No description provided for @bellIssueOverlap.
  ///
  /// In vi, this message translates to:
  /// **'{part}, tiết {n} chồng giờ với tiết trước.'**
  String bellIssueOverlap(String part, int n);

  /// No description provided for @bellIssueOutOfDay.
  ///
  /// In vi, this message translates to:
  /// **'{part}, tiết {n} nằm ngoài ngày (từ 00:00 đến 23:59).'**
  String bellIssueOutOfDay(String part, int n);

  /// No description provided for @bellIssueInvalidLength.
  ///
  /// In vi, this message translates to:
  /// **'{part}, tiết {n} có thời lượng không hợp lệ.'**
  String bellIssueInvalidLength(String part, int n);

  /// No description provided for @bellIssueSessionOverlap.
  ///
  /// In vi, this message translates to:
  /// **'{part} bắt đầu trước khi buổi trước kết thúc.'**
  String bellIssueSessionOverlap(String part);

  /// No description provided for @bellIssueEmpty.
  ///
  /// In vi, this message translates to:
  /// **'Cần ít nhất một buổi có tiết.'**
  String get bellIssueEmpty;

  /// No description provided for @bellIssuePrepOutOfDay.
  ///
  /// In vi, this message translates to:
  /// **'{part}: truy bài bắt đầu trước 00:00.'**
  String bellIssuePrepOutOfDay(String part);

  /// No description provided for @bellPrepTitle.
  ///
  /// In vi, this message translates to:
  /// **'Truy bài'**
  String get bellPrepTitle;

  /// No description provided for @bellPrepNone.
  ///
  /// In vi, this message translates to:
  /// **'Không có truy bài'**
  String get bellPrepNone;

  /// No description provided for @bellPrepField.
  ///
  /// In vi, this message translates to:
  /// **'Số phút truy bài (0 là không có)'**
  String get bellPrepField;

  /// No description provided for @bellPrepRange.
  ///
  /// In vi, this message translates to:
  /// **'Truy bài {start} đến {end}'**
  String bellPrepRange(String start, String end);

  /// No description provided for @bellDefaultName.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ mặc định'**
  String get bellDefaultName;

  /// No description provided for @bellPeriodStart.
  ///
  /// In vi, this message translates to:
  /// **'Giờ bắt đầu'**
  String get bellPeriodStart;

  /// No description provided for @bellPeriodStartAuto.
  ///
  /// In vi, this message translates to:
  /// **'Tự tính theo tiết trước: {time}'**
  String bellPeriodStartAuto(String time);

  /// No description provided for @bellPeriodStartManual.
  ///
  /// In vi, this message translates to:
  /// **'Sửa tay: {time}'**
  String bellPeriodStartManual(String time);

  /// No description provided for @bellPeriodStartReset.
  ///
  /// In vi, this message translates to:
  /// **'Tính lại tự động'**
  String get bellPeriodStartReset;

  /// No description provided for @bellNumberRange.
  ///
  /// In vi, this message translates to:
  /// **'Nhập số nguyên từ {min} đến {max}.'**
  String bellNumberRange(int min, int max);

  /// No description provided for @bellChangeLoseTime.
  ///
  /// In vi, this message translates to:
  /// **'Sau thay đổi này, {count} tiết học trong 7 ngày tới sẽ không có giờ: không hiện ở Trang chủ và không được nhắc. Tiết học không bị xóa; thêm lại tiết vào khung giờ thì giờ trở lại.'**
  String bellChangeLoseTime(int count);

  /// No description provided for @bellChangeTitle.
  ///
  /// In vi, this message translates to:
  /// **'Một số tiết sẽ mất giờ'**
  String get bellChangeTitle;

  /// No description provided for @bellSeasonSection.
  ///
  /// In vi, this message translates to:
  /// **'Đổi mùa'**
  String get bellSeasonSection;

  /// No description provided for @bellSeasonAuto.
  ///
  /// In vi, this message translates to:
  /// **'Tự đổi theo ngày'**
  String get bellSeasonAuto;

  /// No description provided for @bellSeasonAutoHelp.
  ///
  /// In vi, this message translates to:
  /// **'Bật thì app dùng khung giờ của mốc gần nhất đã qua. App không dùng vị trí của máy.'**
  String get bellSeasonAutoHelp;

  /// No description provided for @bellRuleAdd.
  ///
  /// In vi, this message translates to:
  /// **'Thêm mốc đổi mùa'**
  String get bellRuleAdd;

  /// No description provided for @bellRuleLine.
  ///
  /// In vi, this message translates to:
  /// **'Từ {day}/{month}: {name}'**
  String bellRuleLine(int day, int month, String name);

  /// No description provided for @bellRuleDelete.
  ///
  /// In vi, this message translates to:
  /// **'Xóa mốc'**
  String get bellRuleDelete;

  /// No description provided for @bellRuleNeedSchedule.
  ///
  /// In vi, this message translates to:
  /// **'Cần có ít nhất một khung giờ để đặt mốc.'**
  String get bellRuleNeedSchedule;

  /// No description provided for @bellWeekdaySection.
  ///
  /// In vi, this message translates to:
  /// **'Theo thứ'**
  String get bellWeekdaySection;

  /// No description provided for @bellWeekdayHelp.
  ///
  /// In vi, this message translates to:
  /// **'Thứ nào có giờ khác thì chọn khung giờ riêng cho thứ đó.'**
  String get bellWeekdayHelp;

  /// No description provided for @bellWeekdayFollow.
  ///
  /// In vi, this message translates to:
  /// **'Theo cấu hình chung'**
  String get bellWeekdayFollow;

  /// No description provided for @bellOpenFromPeriods.
  ///
  /// In vi, this message translates to:
  /// **'Khung giờ theo trường: mẫu theo miền và mùa'**
  String get bellOpenFromPeriods;

  /// No description provided for @bellOldPeriodsNote.
  ///
  /// In vi, this message translates to:
  /// **'Hồ sơ này dùng Khung giờ theo trường, nên mục Kiểu ra chơi được ẩn. Giờ dưới đây chỉ để xem. Sửa giờ và ra chơi trong màn sửa khung giờ.'**
  String get bellOldPeriodsNote;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
