# iHuou — hợp đồng API nội bộ

Tài liệu này cố định cách gọi phần lõi, để nhiều người (hoặc nhiều agent) viết
màn hình song song mà không phải đoán. **Phần lõi đã viết xong và đã
`flutter analyze` sạch. Không sửa file lõi.**

## Luật bắt buộc

1. **Flutter 3.50: dùng `import 'package:material_ui/material_ui.dart';`**
   `package:flutter/material.dart` đã deprecated. `flutter analyze` thoát mã 1
   kể cả khi chỉ có cảnh báo mức info, nên import sai là CI đỏ.
   Gói này đã export sẵn `package:flutter/widgets.dart`.
2. **Không viết chữ hiển thị trong code.** Mọi chuỗi lấy từ
   `AppLocalizations.of(context)`. Thiếu khóa thì thêm vào **cả hai** file
   `lib/l10n/app_vi.arb` và `lib/l10n/app_en.arb` rồi chạy `flutter gen-l10n`.
3. **Không đặt chiều cao cố định cho dòng/thẻ có chữ.** Ở cỡ chữ lớn nhất của
   iOS, chữ Body là 53pt (mặc định 17pt). Dùng `Column`/`Wrap`, để nội dung tự
   cao. Vùng bấm tối thiểu 44x44 (`Insets.minTouch`).
4. **Không có kính mờ.** Bản 1 đã bỏ hẳn hiệu ứng làm mờ (không còn
   `BackdropFilter`), nên không còn giới hạn số `GlassSurface` trên một màn hình.
   Lớp `GlassSurface` giữ tên cũ nhưng chỉ vẽ nền đặc có viền mảnh. Trong danh
   sách cuộn vẫn nên dùng `AppCard` (nhẹ hơn). Đừng thêm lại blur.
5. **Góc bo dùng squircle**: `RoundedSuperellipseBorder` /
   `ClipRSuperellipse`, không dùng `ClipRRect`. Bán kính lấy từ `Radii`.
6. **Màu lấy từ `context.glass`**, không viết mã màu trong màn hình.
7. **Xóa hoặc thay dữ liệu diện rộng phải hỏi xác nhận** bằng
   `confirmAction(...)`.
8. Mọi hàm sửa dữ liệu của controller là `Future<void>` — luôn `await`.

## Lõi: `AppController` (`lib/app_controller.dart`)

`ChangeNotifier`. Màn hình đọc qua `ListenableBuilder` hoặc nhận sẵn instance.

```dart
AppData        data;            bool isLoaded;  bool isReady;
List<StudentProfile> profiles;  StudentProfile? activeProfile;
AppSettings    settings;        ScheduleEngine? engine;
```

Hồ sơ: `addProfile(p, {makeActive})`, `updateActiveProfile({displayName, grade, className, schoolName})`,
`updateProfile(id, {required displayName, required grade, className, schoolName})`,
`switchProfile(id)`, `deleteProfile(id)`.

- `updateActiveProfile` chỉ sửa hồ sơ đang mở; tham số null nghĩa là giữ nguyên.
- `updateProfile` sửa một hồ sơ bất kỳ mà **không đổi hồ sơ đang mở**. `className` hoặc
  `schoolName` là null hay chuỗi rỗng thì **xóa** giá trị cũ. Đổi `grade` thì cấp học đổi theo.
- `addProfile` ở hồ sơ đầu tiên: nếu hồ sơ có loại nhắc nào đang bật thì tự gọi
  `requestNotificationPermission()` ngay sau khi lưu. Hồ sơ sau không hỏi lại.

Ảnh đại diện hồ sơ (BR-21). Ảnh KHÔNG nằm trong `StudentProfile`: hồ sơ chỉ ghi khung
(`avatarShape`: `circle` hoặc `square`, null là không có ảnh). Ảnh PNG 384×384 là file riêng
`avatars/<mã hồ sơ>.png` trong thư mục Application Support của app, do `AvatarStorage` giữ.

- `avatarBytes(profileId) -> Uint8List?`: ảnh đã cắt, null thì dùng hình linh vật mặc định.
- `avatarShapeOf(profileId) -> AvatarShape?`: khung của ảnh, null nếu không có ảnh.
- `setAvatar(profileId, png, shape) -> Future<bool>`: ghi file rồi lưu khung vào hồ sơ. Trả `false`
  nếu không ghi được (mã lạ, không phải PNG, quá 1 MB, hết chỗ). Khi đó ảnh cũ giữ nguyên.
- `removeAvatar(profileId)`: xóa file, hồ sơ về hình mặc định. Chỗ gọi phải hỏi xác nhận trước.
- `hasAnyAvatar`: có hồ sơ nào đang dùng ảnh tự chọn không (để hiện công tắc "Kèm ảnh đại diện").
- `exportJson({includeAvatars})`: chỉ file sao lưu mới kèm ảnh (khóa `avatars`: mã hồ sơ → PNG base64).
- `restore(data, {avatars})`: nạp ảnh từ file sao lưu. Ảnh nào sai (không phải PNG, quá lớn, mã
  hồ sơ lạ hoặc không an toàn làm tên file) bị bỏ riêng, hồ sơ vẫn khôi phục và dùng hình mặc định.
- `deleteProfile`, `clearAll`, `loadSample`, `restore` đều dọn file ảnh của hồ sơ không còn.
- `photoPicker`: bộ chọn ảnh (`PhotoPicker`). Bản thật gọi kênh native `ihuou/photo_picker`
  (PHPicker của iOS, không xin quyền Thư viện ảnh). Test dùng bộ chọn giả.

Phần giao diện: `AvatarEditor` (chọn/đổi/xóa, nằm trong biểu mẫu sửa hồ sơ), `AvatarCropScreen`
(cắt ảnh), `ProfileAvatar` (hiện ảnh hoặc linh vật). Vùng cắt tính ở `AvatarCrop`
(`lib/logic/avatar_crop.dart`), cắt và mã hóa PNG ở `renderAvatarPng` (`lib/logic/avatar_render.dart`).
Mã chia sẻ `IHUOU1`, PDF và ảnh xuất không bao giờ chứa ảnh đại diện.

Cài đặt chung: `setLanguage(String? code)` (null = theo máy), `markWelcomeSeen()`.

Cài đặt hồ sơ: `setTheme(id)`, `setFirstWeekday(int)`, `setShowEvening(bool)`,
`setReminders(ReminderSettings)`, `requestNotificationPermission() -> Future<bool?>`,
`setWeekCycle(WeekCycle)`,
`setPeriods(List<PeriodSlot>)`, `resetProfileSettings()`.

Môn học: `addSubject`, `updateSubject`, `deleteSubject(id)`,
`lessonsUsingSubject(id) -> int`.

Tiết học: `addLesson`, `updateLesson`, `deleteLesson(id)`,
`lessonAt({weekday, part, period, pattern, ignoreId}) -> Lesson?` (kiểm tra
trùng chỗ trước khi lưu), `copyDay({fromWeekday, toWeekday})`.

Ngoại lệ: `addException(ScheduleException)`, `updateException(ScheduleException)`,
`deleteException(id)`. `updateException` thay thế bản ghi cùng `id`, giữ nguyên mã.

Quyền thông báo: `requestNotificationPermission()` xin quyền với hệ điều hành, trả
`true` (cho phép), `false` (từ chối) hoặc `null` (chưa hỏi được, ví dụ trên web hoặc
trong test). Kết quả lần gần nhất đọc ở getter `notificationPermission` (`bool?`),
chỉ nhớ trong phiên, không lưu xuống máy. Nếu được cho phép thì tự xếp lại lời nhắc.
Gọi hàm này khi người dùng bật một loại nhắc hoặc vừa tạo hồ sơ đầu tiên, không gọi
lúc mở app.

Bài tập: `addHomework`, `updateHomework`, `toggleHomework(id)`, `deleteHomework(id)`.
Kiểm tra: `addExam`, `updateExam`, `deleteExam(id)`.
Lịch riêng: `addEvent`, `updateEvent`, `deleteEvent(id)`.
Sách vở: `addSupply`, `updateSupply`, `deleteSupply(id)`,
`toggleSupplyPacked(id, DateKey)`, `addSuggestedSupplies()`.
Năm học: `addYear`, `updateYear`, `setActiveYear(id)`, `deleteYear(id)`.

Dữ liệu: `loadSample()`, `restore(AppData)`,
`importIntoProfile(profileId, StudentProfile Function(StudentProfile))`,
`exportJson() -> String`, `clearAll()`.

Tổng hợp cho màn hình Hôm nay:
`pendingHomework({today, limit})`, `upcomingExams({today, limit})`,
`eventsOn(DateKey)`, `suppliesFor(DateKey)`.

## Lịch: `ScheduleEngine` (`lib/logic/day_schedule.dart`)

```dart
final engine = controller.engine;            // null khi chưa có hồ sơ
ResolvedDay day   = engine.resolve(DateKey.today());
List<ResolvedDay> week = engine.resolveWeek(anyDayInWeek);
ResolvedDay? next = engine.nextSchoolDay(from, maxDays: 14);
WeekPattern pat   = engine.patternOn(day);
```

`ResolvedDay`: `date`, `weekPattern`, `lessons`, `dayOff`, `dayOffNote`,
`teachingLessons`, `isEmpty`, `firstLesson`, `hasChanges`.

`ResolvedLesson`: `periodIndex`, `dayPart`, `status`, `slot`, `subject`,
`originalSubject`, `lessonId`, `teacher`, `room`, `note`, `isCancelled`, `start`.

`LessonStatus`: `normal` | `cancelled` | `changed` | `makeup`. Giao diện **phải**
cho thấy khác biệt bằng chữ, không chỉ bằng màu: dùng `StatusPill` với
`l10n.lessonStatusCancelled` / `lessonStatusChanged` / `lessonStatusMakeup`.

**Không tự tính lịch trong màn hình.** Luôn đi qua `ScheduleEngine`.

## Kiểu dữ liệu ngày giờ

`DateKey(year, month, day)` — ngày không có giờ.
`DateKey.today()`, `DateKey.fromDateTime`, `DateKey.tryParse('YYYY-MM-DD')`,
`.iso`, `.toDateTime()`, `.weekday` (1=T2…7=CN), `.addDays(n)`,
`.daysSince(other)`, `.startOfWeek(firstWeekday:)`, `.isBefore/.isAfter`,
`.isWithin(from, to)`.

`MinuteOfDay(minutes)` — số phút từ 00:00. `MinuteOfDay.of(h, m)`, `.hour`,
`.minute`, `.addMinutes(n)`.

## Chữ và định dạng

```dart
final l10n = AppLocalizations.of(context);
final fmt  = Fmt.of(context);            // lib/l10n/labels.dart
```

`Labels` (extension trên `AppLocalizations`): `level()`, `dayPart()`,
`weekday(int)`, `weekdayShort(int)`, `examKind()`, `exceptionKind()`,
`weekCycleMode()`, `weekPattern()`, `recurrence()`, `themeName(id)`,
`themeGroup()`, `suggestedSubject(key)`, `importMode()`.

`Fmt`: `dayMonth`, `fullDate`, `weekdayAndDate`, `time(MinuteOfDay)`,
`timeRange(from, to)`, `monthYear`.

Tên môn **do người dùng nhập** (`Subject.name`) không bao giờ dịch — chỉ
`suggestedSubject(key)` của danh mục gợi ý mới dịch.

## Giao diện dùng chung

`lib/style/tokens.dart`: `context.glass` → `GlassTokens` (`accent`, `onAccent`,
`background`, `card`, `label`, `secondaryLabel`, `tertiaryLabel`, `separator`,
`isDark`…). Hằng số: `Radii.{chip,control,dialog,card,panel,sheet}`,
`Insets.{xs,sm,md,screen,lg,xl,minTouch}`, `AppleColors.*`. Hằng số
`Blur.{thin,regular,thick}` vẫn nằm trong `tokens.dart` nhưng **không còn chỗ nào dùng**
(đã bỏ kính mờ); đừng dùng lại.

`lib/style/glass.dart`: `GlassSurface`, `AppCard`, `GlassBackdrop`.

`lib/widgets/common.dart`: `SectionHeader(title, {subtitle, trailing})`,
`EmptyState({title, hint, icon, action})`, `ColorDot(color)`,
`StatusPill(label, {color, icon})`, `AppRow({title, subtitle, leading, trailing, onTap})`,
`RowGroup({children})`, `AppField({controller, label, hint, help, maxLines})`,
`confirmAction(context, {title, message, confirmLabel, cancelLabel, destructive})`,
`showFormSheet<T>(context, {title, builder})`.

## Kiểu chữ

Lấy từ `Theme.of(context).textTheme`, đã khớp thang Dynamic Type của iOS:
`displayLarge` 34/41 · `headlineLarge` 28/34 · `headlineMedium` 22/28 ·
`headlineSmall` 20/25 · `titleLarge` 17/22 · `titleSmall` 15/20 ·
`bodyLarge` 17/22 · `bodyMedium` 16/21 · `bodySmall` 13/18 ·
`labelMedium` 12/16 · `labelSmall` 11/13.

## iPad

Màn hình rộng hơn 700pt thì giới hạn bề ngang nội dung khoảng 700 và căn giữa,
đừng để chữ kéo dài hết màn hình. Lịch tuần dùng được cả màn hình ngang.

## Kiểm tra trước khi xong

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
cd D:\WORK\AI\PROJECT\appstore\ihuou
flutter analyze
flutter test
```

Cả hai phải sạch. `flutter analyze` thoát mã 1 ngay cả với cảnh báo info.
