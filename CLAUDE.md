# Ghi chú cho người (hoặc AI) làm tiếp iHuou

## Cách nói với chủ dự án

Chủ dự án không phải lập trình viên.

- Trả lời bằng tiếng Việt, câu ngắn, giải thích từ kỹ thuật nếu buộc phải dùng.
- Đổi giao diện thì kèm ảnh chụp. Không chụp được phải nói rõ.
- Việc bắt buộc làm trên Apple/Codemagic phải ghi từng bước bấm.
- Tự quyết các lựa chọn kỹ thuật an toàn, rồi nói rõ đã quyết gì và vì sao.
- Không nói OCR hoặc Smart Share website đã làm: hai phần đó vẫn để bản sau.
- Không nói app đã chạy trên iPhone thật. Máy làm bản này là Windows, chưa có
  Xcode.

## Mọi yêu cầu mới phải ghi vào BRD

Chủ dự án yêu cầu ngày 03/12/2026: **mọi yêu cầu mới** (tính năng, sửa giao diện,
sửa lỗi có đổi hành vi, quyết định sản phẩm) phải ghi vào `docs/BRD.md`, cùng
đợt với việc sửa code. Không để BRD chậm hơn code.

- Yêu cầu lớn: thêm một mục BR mới (theo mẫu BR-22 đến BR-25: mục tiêu, luồng,
  quy tắc, tiêu chí chấp nhận) và tăng số nhóm chức năng ở mục 5.
- Yêu cầu nhỏ: thêm gạch đầu dòng vào BR liên quan, hoặc quy tắc ở mục 7.
- Luôn thêm một dòng vào bảng "Lịch sử thay đổi" đầu BRD, ghi rõ mục nào đã sửa.
  Đổi số phiên bản ở bảng thuộc tính, ở ghi chú đầu file và ở dòng cuối file.
- Ghi đúng trạng thái: đã làm, chưa làm, hay chưa kiểm trên iPhone thật.
- `CHANGELOG.md` vẫn ghi như cũ; BRD ghi yêu cầu, CHANGELOG ghi việc đã làm.

## Chạy lệnh Flutter trên máy này

Flutter nằm tại `D:\WORK\AI\tools\flutter`, không nằm trong PATH. Mọi lệnh
Flutter/Dart phải có đoạn đầu sau:

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
```

Ba kiểm tra có thể chạy tại máy này:

```powershell
flutter analyze
flutter test
flutter build web --base-href /iHuou/
```

Không có Xcode, Android SDK hay Java. IPA phải build ở Codemagic. Android không
nằm trong phạm vi phát hành hiện tại.

## Luật dữ liệu không được phá

### Ngoại lệ không sửa lịch gốc

`ScheduleException` chỉ phủ lên kết quả khi hiển thị. Không được sửa
`StudentProfile.lessons` để biểu diễn nghỉ học, đổi tiết hay học bù. Bỏ ngoại lệ
phải trả lịch về nguyên trạng.

Thứ tự ưu tiên (ghi trong `lib/logic/day_schedule.dart`, từ mạnh tới yếu):

```
nghỉ cả ngày > nghỉ buổi > nghỉ tiết > đổi tiết > học bù
```

Các cặp đã có test trong `test/day_schedule_test.dart` (nhóm "thứ tự ưu tiên ngoại lệ"):
nghỉ cả ngày thắng nghỉ buổi, nghỉ tiết, đổi tiết và học bù; nghỉ buổi thắng đổi tiết và
học bù trong buổi đó; nghỉ tiết thắng đổi tiết. Hai cặp còn lại không "thắng" nhau mà cùng
tồn tại: nghỉ buổi và nghỉ tiết cộng lại, đổi tiết và học bù ở cùng một ô không loại nhau.
Đợt 01/12 có bổ sung test khóa đủ mọi cặp: nhóm "thứ tự ưu tiên ngoại lệ" trong
`test/day_schedule_test.dart` (4 cặp liền kề và 6 cặp cách xa, mỗi cặp thử cả hai thứ tự khai báo).
Đổi thứ tự này là đổi kết quả lịch của người dùng, phải sửa test cùng lúc.

### Dữ liệu sai không được biến thành dữ liệu khác

Nếu `weekday: 99`, không kẹp thành Chủ nhật. Bỏ bản ghi. Quy tắc này áp dụng cho
số tiết, ngày trong tuần, chỉ mục period và mọi dữ liệu định danh tương tự.

### Enum đã phát hành không được đổi tên

JSON lưu `enum.name`. Thêm giá trị mới ở cuối được. Đổi tên hoặc bỏ giá trị cũ
làm người dùng mất dữ liệu.

Chỉ có hai chỗ kẹp có chủ đích, đã cân nhắc và giữ lại:

- **Khối lớp** (`grade`) ngoài 1..12 kẹp về 1 hoặc 12. Bỏ hồ sơ vì một con số hỏng
  thì mất cả thời khóa biểu của học sinh, nặng hơn nhiều so với sai một khối lớp
  mà người dùng sửa được trong một chạm. Test: `test/store_test.dart`.
- **Số phút trong cài đặt nhắc nhở** (nhắc trước bao lâu) kẹp trong khoảng cho phép.

Mọi enum đã lưu (kiểu tuần, buổi, loại ngoại lệ, loại kiểm tra, trạng thái bài tập,
kiểu lặp) có khóa mà giá trị lạ thì **bỏ bản ghi**; thiếu hẳn khóa (dữ liệu cũ) thì dùng
mặc định.

### Chia sẻ không mang dữ liệu cá nhân

`ShareCodec` chỉ gửi môn, khung giờ và tiết học của đợt thời khóa biểu đang có
hiệu lực. Không thêm tên, lớp, trường, ghi chú, phòng học, bài tập, kiểm tra,
lịch riêng hay ảnh đại diện vào payload.

Ngoại lệ DUY NHẤT là tên giáo viên (BR-23): chỉ khi người gửi tự bật công tắc
"Kèm tên giáo viên" ở màn Chia sẻ, mặc định TẮT. Tắt thì mã không có tên giáo
viên nào. Bật thì mã thêm bảng `T=` và trường thứ 6 của mỗi tiết; app cũ nhận mã
này vẫn đọc được. Không thêm ngoại lệ thứ hai. Test khóa tập khóa của payload:
`test/share_codec_test.dart` và `test/share_teachers_test.dart`.

### Nội dung người dùng nhập không dịch

Chỉ dịch nhãn giao diện qua `.arb`. Không tự dịch tên môn, tên người, bài tập,
ghi chú, trường, lớp, nội dung ôn.

## Ảnh đại diện (BR-21)

Ảnh đại diện là dữ liệu cá nhân của học sinh. Các luật dưới đây không được phá:

- **Chỉ lưu trên máy.** Ảnh là một file trong thư mục dữ liệu riêng của app. Không
  tải lên đâu, không gửi mạng.
- **Không đưa vào `ShareCodec`, file chia sẻ, Smart Share sau này, PDF hay ảnh xuất.**
  Mã `IHUOU1:` và file chia sẻ luôn loại trừ ảnh. Không thêm tùy chọn "kèm ảnh" cho
  chia sẻ. Chỉ file sao lưu được kèm ảnh, theo công tắc "Kèm ảnh đại diện" (mặc định bật).
- **Không xin quyền Thư viện ảnh, không dùng Camera.** Không thêm khóa quyền Ảnh/Camera
  vào `Info.plist`. Khóa duy nhất còn lại là `NSPhotoLibraryAddUsageDescription`, chỉ cho
  nút "Lưu hình ảnh" khi xuất ảnh thời khóa biểu.
- **Không thêm gói `image_picker`, `photo_manager`, `file_picker`** (hoặc gói tương tự).
  Các gói này kéo theo mã Camera/Photos, làm Apple từ chối bản dựng (ITMS-90683). Dự án đã
  từng bị vì `file_picker`; đã thay bằng `file_selector` cho việc chọn file.
- **Chọn ảnh qua kênh native PHPicker** (chạy ngoài app, app chỉ nhận đúng một ảnh người
  dùng chạm chọn). Mã Swift nằm trong `ios/Runner/`; phần Dart gọi qua method channel.
- **Kết quả cắt lưu 384×384, PNG.** Khung vuông hoặc tròn do người dùng chọn.
- **Xóa hồ sơ phải xóa file ảnh.** "Xóa toàn bộ dữ liệu" cũng xóa mọi ảnh. Xóa ảnh phải
  hỏi xác nhận và đưa hồ sơ về ảnh mặc định (khuôn mặt linh vật theo theme).
- Mỗi hồ sơ có ảnh độc lập. Không bắt buộc có ảnh: app dùng đầy đủ khi không có ảnh.
- Mọi chuỗi mới của tính năng này phải có đủ tiếng Việt và tiếng Anh, nút có nhãn
  VoiceOver, vùng chạm ≥ 44pt.

Tên thật trong code (đã xác nhận 01/12): lưu file ở
`lib/services/avatar_store.dart` (`AvatarStorage`, `FileAvatarStorage`), sao lưu ở
`lib/services/avatar_backup.dart`, chọn ảnh ở `lib/services/photo_picker.dart` (`PhotoPicker`,
`SystemPhotoPicker`, kênh `ihuou/photo_picker`), phía iOS là `PhotoPickerChannel` trong
`ios/Runner/AppDelegate.swift` (viết trong chính file này để khỏi sửa `project.pbxproj` bằng tay).
Test: `test/avatar_test.dart`, `test/avatar_controller_test.dart`, `test/avatar_editor_test.dart`,
`test/avatar_crop_test.dart`. Mã Swift chưa được biên dịch lần nào: Codemagic `ios-check` là lần đầu.

## Giao diện và Flutter 3.50

- **Không import `package:flutter/material.dart`.** Flutter 3.50 đã khai tử
  import đó. Dùng `package:material_ui/material_ui.dart`.
- Dùng `RoundedSuperellipseBorder`, không dùng `ClipRRect` cho góc bo kiểu iOS.
- Nền đặc, không có kính mờ. Bản 1 đã bỏ hẳn `BackdropFilter`, nên không còn giới hạn
  1–2 `GlassSurface` mỗi màn hình và không còn cấm đặt trong item của `ListView`. Lớp
  `GlassSurface` (`lib/style/glass.dart`) giữ nguyên tên để khỏi sửa nhiều chỗ, nhưng chỉ
  vẽ nền đặc. Không thêm lại blur. Quy chuẩn hiện hành: `docs/ui-ux/UI_UX_GUIDELINES.md`.
  `docs/design/ios-liquid-glass.md` là tài liệu lưu trữ.
- Không đặt chiều cao cố định cho widget có chữ. Dynamic Type iOS có thể lên
  Body 53pt.
- Vùng chạm nhỏ nhất 44×44pt.
- Mọi chuỗi mới phải thêm đủ vào `lib/l10n/app_vi.arb` và `app_en.arb`, rồi chạy
  `flutter gen-l10n` và `flutter test test/l10n_test.dart`.
- Không dùng trực tiếp `AppLocalizations.localizationsDelegates`: file do
  `gen-l10n` sinh dùng kiểu localization của Flutter cũ. `lib/app.dart` đã ghép
  `AppLocalizations.delegate` với `GlobalMaterialLocalizations.delegates` của
  `material_ui`; giữ nguyên cách đó.

## Nhắc nhở và widget

- iPhone chỉ giữ tối đa 64 local notifications mỗi app. `ReminderPlanner` cố
  tình chỉ xếp 60, theo độ quan trọng: đổi lịch → kiểm tra → bài tập → ngày mai
  → từng tiết.
- Lời nhắc gửi cho **mọi hồ sơ** (`ReminderPlanner.planAll`), không chỉ hồ sơ đang
  mở. 60 chỗ dùng chung cả máy. Từ hai hồ sơ trở lên, tiêu đề thông báo mang tên
  hồ sơ. `NotificationService.reschedule` nhận danh sách hồ sơ; widget thì vẫn chỉ
  theo hồ sơ đang mở.
- `ios/Runner/AppDelegate.swift` đặt `UNUserNotificationCenter.current().delegate`.
  Thiếu dòng này thì iOS không hiện thông báo khi app đang mở. Đừng xóa.
- Nút "Gửi thông báo thử" (màn Nhắc nhở) đi cùng đường đặt giờ với lời nhắc thật
  (`_scheduleAt`). Khi nghi ngờ nhắc không chạy, bảo người dùng bấm nút này trên máy thật.
- Thông báo chỉ kiểm chứng được trên iPhone thật. Máy Windows chỉ test được phần
  tính kế hoạch và chữ trong thông báo, không test được việc iOS có hiện thông báo.
- Mọi thay đổi dữ liệu đi qua `AppController._commit`, nơi cập nhật cả local
  notifications và widget. Không tạo đường ghi dữ liệu khác mà quên gọi đồng
  bộ này.
- Widget chưa được gắn vào Xcode project. Dart/Swift đã có, nhưng owner phải
  làm theo `docs/IOS_WIDGET.md` trên Mac. Đừng sửa `project.pbxproj` bằng tay
  từ Windows.
- App Group phải đúng tuyệt đối: `group.com.phenv.ihuou`.

## Ảnh App Store

Ảnh đích đã có sẵn trong `docs/app-store/screenshots/`:

- iPhone 6.9": `1290x2796`
- iPhone 6.3": `1206x2622`
- iPad 13": `2064x2752`
- mỗi cỡ có `vi/1..7.png` và `en/1..7.png` (7 ảnh mỗi bộ, tổng 42 ảnh). Thứ tự: 1 Trang
  chủ, 2 Mỗi con một hồ sơ (cho phụ huynh), 3 Lịch ngày, 4 Lịch tuần, 5 Việc cần làm,
  6 Chia sẻ, 7 Chọn giao diện. Thứ tự do `SHOTS` trong `tool/make_store_shots.py` quyết định.

Làm lại ảnh sau khi giao diện đổi:

```powershell
# Ảnh thô ra NGOÀI repo. RAW_DIR tính từ thư mục tool/ (4 lần ../ là D:\WORK\AI).
$src = 'D:/WORK/AI/tools/tmp/avatar/src.png'
$raw = '../../../../tools/tmp/store-avatar-1210/raw'
flutter test tool/screenshots_test.dart --update-goldens --dart-define=AVATAR_SRC=$src --dart-define=RAW_DIR=$raw
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad --dart-define=AVATAR_SRC=$src --dart-define=RAW_DIR=$raw
$env:STORE_SHOTS_RAW = 'D:\WORK\AI\tools\tmp\store-avatar-1210\raw'   # cùng thư mục với $raw
python -X utf8 tool/check_shots.py
python -X utf8 tool/make_store_shots.py
```

Đổi tên thư mục `store-avatar-1210` thành tên mới mỗi lần chụp để không đè bộ cũ. Ảnh gộp
`tool/screenshots/sheet_*.png` chỉ để xem nhanh; `make_store_shots.py` giữ chúng dưới 2000 px.

**Sáu ảnh số 1** (mỗi cỡ máy, mỗi ngôn ngữ) có ảnh khuôn mặt thật của chủ dự án làm
avatar (chủ dự án đồng ý ngày 03/12, kể cả việc ảnh nằm trong repo công khai). Ảnh nguồn
nằm NGOÀI repo (`D:\WORK\AI\tools\tmp\avatar\src.png`), không chép vào repo. Hai lệnh
`flutter test` ở trên đã có biến `AVATAR_SRC` để giữ avatar. Bỏ biến này thì ảnh số 1
quay về hình linh vật mặc định. **Chỉ ảnh số 1 được có mặt thật**: công cụ chụp truyền
`realAvatar: false` cho mọi ảnh khác. Ảnh số 2 dùng một hồ sơ bịa (Hoàng Minh Khôi, lớp 4A)
chỉ có trong `tool/screenshots_test.dart`, không nằm trong `SampleData`. Ảnh thô chụp có mặt
(`tool/screenshots/raw/`, hoặc thư mục đặt bằng `RAW_DIR`) không được vào repo:
`tool/screenshots/raw/` đã bị `.gitignore`, đừng bỏ dòng đó. Lần chụp ngày 03/12 ghi ảnh
thô ra `D:\WORK\AI\tools\tmp\store-avatar\raw`, ngoài repo.

Không xóa ảnh trong `docs/app-store/screenshots/`: đó là file owner tải lên App
Store Connect. Ảnh gộp/check report chỉ để xem nhanh, đã bị `.gitignore` bỏ qua.

## Xem ảnh an toàn

Công cụ xem ảnh báo lỗi `IMAGE_DIMENSION_EXCEEDED` và làm hỏng cả cuộc trò chuyện nếu một
cạnh ảnh quá 3000 px (khi cuộc trò chuyện có nhiều ảnh). Lỗi này đã xảy ra nhiều lần, nên
áp dụng cho MỌI ảnh: ảnh store, ảnh thô, ảnh golden, ảnh gộp, ảnh PDF chuyển ra.

- **Không mở ảnh trực tiếp.** Thu nhỏ trước, rồi chỉ mở file mà script in ở dòng `MO FILE NAY`:

  ```powershell
  python -X utf8 tool/view_safe.py "docs/app-store/screenshots/1290x2796/vi/2.png"
  ```

  Script `tool/view_safe.py` thu nhỏ về tối đa 1600 px, ghi bản sao ra
  `D:\WORK\AI\tools\tmp\view-safe` (ngoài repo, đừng đổi sang thư mục trong repo) và không
  sửa ảnh gốc. Nhận nhiều ảnh hoặc mẫu `*`. Chạy từ thư mục gốc dự án.
- Muốn biết kích thước thì đo bằng Pillow (`Image.open(f).size`), đừng mở ảnh ra xem để đoán.
- Mỗi lần xem tối đa vài ảnh. Cần so sánh nhiều ảnh thì ghép thành một ảnh nhỏ hơn 1600 px.
- Gặp lỗi này thì không mở lại ảnh đó. Thu nhỏ rồi xem bản thu nhỏ.
- Cần thu nhỏ ảnh mà không có script (ví dụ chạy ở máy khác): mở ảnh bằng Pillow, `resize`
  giữ tỉ lệ cho cạnh dài ≤ 1600, lưu ra ngoài repo.

## Phát hành

Đọc `docs/APP_STORE.md` trước khi sửa Codemagic hoặc nộp store. Các điểm chốt:

- Bundle chính: `com.phenv.ihuou`.
- iOS 15.0+, hỗ trợ iPhone và iPad (`TARGETED_DEVICE_FAMILY = 1,2`).
- Education chính, Productivity phụ. Free, 4+.
- App Privacy: Data Not Collected.
- Không chọn Kids Category.
- Release thủ công sau khi Apple duyệt.
- Không tự gửi App Store Connect từ Codemagic; workflow release để hai submit
  flags là false.
