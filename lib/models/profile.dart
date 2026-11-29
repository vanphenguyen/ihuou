import 'package:flutter/foundation.dart';

import 'enums.dart';
import 'ids.dart';
import 'lesson.dart';
import 'period_slot.dart';
import 'settings.dart';
import 'subject.dart';
import 'tasks.dart';

/// Một hồ sơ học sinh và toàn bộ dữ liệu học tập của hồ sơ đó (BR-01).
///
/// BRD yêu cầu dữ liệu của từng hồ sơ phải tách biệt (quy tắc 7.1), nên mọi thứ
/// thuộc về một học sinh nằm trong chính bản ghi này. Xóa hồ sơ là xóa đúng
/// phần dữ liệu đó, không ảnh hưởng hồ sơ khác.
@immutable
class StudentProfile {
  const StudentProfile({
    required this.id,
    required this.displayName,
    required this.level,
    required this.grade,
    this.className,
    this.schoolName,
    this.subjects = const [],
    this.lessons = const [],
    this.exceptions = const [],
    this.homework = const [],
    this.exams = const [],
    this.personalEvents = const [],
    this.supplies = const [],
    this.periods = const [],
    this.years = const [],
    this.activeYearId,
    this.settings = const ProfileSettings(),
  });

  /// Hồ sơ mới với khung tiết mặc định theo cấp học.
  factory StudentProfile.create({
    required String displayName,
    required EducationLevel level,
    required int grade,
    String? className,
    String? schoolName,
  }) => StudentProfile(
    id: IdGen.next(),
    displayName: displayName,
    level: level,
    grade: grade,
    className: className,
    schoolName: schoolName,
    periods: PeriodSlot.defaultsFor(level),
  );

  final String id;

  /// Tên hiển thị. BRD không bắt buộc nhập tên thật (BR-01).
  final String displayName;

  final EducationLevel level;

  /// Khối lớp 1..12.
  final int grade;

  /// Tên lớp do người dùng nhập, ví dụ "10I".
  final String? className;

  final String? schoolName;

  final List<Subject> subjects;
  final List<Lesson> lessons;
  final List<ScheduleException> exceptions;
  final List<Homework> homework;
  final List<Exam> exams;
  final List<PersonalEvent> personalEvents;
  final List<SupplyItem> supplies;

  /// Khung giờ các tiết của trường.
  final List<PeriodSlot> periods;

  final List<SchoolYear> years;
  final String? activeYearId;

  final ProfileSettings settings;

  /// Nhãn lớp để hiện trên giao diện: ưu tiên tên lớp người dùng nhập.
  String get classLabel {
    final name = className;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    return grade.toString();
  }

  /// Cấp học suy ra từ khối lớp. Dùng khi cần gợi ý môn học.
  static EducationLevel levelForGrade(int grade) {
    if (grade <= 5) return EducationLevel.primary;
    if (grade <= 9) return EducationLevel.secondary;
    return EducationLevel.highSchool;
  }

  Subject? subjectById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final s in subjects) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// Các tiết trong khung giờ, theo buổi, đã sắp theo số tiết.
  List<PeriodSlot> periodsOf(DayPart part) {
    final out = periods.where((p) => p.dayPart == part).toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return out;
  }

  PeriodSlot? periodFor(DayPart part, int index) {
    for (final p in periods) {
      if (p.dayPart == part && p.index == index) return p;
    }
    return null;
  }

  SchoolYear? get activeYear {
    final id = activeYearId;
    if (id == null) return null;
    for (final y in years) {
      if (y.id == id) return y;
    }
    return null;
  }

  StudentProfile copyWith({
    String? displayName,
    EducationLevel? level,
    int? grade,
    String? className,
    String? schoolName,
    List<Subject>? subjects,
    List<Lesson>? lessons,
    List<ScheduleException>? exceptions,
    List<Homework>? homework,
    List<Exam>? exams,
    List<PersonalEvent>? personalEvents,
    List<SupplyItem>? supplies,
    List<PeriodSlot>? periods,
    List<SchoolYear>? years,
    String? activeYearId,
    ProfileSettings? settings,
    bool clearClassName = false,
    bool clearSchoolName = false,
    bool clearActiveYear = false,
  }) => StudentProfile(
    id: id,
    displayName: displayName ?? this.displayName,
    level: level ?? this.level,
    grade: grade ?? this.grade,
    className: clearClassName ? null : (className ?? this.className),
    schoolName: clearSchoolName ? null : (schoolName ?? this.schoolName),
    subjects: subjects ?? this.subjects,
    lessons: lessons ?? this.lessons,
    exceptions: exceptions ?? this.exceptions,
    homework: homework ?? this.homework,
    exams: exams ?? this.exams,
    personalEvents: personalEvents ?? this.personalEvents,
    supplies: supplies ?? this.supplies,
    periods: periods ?? this.periods,
    years: years ?? this.years,
    activeYearId: clearActiveYear ? null : (activeYearId ?? this.activeYearId),
    settings: settings ?? this.settings,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': displayName,
    'level': level.name,
    'grade': grade,
    if (className != null) 'class': className,
    if (schoolName != null) 'school': schoolName,
    'subjects': subjects.map((e) => e.toJson()).toList(),
    'lessons': lessons.map((e) => e.toJson()).toList(),
    'exceptions': exceptions.map((e) => e.toJson()).toList(),
    'homework': homework.map((e) => e.toJson()).toList(),
    'exams': exams.map((e) => e.toJson()).toList(),
    'events': personalEvents.map((e) => e.toJson()).toList(),
    'supplies': supplies.map((e) => e.toJson()).toList(),
    'periods': periods.map((e) => e.toJson()).toList(),
    'years': years.map((e) => e.toJson()).toList(),
    if (activeYearId != null) 'activeYear': activeYearId,
    'settings': settings.toJson(),
  };

  /// Đọc hồ sơ từ JSON.
  ///
  /// Bản ghi con nào hỏng thì bỏ qua bản ghi đó, không bỏ cả hồ sơ: mất một
  /// tiết học vẫn tốt hơn mất toàn bộ dữ liệu của học sinh (BRD 8.3).
  static StudentProfile? fromJson(Map<String, Object?> json) {
    final id = asString(json['id']);
    if (id.isEmpty) return null;
    final grade = asInt(json['grade'], fallback: 10, min: 1, max: 12);
    final settingsRaw = json['settings'];
    final periods = asMapList(json['periods'])
        .map(PeriodSlot.fromJson)
        .whereType<PeriodSlot>()
        .toList();
    final level = enumFromName(
      EducationLevel.values,
      json['level'],
      levelForGrade(grade),
    );
    return StudentProfile(
      id: id,
      displayName: asString(json['name']),
      level: level,
      grade: grade,
      className: asStringOrNull(json['class']),
      schoolName: asStringOrNull(json['school']),
      subjects: asMapList(json['subjects'])
          .map(Subject.fromJson)
          .whereType<Subject>()
          .toList(),
      lessons: asMapList(json['lessons'])
          .map(Lesson.fromJson)
          .whereType<Lesson>()
          .toList(),
      exceptions: asMapList(json['exceptions'])
          .map(ScheduleException.fromJson)
          .whereType<ScheduleException>()
          .toList(),
      homework: asMapList(json['homework'])
          .map(Homework.fromJson)
          .whereType<Homework>()
          .toList(),
      exams: asMapList(json['exams'])
          .map(Exam.fromJson)
          .whereType<Exam>()
          .toList(),
      personalEvents: asMapList(json['events'])
          .map(PersonalEvent.fromJson)
          .whereType<PersonalEvent>()
          .toList(),
      supplies: asMapList(json['supplies'])
          .map(SupplyItem.fromJson)
          .whereType<SupplyItem>()
          .toList(),
      // Hồ sơ cũ không có khung tiết thì dùng khung mặc định của cấp học.
      periods: periods.isEmpty ? PeriodSlot.defaultsFor(level) : periods,
      years: asMapList(json['years'])
          .map(SchoolYear.fromJson)
          .whereType<SchoolYear>()
          .toList(),
      activeYearId: asStringOrNull(json['activeYear']),
      settings: settingsRaw is Map
          ? ProfileSettings.fromJson(settingsRaw.cast<String, Object?>())
          : const ProfileSettings(),
    );
  }
}

/// Toàn bộ dữ liệu app: danh sách hồ sơ và cài đặt chung.
@immutable
class AppData {
  const AppData({
    this.profiles = const [],
    this.settings = const AppSettings(),
  });

  final List<StudentProfile> profiles;
  final AppSettings settings;

  /// Hồ sơ đang mở. Nếu mã hồ sơ đang lưu không còn thì lấy hồ sơ đầu tiên,
  /// để app không bao giờ ở trạng thái "có hồ sơ nhưng không mở được".
  StudentProfile? get activeProfile {
    if (profiles.isEmpty) return null;
    final id = settings.activeProfileId;
    if (id != null) {
      for (final p in profiles) {
        if (p.id == id) return p;
      }
    }
    return profiles.first;
  }

  StudentProfile? profileById(String id) {
    for (final p in profiles) {
      if (p.id == id) return p;
    }
    return null;
  }

  AppData copyWith({
    List<StudentProfile>? profiles,
    AppSettings? settings,
  }) => AppData(
    profiles: profiles ?? this.profiles,
    settings: settings ?? this.settings,
  );

  /// Thay một hồ sơ bằng bản đã sửa, giữ nguyên thứ tự.
  AppData withProfile(StudentProfile updated) => copyWith(
    profiles: [
      for (final p in profiles)
        if (p.id == updated.id) updated else p,
    ],
  );

  Map<String, Object?> toJson() => {
    'profiles': profiles.map((e) => e.toJson()).toList(),
    'settings': settings.toJson(),
  };

  static AppData fromJson(Map<String, Object?> json) {
    final settingsRaw = json['settings'];
    return AppData(
      profiles: asMapList(json['profiles'])
          .map(StudentProfile.fromJson)
          .whereType<StudentProfile>()
          .toList(),
      settings: settingsRaw is Map
          ? AppSettings.fromJson(settingsRaw.cast<String, Object?>())
          : const AppSettings(),
    );
  }
}
