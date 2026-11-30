import 'package:flutter/foundation.dart';

import 'data/sample_data.dart';
import 'logic/day_schedule.dart';
import 'models/date_key.dart';
import 'models/enums.dart';
import 'models/lesson.dart';
import 'models/period_slot.dart';
import 'models/profile.dart';
import 'models/settings.dart';
import 'models/subject.dart';
import 'models/tasks.dart';
import 'services/notifications.dart';
import 'services/store.dart';
import 'services/widget_bridge.dart';

/// Trạng thái của cả ứng dụng. Các màn hình lắng nghe đối tượng này.
///
/// Mọi thay đổi đi qua đây rồi được ghi xuống máy, nên không có chỗ nào sửa dữ
/// liệu mà quên lưu. Theme và ngôn ngữ cũng ở đây vì chúng nằm trong dữ liệu.
class AppController extends ChangeNotifier {
  AppController({
    AppStore? store,
    NotificationService? notifications,
    WidgetBridge? widgets,
  }) : _store = store ?? AppStore(),
       _notifications = notifications ?? NotificationService(),
       _widgets = widgets ?? const WidgetBridge();

  final AppStore _store;
  final NotificationService _notifications;
  final WidgetBridge _widgets;

  AppData _data = const AppData();
  bool _loaded = false;

  AppData get data => _data;
  bool get isLoaded => _loaded;

  List<StudentProfile> get profiles => _data.profiles;
  StudentProfile? get activeProfile => _data.activeProfile;
  AppSettings get settings => _data.settings;

  /// Đã qua màn hình chào mừng và có hồ sơ để dùng.
  bool get isReady => _data.settings.seenWelcome && _data.profiles.isNotEmpty;

  /// Bộ tính lịch của hồ sơ đang mở.
  ScheduleEngine? get engine {
    final p = activeProfile;
    return p == null ? null : ScheduleEngine(p);
  }

  Future<void> load() async {
    _data = await _store.load();
    _loaded = true;
    notifyListeners();
    await _notifications.init();
    await _widgets.init();
    await _syncOutside();
  }

  /// Ghi dữ liệu xuống máy rồi báo cho giao diện vẽ lại.
  ///
  /// Dùng `await` ở mọi chỗ gọi để không có hai lần ghi chồng nhau.
  Future<void> _commit(AppData next) async {
    _data = next;
    notifyListeners();
    await _store.save(next);
    await _syncOutside();
  }

  /// Cập nhật những thứ nằm ngoài app: lời nhắc đã xếp giờ và widget.
  ///
  /// Gọi sau **mọi** lần dữ liệu đổi, vì sửa một tiết cũng có thể làm đổi hàng
  /// chục lời nhắc. Đặt ở đây, trong [_commit], để không có đường nào sửa được
  /// dữ liệu mà quên cập nhật hai thứ này.
  Future<void> _syncOutside() async {
    final p = activeProfile;
    await _notifications.reschedule(p, languageCode: _data.settings.languageCode);
    await _widgets.push(p);
  }

  /// Sửa hồ sơ đang mở.
  Future<void> _editActive(
    StudentProfile Function(StudentProfile) change,
  ) async {
    final p = activeProfile;
    if (p == null) return;
    await _commit(_data.withProfile(change(p)));
  }

  // --- Hồ sơ (BR-01) ---

  Future<void> addProfile(StudentProfile profile, {bool makeActive = true}) =>
      _commit(
        _data.copyWith(
          profiles: [..._data.profiles, profile],
          settings: _data.settings.copyWith(
            activeProfileId: makeActive ? profile.id : null,
            seenWelcome: true,
          ),
        ),
      );

  Future<void> updateActiveProfile({
    String? displayName,
    int? grade,
    String? className,
    String? schoolName,
  }) => _editActive(
    (p) => p.copyWith(
      displayName: displayName,
      grade: grade,
      // Đổi khối lớp thì cấp học đổi theo, để gợi ý môn đúng cấp.
      level: grade == null ? null : StudentProfile.levelForGrade(grade),
      className: className,
      schoolName: schoolName,
    ),
  );

  /// Sửa một hồ sơ bất kỳ mà không đổi hồ sơ đang mở (A-10).
  ///
  /// [className] hoặc [schoolName] là null hay chuỗi rỗng thì xóa giá trị cũ
  /// (A-11): ô để trống nghĩa là người dùng muốn bỏ thông tin đó.
  Future<void> updateProfile(
    String id, {
    required String displayName,
    required int grade,
    String? className,
    String? schoolName,
  }) async {
    final target = _data.profileById(id);
    if (target == null) return;
    final cls = className?.trim() ?? '';
    final school = schoolName?.trim() ?? '';
    await _commit(
      _data.withProfile(
        target.copyWith(
          displayName: displayName,
          grade: grade,
          level: StudentProfile.levelForGrade(grade),
          className: cls.isEmpty ? null : cls,
          clearClassName: cls.isEmpty,
          schoolName: school.isEmpty ? null : school,
          clearSchoolName: school.isEmpty,
        ),
      ),
    );
  }

  Future<void> switchProfile(String id) => _commit(
    _data.copyWith(
      settings: _data.settings.copyWith(activeProfileId: id),
    ),
  );

  /// Xóa một hồ sơ. Chỗ gọi phải hỏi xác nhận trước (BRD quy tắc 7.2).
  Future<void> deleteProfile(String id) async {
    final rest = _data.profiles.where((p) => p.id != id).toList();
    final wasActive = _data.settings.activeProfileId == id;
    await _commit(
      AppData(
        profiles: rest,
        settings: _data.settings.copyWith(
          activeProfileId: wasActive ? null : _data.settings.activeProfileId,
          clearActiveProfile: wasActive,
          // Hết hồ sơ thì quay lại màn hình chào.
          seenWelcome: rest.isNotEmpty,
        ),
      ),
    );
  }

  // --- Cài đặt chung (BR-13) ---

  /// Đổi ngôn ngữ. Null nghĩa là theo ngôn ngữ của máy.
  ///
  /// Không chạm vào dữ liệu người dùng đã nhập (BRD tiêu chí 10.13).
  Future<void> setLanguage(String? code) => _commit(
    _data.copyWith(
      settings: _data.settings.copyWith(
        languageCode: code,
        clearLanguage: code == null,
      ),
    ),
  );

  Future<void> markWelcomeSeen() async {
    await _commit(
      _data.copyWith(settings: _data.settings.copyWith(seenWelcome: true)),
    );
    // Hồ sơ mới bật sẵn vài loại nhắc. Không xin quyền lúc này thì người
    // không mở màn Nhắc nhở sẽ không bao giờ nhận được nhắc, trong khi app
    // vẫn ghi "Đang bật". Hỏi ngay khi vừa thiết lập xong (đúng ngữ cảnh),
    // không hỏi lúc mở app.
    if (activeProfile?.settings.reminders.anyEnabled ?? false) {
      await requestNotificationPermission();
    }
  }

  // --- Cài đặt của hồ sơ (BR-13, BR-20) ---

  Future<void> setTheme(String themeId) => _editActive(
    (p) => p.copyWith(settings: p.settings.copyWith(themeId: themeId)),
  );

  Future<void> setFirstWeekday(int weekday) => _editActive(
    (p) => p.copyWith(settings: p.settings.copyWith(firstWeekday: weekday)),
  );

  Future<void> setShowEvening(bool show) => _editActive(
    (p) => p.copyWith(settings: p.settings.copyWith(showEveningPart: show)),
  );

  Future<void> setReminders(ReminderSettings reminders) => _editActive(
    (p) => p.copyWith(settings: p.settings.copyWith(reminders: reminders)),
  );

  /// Kết quả lần xin quyền thông báo gần nhất trong phiên này.
  ///
  /// null: chưa hỏi, hoặc máy không hỏi được (web, test). false: người dùng
  /// đã từ chối. Không lưu xuống máy, vì người dùng có thể bật lại trong Cài
  /// đặt của iPhone bất cứ lúc nào; lần bật nhắc sau sẽ hỏi lại hệ thống.
  bool? get notificationPermission => _notificationPermission;
  bool? _notificationPermission;

  /// Xin quyền hiện thông báo. Gọi khi người dùng bật một loại nhắc, không
  /// gọi lúc mở app (để hộp thoại của iOS hiện đúng lúc người dùng hiểu vì
  /// sao cần).
  Future<bool?> requestNotificationPermission() async {
    final granted = await _notifications.requestPermissionStatus();
    _notificationPermission = granted;
    notifyListeners();
    if (granted == true) await _syncOutside();
    return granted;
  }

  Future<void> setWeekCycle(WeekCycle cycle) => _editActive(
    (p) => p.copyWith(settings: p.settings.copyWith(weekCycle: cycle)),
  );

  Future<void> setPeriods(List<PeriodSlot> periods) =>
      _editActive((p) => p.copyWith(periods: periods));

  /// Trả cài đặt hiển thị về mặc định, giữ nguyên dữ liệu học tập
  /// (BR-13: khôi phục thiết lập mặc định).
  Future<void> resetProfileSettings() => _editActive(
    (p) => p.copyWith(
      settings: ProfileSettings(themeId: p.settings.themeId),
      periods: PeriodSlot.defaultsFor(p.level),
    ),
  );

  // --- Môn học (BR-03) ---

  Future<void> addSubject(Subject subject) =>
      _editActive((p) => p.copyWith(subjects: [...p.subjects, subject]));

  Future<void> updateSubject(Subject subject) => _editActive(
    (p) => p.copyWith(
      subjects: [
        for (final s in p.subjects)
          if (s.id == subject.id) subject else s,
      ],
    ),
  );

  /// Xóa môn học và các tiết của môn đó.
  ///
  /// Trước đây tiết được giữ lại nhưng không còn môn: ô hiện "Tiết trống" mà
  /// vẫn bị coi là đã có môn, nên không thêm được tiết mới vào đó. Câu xác
  /// nhận xóa nói rõ số tiết sẽ mất (BRD quy tắc 7.11).
  Future<void> deleteSubject(String id) => _editActive(
    (p) => p.copyWith(
      subjects: p.subjects.where((s) => s.id != id).toList(),
      lessons: p.lessons.where((l) => l.subjectId != id).toList(),
    ),
  );

  /// Số tiết đang dùng một môn, để hiện cảnh báo trước khi xóa.
  int lessonsUsingSubject(String subjectId) {
    final p = activeProfile;
    if (p == null) return 0;
    return p.lessons.where((l) => l.subjectId == subjectId).length;
  }

  // --- Tiết học (BR-02) ---

  Future<void> addLesson(Lesson lesson) =>
      _editActive((p) => p.copyWith(lessons: [...p.lessons, lesson]));

  Future<void> updateLesson(Lesson lesson) => _editActive(
    (p) => p.copyWith(
      lessons: [
        for (final l in p.lessons)
          if (l.id == lesson.id) lesson else l,
      ],
    ),
  );

  Future<void> deleteLesson(String id) => _editActive(
    (p) => p.copyWith(lessons: p.lessons.where((l) => l.id != id).toList()),
  );

  /// Chỗ này đã có tiết nào chưa, để không xếp hai môn vào cùng một tiết.
  Lesson? lessonAt({
    required int weekday,
    required DayPart part,
    required int period,
    WeekPattern pattern = WeekPattern.every,
    String? ignoreId,
  }) {
    final p = activeProfile;
    if (p == null) return null;
    // Chu kỳ tuần tắt thì mọi tiết coi như "mọi tuần" (F-05).
    final cycleOff = p.settings.weekCycle.mode == WeekCycleMode.none;
    for (final l in p.lessons) {
      if (l.id == ignoreId) continue;
      if (l.weekday != weekday ||
          l.dayPart != part ||
          l.periodIndex != period) {
        continue;
      }
      // Tiết "mọi tuần" chiếm chỗ của cả tuần A và tuần B.
      if (cycleOff ||
          l.weekPattern == WeekPattern.every ||
          pattern == WeekPattern.every ||
          l.weekPattern == pattern) {
        return l;
      }
    }
    return null;
  }

  /// Chép toàn bộ tiết của một thứ sang thứ khác (BR-02).
  Future<void> copyDay({required int fromWeekday, required int toWeekday}) =>
      _editActive((p) {
        final source = p.lessons.where((l) => l.weekday == fromWeekday);
        final kept = p.lessons.where((l) => l.weekday != toWeekday);
        return p.copyWith(
          lessons: [
            ...kept,
            for (final l in source)
              Lesson(
                id: '${l.id}-copy-$toWeekday',
                subjectId: l.subjectId,
                weekday: toWeekday,
                dayPart: l.dayPart,
                periodIndex: l.periodIndex,
                weekPattern: l.weekPattern,
                teacher: l.teacher,
                room: l.room,
                note: l.note,
              ),
          ],
        );
      });

  // --- Thay đổi lịch (BR-04, BR-16) ---

  Future<void> addException(ScheduleException e) =>
      _editActive((p) => p.copyWith(exceptions: [...p.exceptions, e]));

  /// Sửa một thay đổi lịch đã tạo, giữ nguyên mã của nó (A-09).
  Future<void> updateException(ScheduleException e) => _editActive(
    (p) => p.copyWith(
      exceptions: [
        for (final x in p.exceptions)
          if (x.id == e.id) e else x,
      ],
    ),
  );

  Future<void> deleteException(String id) => _editActive(
    (p) =>
        p.copyWith(exceptions: p.exceptions.where((e) => e.id != id).toList()),
  );

  // --- Bài tập (BR-05) ---

  Future<void> addHomework(Homework hw) =>
      _editActive((p) => p.copyWith(homework: [...p.homework, hw]));

  Future<void> updateHomework(Homework hw) => _editActive(
    (p) => p.copyWith(
      homework: [
        for (final h in p.homework)
          if (h.id == hw.id) hw else h,
      ],
    ),
  );

  Future<void> toggleHomework(String id) => _editActive(
    (p) => p.copyWith(
      homework: [
        for (final h in p.homework)
          if (h.id == id) h.toggled() else h,
      ],
    ),
  );

  Future<void> deleteHomework(String id) => _editActive(
    (p) => p.copyWith(homework: p.homework.where((h) => h.id != id).toList()),
  );

  // --- Kiểm tra (BR-06) ---

  Future<void> addExam(Exam exam) =>
      _editActive((p) => p.copyWith(exams: [...p.exams, exam]));

  Future<void> updateExam(Exam exam) => _editActive(
    (p) => p.copyWith(
      exams: [
        for (final e in p.exams)
          if (e.id == exam.id) exam else e,
      ],
    ),
  );

  Future<void> deleteExam(String id) => _editActive(
    (p) => p.copyWith(exams: p.exams.where((e) => e.id != id).toList()),
  );

  // --- Lịch riêng (BR-17) ---

  Future<void> addEvent(PersonalEvent e) =>
      _editActive((p) => p.copyWith(personalEvents: [...p.personalEvents, e]));

  Future<void> updateEvent(PersonalEvent e) => _editActive(
    (p) => p.copyWith(
      personalEvents: [
        for (final x in p.personalEvents)
          if (x.id == e.id) e else x,
      ],
    ),
  );

  Future<void> deleteEvent(String id) => _editActive(
    (p) => p.copyWith(
      personalEvents: p.personalEvents.where((e) => e.id != id).toList(),
    ),
  );

  // --- Sách vở (BR-18) ---

  Future<void> addSupply(SupplyItem item) =>
      _editActive((p) => p.copyWith(supplies: [...p.supplies, item]));

  Future<void> updateSupply(SupplyItem item) => _editActive(
    (p) => p.copyWith(
      supplies: [
        for (final s in p.supplies)
          if (s.id == item.id) item else s,
      ],
    ),
  );

  Future<void> deleteSupply(String id) => _editActive(
    (p) => p.copyWith(supplies: p.supplies.where((s) => s.id != id).toList()),
  );

  /// Đánh dấu đã chuẩn bị cho một ngày. Bấm lại thì bỏ dấu.
  Future<void> toggleSupplyPacked(String id, DateKey day) => _editActive(
    (p) => p.copyWith(
      supplies: [
        for (final s in p.supplies)
          if (s.id == id)
            s.isPackedOn(day)
                ? s.copyWith(clearPackedOn: true)
                : s.copyWith(packedOn: day)
          else
            s,
      ],
    ),
  );

  /// Thêm danh sách sách vở gợi ý từ thời khóa biểu (BR-18).
  Future<void> addSuggestedSupplies() => _editActive((p) {
    final existing = <String>{
      for (final s in p.supplies) '${s.subjectId}#${s.weekday}',
    };
    final added = SampleData.suggestFromTimetable(p)
        .where((s) => !existing.contains('${s.subjectId}#${s.weekday}'))
        .toList();
    return p.copyWith(supplies: [...p.supplies, ...added]);
  });

  // --- Năm học (BR-14) ---

  Future<void> addYear(SchoolYear year, {bool makeActive = true}) =>
      _editActive(
        (p) => p.copyWith(
          years: [...p.years, year],
          activeYearId: makeActive ? year.id : null,
        ),
      );

  Future<void> updateYear(SchoolYear year) => _editActive(
    (p) => p.copyWith(
      years: [
        for (final y in p.years)
          if (y.id == year.id) year else y,
      ],
    ),
  );

  Future<void> setActiveYear(String id) =>
      _editActive((p) => p.copyWith(activeYearId: id));

  /// Xóa năm học. Dữ liệu các năm khác không bị ảnh hưởng
  /// (BRD quy tắc 7.3).
  Future<void> deleteYear(String id) => _editActive((p) {
    final rest = p.years.where((y) => y.id != id).toList();
    return p.copyWith(
      years: rest,
      activeYearId: p.activeYearId == id ? null : p.activeYearId,
      clearActiveYear: p.activeYearId == id,
    );
  });

  // --- Dữ liệu mẫu, sao lưu, nhập (BR-09, BR-19) ---

  /// Nạp hồ sơ mẫu để xem thử giao diện (BRD DEC-13).
  Future<void> loadSample() => _commit(SampleData.appData());

  /// Thay toàn bộ dữ liệu bằng dữ liệu vừa nhập.
  ///
  /// Chỗ gọi phải cho người dùng xem trước và xác nhận
  /// (BRD quy tắc 7.6, 7.11).
  Future<void> restore(AppData incoming) => _commit(incoming);

  /// Nhập thời khóa biểu vào một hồ sơ đang có (BR-09).
  Future<void> importIntoProfile(
    String profileId,
    StudentProfile Function(StudentProfile) apply,
  ) async {
    final target = _data.profileById(profileId);
    if (target == null) return;
    await _commit(_data.withProfile(apply(target)));
  }

  /// Chuỗi JSON để lưu ra file sao lưu (BR-19).
  String exportJson() => AppStore.encode(_data);

  /// Xóa sạch dữ liệu. Chỉ gọi sau khi người dùng xác nhận.
  Future<void> clearAll() async {
    await _store.clear();
    _data = const AppData();
    notifyListeners();
    // Phải gọi cả hai: nếu không, lời nhắc đã xếp vẫn nổ và widget vẫn hiện
    // lịch của hồ sơ vừa bị xóa.
    await _notifications.cancelAll();
    await _widgets.push(null);
  }

  // --- Thông tin cho màn hình Hôm nay ---

  /// Bài tập chưa làm, sắp đến hạn trước, kèm bài quá hạn.
  List<Homework> pendingHomework({DateKey? today, int limit = 0}) {
    final p = activeProfile;
    if (p == null) return const [];
    final list = p.homework.where((h) => !h.isDone).toList()
      ..sort((a, b) => a.due.compareTo(b.due));
    if (limit > 0 && list.length > limit) return list.sublist(0, limit);
    return list;
  }

  /// Lịch kiểm tra từ hôm nay trở đi.
  List<Exam> upcomingExams({DateKey? today, int limit = 0}) {
    final p = activeProfile;
    if (p == null) return const [];
    final now = today ?? DateKey.today();
    final list = p.exams.where((e) => !e.date.isBefore(now)).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    if (limit > 0 && list.length > limit) return list.sublist(0, limit);
    return list;
  }

  /// Hoạt động riêng của một ngày (BR-17).
  List<PersonalEvent> eventsOn(DateKey day) {
    final p = activeProfile;
    if (p == null) return const [];
    final list = p.personalEvents.where((e) => e.occursOn(day)).toList()
      ..sort((a, b) => a.start.minutes.compareTo(b.start.minutes));
    return list;
  }

  /// Sách vở cần mang cho một ngày (BR-18).
  List<SupplyItem> suppliesFor(DateKey day) {
    final p = activeProfile;
    if (p == null) return const [];
    return p.supplies.where((s) => s.neededOn(day)).toList();
  }
}
