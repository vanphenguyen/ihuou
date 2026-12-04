# iHuou — Thời khóa biểu và kế hoạch học tập

Ứng dụng iPhone/iPad giúp học sinh xem thời khóa biểu, theo dõi bài tập, lịch
kiểm tra và đồ dùng cần mang. Dữ liệu nằm **hoàn toàn trên máy**: không tài
khoản, không máy chủ, không thu thập gì.

Tiếng Việt và tiếng Anh, chọn được trong app.

## Bản 1.0.0 có gì

- 4 thẻ: Trang chủ, Lịch học, Việc cần làm, Khác. iPad có thanh bên.
- Thời khóa biểu theo ngày và tuần, nghỉ học, đổi tiết, học bù, tuần A/B, năm học và học kỳ.
- Bài tập, kiểm tra, lịch cá nhân, danh sách đồ dùng, nhắc nhở (thông báo tạo ngay trên máy).
- Nhiều hồ sơ học sinh. Mỗi hồ sơ có thể có **ảnh đại diện** riêng (không bắt buộc): chọn bằng bộ chọn
  ảnh của iOS, cắt vuông hoặc tròn, lưu 384×384 PNG trên máy. Không xin quyền Thư viện ảnh.
- 3 giao diện, mỗi giao diện có bản sáng và tối: Khu rừng nhỏ (mặc định), Vườn hoa xinh, Nhà thám hiểm.
  Nền đặc.
- Chia sẻ bằng chuỗi mã `IHUOU1:` hoặc file. Xuất PDF và ảnh. Sao lưu và khôi phục ra file.
- Chia sẻ, PDF và ảnh xuất **không** mang ảnh đại diện. File sao lưu mang ảnh nếu bật công tắc.

**Bản 1 không có:** widget, mã QR (đang tắt), nhập lịch từ ảnh (OCR), website Smart Share, kính mờ.

### Đợt 02/12/2026 (BRD 1.3)

Làm theo thời khóa biểu thật của lớp 10I và khảo sát nhỏ về giờ học. Code đã làm xong và có test; giao diện chưa chạy trên iPhone hay iPad thật.

- **Dữ liệu mẫu** theo thời khóa biểu thật (có tên giáo viên viết tắt đúng như ảnh, chủ dự án đã đồng ý).
- **Đợt thời khóa biểu "áp dụng từ ngày"** (BR-22): Khác > Học tập > "Đợt thời khóa biểu".
- **Giáo viên theo tiết** (BR-23): gợi ý khi nhập, hiện ở ô lưới tuần. Công tắc "Kèm tên giáo viên" khi chia sẻ, mặc định tắt.
- **Mẫu giờ học** (BR-24): năm mẫu ở màn "Khung giờ các tiết". Các con số mẫu lấy từ khảo sát nhỏ, không phải quy định.
- Đối chiếu app với thực tế, và trả lời "ra chơi 20 phút là văn hóa ở đâu": [docs/TKB_THUC_TE_DANH_GIA.md](docs/TKB_THUC_TE_DANH_GIA.md).

---

## Ảnh giới thiệu

Ảnh đã đóng khung, đúng kích thước App Store Connect yêu cầu:

| Máy | Kích thước | Tiếng Việt | English |
| --- | --- | --- | --- |
| iPhone 6.9" | 1290×2796 | [docs/app-store/screenshots/1290x2796/vi/](docs/app-store/screenshots/1290x2796/vi/) | [.../en/](docs/app-store/screenshots/1290x2796/en/) |
| iPhone 6.3" | 1206×2622 | [.../vi/](docs/app-store/screenshots/1206x2622/vi/) | [.../en/](docs/app-store/screenshots/1206x2622/en/) |
| iPad 13" | 2064×2752 | [.../vi/](docs/app-store/screenshots/2064x2752/vi/) | [.../en/](docs/app-store/screenshots/2064x2752/en/) |

Sáu ảnh mỗi bộ: Trang chủ, Lịch học theo ngày, Lịch tuần, Việc cần làm, Chia sẻ
thời khóa biểu, Chọn giao diện. Tổng 36 ảnh (3 cỡ × 2 ngôn ngữ × 6).

Làm lại ảnh khi giao diện đổi:

```powershell
# 1. Chụp ảnh thô (chạy cả hai lệnh)
flutter test tool/screenshots_test.dart --update-goldens
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad

# 2. Tự kiểm tra ảnh không bị trắng, không bị tràn khung
python tool/check_shots.py

# 3. Đóng khung máy, thêm tiêu đề
python tool/make_store_shots.py
```

Ảnh dùng hồ sơ mẫu **Hoàng Thu Hương, lớp 10I, THPT Triệu Quang Phục** (BRD mục
2.3). Đây là dữ liệu giả lập cho ảnh minh họa, không phải người thật.

---

## Chạy trên máy này

Flutter **không cài vào hệ thống**, nằm ở `D:\WORK\AI\tools\flutter`. Máy cũng
không cho ghi vào thư mục AppData mặc định. Vì vậy **mọi lệnh flutter/dart phải
đặt lại biến môi trường trước**:

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
```

Không làm thế thì lệnh báo "Access is denied" hoặc "Flutter failed to write to
a file".

Máy **không có Xcode, không có Android SDK, không có Java**, nên **không build
được bản iPhone hay APK tại máy**. Kiểm tra tại máy chỉ gồm ba lệnh:

```powershell
flutter analyze      # phải sạch, không còn dòng nào
flutter test         # 601 test (03/12)
flutter build web    # chạy được là bố cục không vỡ
```

Bản iPhone lấy từ Codemagic (xem [docs/APP_STORE.md](docs/APP_STORE.md)).

Mạng hay đứt lúc tải gói. `flutter pub get` báo "Connection closed while
receiving data" thì chạy lại vài lần.

---

## Cấu trúc code

```
lib/
  models/      Dữ liệu: hồ sơ, môn, tiết, bài tập, kiểm tra, cài đặt
  logic/       Tính toán thuần, không dính giao diện:
                 day_schedule.dart   lịch một ngày, xử lý ngoại lệ
                 share_codec.dart    mã chia sẻ thời khóa biểu
                 reminder_plan.dart  xếp giờ lời nhắc
  services/    Nói chuyện với hệ thống: lưu dữ liệu, thông báo, file
  screens/     24 file .dart (màn hình, khung điều hướng, bảng nhập)
  style/       Màu, theme, linh vật (lớp GlassSurface giữ tên cũ, nền đặc)
  widgets/     Mảnh dùng lại: dòng, thẻ, nhãn trạng thái
  l10n/        Hai file dịch .arb (tiếng Việt là bản gốc)
```

**Phần logic tách khỏi giao diện là có chủ ý**: nhờ vậy luật tính lịch, mã chia
sẻ và cách xếp lời nhắc đều test được đầy đủ mà không cần mở màn hình nào.

---

## Những luật không được phá

### Ngoại lệ không bao giờ sửa thời khóa biểu gốc

Đánh dấu nghỉ một ngày, đổi tiết, hay học bù đều lưu thành một `ScheduleException`
**riêng**, không sửa danh sách tiết hằng tuần (BRD quy tắc 7.4). Bỏ ngoại lệ đi
là lịch trở lại như cũ. Có test cho đúng điều này trong
[test/day_schedule_test.dart](test/day_schedule_test.dart).

### Dữ liệu hỏng không được làm app văng

Mọi chỗ đọc JSON đều bắt lỗi và bỏ qua bản ghi hỏng, giữ phần còn lại (BRD 8.3).

**Không "kẹp" giá trị sai về khoảng hợp lệ.** Một tiết lưu `weekday: 99` mà kẹp
thành `7` thì tiết học nhảy sang Chủ nhật, tức là tự bịa dữ liệu. Sai khoảng thì
**bỏ bản ghi đó**.

### Tên ở `enum` đã phát hành thì không đổi

Dữ liệu lưu theo **tên** (`'midterm'`), không theo số thứ tự. Nên thêm loại mới
thì thêm thoải mái, nhưng **đổi tên một giá trị đã phát hành là làm mất dữ liệu
của người đang dùng**.

### Chia sẻ thời khóa biểu không mang thông tin cá nhân

`ShareCodec` chỉ gói **môn học, khung giờ và các tiết**. Tên học sinh, tên lớp,
tên trường, ghi chú riêng, phòng học, ảnh đại diện đều không đi theo (BRD 7.7, 7.8). Có
test đọc ngược chuỗi đã mã hóa để chắc chắn không lọt.

**Ngoại lệ duy nhất (từ BRD 1.3): tên giáo viên.** Chỉ đi theo khi người gửi tự bật công tắc
"Kèm tên giáo viên" ở màn Chia sẻ, mặc định tắt (BR-23). Tắt thì mã như cũ.

### Nội dung người dùng nhập không bao giờ bị dịch

Đổi app sang tiếng Anh thì nhãn giao diện đổi, còn tên môn "Ngữ văn", tên bài
tập "Soạn bài Thu hứng" vẫn nguyên văn (BRD 8.6).

### Chỉ dùng `package:material_ui/material_ui.dart`

Flutter 3.50 đã khai tử `package:flutter/material.dart`. Import file cũ sẽ làm
`flutter analyze` báo "deprecated", mà lệnh này coi cả mức thông tin là lỗi.

Một cái bẫy đã gặp: **không dùng `AppLocalizations.localizationsDelegates`** do
`flutter gen-l10n` sinh ra. Nó lấy bộ dịch từ gói `flutter_localizations`, còn
widget của app lấy từ `material_ui` — hai kiểu trùng tên nhưng khác nhau, nên
mọi màn hình có `AppBar` sẽ văng với lỗi "No MaterialLocalizations found". Cách
đúng ghi trong [lib/app.dart](lib/app.dart).

### iPhone chỉ giữ 64 thông báo mỗi app

Quá số đó iOS **bỏ bớt mà không báo**. `ReminderPlanner` giữ tối đa 60 và tự
chọn cái quan trọng trước: lịch thay đổi → kiểm tra → bài tập → lịch ngày mai →
từng tiết học.

---

## Chưa làm, và biết là chưa làm

- **Chưa chạy thử trên iPhone thật.** Máy làm bản này là Windows, không có
  Xcode. Mọi thứ đã qua `flutter analyze`, 364 test (01/12)
  và `flutter build web`, nhưng cảm giác khi chạm, độ mượt khi cuộn,
  bộ chọn ảnh của iOS và việc cắt ảnh đại diện trên máy thật thì chưa ai thấy.
- **Widget: không có ở bản 1.** Code Dart và Swift để dành cho bản sau, chưa gắn
  vào Xcode và gói `home_widget` đã gỡ khỏi `pubspec.yaml`. Muốn làm lại, đọc
  [docs/IOS_WIDGET.md](docs/IOS_WIDGET.md).
- **Mã QR: đang tắt** ở mọi nơi vì app chưa có máy quét. Chia sẻ bằng chuỗi mã
  `IHUOU1:` và file.
- **Chụp ảnh thời khóa biểu để app tự đọc (OCR, BR-09): chưa làm.** Để bản sau.
- **Trang web xem trước khi chia sẻ (Smart Share, BR-10): chưa làm.**
- **Chưa kiểm tra tên "iHuou" có bị trùng trên App Store hay chưa.**
- **Chưa khảo sát đối thủ trên store.**

---

## Tài liệu

| File | Nội dung |
| --- | --- |
| [docs/BRD.md](docs/BRD.md) | Bản yêu cầu nghiệp vụ (bản 1.3), 24 nhóm chức năng, gồm BR-21 ảnh đại diện, BR-22 đợt thời khóa biểu, BR-23 giáo viên theo tiết, BR-24 mẫu giờ học, Phụ lục A dữ liệu mẫu |
| [docs/TKB_THUC_TE_DANH_GIA.md](docs/TKB_THUC_TE_DANH_GIA.md) | Thời khóa biểu thật lớp 10I, đối chiếu app với thực tế, khảo sát giờ học, điều chưa kiểm chứng |
| [docs/APP_STORE.md](docs/APP_STORE.md) | Từng bước phát hành, rủi ro bị từ chối |
| [docs/app-store/listing.md](docs/app-store/listing.md) | Tên, mô tả, từ khóa |
| [docs/app-store/review-fields.md](docs/app-store/review-fields.md) | Điền gì vào từng ô của App Store Connect |
| [docs/IOS_WIDGET.md](docs/IOS_WIDGET.md) | Thêm widget trong Xcode (để bản sau) |
| [docs/dev/API.md](docs/dev/API.md) | Giao diện lập trình bên trong |
| [docs/ui-ux/UI_UX_GUIDELINES.md](docs/ui-ux/UI_UX_GUIDELINES.md) | Quy chuẩn giao diện hiện hành (nền đặc) |
| [docs/design/ios-liquid-glass.md](docs/design/ios-liquid-glass.md) | Tài liệu lưu trữ: thiết kế kính mờ đã bỏ ở bản 1 |
| [VIEC_CON_DO.md](VIEC_CON_DO.md) | Việc đã làm và việc còn dở |
| [CHANGELOG.md](CHANGELOG.md) | Lịch sử thay đổi |
