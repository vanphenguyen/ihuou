// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'iHuou';

  @override
  String get appTagline => 'Timetable, homework and exams';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get formDiscardTitle => 'Discard changes?';

  @override
  String get formDiscardMessage => 'What you just typed won\'t be saved.';

  @override
  String get formDiscardConfirm => 'Discard';

  @override
  String get formKeepEditing => 'Keep editing';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionShare => 'Share';

  @override
  String get actionCopied => 'Copied';

  @override
  String get actionToday => 'Today';

  @override
  String get tabTimetable => 'Timetable';

  @override
  String get welcomeTitle => 'Hello';

  @override
  String get welcomeBody =>
      'iHuou keeps your timetable, homework and exams in one place. Everything stays on your device. No account, no internet needed.';

  @override
  String get welcomeCreateProfile => 'Create my profile';

  @override
  String get welcomeTrySample => 'Look around with sample data';

  @override
  String get welcomeSampleNote =>
      'The sample is a made-up profile so you can see how the app looks. You can delete it whenever you like.';

  @override
  String get profileTitle => 'Student profile';

  @override
  String get profileNew => 'New profile';

  @override
  String get profileName => 'Name';

  @override
  String get profileNameHint => 'A nickname is fine';

  @override
  String get profileNameHelp =>
      'You don\'t have to use a real name. It only shows on this device.';

  @override
  String get profileGrade => 'Grade';

  @override
  String get profileClassName => 'Class';

  @override
  String get profileClassNameHint => 'For example: 10I';

  @override
  String get profileSchool => 'School';

  @override
  String get profileSchoolHint => 'For example: Trieu Quang Phuc High School';

  @override
  String get profileLevel => 'School level';

  @override
  String get profileSwitch => 'Switch profile';

  @override
  String get profileManage => 'Manage profiles';

  @override
  String get profileEmptyName => 'Please enter a name.';

  @override
  String get profileDeleteTitle => 'Delete this profile?';

  @override
  String profileDeleteBody(String name) {
    return 'Deleting $name also deletes that profile\'s timetable, homework, exams and everything else. This cannot be undone.';
  }

  @override
  String get profileDeleteLast =>
      'This is your only profile. After deleting it you\'ll be back at the welcome screen.';

  @override
  String profileCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count profiles',
      one: '1 profile',
    );
    return '$_temp0';
  }

  @override
  String get levelPrimary => 'Primary';

  @override
  String get levelSecondary => 'Lower secondary';

  @override
  String get levelHighSchool => 'Upper secondary';

  @override
  String gradeLabel(int grade) {
    return 'Grade $grade';
  }

  @override
  String get weekdayMon => 'Monday';

  @override
  String get weekdayTue => 'Tuesday';

  @override
  String get weekdayWed => 'Wednesday';

  @override
  String get weekdayThu => 'Thursday';

  @override
  String get weekdayFri => 'Friday';

  @override
  String get weekdaySat => 'Saturday';

  @override
  String get weekdaySun => 'Sunday';

  @override
  String get weekdayShortMon => 'Mon';

  @override
  String get weekdayShortTue => 'Tue';

  @override
  String get weekdayShortWed => 'Wed';

  @override
  String get weekdayShortThu => 'Thu';

  @override
  String get weekdayShortFri => 'Fri';

  @override
  String get weekdayShortSat => 'Sat';

  @override
  String get weekdayShortSun => 'Sun';

  @override
  String get partMorning => 'Morning';

  @override
  String get partAfternoon => 'Afternoon';

  @override
  String get partEvening => 'Evening';

  @override
  String periodLabel(int index) {
    return 'Period $index';
  }

  @override
  String periodShort(int index) {
    return 'P$index';
  }

  @override
  String get todayGreeting => 'Today\'s lessons';

  @override
  String get todayNoSchool => 'No lessons today.';

  @override
  String get todayDayOff => 'No school today';

  @override
  String todayLessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
      zero: 'No lessons',
    );
    return '$_temp0';
  }

  @override
  String get todayDueSoon => 'Due soon';

  @override
  String get todayBringToday => 'Bring today';

  @override
  String get todayNothingToBring => 'Nothing extra to bring.';

  @override
  String get todayAllDone => 'All homework done.';

  @override
  String get timetableWeekView => 'Week';

  @override
  String get timetableDayView => 'Day';

  @override
  String get timetableEmpty => 'No lessons this week yet.';

  @override
  String get timetableEmptyHint =>
      'Tap Add lesson to build your timetable, or go to More > Receive a timetable to use one a classmate sent you.';

  @override
  String get timetableAddLesson => 'Add lesson';

  @override
  String get timetableEditLesson => 'Edit lesson';

  @override
  String get timetableFreePeriod => 'Free period';

  @override
  String timetableWeekOf(String start, String end) {
    return '$start – $end';
  }

  @override
  String get timetableThisWeek => 'This week';

  @override
  String get timetableNextWeek => 'Next week';

  @override
  String get timetablePrevWeek => 'Last week';

  @override
  String get timetableCopyDay => 'Copy this day to another';

  @override
  String timetableCopiedDay(String day) {
    return 'Copied the lessons from $day.';
  }

  @override
  String get timetableSlotTaken =>
      'That period already has a subject. Pick another period or remove the old one first.';

  @override
  String get lessonSubject => 'Subject';

  @override
  String get lessonTeacher => 'Teacher';

  @override
  String get lessonRoom => 'Room';

  @override
  String get lessonNote => 'Note';

  @override
  String get lessonWeekday => 'Day';

  @override
  String get lessonPart => 'Part of day';

  @override
  String get lessonPeriod => 'Period';

  @override
  String get lessonPickSubject => 'Pick a subject';

  @override
  String get lessonNoSubjectYet => 'You have no subjects yet. Add one first.';

  @override
  String get lessonStatusChanged => 'Changed';

  @override
  String get lessonStatusCancelled => 'Cancelled';

  @override
  String get lessonStatusMakeup => 'Make-up';

  @override
  String lessonChangedFrom(String subject) {
    return 'Normally: $subject';
  }

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String get subjectsAdd => 'Add subject';

  @override
  String get subjectsEdit => 'Edit subject';

  @override
  String get subjectsName => 'Subject name';

  @override
  String get subjectsShortName => 'Short name';

  @override
  String get subjectsShortNameHelp =>
      'Used in narrow timetable cells, for example Phys, Lit, PE. Leave empty to show the full name.';

  @override
  String get subjectsColor => 'Colour';

  @override
  String get subjectColorBlue => 'Blue';

  @override
  String get subjectColorIndigo => 'Indigo';

  @override
  String get subjectColorTeal => 'Teal';

  @override
  String get subjectColorMint => 'Mint';

  @override
  String get subjectColorGreen => 'Green';

  @override
  String get subjectColorYellow => 'Yellow';

  @override
  String get subjectColorOrange => 'Orange';

  @override
  String get subjectColorRed => 'Red';

  @override
  String get subjectColorPink => 'Pink';

  @override
  String get subjectColorPurple => 'Purple';

  @override
  String get subjectColorBrown => 'Brown';

  @override
  String subjectsSuggested(String level) {
    return 'Common subjects in $level';
  }

  @override
  String get subjectsEmpty => 'No subjects yet.';

  @override
  String subjectsDeleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get subjectsDeleteBody =>
      'Its lessons on the timetable are deleted too. Homework is kept but will show \"No subject\".';

  @override
  String subjectsInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used in $count periods',
      one: 'Used in 1 period',
      zero: 'Not used in any period',
    );
    return '$_temp0';
  }

  @override
  String get subjectMath => 'Maths';

  @override
  String get subjectVietnamese => 'Vietnamese';

  @override
  String get subjectLiterature => 'Literature';

  @override
  String get subjectEnglish => 'English';

  @override
  String get subjectPhysics => 'Physics';

  @override
  String get subjectChemistry => 'Chemistry';

  @override
  String get subjectBiology => 'Biology';

  @override
  String get subjectHistory => 'History';

  @override
  String get subjectGeography => 'Geography';

  @override
  String get subjectCivics => 'Civic education';

  @override
  String get subjectNatureSociety => 'Nature and Society';

  @override
  String get subjectEthics => 'Ethics';

  @override
  String get subjectArt => 'Art';

  @override
  String get subjectMusic => 'Music';

  @override
  String get subjectPe => 'PE';

  @override
  String get subjectIt => 'Computing';

  @override
  String get subjectTechnology => 'Technology';

  @override
  String get subjectDefence => 'National defence and security education';

  @override
  String get subjectExperience => 'Experiential activities';

  @override
  String get subjectCareer => 'Careers';

  @override
  String get homeworkTitle => 'Homework';

  @override
  String get homeworkAdd => 'Add homework';

  @override
  String get homeworkEdit => 'Edit homework';

  @override
  String get homeworkWhat => 'What to do';

  @override
  String get homeworkWhatHint => 'For example: Exercise 3 on page 47';

  @override
  String get homeworkDetail => 'More detail';

  @override
  String get homeworkDue => 'Due';

  @override
  String get homeworkAssigned => 'Set on';

  @override
  String get homeworkDone => 'Done';

  @override
  String get homeworkTodo => 'To do';

  @override
  String get homeworkOverdue => 'Overdue';

  @override
  String get homeworkDueToday => 'Due today';

  @override
  String get homeworkDueTomorrow => 'Due tomorrow';

  @override
  String homeworkDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String homeworkOverdueByDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String get homeworkFilterAll => 'All';

  @override
  String get homeworkFilterDone => 'Done';

  @override
  String get examsTitle => 'Exams';

  @override
  String get examsAdd => 'Add an exam';

  @override
  String get examsEdit => 'Edit exam';

  @override
  String get examsKind => 'Type';

  @override
  String get examsDate => 'Date';

  @override
  String get examsTime => 'Start time';

  @override
  String get examsRoom => 'Room';

  @override
  String get examsScope => 'What to revise';

  @override
  String get examsScopeHint => 'For example: chapters 1 and 2';

  @override
  String get examsEmpty => 'No exams yet.';

  @override
  String get examsEmptyHint =>
      'Add an exam and the app will remind you to revise beforehand.';

  @override
  String get examsPast => 'Past';

  @override
  String get examsUpcoming => 'Coming up';

  @override
  String examsInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get examKindQuiz => '15-minute test';

  @override
  String get examKindPeriodic => '45-minute test';

  @override
  String get examKindMidterm => 'Mid-term exam';

  @override
  String get examKindFinal => 'End-of-term exam';

  @override
  String get examKindOther => 'Other';

  @override
  String get exceptionsTitle => 'Schedule changes';

  @override
  String get exceptionsAdd => 'Add a change';

  @override
  String get exceptionsEmpty => 'No changes yet.';

  @override
  String get exceptionsEmptyHint =>
      'Use this when school is closed, a period is swapped, or a make-up class is added. Your normal timetable stays as it is.';

  @override
  String get exceptionsKind => 'Type of change';

  @override
  String get exceptionsFrom => 'From';

  @override
  String get exceptionsTo => 'To';

  @override
  String get exceptionsToHelp => 'Leave empty if it applies to one day only.';

  @override
  String get exceptionsReason => 'Reason';

  @override
  String get exceptionsReasonHint =>
      'For example: public holiday, staff meeting';

  @override
  String get exceptionsNewSubject => 'Subject instead';

  @override
  String get exceptionKindDayOff => 'No school all day';

  @override
  String get exceptionKindPartOff => 'Half day off';

  @override
  String get exceptionKindLessonOff => 'One period off';

  @override
  String get exceptionKindLessonChanged => 'Period changed';

  @override
  String get exceptionKindMakeup => 'Make-up class';

  @override
  String exceptionsAppliesOneDay(String date) {
    return 'On $date';
  }

  @override
  String exceptionsAppliesRange(String from, String to) {
    return 'From $from to $to';
  }

  @override
  String get eventsTitle => 'My own schedule';

  @override
  String get eventsAdd => 'Add an activity';

  @override
  String get eventsEdit => 'Edit activity';

  @override
  String get eventsName => 'Activity';

  @override
  String get eventsNameHint => 'For example: Maths tutoring, basketball';

  @override
  String get eventsPlace => 'Place';

  @override
  String get eventsStart => 'Starts';

  @override
  String get eventsEnd => 'Ends';

  @override
  String get eventsRepeat => 'Repeat';

  @override
  String get eventsRepeatOnce => 'Once';

  @override
  String get eventsRepeatWeekly => 'Every week';

  @override
  String get eventsEmpty => 'No activities yet.';

  @override
  String get eventsEmptyHint =>
      'Put tutoring, clubs or family plans here. They show next to your lessons but stay out of the timetable.';

  @override
  String get eventsEndBeforeStart =>
      'The end time has to be after the start time.';

  @override
  String get suppliesTitle => 'What to pack';

  @override
  String get suppliesAdd => 'Add an item';

  @override
  String get suppliesEdit => 'Edit item';

  @override
  String get suppliesName => 'Item';

  @override
  String get suppliesNameHint => 'For example: maths book, ruler';

  @override
  String get suppliesQuantity => 'How many';

  @override
  String get suppliesForSubject => 'For subject';

  @override
  String get suppliesForDay => 'Needed on';

  @override
  String get suppliesEveryDay => 'Every school day';

  @override
  String get suppliesPacked => 'Packed';

  @override
  String get suppliesEmpty => 'Nothing on the list yet.';

  @override
  String get suppliesEmptyHint =>
      'Add the things you tend to forget and the app will list them for each school day.';

  @override
  String get suppliesSuggest => 'Suggest from my timetable';

  @override
  String get suppliesSuggestBody =>
      'The app can build a list from the subjects in your week. You can edit it afterwards.';

  @override
  String suppliesPackedCount(int done, int total) {
    return '$done of $total packed';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageSystem => 'Same as device';

  @override
  String get settingsLanguageVi => 'Tiếng Việt';

  @override
  String get settingsLanguageEn => 'English';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemePick => 'Choose a look';

  @override
  String get settingsFirstWeekday => 'Week starts on';

  @override
  String get settingsShowEvening => 'Show evening';

  @override
  String get settingsShowEveningHelp =>
      'Turn this on if you have evening lessons or activities.';

  @override
  String get settingsPeriods => 'Period times';

  @override
  String get settingsPeriodsHelp =>
      'Every school runs to its own bell times. Set yours here.';

  @override
  String get settingsWeekCycle => 'Week cycle';

  @override
  String get settingsSchoolYear => 'School year';

  @override
  String get settingsReminders => 'Reminders';

  @override
  String get settingsAbout => 'About iHuou';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsPrivacyBody =>
      'iHuou collects nothing, has no account and sends nothing anywhere. What you type stays on this device.';

  @override
  String get settingsResetTitle => 'Reset settings?';

  @override
  String get settingsResetBody =>
      'Display options, reminders and period times go back to their defaults. Every schedule you created or edited in \"School bell schedule\" is deleted, including season dates and weekday schedules. Your timetable, homework and exams stay.';

  @override
  String get settingsReset => 'Reset to defaults';

  @override
  String get themeGroupCalm => 'Calm';

  @override
  String get themeGroupPlayful => 'Playful';

  @override
  String get themeGroupModern => 'Modern';

  @override
  String get themeGroupNature => 'Nature';

  @override
  String get themePreview => 'Preview';

  @override
  String get themeApplied => 'Appearance changed.';

  @override
  String get themeSavedPerProfile => 'Each profile keeps its own look.';

  @override
  String get weekCycleTitle => 'Week cycle';

  @override
  String get weekCycleNone => 'Every week the same';

  @override
  String get weekCycleAb => 'Week A and week B';

  @override
  String get weekCycleOddEven => 'Odd and even weeks';

  @override
  String get weekCycleHelp =>
      'Choose this if your school runs two different weeks and then repeats them.';

  @override
  String get weekCycleAnchor => 'Week A starts on';

  @override
  String get weekCycleAnchorHelp =>
      'Pick any day in a week that counts as week A. Later weeks follow from there.';

  @override
  String get weekCycleNeedsAnchor => 'Pick the start of week A first.';

  @override
  String get weekPatternEvery => 'Every week';

  @override
  String get weekPatternA => 'Week A';

  @override
  String get weekPatternB => 'Week B';

  @override
  String get weekCycleNowA => 'This is week A';

  @override
  String get weekCycleNowB => 'This is week B';

  @override
  String get yearTitle => 'School year';

  @override
  String get yearAdd => 'Add a school year';

  @override
  String get yearName => 'Name';

  @override
  String get yearNameHint => 'For example: 2026-2027';

  @override
  String get yearStart => 'Starts';

  @override
  String get yearEnd => 'Ends';

  @override
  String get yearTerms => 'Terms';

  @override
  String get yearTermAdd => 'Add a term';

  @override
  String get yearTermName => 'Term name';

  @override
  String get yearTermNameHint => 'For example: Term 1';

  @override
  String get yearActive => 'In use';

  @override
  String get yearSetActive => 'Use this school year';

  @override
  String get yearEmpty => 'No school year set up yet.';

  @override
  String get yearEmptyHint =>
      'Set up a school year so you can look back at earlier years later on.';

  @override
  String get yearEndBeforeStart =>
      'The end date has to be after the start date.';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get remindersNextLesson => 'Before each lesson';

  @override
  String get remindersNextLessonHelp =>
      'This one goes off several times a day. Most people leave it off.';

  @override
  String get remindersTomorrow => 'Tomorrow\'s lessons';

  @override
  String get remindersHomework => 'Homework deadlines';

  @override
  String get remindersExams => 'Exams';

  @override
  String get remindersChanges => 'When the schedule changes';

  @override
  String remindersMinutesBefore(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String remindersDaysBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: '1 day before',
      zero: 'On the day',
    );
    return '$_temp0';
  }

  @override
  String remindersAtTime(String time) {
    return 'Remind me at $time';
  }

  @override
  String get remindersPermissionTitle => 'Allow notifications';

  @override
  String get remindersPermissionBody =>
      'iHuou needs permission to notify you. Reminders are created on this device and nothing is sent anywhere.';

  @override
  String get remindersPermissionDenied =>
      'Notifications for iHuou are turned off. Open your device settings to turn them back on.';

  @override
  String get remindersOpenSettings => 'Open Settings';

  @override
  String get shareTitle => 'Share your timetable';

  @override
  String get shareIntro =>
      'Send your timetable to a classmate or to another device.';

  @override
  String get shareByCode => 'Text code';

  @override
  String get shareByFile => 'File';

  @override
  String get shareQrHelp =>
      'The other person opens iHuou, goes to More > Receive a timetable and pastes the share code.';

  @override
  String get shareCodeHelp =>
      'Copy this and send it in a message. They paste it in More > Receive a timetable.';

  @override
  String get shareFileHelp =>
      'Send the file by AirDrop, chat, email, whatever suits you.';

  @override
  String get shareNothingToShare =>
      'Your timetable is still empty, so there\'s nothing to share.';

  @override
  String get sharePrivacyNote =>
      'A shared timetable never includes the student\'s name, school, private notes or profile picture. Teacher names are sent only if you turn on the switch below.';

  @override
  String get receiveTitle => 'Receive a timetable';

  @override
  String get receiveIntro =>
      'Paste the code or choose the file someone sent you. You\'ll see what\'s inside before anything is saved.';

  @override
  String get receivePasteCode => 'Paste the code';

  @override
  String get receivePickFile => 'Choose a file';

  @override
  String get receivePreviewTitle => 'What\'s inside';

  @override
  String receivePreviewLessons(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String receivePreviewSubjects(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subjects',
      one: '1 subject',
    );
    return '$_temp0';
  }

  @override
  String get receiveIntoProfile => 'Add to profile';

  @override
  String get receiveMode => 'How to add it';

  @override
  String get receiveModeMerge => 'Add to my timetable';

  @override
  String get receiveModeMergeHelp =>
      'Keeps your current lessons and only adds the ones you don\'t have.';

  @override
  String get receiveModeReplace => 'Replace my timetable';

  @override
  String get receiveModeReplaceHelp =>
      'Clears this profile\'s timetable first, then uses the new one.';

  @override
  String get receiveConfirm => 'Add it';

  @override
  String get receiveDone => 'Added.';

  @override
  String get receiveErrorNotReadable =>
      'This can\'t be read. The code may have lost a piece when it was copied.';

  @override
  String get receiveErrorEmpty => 'There\'s no timetable in this.';

  @override
  String get receiveErrorTooNew =>
      'This was made with a newer version of iHuou. Update the app and try again.';

  @override
  String get backupTitle => 'Back up and restore';

  @override
  String get backupIntro =>
      'A backup holds everything from every profile: timetables, homework, exams, your own activities, packing lists and settings.';

  @override
  String get backupExport => 'Save a backup file';

  @override
  String get backupImport => 'Restore from a file';

  @override
  String get backupExportDone => 'Backup file created.';

  @override
  String get backupWarning =>
      'A backup holds everything you typed, including names and school. Keep the file somewhere private and don\'t send it to strangers.';

  @override
  String get backupNoCloudNote =>
      'iHuou has no server, so it can\'t back up by itself. The file is yours to keep.';

  @override
  String get backupRestoreTitle => 'Restore this data?';

  @override
  String get backupRestoreBody =>
      'Everything on this device, for every profile, will be replaced by the data in the file. This can\'t be undone.';

  @override
  String get backupRestoreDone => 'Data restored.';

  @override
  String backupProfilesInFile(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This file has $count profiles',
      one: 'This file has 1 profile',
    );
    return '$_temp0';
  }

  @override
  String get exportTitle => 'Export and print';

  @override
  String get exportIntro =>
      'Make an image or a PDF of your timetable to keep offline, send to someone, or print and pin up by your desk.';

  @override
  String get exportImage => 'Save as image';

  @override
  String get exportPdf => 'Save as PDF';

  @override
  String get exportRangeDay => 'One day';

  @override
  String get exportRangeWeek => 'Whole week';

  @override
  String get exportIncludeQr => 'Include a share QR code';

  @override
  String get exportDone => 'File created.';

  @override
  String get exportFailed => 'The file couldn\'t be made. Please try again.';

  @override
  String get emptyNoData => 'Nothing here yet.';

  @override
  String get errorSomethingWrong => 'Something went wrong. Please try again.';

  @override
  String get errorRequiredField => 'This can\'t be empty.';

  @override
  String get validationPickSubject => 'Please pick a subject.';

  @override
  String get validationPickDate => 'Please pick a date.';

  @override
  String get sampleStudentName => 'Hoàng Thu Hương';

  @override
  String get sampleClassName => '10I';

  @override
  String get sampleSchoolName => 'THPT Triệu Quang Phục';

  @override
  String get settingsProfileSectionHelp =>
      'Applies only to the profile you have open. Other profiles keep their own choices.';

  @override
  String get periodsAdd => 'Add a period to this part of the day';

  @override
  String periodsDeleteTitle(int index) {
    return 'Delete period $index?';
  }

  @override
  String get yearDeleteTitle => 'Delete this school year?';

  @override
  String get yearDeleteBody =>
      'Only this school year and its terms are removed. The timetable, homework and exams you entered are kept.';

  @override
  String get yearTermDeleteTitle => 'Delete this term?';

  @override
  String get yearTermDeleteBody =>
      'The term is removed from the school year. Your study data for those dates is kept.';

  @override
  String get yearTermEmpty => 'No terms yet.';

  @override
  String get valueNotSet => 'Not set';

  @override
  String get subjectNone => 'No subject';

  @override
  String get profileNeedOneHint => 'Create a student profile first.';

  @override
  String get actionPreviousDay => 'Previous day';

  @override
  String get actionNextDay => 'Next day';

  @override
  String get validationPickWeekday => 'Please pick a day of the week.';

  @override
  String get lessonWeekPattern => 'Applies to weeks';

  @override
  String get timetableDayOff => 'Day off';

  @override
  String get timetableDeleteLessonTitle => 'Delete this lesson?';

  @override
  String get timetableDeleteLessonBody =>
      'The lesson is removed from the weekly timetable. Homework and exams for that subject are kept.';

  @override
  String get timetableCopyFrom => 'Copy from';

  @override
  String get timetableCopyTo => 'Copy to';

  @override
  String timetableCopyConfirmTitle(String day) {
    return 'Copy the timetable to $day?';
  }

  @override
  String get timetableCopyConfirmBody =>
      'The lessons already on that day will be replaced by the ones you copy.';

  @override
  String get timetableCopyEmptySource =>
      'The day you picked has no lessons to copy. Pick another day.';

  @override
  String get homeworkDeleteTitle => 'Delete this homework?';

  @override
  String get homeworkDeleteBody =>
      'The homework is removed from the list and will no longer be in reminders.';

  @override
  String get examsDeleteTitle => 'Delete this exam?';

  @override
  String get examsDeleteBody =>
      'The exam is removed from the list and will no longer be in reminders.';

  @override
  String get remindersUseDefault => 'Use the general setting';

  @override
  String get eventsDate => 'Date';

  @override
  String get eventsDeleteTitle => 'Delete this activity?';

  @override
  String get eventsDeleteBody =>
      'The activity is removed from your personal schedule. The school timetable does not change.';

  @override
  String get exceptionsDeleteTitle => 'Undo this change?';

  @override
  String get exceptionsDeleteBody =>
      'That day will go back to the regular weekly timetable.';

  @override
  String get suppliesAllItems => 'All items';

  @override
  String get suppliesBindingHint => 'Leave empty if it is needed every day.';

  @override
  String get suppliesEveryDayHint => 'Needed every day';

  @override
  String suppliesBoundSubject(String subject) {
    return 'For $subject';
  }

  @override
  String suppliesBoundDay(String day) {
    return 'Needed on $day';
  }

  @override
  String get suppliesPackedResetsDaily =>
      '\"Packed\" marks clear when a new day starts.';

  @override
  String get suppliesDeleteTitle => 'Delete this item?';

  @override
  String get suppliesDeleteBody =>
      'The item is removed from your packing list.';

  @override
  String notifLessonTitle(String subject) {
    return '$subject is coming up';
  }

  @override
  String notifLessonBody(int period, String time) {
    return 'Period $period starts at $time.';
  }

  @override
  String get notifTomorrowTitle => 'Tomorrow\'s lessons';

  @override
  String notifTomorrowBody(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons tomorrow, starting at $time.',
      one: '1 lesson tomorrow, starting at $time.',
    );
    return '$_temp0';
  }

  @override
  String get notifHomeworkTitle => 'Homework due soon';

  @override
  String notifHomeworkBody(String subject, String title) {
    return '$subject: $title';
  }

  @override
  String notifExamTitle(String subject) {
    return '$subject exam coming up';
  }

  @override
  String get notifExamBody => 'Remember to revise.';

  @override
  String get notifChangeTitle => 'Tomorrow\'s timetable has changed';

  @override
  String get notifChangeBody => 'Open iHuou to check.';

  @override
  String get navHome => 'Home';

  @override
  String get navSchedule => 'Schedule';

  @override
  String get navTasks => 'To do';

  @override
  String get navMore => 'More';

  @override
  String get themeForest => 'Little Forest';

  @override
  String get themeBloom => 'Sweet Bloom';

  @override
  String get themeExplorer => 'Brave Explorer';

  @override
  String get themePixel => 'Pixel Pop';

  @override
  String get themePixelNote =>
      'Square corners, bold outlines and pixel letters, like a retro video game.';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeInUse => 'In use';

  @override
  String get homeHello => 'Hello!';

  @override
  String homeLessonsToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons today',
      one: '1 lesson today',
      zero: 'No lessons today',
    );
    return '$_temp0';
  }

  @override
  String homeLessonsOnDay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
      zero: 'No lessons',
    );
    return '$_temp0';
  }

  @override
  String homeNextAt(String subject, String time) {
    return 'Next: $subject at $time';
  }

  @override
  String get homeDoneForToday => 'School is done for today!';

  @override
  String get homeSeeWeek => 'See week';

  @override
  String get homeSeeAll => 'All tasks';

  @override
  String get lessonNow => 'Now';

  @override
  String get tasksGroupSoon => 'Today and tomorrow';

  @override
  String get tasksGroupThisWeek => 'This week';

  @override
  String get tasksGroupLater => 'Later';

  @override
  String get tasksEmpty => 'Nothing to do yet.';

  @override
  String get tasksEmptyHint =>
      'Write down homework or exams here so you don\'t forget.';

  @override
  String tasksDue(String when) {
    return 'Due: $when';
  }

  @override
  String tasksReview(String scope) {
    return 'Revise: $scope';
  }

  @override
  String timetableBreak(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes-minute break',
      one: '1-minute break',
    );
    return '$_temp0';
  }

  @override
  String timetableWeekNumber(int week) {
    return 'Week $week';
  }

  @override
  String get timetablePrevDay => 'Previous day';

  @override
  String get timetableNextDay => 'Next day';

  @override
  String get moreStudy => 'School';

  @override
  String get moreShareData => 'Sharing and data';

  @override
  String get moreProfileActions => 'Switch profile · Add profile';

  @override
  String get moreOtherSettings => 'More settings';

  @override
  String get statusOn => 'On';

  @override
  String get statusOff => 'Off';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get unsavedTitle => 'Unsaved changes';

  @override
  String get unsavedBody =>
      'You changed something but haven\'t tapped Save. If you leave now, your new choice will be lost.';

  @override
  String get unsavedKeepEditing => 'Stay';

  @override
  String get exceptionsEdit => 'Edit change';

  @override
  String periodsDeleteAffected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count lessons are placed in this period. They stay in the timetable but will no longer have a time.',
      one: '1 lesson is placed in this period. It stays in the timetable but will no longer have a time.',
      zero: 'No lessons are placed in this period, so the timetable is not affected.',
    );
    return '$_temp0';
  }

  @override
  String timetableSlotTakenBy(String subject) {
    return 'This period already has $subject. Pick another period or remove the $subject lesson first.';
  }

  @override
  String periodsOverlap(String period, String range) {
    return 'This time overlaps $period ($range).';
  }

  @override
  String get homeworkAssignedAfterDue =>
      'The assigned date must be on or before the due date.';

  @override
  String yearTermOutsideYear(String start, String end) {
    return 'The term must be inside the school year ($start – $end).';
  }

  @override
  String exceptionsMakeupSlotTaken(String subject) {
    return 'This period already has $subject. Use Change lesson or pick a free period.';
  }

  @override
  String get exceptionsLessonOffEmpty =>
      'There is no lesson in this period on the chosen days.';

  @override
  String subjectsDuplicateName(String name) {
    return 'You already have a subject called $name. Please use another name.';
  }

  @override
  String get avatarTitle => 'Profile photo';

  @override
  String get avatarChoose => 'Choose photo';

  @override
  String get avatarChange => 'Change photo';

  @override
  String get avatarRemove => 'Remove photo';

  @override
  String get avatarRemoveTitle => 'Remove the profile photo?';

  @override
  String get avatarRemoveBody =>
      'This profile will go back to the default mascot picture. The photo on this device will be deleted.';

  @override
  String get avatarHelp =>
      'The photo stays on this device. iHuou never asks to see your photo library: it only receives the one photo you pick.';

  @override
  String get avatarCropTitle => 'Crop photo';

  @override
  String get avatarCropHint => 'Drag to move the photo, pinch to zoom.';

  @override
  String get avatarShapeCircle => 'Circle';

  @override
  String get avatarShapeSquare => 'Square';

  @override
  String get avatarZoom => 'Zoom';

  @override
  String get avatarPickFailed =>
      'Couldn\'t open this photo. Please pick another one.';

  @override
  String get avatarSaveFailed => 'Couldn\'t save the profile photo.';

  @override
  String get backupIncludeAvatars => 'Include profile photos';

  @override
  String get backupIncludeAvatarsHelp =>
      'Photos are stored inside the backup file. Don\'t send this file to other people.';

  @override
  String get subjectLocalEdu => 'Local education';

  @override
  String get subjectFlagCeremony => 'Flag ceremony';

  @override
  String get subjectHomeroom => 'Homeroom';

  @override
  String get editionsTitle => 'Timetable versions';

  @override
  String get editionsIntro =>
      'Schools often change the timetable a few times a year. Each version starts on a date, and earlier weeks keep the old schedule.';

  @override
  String editionFromDate(String date) {
    return 'Starts $date';
  }

  @override
  String get editionFromStart => 'From the beginning';

  @override
  String editionLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
      zero: 'No lessons yet',
    );
    return '$_temp0';
  }

  @override
  String get editionInUse => 'In use';

  @override
  String get editionUpcoming => 'Upcoming';

  @override
  String get editionPast => 'Past';

  @override
  String get editionAdd => 'Add a version';

  @override
  String get editionStartDate => 'Start date';

  @override
  String get editionCopyCurrent => 'Copy the timetable in use';

  @override
  String get editionStartEmpty => 'Start with an empty timetable';

  @override
  String get editionChangeDate => 'Change start date';

  @override
  String get editionDelete => 'Delete this version';

  @override
  String get editionDeleteTitle => 'Delete this timetable version?';

  @override
  String editionDeleteBody(int count) {
    return 'This version has $count lessons and will be deleted. Its days will use the version before it.';
  }

  @override
  String get editionDateTaken =>
      'A version already starts on this date. Please pick another date.';

  @override
  String timetableStartsOn(String date) {
    return 'Your timetable starts on $date.';
  }

  @override
  String get lessonTeacherSuggest => 'Teachers who usually teach this subject';

  @override
  String get lessonTeacherHint => 'For example: Ms. Anh';

  @override
  String get shareIncludeTeachers => 'Include teacher names';

  @override
  String get shareIncludeTeachersHelp =>
      'Classmates usually share teachers, so this is handy. Teacher names are other people\'s details, so it is off by default.';

  @override
  String get periodTemplatesTitle => 'Break patterns';

  @override
  String get periodTemplatesHelp =>
      'Move and resize the breaks in a common style, keeping the start time and number of periods. These are suggestions from a small survey, not a rule. You can still edit each period.';

  @override
  String get periodTemplateStandard =>
      'Default: 20 minute break in the morning, 15 in the afternoon, after period 2';

  @override
  String get periodTemplate15After2 => '15 minute break after period 2';

  @override
  String get periodTemplate30After2 => '30 minute break after period 2';

  @override
  String get periodTemplate15After3 => '15 minute break after period 3';

  @override
  String get periodTemplateNone =>
      'No long break, only 5 minutes between periods';

  @override
  String get periodTemplateConfirmTitle => 'Apply this break pattern?';

  @override
  String periodTemplateConfirmBody(String name) {
    return 'The morning and afternoon period times will be recalculated using \"$name\". Lessons you already placed are not affected.';
  }

  @override
  String get periodTemplateApplied => 'Break pattern applied';

  @override
  String get receivePreviewTeachers => 'Includes teacher names';

  @override
  String get noticeSaveFailed =>
      'Couldn\'t save your last change. Your device may be out of space. Please try again.';

  @override
  String get noticeDataRecovered =>
      'Your saved data couldn\'t be read, so the app opened empty. The original is still kept on this device. Please don\'t delete the app before asking for help.';

  @override
  String get noticeBellDropped =>
      'A bell schedule was damaged, so it was removed. Please check School bell schedule.';

  @override
  String get noticeAcknowledge => 'Got it';

  @override
  String get noticeImportTooBig =>
      'This file is far larger than an iHuou backup or timetable, so it was not read. You may have picked the wrong file.';

  @override
  String notifTitleForProfile(String name, String title) {
    return '$name: $title';
  }

  @override
  String get notifTestTitle => 'iHuou test notification';

  @override
  String get notifTestNow =>
      'This one appears right away. If you can see it, the app can send notifications.';

  @override
  String get notifTestLater =>
      'A timed notification, sent one minute later. If you can see it, timed reminders work too.';

  @override
  String get remindersTestButton => 'Send a test notification';

  @override
  String get remindersTestHelp =>
      'Sends one notification right away and one a minute later. Go back to the Home Screen to see the second one.';

  @override
  String get remindersTestSent => 'Sent. The second one arrives in a minute.';

  @override
  String get remindersTestDenied =>
      'Notifications are not allowed. Turn them on in Settings and try again.';

  @override
  String get remindersTestUnavailable =>
      'This device can\'t send notifications (for example in a web browser).';

  @override
  String get remindersSoundTitle => 'iHuou\'s playful reminder sound';

  @override
  String get remindersSoundHelp =>
      'On: reminders play iHuou\'s cheerful chime. Off: the default iPhone sound. Nothing plays while the phone is on silent or a Focus is active.';

  @override
  String remindersAllProfilesNote(int count, String name) {
    return 'Reminders go out for all $count profiles on this device. Each profile uses its own reminder settings, and notifications show the profile name. You are editing the settings of $name.';
  }

  @override
  String remindersIssueSome(int failed, int total, String message) {
    return 'The last reminder setup failed: $failed of $total reminders could not be set. Error: $message';
  }

  @override
  String remindersIssueSetup(String message) {
    return 'Reminders could not be set. Error: $message';
  }

  @override
  String homeNowUntil(String subject, String time) {
    return 'Now: $subject, until $time';
  }

  @override
  String get timetableWeekScrollHint => 'Swipe sideways to see the other days';

  @override
  String get timetableCopyDayShort => 'Copy day';

  @override
  String get examsAddShort => 'Add exam';

  @override
  String get shareCopyCode => 'Copy code';

  @override
  String get shareShowFullCode => 'Show the whole code';

  @override
  String get shareHideFullCode => 'Show less';

  @override
  String get themeFollowsSystem =>
      'The Light and Dark boxes are previews only. The app switches between light and dark with your iPhone settings.';

  @override
  String get themeDefaultTag => 'Default';

  @override
  String a11yItemState(String name, String state) {
    return '$name, $state';
  }

  @override
  String get bellTitle => 'School bell schedule';

  @override
  String get bellMenuHelp =>
      'Templates by level, region and season, switching by date';

  @override
  String get bellIntro =>
      'Pick a schedule close to your school, then adjust it. The times in the templates are only a reference, not a rule.';

  @override
  String get bellNone =>
      'No school schedule yet. The app is using the times from Period times.';

  @override
  String get bellPickTemplate => 'Pick by level, region, season';

  @override
  String get bellTemplateNote =>
      'The times are a reference only. You can change everything.';

  @override
  String get bellLevel => 'Level';

  @override
  String get bellRegion => 'Region';

  @override
  String get bellSeason => 'Season';

  @override
  String get bellAny => 'Any';

  @override
  String get bellRegionNorth => 'North';

  @override
  String get bellRegionCentral => 'Central';

  @override
  String get bellRegionSouth => 'South';

  @override
  String get bellSeasonSummer => 'Summer';

  @override
  String get bellSeasonWinter => 'Winter';

  @override
  String get bellSeasonNone => 'No seasons';

  @override
  String get bellNoTemplate => 'No template matches. Try removing a filter.';

  @override
  String get bellUseTemplate => 'Use this template';

  @override
  String get bellCustomize => 'Customize';

  @override
  String get bellPreview => 'Preview';

  @override
  String get bellApplied => 'Schedule applied.';

  @override
  String bellLessonsLoseTime(int count) {
    return 'This schedule has no time for $count lessons already in your timetable. They are kept, but have no time until you add periods.';
  }

  @override
  String get bellYourSchedules => 'Your schedules';

  @override
  String get bellActive => 'In use';

  @override
  String get bellSetActive => 'Use this schedule';

  @override
  String get bellEdit => 'Edit';

  @override
  String get bellDuplicate => 'Duplicate';

  @override
  String bellCopyName(String name) {
    return '$name (copy)';
  }

  @override
  String get bellDelete => 'Delete';

  @override
  String bellDeleteTitle(String name) {
    return 'Delete \"$name\"?';
  }

  @override
  String bellDeleteBody(int count) {
    return 'This schedule is used in $count places (season dates or weekdays). They will be removed. Your lessons are not affected.';
  }

  @override
  String get bellDeleteSimple => 'Your lessons are not affected.';

  @override
  String bellMinutes(int n) {
    return '$n min';
  }

  @override
  String bellTransition(int n) {
    return 'Change $n min';
  }

  @override
  String bellRecessMinutes(int n) {
    return 'Break $n min';
  }

  @override
  String bellLunch(String start, String end) {
    return 'Lunch $start to $end';
  }

  @override
  String bellDayEnd(String time) {
    return 'School ends at $time';
  }

  @override
  String get bellName => 'Schedule name';

  @override
  String get bellStart => 'Start time';

  @override
  String get bellPeriodLength => 'Period length';

  @override
  String get bellGapAfter => 'Gap after';

  @override
  String get bellGapKindRecess => 'Break';

  @override
  String get bellGapKindTransition => 'Change';

  @override
  String get bellAddPeriod => 'Add period';

  @override
  String bellMaxPeriods(int max) {
    return 'Each part of the day can have at most $max periods.';
  }

  @override
  String get bellRemovePeriod => 'Remove period';

  @override
  String bellAddSession(String part) {
    return 'Add $part';
  }

  @override
  String get bellRemoveSession => 'Remove this part';

  @override
  String get bellSetFirstStart => 'Choose the start time';

  @override
  String get bellIssuesTitle => 'Fix before saving';

  @override
  String bellIssueOverlap(String part, int n) {
    return '$part, period $n overlaps the one before.';
  }

  @override
  String bellIssueOutOfDay(String part, int n) {
    return '$part, period $n falls outside the day (00:00 to 23:59).';
  }

  @override
  String bellIssueInvalidLength(String part, int n) {
    return '$part, period $n has an invalid length.';
  }

  @override
  String bellIssueSessionOverlap(String part) {
    return '$part starts before the previous part ends.';
  }

  @override
  String get bellIssueEmpty => 'At least one part with periods is needed.';

  @override
  String bellIssuePrepOutOfDay(String part) {
    return '$part: pre-class review starts before 00:00.';
  }

  @override
  String get bellPrepTitle => 'Pre-class review';

  @override
  String get bellPrepNone => 'No pre-class review';

  @override
  String get bellPrepField => 'Pre-class review minutes (0 for none)';

  @override
  String bellPrepRange(String start, String end) {
    return 'Pre-class review $start to $end';
  }

  @override
  String get bellDefaultName => 'Default schedule';

  @override
  String get bellPeriodStart => 'Start time';

  @override
  String bellPeriodStartAuto(String time) {
    return 'Follows the previous period: $time';
  }

  @override
  String bellPeriodStartManual(String time) {
    return 'Set by hand: $time';
  }

  @override
  String get bellPeriodStartReset => 'Calculate automatically';

  @override
  String bellNumberRange(int min, int max) {
    return 'Enter a whole number from $min to $max.';
  }

  @override
  String bellChangeLoseTime(int count) {
    return 'After this change, $count lessons in the next 7 days will have no time: they won\'t show on Home and won\'t get reminders. The lessons are not deleted; add the period back and their times return.';
  }

  @override
  String get bellChangeTitle => 'Some lessons will lose their time';

  @override
  String get bellSeasonSection => 'Seasons';

  @override
  String get bellSeasonAuto => 'Switch by date';

  @override
  String get bellSeasonAutoHelp =>
      'When on, the app uses the schedule of the latest date that has passed. The app never uses your location.';

  @override
  String get bellRuleAdd => 'Add a switch date';

  @override
  String bellRuleLine(int day, int month, String name) {
    return 'From $day/$month: $name';
  }

  @override
  String get bellRuleDelete => 'Remove date';

  @override
  String get bellRuleNeedSchedule =>
      'You need at least one schedule to set a date.';

  @override
  String get bellWeekdaySection => 'By weekday';

  @override
  String get bellWeekdayHelp =>
      'Pick a separate schedule for a weekday that has different times.';

  @override
  String get bellWeekdayFollow => 'Follow the general setting';

  @override
  String get bellOpenFromPeriods =>
      'School bell schedule: templates by region and season';

  @override
  String get bellOldPeriodsNote =>
      'This profile uses School bell schedule, so Break patterns is hidden. The times below are view only. Edit times and breaks in the schedule editor.';
}
