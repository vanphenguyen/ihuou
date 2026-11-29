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

Thứ tự ưu tiên đã test:

```
nghỉ cả ngày > nghỉ buổi > nghỉ tiết > đổi tiết > học bù
```

### Dữ liệu sai không được biến thành dữ liệu khác

Nếu `weekday: 99`, không kẹp thành Chủ nhật. Bỏ bản ghi. Quy tắc này áp dụng cho
số tiết, ngày trong tuần, chỉ mục period và mọi dữ liệu định danh tương tự.

### Enum đã phát hành không được đổi tên

JSON lưu `enum.name`. Thêm giá trị mới ở cuối được. Đổi tên hoặc bỏ giá trị cũ
làm người dùng mất dữ liệu.

### Chia sẻ không mang dữ liệu cá nhân

`ShareCodec` chỉ gửi môn, khung giờ và tiết học. Không thêm tên, lớp, trường,
ghi chú, giáo viên, bài tập, kiểm tra hay lịch riêng vào payload.

### Nội dung người dùng nhập không dịch

Chỉ dịch nhãn giao diện qua `.arb`. Không tự dịch tên môn, tên người, bài tập,
ghi chú, trường, lớp, nội dung ôn.

## Giao diện và Flutter 3.50

- **Không import `package:flutter/material.dart`.** Flutter 3.50 đã khai tử
  import đó. Dùng `package:material_ui/material_ui.dart`.
- Dùng `RoundedSuperellipseBorder`, không dùng `ClipRRect` cho góc bo kiểu iOS.
- Glass: tối đa 1–2 `GlassSurface` trên một màn hình; không đặt glass trong một
  item của `ListView`.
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
- mỗi cỡ có `vi/1..6.png` và `en/1..6.png`.

Làm lại ảnh sau khi giao diện đổi:

```powershell
flutter test tool/screenshots_test.dart --update-goldens
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
python tool/check_shots.py
python tool/make_store_shots.py
```

Không xóa ảnh trong `docs/app-store/screenshots/`: đó là file owner tải lên App
Store Connect. Ảnh gộp/check report chỉ để xem nhanh, đã bị `.gitignore` bỏ qua.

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
