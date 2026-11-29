import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/ids.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../models/profile.dart';
import '../models/settings.dart';
import '../models/subject.dart';
import '../models/tasks.dart';
import 'subject_catalog.dart';

/// Hồ sơ mẫu dùng cho ảnh giới thiệu, bản demo và phần App Review của Apple.
///
/// BRD chốt hồ sơ mẫu là Hoàng Thu Hương, lớp 10I, THPT Triệu Quang Phục
/// (DEC-13), và mọi ảnh trong cùng một bộ phải dùng chung dữ liệu này
/// (tiêu chí 10.14).
///
/// ĐÂY LÀ DỮ LIỆU GIẢ LẬP. Không phải dữ liệu người dùng thật, và không lấy từ
/// trường học nào.
abstract final class SampleData {
  /// Tên môn trong dữ liệu mẫu viết sẵn bằng tiếng Việt.
  ///
  /// Môn học là **dữ liệu người dùng nhập**, nên không được tự dịch khi đổi
  /// ngôn ngữ (BRD 2.3). Bộ ảnh tiếng Anh vẫn thấy tên môn tiếng Việt, đúng như
  /// một học sinh Việt Nam tự nhập.
  static const Map<String, String> _subjectNames = {
    'math': 'Toán',
    'literature': 'Ngữ văn',
    'english': 'Tiếng Anh',
    'physics': 'Vật lí',
    'chemistry': 'Hóa học',
    'biology': 'Sinh học',
    'history': 'Lịch sử',
    'geography': 'Địa lí',
    'civics': 'GDCD',
    'it': 'Tin học',
    'pe': 'Thể dục',
    'technology': 'Công nghệ',
  };

  static const Map<String, String> _subjectShort = {
    'math': 'Toán',
    'literature': 'Văn',
    'english': 'Anh',
    'physics': 'Lí',
    'chemistry': 'Hóa',
    'biology': 'Sinh',
    'history': 'Sử',
    'geography': 'Địa',
    'civics': 'GDCD',
    'it': 'Tin',
    'pe': 'TD',
    'technology': 'CN',
  };

  /// Tạo hồ sơ mẫu đầy đủ.
  ///
  /// [today] cho phép test và công cụ chụp ảnh cố định ngày, để ảnh chụp lần
  /// nào cũng giống nhau.
  static StudentProfile profile({DateKey? today}) {
    final now = today ?? DateKey.today();
    // Mốc tuần: thứ Hai của tuần chứa ngày hiện tại.
    final monday = now.startOfWeek();

    final catalog = {
      for (final s in SubjectCatalog.forLevel(EducationLevel.highSchool))
        s.key: s,
    };

    final subjects = <String, Subject>{};
    for (final entry in _subjectNames.entries) {
      final spec = catalog[entry.key];
      subjects[entry.key] = Subject(
        id: 'sub-${entry.key}',
        name: entry.value,
        colorValue: spec?.colorValue ?? SubjectCatalog.fallbackColor,
        shortName: _subjectShort[entry.key],
      );
    }

    String id(String key) => subjects[key]!.id;

    // Thời khóa biểu một tuần của lớp 10: học buổi sáng 5 tiết, thứ Hai đến
    // thứ Sáu, thêm hai tiết chiều thứ Ba và thứ Năm.
    final lessons = <Lesson>[
      // Thứ Hai
      _l(1, DayPart.morning, 1, id('math')),
      _l(1, DayPart.morning, 2, id('literature')),
      _l(1, DayPart.morning, 3, id('english')),
      _l(1, DayPart.morning, 4, id('physics')),
      _l(1, DayPart.morning, 5, id('civics')),
      // Thứ Ba
      _l(2, DayPart.morning, 1, id('chemistry')),
      _l(2, DayPart.morning, 2, id('math')),
      _l(2, DayPart.morning, 3, id('geography')),
      _l(2, DayPart.morning, 4, id('biology')),
      _l(2, DayPart.morning, 5, id('english')),
      _l(2, DayPart.afternoon, 1, id('pe')),
      _l(2, DayPart.afternoon, 2, id('technology')),
      // Thứ Tư
      _l(3, DayPart.morning, 1, id('literature')),
      _l(3, DayPart.morning, 2, id('literature')),
      _l(3, DayPart.morning, 3, id('math')),
      _l(3, DayPart.morning, 4, id('history')),
      _l(3, DayPart.morning, 5, id('it')),
      // Thứ Năm
      _l(4, DayPart.morning, 1, id('physics')),
      _l(4, DayPart.morning, 2, id('english')),
      _l(4, DayPart.morning, 3, id('chemistry')),
      _l(4, DayPart.morning, 4, id('math')),
      _l(4, DayPart.morning, 5, id('geography')),
      _l(4, DayPart.afternoon, 1, id('it')),
      _l(4, DayPart.afternoon, 2, id('biology')),
      // Thứ Sáu
      _l(5, DayPart.morning, 1, id('math')),
      _l(5, DayPart.morning, 2, id('history')),
      _l(5, DayPart.morning, 3, id('literature')),
      _l(5, DayPart.morning, 4, id('english')),
      _l(5, DayPart.morning, 5, id('pe')),
    ];

    final homework = <Homework>[
      Homework(
        id: 'hw-1',
        subjectId: id('math'),
        title: 'Làm bài 5 đến bài 8 trang 47',
        due: now.addDays(1),
        assigned: now,
      ),
      Homework(
        id: 'hw-2',
        subjectId: id('literature'),
        title: 'Soạn bài Thu hứng',
        due: now.addDays(2),
        assigned: now,
      ),
      Homework(
        id: 'hw-3',
        subjectId: id('english'),
        title: 'Viết đoạn văn 120 từ về gia đình',
        due: now.addDays(3),
        assigned: now,
      ),
      Homework(
        id: 'hw-4',
        subjectId: id('chemistry'),
        title: 'Cân bằng phương trình bài 3',
        due: now,
        assigned: now.addDays(-2),
        state: HomeworkState.done,
      ),
      Homework(
        id: 'hw-5',
        subjectId: id('physics'),
        title: 'Ôn công thức chuyển động thẳng',
        due: now.addDays(5),
      ),
    ];

    final exams = <Exam>[
      Exam(
        id: 'ex-1',
        subjectId: id('math'),
        date: now.addDays(6),
        kind: ExamKind.midterm,
        start: const MinuteOfDay(7 * 60 + 30),
        room: 'P.204',
        scope: 'Chương 1 và chương 2',
      ),
      Exam(
        id: 'ex-2',
        subjectId: id('english'),
        date: now.addDays(9),
        kind: ExamKind.periodic,
        scope: 'Unit 1 đến Unit 3',
      ),
      // Thêm hai bài nữa cho đủ các loại kiểm tra: ảnh giới thiệu trên App
      // Store cần thấy rõ app quản lý được cả bài kiểm tra ngắn và bài thi
      // cuối kỳ, không chỉ một loại.
      Exam(
        id: 'ex-3',
        subjectId: id('literature'),
        date: now.addDays(2),
        kind: ExamKind.quiz,
        start: const MinuteOfDay(9 * 60 + 45),
        scope: 'Thu hứng và Tự tình',
      ),
      Exam(
        id: 'ex-4',
        subjectId: id('physics'),
        date: now.addDays(12),
        kind: ExamKind.finalTerm,
        start: const MinuteOfDay(7 * 60 + 30),
        room: 'P.301',
        scope: 'Toàn bộ học kỳ I',
        remindDaysBefore: 5,
      ),
    ];

    final events = <PersonalEvent>[
      PersonalEvent(
        id: 'ev-1',
        title: 'Học thêm Toán',
        start: const MinuteOfDay(18 * 60),
        end: const MinuteOfDay(19 * 60 + 30),
        mode: RecurrenceMode.weekly,
        weekday: 3,
        place: 'Nhà cô Lan',
      ),
      PersonalEvent(
        id: 'ev-2',
        title: 'Câu lạc bộ bóng rổ',
        start: const MinuteOfDay(16 * 60 + 30),
        end: const MinuteOfDay(18 * 60),
        mode: RecurrenceMode.weekly,
        weekday: 6,
        place: 'Sân trường',
      ),
    ];

    final supplies = <SupplyItem>[
      SupplyItem(id: 'sp-1', name: 'Máy tính cầm tay', subjectId: id('math')),
      SupplyItem(id: 'sp-2', name: 'Thước kẻ và compa', subjectId: id('math')),
      SupplyItem(id: 'sp-3', name: 'Đồ thể dục', subjectId: id('pe')),
      SupplyItem(id: 'sp-4', name: 'Vở bài tập Hóa', subjectId: id('chemistry')),
      SupplyItem(id: 'sp-5', name: 'Thẻ học sinh'),
    ];

    // Một thay đổi lịch để ảnh chụp cho thấy chức năng này có thật: thứ Sáu
    // tuần này nghỉ tiết Thể dục vì sân trường có việc.
    final exceptions = <ScheduleException>[
      ScheduleException(
        id: 'exc-1',
        kind: ScheduleExceptionKind.lessonOff,
        date: monday.addDays(4),
        dayPart: DayPart.morning,
        periodIndex: 5,
        note: 'Sân trường có hội diễn',
      ),
    ];

    final yearStart = DateKey(now.year - (now.month >= 8 ? 0 : 1), 9, 5);
    final year = SchoolYear(
      id: 'year-1',
      name: '${yearStart.year}-${yearStart.year + 1}',
      start: yearStart,
      end: DateKey(yearStart.year + 1, 5, 31),
      terms: [
        Term(
          id: 'term-1',
          name: 'Học kỳ I',
          start: yearStart,
          end: DateKey(yearStart.year + 1, 1, 12),
        ),
        Term(
          id: 'term-2',
          name: 'Học kỳ II',
          start: DateKey(yearStart.year + 1, 1, 13),
          end: DateKey(yearStart.year + 1, 5, 31),
        ),
      ],
    );

    return StudentProfile(
      id: 'sample-profile',
      displayName: 'Hoàng Thu Hương',
      level: EducationLevel.highSchool,
      grade: 10,
      className: '10I',
      schoolName: 'THPT Triệu Quang Phục',
      subjects: subjects.values.toList(),
      lessons: lessons,
      exceptions: exceptions,
      homework: homework,
      exams: exams,
      personalEvents: events,
      supplies: supplies,
      periods: PeriodSlot.defaultsFor(EducationLevel.highSchool),
      years: [year],
      activeYearId: year.id,
      settings: const ProfileSettings(themeId: 'default'),
    );
  }

  /// Toàn bộ dữ liệu app với hồ sơ mẫu, dùng cho bản demo và chụp ảnh.
  static AppData appData({DateKey? today}) {
    final p = profile(today: today);
    return AppData(
      profiles: [p],
      settings: AppSettings(activeProfileId: p.id, seenWelcome: true),
    );
  }

  static Lesson _l(int weekday, DayPart part, int period, String subjectId) =>
      Lesson(
        id: 'les-$weekday-${part.index}-$period',
        subjectId: subjectId,
        weekday: weekday,
        dayPart: part,
        periodIndex: period,
      );

  /// Danh sách sách vở gợi ý từ thời khóa biểu (BR-18).
  ///
  /// Chỉ **gợi ý**: người dùng phải sửa được, và app không tự khẳng định học
  /// sinh cần mang gì khi chưa khai báo (BRD BR-18).
  static List<SupplyItem> suggestFromTimetable(StudentProfile profile) {
    final out = <SupplyItem>[];
    final seen = <String>{};
    for (final lesson in profile.lessons) {
      final subject = profile.subjectById(lesson.subjectId);
      if (subject == null) continue;
      final key = '${subject.id}#${lesson.weekday}';
      if (!seen.add(key)) continue;
      out.add(
        SupplyItem(
          id: IdGen.next(),
          name: subject.name,
          subjectId: subject.id,
          weekday: lesson.weekday,
        ),
      );
    }
    return out;
  }
}
