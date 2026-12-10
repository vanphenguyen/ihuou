import 'package:flutter/foundation.dart';

import 'data/bell_defaults.dart';
import 'data/bell_templates.dart';
import 'data/sample_data.dart';
import 'logic/bell_calc.dart';
import 'logic/day_schedule.dart';
import 'logic/timetable_editions.dart';
import 'models/avatar.dart';
import 'models/bell_config.dart';
import 'models/bell_schedule.dart';
import 'models/date_key.dart';
import 'models/enums.dart';
import 'models/ids.dart';
import 'models/lesson.dart';
import 'models/period_slot.dart';
import 'models/profile.dart';
import 'models/settings.dart';
import 'models/subject.dart';
import 'models/tasks.dart';
import 'services/avatar_backup.dart';
import 'services/avatar_store.dart';
import 'services/notifications.dart';
import 'services/photo_picker.dart';
import 'services/store.dart';
import 'services/widget_bridge.dart';

/// Việc cần báo cho người dùng, ngoài các thông báo riêng của từng màn hình.
enum AppNotice {
  /// Dữ liệu đã lưu không đọc được nên app mở với dữ liệu trống. Bản gốc được
  /// giữ lại trong máy.
  dataRecovered,

  /// Ghi dữ liệu xuống máy bị lỗi: thay đổi vừa làm chưa được lưu.
  saveFailed,

  /// Lúc đọc dữ liệu (mở app hoặc khôi phục sao lưu) có ít nhất một khung giờ
  /// theo trường bị hỏng nên đã bỏ, kèm mốc đổi mùa và gán theo thứ trỏ tới nó
  /// (F25-07). Thêm ở cuối enum: không đổi tên giá trị cũ.
  bellDropped,
}

/// Trạng thái của cả ứng dụng. Các màn hình lắng nghe đối tượng này.
///
/// Mọi thay đổi đi qua đây rồi được ghi xuống máy, nên không có chỗ nào sửa dữ
/// liệu mà quên lưu. Theme và ngôn ngữ cũng ở đây vì chúng nằm trong dữ liệu.
class AppController extends ChangeNotifier {
  AppController({
    AppStore? store,
    NotificationService? notifications,
    WidgetBridge? widgets,
    AvatarStorage? avatarStorage,
    PhotoPicker? photoPicker,
  }) : _store = store ?? AppStore(),
       _notifications = notifications ?? NotificationService(),
       _widgets = widgets ?? const WidgetBridge(),
       _avatarStorage = avatarStorage ?? FileAvatarStorage(),
       photoPicker = photoPicker ?? const SystemPhotoPicker();

  final AppStore _store;
  final NotificationService _notifications;
  final WidgetBridge _widgets;
  final AvatarStorage _avatarStorage;

  /// Cách chọn ảnh từ thư viện ảnh (BR-21). Màn hình cắt ảnh dùng cái này.
  final PhotoPicker photoPicker;

  AppData _data = const AppData();
  bool _loaded = false;

  /// Ảnh đại diện đã cắt, theo mã hồ sơ. Chỉ giữ trong bộ nhớ để màn hình đọc
  /// đồng bộ; bản gốc là file trên máy do [_avatarStorage] giữ.
  final Map<String, Uint8List> _avatars = {};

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
    // Dữ liệu cũ có nhưng không đọc được: báo người dùng, đừng im lặng.
    if (_store.lastLoadRecovered) {
      _notice = AppNotice.dataRecovered;
    } else if (_hasDroppedBell(_data)) {
      // Đọc được, nhưng có khung giờ hỏng đã bị bỏ (F25-07).
      _notice = AppNotice.bellDropped;
    }
    await _loadAvatars();
    _loaded = true;
    notifyListeners();
    await _notifications.init();
    await _widgets.init();
    // Chỉ ĐỌC quyền, không hiện hộp thoại (A2). Người đã tạo hồ sơ từ bản cũ
    // hoặc đã từ chối quyền vẫn thấy cảnh báo ở màn Nhắc nhở.
    await refreshNotificationPermission();
    await _syncOutside();
  }

  // --- Ảnh đại diện (BR-21) ---

  /// Ảnh PNG đã cắt của một hồ sơ, hoặc null: dùng hình linh vật mặc định.
  Uint8List? avatarBytes(String profileId) {
    final p = _data.profileById(profileId);
    if (p == null || p.avatarShape == null) return null;
    return _avatars[profileId];
  }

  /// Khung (tròn/vuông) của ảnh đại diện, hoặc null nếu không có ảnh.
  AvatarShape? avatarShapeOf(String profileId) {
    if (avatarBytes(profileId) == null) return null;
    return _data.profileById(profileId)?.avatarShape;
  }

  /// Đọc ảnh của mọi hồ sơ từ file trên máy vào bộ nhớ.
  ///
  /// Hồ sơ ghi là có ảnh nhưng file mất hay hỏng thì xem như không có ảnh:
  /// hiện hình mặc định, không báo lỗi.
  Future<void> _loadAvatars() async {
    _avatars.clear();
    for (final p in _data.profiles) {
      if (p.avatarShape == null) continue;
      final bytes = await _avatarStorage.read(p.id);
      if (bytes != null) _avatars[p.id] = bytes;
    }
  }

  /// Đặt hoặc thay ảnh đại diện của một hồ sơ. Trả false nếu không lưu được:
  /// khi đó ảnh cũ (nếu có) được giữ nguyên.
  Future<bool> setAvatar(
    String profileId,
    Uint8List png,
    AvatarShape shape,
  ) async {
    final target = _data.profileById(profileId);
    if (target == null) return false;
    final saved = await _avatarStorage.write(profileId, png);
    if (!saved) return false;
    _avatars[profileId] = png;
    await _commit(_data.withProfile(target.copyWith(avatarShape: shape)));
    return true;
  }

  /// Xóa ảnh đại diện, hồ sơ quay về hình linh vật mặc định.
  /// Chỗ gọi phải hỏi xác nhận trước (BRD quy tắc 7.11).
  Future<void> removeAvatar(String profileId) async {
    final target = _data.profileById(profileId);
    if (target == null) return;
    _avatars.remove(profileId);
    await _avatarStorage.delete(profileId);
    await _commit(_data.withProfile(target.copyWith(clearAvatar: true)));
  }

  /// Giữ ảnh của đúng các hồ sơ còn tồn tại, xóa phần còn lại (file và bộ nhớ).
  Future<void> _pruneAvatars() async {
    final ids = _data.profiles.map((p) => p.id).toSet();
    _avatars.removeWhere((id, _) => !ids.contains(id));
    await _avatarStorage.keepOnly(ids);
  }

  /// Ghi dữ liệu xuống máy rồi báo cho giao diện vẽ lại.
  ///
  /// Dữ liệu trong bộ nhớ và giao diện đổi ngay. Phần ghi xuống máy và cập nhật
  /// lời nhắc xếp hàng nối đuôi nhau, nên bấm nhanh nhiều lần (ví dụ tích liên
  /// tiếp các bài tập) cũng không có hai lần đặt lời nhắc chạy chồng lên nhau,
  /// và lần ghi cuối luôn là dữ liệu mới nhất.
  Future<void> _commit(AppData next) {
    _data = next;
    notifyListeners();
    return _enqueue(() async {
      try {
        await _store.save(_data);
      } catch (_) {
        // Lưu lỗi (hết chỗ, lỗi hệ thống): báo cho người dùng biết thay đổi
        // chưa được lưu, rồi vẫn ném lỗi lên để chỗ gọi tự xử lý nếu muốn.
        _raise(AppNotice.saveFailed);
        rethrow;
      }
      await _syncOutside();
    });
  }

  /// Xếp một việc ghi hoặc đặt lời nhắc vào hàng: các việc chạy lần lượt, không
  /// bao giờ chồng lên nhau.
  Future<void> _enqueue(Future<void> Function() work) {
    // Không có việc nào đang chạy thì chạy luôn, không nối vào Future cũ: nhờ
    // vậy không phụ thuộc vào chỗ (vùng chạy) Future cũ được tạo ra.
    final previous = _inFlight == 0 ? null : _persistTail;
    _inFlight++;
    final run = (previous == null ? work() : previous.then((_) => work()))
        .whenComplete(() => _inFlight--);
    // Một lần ghi lỗi không được chặn các lần sau. Lỗi vẫn trả về cho chỗ gọi.
    _persistTail = run.catchError((Object _) {});
    return run;
  }

  /// "Hôm nay" theo lần làm mới đồng hồ gần nhất ([refreshClock]).
  ///
  /// Màn Hôm nay và màn Lịch học nhớ ngày đang xem. Nếu app mở xuyên đêm mà
  /// không ai báo qua ngày thì chúng vẫn hiện ngày hôm qua. Chúng so sánh giá
  /// trị này với ngày đã thấy lần trước, đổi thì nhảy về hôm nay.
  DateKey get today => _today;
  DateKey _today = DateKey.today();

  /// Số lần ghi đang chạy hoặc đang chờ.
  int _inFlight = 0;
  Future<void> _persistTail = Future<void>.value();

  /// Gọi khi app được mở lại từ nền hoặc khi qua nửa đêm.
  ///
  /// Lời nhắc chỉ được xếp cho 14 ngày tới, tính từ lúc xếp. Nếu chỉ xếp lúc dữ
  /// liệu đổi thì người dùng không sửa gì sẽ hết lời nhắc sau vài ngày. Hàm này
  /// xếp lại, và báo giao diện vẽ lại để màn hình "hôm nay" sang ngày mới.
  Future<void> refreshClock() async {
    if (!_loaded) return;
    // Cập nhật "hôm nay" trước khi báo giao diện: các màn hình so sánh với giá
    // trị này để tự nhảy sang ngày mới (xem [today]).
    _today = DateKey.today();
    notifyListeners();
    try {
      await _enqueue(_syncOutside);
    } catch (_) {
      // Không đặt được lời nhắc thì app vẫn chạy bình thường.
    }
  }

  // --- Thông báo lỗi cho người dùng ---

  /// Việc cần báo cho người dùng: lưu lỗi hoặc dữ liệu cũ không đọc được.
  /// Giao diện đọc rồi gọi [clearNotice].
  AppNotice? get notice => _notice;
  AppNotice? _notice;

  void _raise(AppNotice notice) {
    // Giữ thông báo nặng hơn nếu đang có sẵn.
    if (_notice == AppNotice.dataRecovered) return;
    _notice = notice;
    notifyListeners();
  }

  void clearNotice() {
    if (_notice == null) return;
    _notice = null;
  }

  /// Có hồ sơ nào bị bỏ khung giờ hỏng ở lần đọc vừa rồi không (F25-07).
  static bool _hasDroppedBell(AppData data) =>
      data.profiles.any((p) => p.bell.droppedOnRead > 0);

  /// Cập nhật những thứ nằm ngoài app: lời nhắc đã xếp giờ và widget.
  ///
  /// Gọi sau **mọi** lần dữ liệu đổi, vì sửa một tiết cũng có thể làm đổi hàng
  /// chục lời nhắc. Đặt ở đây, trong [_commit], để không có đường nào sửa được
  /// dữ liệu mà quên cập nhật hai thứ này.
  Future<void> _syncOutside() async {
    final p = activeProfile;
    // Lời nhắc của MỌI hồ sơ (phụ huynh hay tạo hồ sơ cho nhiều con), không chỉ
    // hồ sơ đang mở. Widget thì vẫn chỉ theo hồ sơ đang mở.
    final before = _notifications.lastIssue;
    // Âm lời nhắc (âm vui nhộn của iHuou hay âm mặc định của iPhone).
    _notifications.useCustomSound = _data.settings.customReminderSound;
    await _notifications.reschedule(
      _data.profiles,
      languageCode: _data.settings.languageCode,
    );
    // Giao diện đã được báo từ trước lúc đặt nhắc. Nếu lần đặt này đổi kết quả
    // (lỗi mới hoặc hết lỗi) thì báo lại để màn Nhắc nhở cập nhật dòng lỗi.
    if (before != _notifications.lastIssue) notifyListeners();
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

  Future<void> addProfile(
    StudentProfile profile, {
    bool makeActive = true,
  }) async {
    final isFirst = _data.profiles.isEmpty;
    await _commit(
      _data.copyWith(
        profiles: [..._data.profiles, profile],
        settings: _data.settings.copyWith(
          activeProfileId: makeActive ? profile.id : null,
          seenWelcome: true,
        ),
      ),
    );
    // Hồ sơ mới bật sẵn vài loại nhắc. Hỏi quyền thông báo ngay lúc vừa tạo
    // hồ sơ đầu tiên (đúng ngữ cảnh), nếu không thì app ghi "Đang bật" mà iPhone
    // chưa cho phép và người dùng không nhận được nhắc nào. Không hỏi lúc mở
    // app, và không hỏi lại ở các hồ sơ sau.
    if (isFirst && (activeProfile?.settings.reminders.anyEnabled ?? false)) {
      await requestNotificationPermission();
    }
  }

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
    // Xóa hồ sơ là xóa luôn ảnh đại diện của hồ sơ đó (BR-21).
    await _pruneAvatars();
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

  /// Âm lời nhắc đang chọn (xem [setCustomReminderSound]).
  bool get customReminderSound => _data.settings.customReminderSound;

  /// Chọn âm lời nhắc: true là âm vui nhộn của iHuou, false là âm mặc định của
  /// iPhone. Đi qua [_commit] nên lời nhắc đã xếp được đặt lại với âm mới.
  Future<void> setCustomReminderSound(bool on) => _commit(
    _data.copyWith(
      settings: _data.settings.copyWith(customReminderSound: on),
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

  /// Đọc lại quyền thông báo hiện tại của iPhone, KHÔNG hiện hộp thoại xin quyền.
  ///
  /// Gọi lúc mở app và mỗi lần app quay lại từ nền (người dùng có thể vừa bật
  /// hoặc tắt thông báo trong Cài đặt của iPhone). Kết quả null (máy không đọc
  /// được: web, test) thì giữ giá trị đang có, không xóa.
  ///
  /// iOS gộp "đã từ chối" và "chưa từng hỏi" thành một kết quả: chưa được phép.
  /// Cả hai đều có nghĩa là nhắc sẽ không tới, nên màn Nhắc nhở báo cảnh cho cả
  /// hai.
  Future<void> refreshNotificationPermission() async {
    final now = await _notifications.checkPermission();
    if (now == null || now == _notificationPermission) return;
    _notificationPermission = now;
    notifyListeners();
  }

  /// Lỗi của lần đặt lời nhắc gần nhất (A3), hoặc null nếu lần đó trót lọt.
  ReminderIssue? get reminderIssue => _notifications.lastIssue;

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

  /// Gửi thông báo thử (nút ở màn Nhắc nhở): một cái hiện ngay, một cái hẹn
  /// sau 1 phút. Xem [NotificationService.sendTest].
  ///
  /// Kết quả cũng cập nhật [notificationPermission], để màn Nhắc nhở hiện
  /// đúng khung "thông báo đang bị tắt" nếu iPhone từ chối.
  Future<TestNotificationResult> sendTestNotification() async {
    _notifications.useCustomSound = _data.settings.customReminderSound;
    final result = await _notifications.sendTest(
      languageCode: _data.settings.languageCode,
    );
    switch (result) {
      case TestNotificationResult.sent:
        _notificationPermission = true;
      case TestNotificationResult.denied:
        _notificationPermission = false;
      case TestNotificationResult.unavailable:
        break;
    }
    notifyListeners();
    return result;
  }

  Future<void> setWeekCycle(WeekCycle cycle) => _editActive(
    (p) => p.copyWith(settings: p.settings.copyWith(weekCycle: cycle)),
  );

  /// Sửa khung giờ cũ (BR-13, BR-24) của hồ sơ đang mở.
  ///
  /// Hồ sơ đang dùng khung giờ theo trường (BR-25) thì KHÔNG ghi gì (F25-14):
  /// giờ thật do khung giờ đó quyết định, và `periods` được đồng bộ lại từ nó
  /// ở lần sửa kế tiếp, nên ghi ở đây chỉ làm giờ lệch nhau giữa các màn hình.
  /// Trả false để chỗ gọi biết là chưa ghi.
  Future<bool> setPeriods(List<PeriodSlot> periods) async {
    final p = activeProfile;
    if (p == null || !p.bell.isEmpty) return false;
    await _editActive((p) => p.copyWith(periods: periods));
    return true;
  }

  // --- Khung giờ học của trường (BR-25) ---

  /// Đặt cấu hình khung giờ cho hồ sơ đang mở và đồng bộ `periods` với khung
  /// giờ chung đang dùng, để các màn hình cũ (biểu mẫu tiết, xuất file, ngoại
  /// lệ) vẫn thấy giờ đúng. Tiết học, ngoại lệ, bài tập không bị chạm tới.
  ///
  /// Cấu hình rỗng thì giữ nguyên `periods` (hồ sơ quay về khung giờ cũ).
  StudentProfile _withBell(StudentProfile p, BellConfig bell) {
    final active = bell.active;
    if (active == null) return p.copyWith(bell: bell);
    final timeline = BellCalc.timeline(active);
    return p.copyWith(bell: bell, periods: timeline.toPeriodSlots());
  }

  /// Số tiết học trong [days] ngày tới (tính từ hôm nay) đang có giờ mà sẽ MẤT
  /// giờ nếu hồ sơ đổi sang cấu hình [next] (F25-05). Tiết mất giờ không hiện ở
  /// Trang chủ và không được nhắc, nên giao diện phải hỏi trước khi áp.
  int lessonsLosingTime(BellConfig next, {int days = 7}) {
    final p = activeProfile;
    if (p == null) return 0;
    final before = ScheduleEngine(p);
    final after = ScheduleEngine(_withBell(p, next));
    final today = DateKey.today();
    var count = 0;
    for (var i = 0; i < days; i++) {
      final day = today.addDays(i);
      final newDay = after.resolve(day);
      for (final l in before.resolve(day).teachingLessons) {
        if (l.slot == null) continue;
        final still = newDay.teachingLessons.any(
          (x) =>
              x.dayPart == l.dayPart &&
              x.periodIndex == l.periodIndex &&
              x.slot != null,
        );
        if (!still) count++;
      }
    }
    return count;
  }

  /// Cấu hình khung giờ sau khi lưu [schedule] (thêm mới hoặc thay bản cùng
  /// mã). Dùng chung cho [saveBellSchedule] và cho việc hỏi trước khi lưu.
  BellConfig bellAfterSave(BellSchedule schedule, {bool makeActive = false}) {
    final bell = activeProfile?.bell ?? BellConfig.empty;
    final exists = bell.schedules.any((s) => s.id == schedule.id);
    final list = exists
        ? [for (final s in bell.schedules) s.id == schedule.id ? schedule : s]
        : [...bell.schedules, schedule];
    return bell.copyWith(
      schedules: list,
      activeId: makeActive || bell.activeId == null ? schedule.id : bell.activeId,
    );
  }

  /// Chọn một mẫu: tạo BẢN SAO trong hồ sơ và cho nó thành khung giờ đang dùng.
  /// Mẫu gốc không đổi. Trả mã khung giờ mới, hoặc null nếu mã mẫu không có.
  Future<String?> addBellFromTemplate(String templateId, {String? name}) async {
    final template = BellTemplates.byId(templateId);
    if (template == null) return null;
    final id = IdGen.next();
    final schedule = template.toSchedule(
      scheduleId: id,
      name: name ?? templateId,
    );
    await _editActive(
      (p) => _withBell(
        p,
        p.bell.copyWith(schedules: [...p.bell.schedules, schedule], activeId: id),
      ),
    );
    return id;
  }

  /// Lưu một khung giờ (thêm mới hoặc thay bản cùng mã). Từ chối, ném
  /// [StateError], nếu khung giờ chưa hợp lệ: không bao giờ tự sửa số liệu.
  Future<void> saveBellSchedule(BellSchedule schedule, {bool makeActive = false}) {
    final timeline = BellCalc.timeline(schedule);
    if (!timeline.isValid) {
      throw StateError('Khung giờ chưa hợp lệ: ${timeline.issues}');
    }
    // Cùng giới hạn với lúc đọc (F25-06): lưu quá thì lần mở app sau sẽ bỏ cả
    // khung giờ. Màn sửa đã chặn trước; đây là lớp chặn cuối.
    final tooMany = schedule.sessions.any(
      (s) => s.periods.length > BellSession.maxPeriods,
    );
    if (tooMany) {
      throw StateError('Buổi có quá ${BellSession.maxPeriods} tiết');
    }
    return _editActive((p) {
      final exists = p.bell.schedules.any((s) => s.id == schedule.id);
      final list = exists
          ? [for (final s in p.bell.schedules) s.id == schedule.id ? schedule : s]
          : [...p.bell.schedules, schedule];
      return _withBell(
        p,
        p.bell.copyWith(
          schedules: list,
          activeId: makeActive || p.bell.activeId == null
              ? schedule.id
              : p.bell.activeId,
        ),
      );
    });
  }

  /// Đổi khung giờ đang dùng (đổi mùa thủ công).
  Future<void> setActiveBell(String id) => _editActive((p) {
    if (p.bell.scheduleById(id) == null) return p;
    return _withBell(p, p.bell.copyWith(activeId: id));
  });

  /// Xóa một khung giờ. Mọi mốc đổi mùa và phép gán theo thứ trỏ tới nó bị gỡ.
  /// Hỏi người dùng trước bằng [bellReferencesTo].
  Future<void> deleteBellSchedule(String id) =>
      _editActive((p) => _withBell(p, p.bell.without(id)));

  /// Số chỗ đang dùng khung giờ [id] (mốc đổi mùa, thứ gán riêng).
  int bellReferencesTo(String id) => activeProfile?.bell.referencesTo(id) ?? 0;

  /// Bật hoặc tắt tự đổi khung giờ theo ngày. Mặc định tắt.
  Future<void> setBellSeasonAuto(bool on) => _editActive(
    (p) => _withBell(p, p.bell.copyWith(seasonAuto: on)),
  );

  /// Thay toàn bộ các mốc đổi mùa.
  Future<void> setBellRules(List<SeasonRule> rules) => _editActive(
    (p) => _withBell(p, p.bell.copyWith(rules: rules)),
  );

  /// Gán khung giờ riêng cho một thứ (1 = thứ Hai ... 7 = Chủ nhật). [id] null
  /// thì gỡ gán, thứ đó theo cấu hình chung.
  Future<void> setBellForWeekday(int weekday, String? id) => _editActive((p) {
    if (weekday < 1 || weekday > 7) return p;
    final map = {...p.bell.weekdays};
    if (id == null) {
      map.remove(weekday);
    } else if (p.bell.scheduleById(id) != null) {
      map[weekday] = id;
    }
    return _withBell(p, p.bell.copyWith(weekdays: map));
  });

  /// Trả cài đặt hiển thị về mặc định, giữ nguyên dữ liệu học tập
  /// (BR-13: khôi phục thiết lập mặc định).
  Future<void> resetProfileSettings() => _editActive(
    (p) => p.copyWith(
      settings: ProfileSettings(themeId: p.settings.themeId),
      // Về đúng khung giờ của hồ sơ mới cùng cấp: THCS và THPT là khung giờ mặc
      // định có truy bài, tiểu học là khung cũ (BR-25, mục 25.11).
      periods: BellDefaults.periodsFor(p.level),
      bell: BellDefaults.configFor(p.level),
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
  ///
  /// Chỉ xét các tiết cùng một đợt thời khóa biểu [edition] (BR-22). Để null là
  /// đợt đầu tiên: hai đợt khác nhau được phép có tiết ở cùng một chỗ.
  Lesson? lessonAt({
    required int weekday,
    required DayPart part,
    required int period,
    WeekPattern pattern = WeekPattern.every,
    String? ignoreId,
    DateKey? edition,
  }) {
    final p = activeProfile;
    if (p == null) return null;
    // Chu kỳ tuần tắt thì mọi tiết coi như "mọi tuần" (F-05).
    final cycleOff = p.settings.weekCycle.mode == WeekCycleMode.none;
    for (final l in p.lessons) {
      if (l.id == ignoreId) continue;
      if (l.effectiveFrom != edition) continue;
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

  /// Chép toàn bộ tiết của một thứ sang thứ khác (BR-02), trong cùng một đợt
  /// thời khóa biểu [edition] (BR-22). Các đợt khác không bị đụng tới.
  Future<void> copyDay({
    required int fromWeekday,
    required int toWeekday,
    DateKey? edition,
  }) => _editActive((p) {
    bool inEdition(Lesson l) => l.effectiveFrom == edition;
    final source = p.lessons.where(
      (l) => inEdition(l) && l.weekday == fromWeekday,
    );
    final kept = p.lessons.where(
      (l) => !(inEdition(l) && l.weekday == toWeekday),
    );
    return p.copyWith(
      lessons: [
        ...kept,
        for (final l in source)
          Lesson(
            // Mã mới hoàn toàn. Ghép từ mã cũ ("<mã>-copy-<thứ>") từng sinh mã
            // trùng: chép sang thứ Ba, sửa tiết đó sang thứ Tư, rồi chép lại
            // sang thứ Ba thì ra đúng mã đang có ở thứ Tư. Mã trùng làm xóa
            // một tiết kéo theo tiết kia.
            id: IdGen.next(),
            subjectId: l.subjectId,
            weekday: toWeekday,
            dayPart: l.dayPart,
            periodIndex: l.periodIndex,
            weekPattern: l.weekPattern,
            teacher: l.teacher,
            room: l.room,
            note: l.note,
            effectiveFrom: edition,
          ),
      ],
    );
  });

  // --- Đợt thời khóa biểu (BR-22) ---

  /// Thêm một đợt thời khóa biểu bắt đầu áp dụng từ [start].
  ///
  /// [copyCurrent] bật thì chép các tiết của đợt đang có hiệu lực vào ngày
  /// [start] sang đợt mới (mỗi tiết một mã mới); tắt thì đợt mới bắt đầu với
  /// bảng trống. Trả `false` nếu đã có một đợt bắt đầu đúng ngày đó, khi ấy
  /// không đổi gì.
  Future<bool> addEdition(DateKey start, {bool copyCurrent = true}) async {
    final p = activeProfile;
    if (p == null) return false;
    if (TimetableEditions.isStart(p, start)) return false;
    final source = copyCurrent
        ? TimetableEditions.lessonsOn(p, start)
        : const <Lesson>[];
    await _editActive(
      (p) => p.copyWith(
        editions: [...p.editions, start]..sort((a, b) => a.compareTo(b)),
        lessons: [
          ...p.lessons,
          for (final l in source)
            Lesson(
              id: IdGen.next(),
              subjectId: l.subjectId,
              weekday: l.weekday,
              dayPart: l.dayPart,
              periodIndex: l.periodIndex,
              weekPattern: l.weekPattern,
              teacher: l.teacher,
              room: l.room,
              note: l.note,
              effectiveFrom: start,
            ),
        ],
      ),
    );
    return true;
  }

  /// Đổi ngày bắt đầu của một đợt từ [from] sang [to]. Không đổi được đợt đầu
  /// tiên (không có ngày). Trả `false` nếu [to] đã là ngày bắt đầu của một đợt
  /// khác hoặc [from] không phải một đợt.
  Future<bool> moveEdition(DateKey from, DateKey to) async {
    final p = activeProfile;
    if (p == null) return false;
    if (!TimetableEditions.isStart(p, from)) return false;
    if (from == to) return true;
    if (TimetableEditions.isStart(p, to)) return false;
    await _editActive(
      (p) => p.copyWith(
        editions: [
          for (final d in TimetableEditions.starts(p))
            if (d == from) to else d,
        ]..sort((a, b) => a.compareTo(b)),
        lessons: [
          for (final l in p.lessons)
            if (l.effectiveFrom == from) l.copyWith(effectiveFrom: to) else l,
        ],
      ),
    );
    return true;
  }

  /// Xóa một đợt và các tiết của đợt đó. Không xóa được đợt đầu tiên. Các ngày
  /// thuộc đợt bị xóa dùng đợt đứng ngay trước nó. Chỗ gọi phải hỏi xác nhận
  /// trước (BRD quy tắc 7.11).
  Future<void> deleteEdition(DateKey start) async {
    final p = activeProfile;
    if (p == null || !TimetableEditions.isStart(p, start)) return;
    await _editActive(
      (p) => p.copyWith(
        editions: [
          for (final d in p.editions)
            if (d != start) d,
        ],
        lessons: [
          for (final l in p.lessons)
            if (l.effectiveFrom != start) l,
        ],
      ),
    );
  }

  /// Số tiết của một đợt, để báo trước khi xóa.
  int lessonsInEdition(DateKey? edition) {
    final p = activeProfile;
    if (p == null) return 0;
    return TimetableEditions.lessonsOf(p, edition).length;
  }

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
  Future<void> loadSample() async {
    final isFirst = _data.profiles.isEmpty;
    await _commit(SampleData.appData());
    // Dữ liệu mẫu thay hết hồ sơ cũ, nên ảnh của hồ sơ cũ cũng bị xóa.
    await _pruneAvatars();
    // Giống lúc tạo hồ sơ đầu tiên: hồ sơ mẫu bật sẵn nhắc nhở, nên hỏi quyền
    // thông báo ngay để người xem thử cũng thấy hộp xin quyền của iPhone.
    if (isFirst && (activeProfile?.settings.reminders.anyEnabled ?? false)) {
      await requestNotificationPermission();
    }
  }

  /// Thay toàn bộ dữ liệu bằng dữ liệu vừa nhập.
  ///
  /// Chỗ gọi phải cho người dùng xem trước và xác nhận
  /// (BRD quy tắc 7.6, 7.11).
  ///
  /// [avatars] là ảnh đại diện đọc từ file sao lưu (xem `extractAvatars`).
  /// Hồ sơ ghi là có ảnh mà file không kèm ảnh hợp lệ thì về hình mặc định.
  /// Ảnh của hồ sơ không còn trong dữ liệu mới bị xóa khỏi máy.
  ///
  /// [askPermission] tắt thì không hỏi quyền thông báo sau khi khôi phục. Mặc
  /// định bật. Test và công cụ chụp ảnh dựng dữ liệu mẫu bằng hàm này, không
  /// muốn hộp xin quyền xen vào.
  Future<void> restore(
    AppData incoming, {
    Map<String, Uint8List> avatars = const {},
    bool askPermission = true,
  }) async {
    final profiles = <StudentProfile>[];
    final restored = <String, Uint8List>{};
    for (final p in incoming.profiles) {
      final bytes = avatars[p.id];
      if (p.avatarShape == null) {
        profiles.add(p);
      } else if (bytes != null && await _avatarStorage.stage(p.id, bytes)) {
        // Ghi vào CHỖ TẠM, chưa đè lên ảnh đang dùng (F-14).
        restored[p.id] = bytes;
        profiles.add(p);
      } else {
        profiles.add(p.copyWith(clearAvatar: true));
      }
    }
    _avatars
      ..clear()
      ..addAll(restored);
    try {
      await _commit(incoming.copyWith(profiles: profiles));
    } catch (_) {
      // Lưu dữ liệu lỗi: bỏ ảnh tạm. Máy giữ nguyên dữ liệu cũ VÀ ảnh cũ, không
      // rơi vào trạng thái dữ liệu cũ mang ảnh mới.
      await _avatarStorage.discardStaged();
      rethrow;
    }
    // Dữ liệu đã lưu xong: lúc này mới đổi ảnh tạm thành ảnh thật.
    await _avatarStorage.promoteStaged();
    await _pruneAvatars();
    // File sao lưu có khung giờ hỏng đã bị bỏ lúc đọc: báo người dùng (F25-07).
    if (_hasDroppedBell(incoming)) _raise(AppNotice.bellDropped);
    // Máy mới hoặc cài lại app: dữ liệu khôi phục có nhắc đang bật nhưng iPhone
    // chưa từng được hỏi quyền, nên không thông báo nào tới. Hỏi ngay lúc này
    // (đúng ngữ cảnh: người dùng vừa chủ động khôi phục). iOS chỉ hiện hộp
    // thoại lần đầu, lần sau trả kết quả cũ. Không hỏi khi mọi nhắc đều tắt.
    if (askPermission &&
        _data.profiles.any((p) => p.settings.reminders.anyEnabled)) {
      await requestNotificationPermission();
    }
  }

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
  ///
  /// [includeAvatars] bật thì kèm ảnh đại diện (BR-21). Chỉ file sao lưu mới
  /// được kèm ảnh. Mã chia sẻ, file chia sẻ, PDF và ảnh xuất không đi qua hàm
  /// này nên không bao giờ có ảnh.
  String exportJson({bool includeAvatars = false}) {
    final json = AppStore.encode(_data);
    if (!includeAvatars) return json;
    return attachAvatars(json, {
      for (final p in _data.profiles)
        if (avatarBytes(p.id) != null) p.id: avatarBytes(p.id)!,
    });
  }

  /// Có hồ sơ nào đang dùng ảnh đại diện tự chọn không (để hiện công tắc
  /// "Kèm ảnh đại diện" ở màn Sao lưu).
  bool get hasAnyAvatar => _data.profiles.any((p) => avatarBytes(p.id) != null);

  /// Xóa sạch dữ liệu. Chỉ gọi sau khi người dùng xác nhận.
  Future<void> clearAll() async {
    await _store.clear();
    _data = const AppData();
    _avatars.clear();
    await _avatarStorage.keepOnly(const {});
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
  ///
  /// Xét theo lịch thật của ngày đó (đã áp dụng đợt thời khóa biểu, tuần A/B và
  /// các ngoại lệ), không chỉ theo thứ trong tuần:
  ///  - Đồ ghi đúng một ngày cụ thể (`date`) là người dùng tự chọn: luôn hiện.
  ///  - Đồ ghi một thứ (`weekday`): hiện vào thứ đó, trừ ngày nghỉ cả ngày. Nếu
  ///    đồ gắn môn và thời khóa biểu có môn đó vào thứ này (đồ do "gợi ý từ thời
  ///    khóa biểu" sinh ra) thì còn phải có tiết thật hôm đó: môn chỉ học tuần A
  ///    thì tuần B không hiện, tiết bị nghỉ thì không hiện. Đồ người dùng tự gắn
  ///    một môn với một thứ mà thời khóa biểu không có thì giữ nguyên ý họ.
  ///  - Đồ chỉ gắn môn: hiện khi môn đó có tiết hôm nay (tiết đổi sang môn khác
  ///    thì hiện đồ của môn mới).
  ///  - Đồ không gắn gì: là đồ dùng hằng ngày, chỉ hiện ngày có tiết học.
  List<SupplyItem> suppliesFor(DateKey day) {
    final p = activeProfile;
    if (p == null) return const [];
    final resolved = ScheduleEngine(p).resolve(day);
    final taught = <String>{
      for (final l in resolved.teachingLessons)
        if (l.subject != null) l.subject!.id,
    };
    final scheduled = TimetableEditions.lessonsOn(p, day);
    bool inTimetable(String subjectId, int weekday) => scheduled.any(
      (l) => l.subjectId == subjectId && l.weekday == weekday,
    );

    return p.supplies.where((s) {
      if (!s.neededOn(day)) return false;
      if (s.date != null) return true;
      final subjectId = s.subjectId;
      final hasSubject = subjectId != null && subjectId.isNotEmpty;
      final weekday = s.weekday;
      if (weekday != null) {
        if (resolved.dayOff) return false;
        if (hasSubject && inTimetable(subjectId, weekday)) {
          return taught.contains(subjectId);
        }
        return true;
      }
      if (hasSubject) return taught.contains(subjectId);
      return !resolved.isEmpty;
    }).toList();
  }
}
