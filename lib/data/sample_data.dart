import '../logic/bell_calc.dart';
import '../logic/timetable_editions.dart';
import '../models/bell_config.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/ids.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../models/profile.dart';
import '../models/settings.dart';
import '../models/subject.dart';
import '../models/tasks.dart';
import 'bell_defaults.dart';
import 'subject_catalog.dart';

/// Một môn trong dữ liệu mẫu: khóa tra màu gợi ý, tên đầy đủ, tên viết tắt
/// như học sinh vẫn viết trên bảng, và màu riêng nếu không có trong danh mục.
class _SampleSubject {
  const _SampleSubject(this.key, this.name, this.short, {this.color});

  final String key;
  final String name;
  final String short;
  final int? color;
}

/// Hồ sơ mẫu dùng cho ảnh giới thiệu, bản demo và phần App Review của Apple.
///
/// BRD chốt hồ sơ mẫu là Hoàng Thu Hương, lớp 10I, THPT Triệu Quang Phục
/// (DEC-13), và mọi ảnh trong cùng một bộ phải dùng chung dữ liệu này
/// (tiêu chí 10.14).
///
/// ĐÂY LÀ DỮ LIỆU GIẢ LẬP. Không phải dữ liệu người dùng thật, và không lấy từ
/// trường học nào.
abstract final class SampleData {
  /// Môn trong dữ liệu mẫu, đúng theo thời khóa biểu thật của một lớp 10
  /// (áp dụng từ 09/11/2026): tên đầy đủ và tên viết tắt như học sinh vẫn viết
  /// trên bảng ("Lý", "Văn", "GDTC", "QPAN", "SHL"...).
  ///
  /// Môn học là **dữ liệu người dùng nhập**, nên không được tự dịch khi đổi
  /// ngôn ngữ (BRD 2.3). Bộ ảnh tiếng Anh vẫn thấy tên môn tiếng Việt, đúng như
  /// một học sinh Việt Nam tự nhập.
  static const List<_SampleSubject> _specs = [
    _SampleSubject('math', 'Toán', 'Toán'),
    _SampleSubject('literature', 'Ngữ văn', 'Văn'),
    _SampleSubject('english', 'Tiếng Anh', 'Anh'),
    _SampleSubject('physics', 'Vật lí', 'Lý'),
    _SampleSubject('chemistry', 'Hóa học', 'Hóa'),
    _SampleSubject('biology', 'Sinh học', 'Sinh'),
    _SampleSubject('geography', 'Địa lí', 'Địa'),
    _SampleSubject('pe', 'Giáo dục thể chất', 'GDTC'),
    _SampleSubject('defence', 'Giáo dục quốc phòng và an ninh', 'QPAN'),
    _SampleSubject('local_edu', 'Giáo dục địa phương', 'GDĐP'),
    _SampleSubject('experience', 'Hoạt động trải nghiệm', 'HĐTN'),
    _SampleSubject('flag_ceremony', 'Chào cờ', 'Chào cờ'),
    _SampleSubject('homeroom', 'Sinh hoạt lớp', 'SHL'),
    // Chuyên đề học tập: môn lớp 10 có trong thời khóa biểu thật nhưng không
    // có trong danh mục gợi ý, nên học sinh phải tự thêm.
    _SampleSubject('bio_topic', 'Chuyên đề học tập Sinh học', 'Sinh CĐHT',
        color: 0xFF1FA84A),
    _SampleSubject('chem_topic', 'Chuyên đề học tập Hóa học', 'Hóa CĐHT',
        color: 0xFF0FA394),
  ];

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
    for (final spec in _specs) {
      final suggested = catalog[spec.key];
      subjects[spec.key] = Subject(
        id: 'sub-${spec.key}',
        name: spec.name,
        colorValue:
            spec.color ?? suggested?.colorValue ?? SubjectCatalog.fallbackColor,
        shortName: spec.short,
      );
    }

    String id(String key) => subjects[key]!.id;

    // Thời khóa biểu thật của một lớp 10 (áp dụng từ 09/11/2026): sáng 5 tiết,
    // chiều 3 tiết thứ Ba và thứ Tư, thứ Hai đến thứ Sáu. Tên giáo viên viết
    // tắt đúng như trên bảng của trường. Thứ Ba, thứ Tư, thứ Năm tan học sớm
    // sau tiết 4 buổi sáng, nên tiết 5 để trống.
    final lessons = <Lesson>[
      // Thứ Hai
      _l(1, DayPart.morning, 1, id('flag_ceremony'), 'N.Dung'),
      _l(1, DayPart.morning, 2, id('physics'), 'K.Anh'),
      _l(1, DayPart.morning, 3, id('chemistry'), 'Hà'),
      _l(1, DayPart.morning, 4, id('math'), 'P.Anh'),
      _l(1, DayPart.morning, 5, id('math'), 'P.Anh'),
      // Thứ Ba
      _l(2, DayPart.morning, 1, id('geography'), 'Đinh'),
      _l(2, DayPart.morning, 2, id('biology'), 'T.Hương'),
      _l(2, DayPart.morning, 3, id('literature'), 'D.Hiếu'),
      _l(2, DayPart.morning, 4, id('literature'), 'D.Hiếu'),
      _l(2, DayPart.afternoon, 1, id('bio_topic'), 'T.Hương'),
      _l(2, DayPart.afternoon, 2, id('literature'), 'D.Hiếu'),
      _l(2, DayPart.afternoon, 3, id('pe'), 'N.Hào'),
      // Thứ Tư
      _l(3, DayPart.morning, 1, id('biology'), 'T.Hương'),
      _l(3, DayPart.morning, 2, id('defence'), 'Tuyền'),
      _l(3, DayPart.morning, 3, id('local_edu'), 'Q.Vân'),
      _l(3, DayPart.morning, 4, id('math'), 'Điền'),
      _l(3, DayPart.afternoon, 1, id('chem_topic'), 'Hà'),
      _l(3, DayPart.afternoon, 2, id('experience'), 'Thi'),
      _l(3, DayPart.afternoon, 3, id('english'), 'N.Dung'),
      // Thứ Năm
      _l(4, DayPart.morning, 1, id('english'), 'N.Dung'),
      _l(4, DayPart.morning, 2, id('english'), 'N.Dung'),
      _l(4, DayPart.morning, 3, id('geography'), 'Đinh'),
      _l(4, DayPart.morning, 4, id('math'), 'P.Anh'),
      // Thứ Sáu
      _l(5, DayPart.morning, 1, id('physics'), 'K.Anh'),
      _l(5, DayPart.morning, 2, id('pe'), 'N.Hào'),
      _l(5, DayPart.morning, 3, id('chemistry'), 'Hà'),
      _l(5, DayPart.morning, 4, id('biology'), 'N.Hiếu'),
      _l(5, DayPart.morning, 5, id('homeroom'), 'N.Dung'),
    ];

    // Khung giờ của hồ sơ mẫu: đúng khung giờ mặc định của hồ sơ THPT mới
    // (BR-25, mục 25.11): truy bài 7:00, tiết 1 lúc 7:15, sáng 5 tiết; chiều
    // truy bài 14:00, 3 tiết. Khớp thời khóa biểu mẫu (sáng tối đa 5 tiết,
    // chiều tối đa 3 tiết) mà không cần tùy chỉnh.
    const bellSchedule = BellDefaults.schedule;
    const bell = BellConfig(
      schedules: [bellSchedule],
      activeId: BellDefaults.scheduleId,
    );
    final periods = BellCalc.timeline(bellSchedule).toPeriodSlots();

    // Hạn bài tập và ngày kiểm tra phải rơi vào ngày môn đó CÓ TIẾT, và giờ
    // kiểm tra phải đúng giờ của tiết (BRD 2.3: các ảnh trong một bộ phải khớp
    // nhau). Cách làm: lấy "hôm nay" cộng vài ngày, rồi dời tới ngày đầu tiên
    // có tiết của môn đó. Nhờ vậy dữ liệu đúng với mọi ngày chạy, không chỉ
    // thứ Hai 23/11.
    DateKey dueOf(String key, int afterDays) =>
        _firstLessonFrom(lessons, id(key), now.addDays(afterDays)).date;

    ({DateKey date, MinuteOfDay start}) examSlot(
      String key,
      int afterDays, {
      DayPart? part,
      int? period,
    }) {
      final hit = _firstLessonFrom(
        lessons,
        id(key),
        now.addDays(afterDays),
        part: part,
        period: period,
      );
      final slot = periods.firstWhere(
        (p) =>
            p.dayPart == hit.lesson.dayPart && p.index == hit.lesson.periodIndex,
      );
      return (date: hit.date, start: slot.start);
    }

    final homework = <Homework>[
      // Hạn "ngày mai" khi chạy vào thứ Hai: Ngữ văn có tiết thứ Ba.
      Homework(
        id: 'hw-1',
        subjectId: id('literature'),
        title: 'Soạn bài Thu hứng',
        due: dueOf('literature', 1),
        assigned: now,
      ),
      Homework(
        id: 'hw-2',
        subjectId: id('math'),
        title: 'Làm bài 5 đến bài 8 trang 47',
        due: dueOf('math', 1),
        assigned: now,
      ),
      Homework(
        id: 'hw-3',
        subjectId: id('english'),
        title: 'Viết đoạn văn 120 từ về gia đình',
        due: dueOf('english', 3),
        assigned: now,
      ),
      Homework(
        id: 'hw-4',
        subjectId: id('chemistry'),
        title: 'Cân bằng phương trình bài 3',
        due: dueOf('chemistry', 0),
        assigned: now.addDays(-2),
        state: HomeworkState.done,
      ),
      Homework(
        id: 'hw-5',
        subjectId: id('physics'),
        title: 'Ôn công thức chuyển động thẳng',
        // Vật lí chỉ có tiết thứ Hai và thứ Sáu: không đặt hạn vào thứ Bảy.
        due: dueOf('physics', 4),
      ),
    ];

    // Mỗi bài kiểm tra rơi đúng ngày có tiết của môn đó và đúng giờ của tiết ấy
    // (học sinh kiểm tra ngay trong giờ học môn đó).
    final midtermSlot = examSlot(
      'math',
      3,
      part: DayPart.morning,
      period: 4,
    );
    final periodicSlot = examSlot(
      'english',
      9,
      part: DayPart.morning,
      period: 1,
    );
    final quizSlot = examSlot(
      'literature',
      1,
      part: DayPart.morning,
      period: 4,
    );
    final finalSlot = examSlot('physics', 11, part: DayPart.morning, period: 1);

    final exams = <Exam>[
      Exam(
        id: 'ex-1',
        subjectId: id('math'),
        date: midtermSlot.date,
        kind: ExamKind.midterm,
        start: midtermSlot.start,
        room: 'P.204',
        scope: 'Chương 1 và chương 2',
      ),
      Exam(
        id: 'ex-2',
        subjectId: id('english'),
        date: periodicSlot.date,
        kind: ExamKind.periodic,
        start: periodicSlot.start,
        scope: 'Unit 1 đến Unit 3',
      ),
      // Thêm hai bài nữa cho đủ các loại kiểm tra: ảnh giới thiệu trên App
      // Store cần thấy rõ app quản lý được cả bài kiểm tra ngắn và bài thi
      // cuối kỳ, không chỉ một loại.
      Exam(
        id: 'ex-3',
        subjectId: id('literature'),
        date: quizSlot.date,
        kind: ExamKind.quiz,
        start: quizSlot.start,
        scope: 'Thu hứng và Tự tình',
      ),
      Exam(
        id: 'ex-4',
        subjectId: id('physics'),
        date: finalSlot.date,
        kind: ExamKind.finalTerm,
        start: finalSlot.start,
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
        periodIndex: 2,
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
      periods: periods,
      bell: bell,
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

  /// Ngày đầu tiên, tính từ [from] trở đi, mà môn [subjectId] có tiết, kèm tiết
  /// đó. [part] và [period] thu hẹp tiết cần tìm (ví dụ chỉ tiết 4 buổi sáng).
  ///
  /// Dùng để đặt hạn bài tập và ngày kiểm tra của dữ liệu mẫu vào đúng ngày có
  /// tiết, đúng với mọi ngày chạy chứ không chỉ thứ Hai 23/11 (BRD 2.3).
  static ({DateKey date, Lesson lesson}) _firstLessonFrom(
    List<Lesson> lessons,
    String subjectId,
    DateKey from, {
    DayPart? part,
    int? period,
  }) {
    // Một tuần là đủ để gặp mọi thứ; lấy hai tuần cho chắc.
    for (var i = 0; i < 14; i++) {
      final date = from.addDays(i);
      final hits = lessons
          .where(
            (l) =>
                l.subjectId == subjectId &&
                l.weekday == date.weekday &&
                (part == null || l.dayPart == part) &&
                (period == null || l.periodIndex == period),
          )
          .toList()
        ..sort((a, b) {
          final byPart = a.dayPart.index.compareTo(b.dayPart.index);
          return byPart != 0 ? byPart : a.periodIndex.compareTo(b.periodIndex);
        });
      if (hits.isNotEmpty) return (date: date, lesson: hits.first);
    }
    throw StateError('Dữ liệu mẫu: môn $subjectId không có tiết nào');
  }

  /// Một tiết của thời khóa biểu mẫu. Giáo viên ghi theo từng tiết, vì cùng một
  /// môn có thể do nhiều thầy cô dạy trong một lớp (ví dụ Toán có hai người).
  static Lesson _l(
    int weekday,
    DayPart part,
    int period,
    String subjectId,
    String teacher,
  ) => Lesson(
    id: 'les-$weekday-${part.index}-$period',
    subjectId: subjectId,
    weekday: weekday,
    dayPart: part,
    periodIndex: period,
    teacher: teacher,
  );

  /// Danh sách sách vở gợi ý từ thời khóa biểu (BR-18).
  ///
  /// Chỉ **gợi ý**: người dùng phải sửa được, và app không tự khẳng định học
  /// sinh cần mang gì khi chưa khai báo (BRD BR-18).
  ///
  /// Chỉ đọc các tiết của đợt thời khóa biểu đang có hiệu lực vào [today] (mặc
  /// định là hôm nay). Đọc cả mọi đợt sẽ gợi ý cả môn đã bỏ ở đợt mới (BR-22).
  static List<SupplyItem> suggestFromTimetable(
    StudentProfile profile, {
    DateKey? today,
  }) {
    final out = <SupplyItem>[];
    final seen = <String>{};
    final current = TimetableEditions.lessonsOn(
      profile,
      today ?? DateKey.today(),
    );
    for (final lesson in current) {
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
