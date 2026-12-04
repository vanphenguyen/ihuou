# iHuou: việc đã làm và việc còn dở

Cập nhật: 01/12/2026 (bảng kiểm ở mục 2 là của 30/11, 23:08; đợt 01/12 xem mục 9). Đọc file này đầu tiên khi mở workspace `D:\WORK\AI\PROJECT\appstore\ihuou`.
Quy tắc làm việc của dự án nằm trong `CLAUDE.md` (cùng thư mục).

## 1. Thư mục này là gì

- Đây là bản đầy đủ của app iHuou, đúng cấu trúc repo GitHub `vanphenguyen/ihuou`.
- Được chép từ bản làm việc cũ `D:\WORK\AI\rot-day\ihuou-repo-fix` (bản cũ vẫn còn, không xóa).
- Không chép: `build/`, `.dart_tool/`, ảnh duyệt tạm (`tool/redesign_out/`, `tool/mockup/out/`,
  `tool/screenshots/raw/`). Các thư mục này tự sinh lại khi chạy lệnh.
- Thư mục này **chưa phải kho git**. Theo đối chiếu ngày 01/12, repo GitHub hiện ở commit `b0b85fe`
  (không còn `0754eb1`), vẫn khác bản local: **25 file khác nhau** và **thiếu 36 ảnh store**.
  Muốn GitHub có bản mới thì phải đẩy lên (mục 4). Sau đợt 01/12 số file khác còn nhiều hơn (thêm
  ảnh đại diện, sửa lỗi, tài liệu), nên khi đẩy hãy đẩy cả thư mục, đừng chọn từng file.

## 2. Trạng thái lúc bàn giao

Kiểm tra trên chính thư mục này, lúc 30/11, 23:08 (chạy hết khoảng 90 giây):

| Kiểm tra | Kết quả |
|---|---|
| `flutter analyze` (toàn repo) | Sạch, không lỗi |
| `flutter test` | 364/364 qua (01/12; trước đợt này là 231) |
| `flutter build web --release --no-web-resources-cdn` | Build được |
| Ảnh App Store | 36 ảnh mới (3 cỡ × vi/en × 6). `check_shots.py` kiểm **24 ảnh thô** (`tool/screenshots/raw`) trước khi ghép khung, 0 lỗi. 36 ảnh thành phẩm do `make_store_shots.py` ghép ra, script đó không kiểm lại |
| iPhone thật, Xcode, IPA | **Chưa thử** (máy Windows, không có Xcode) |

Lệnh Flutter trên máy này luôn phải đặt biến môi trường trước (xem `CLAUDE.md`):

```powershell
$t='D:\WORK\AI\tools'
$env:TEMP="$t\tmp"; $env:TMP="$t\tmp"
$env:APPDATA="$t\appdata"; $env:LOCALAPPDATA="$t\localappdata"
$env:PUB_CACHE="$t\pub-cache"
$env:Path="$t\flutter\bin;$env:Path"
flutter pub get
flutter analyze
flutter test
```

## 3. Đã làm trong đợt này

### Lỗi Apple ITMS-90683 (quyền Ảnh, Camera)
- Nguyên nhân: gói `file_picker` có sẵn mã chọn ảnh. Đã thay bằng `file_selector`.
- `Info.plist` chỉ còn một khóa quyền: `NSPhotoLibraryAddUsageDescription` (chỉ để nút
  "Lưu hình ảnh" của bảng chia sẻ iPhone không làm app văng khi xuất ảnh thời khóa biểu).
- Tên dưới biểu tượng app đã sửa từ "Ihuou" thành "iHuou".

### Giao diện mới (theo 4 ảnh mẫu đã duyệt)
- Bỏ hẳn kính mờ, nền đặc. Chữ thường 17pt, chữ phụ tối thiểu 13pt.
- 4 tab: Trang chủ / Lịch học / Việc cần làm / Khác. iPad có thanh bên và chia 2 cột khi xoay ngang.
- 3 theme, mỗi theme có bản sáng và tối theo cài đặt iPhone:
  Khu rừng nhỏ (Little Forest, mặc định), Vườn hoa xinh (Sweet Bloom), Nhà thám hiểm (Brave Explorer).
- Ảnh linh vật hươu có sẵn trong app (`assets/mascot/bloom`, `assets/mascot/explorer`),
  không cần quyền gì. Độ tương phản mọi cặp màu đã đo đạt chuẩn (`tool/mockup/palette_check.py`).
- Ngày tiếng Việt ghi kiểu "Thứ Hai, 23/11". Giờ ghi "7:00" ở cả app và thông báo.

### Lỗi đã sửa (3 vòng kiểm tra độc lập)
- Mọi bảng nhập có nút Hủy ở trên cùng; chạm ra ngoài không làm mất chữ đang gõ.
- Báo lỗi chữ đỏ ngay dưới ô bị sai, báo hết các ô thiếu cùng lúc, lỗi tự mất khi sửa.
- Mã QR tạm ẩn ở mọi nơi (app chưa có máy quét). Chia sẻ bằng chuỗi mã hoặc file.
- Bỏ chữ hướng dẫn widget và dòng "Chưa có trong bản này" (dễ bị Apple từ chối).
- Xin quyền thông báo đúng lúc: khi bật một loại nhắc, hoặc khi vừa tạo xong hồ sơ.
  Nút "Mở Cài đặt" mở được trang Cài đặt của iHuou. Lúc mở app không hỏi gì.
- Xóa môn thì xóa luôn tiết của môn đó (hết "tiết ma"). Tắt tuần A/B thì tiết A/B cũ hiện ra để xóa được.
- Chép lịch từ ngày trống bị chặn (không còn xóa sạch ngày đích).
- Kiểm tra chồng giờ tiết, học bù vào tiết đã có môn, học kỳ ngoài năm học, ngày giao sau hạn nộp,
  trùng tên môn, nghỉ tiết vốn không có môn.
- Sửa hồ sơ khác không tự đổi hồ sơ đang mở; xóa được tên trường, tên lớp.
- Sửa được "Thay đổi lịch" đã tạo. Báo "đã xong" chỉ khi bảng chia sẻ thật sự thành công.
- Lịch tuần trên iPad đủ cột, không cuộn ngang. Vùng bấm tối thiểu 44pt.
- Chữ tiếng Việt soát lại: "Kiểm tra 15 phút / 1 tiết / giữa kỳ / cuối kỳ", "Sao chép", v.v.

### Tài liệu App Store
- `docs/app-store/listing.md`: tên, mô tả vi/en, từ khóa, ghi chú cho người duyệt (App Review Notes)
  đã viết lại theo app hiện tại. Không còn QR, widget, "8 theme".
- `docs/APP_STORE.md`: các bước Codemagic và App Store Connect, mục "Quyền iPhone mà app xin".

## 4. Việc chủ dự án cần làm (theo thứ tự)

1. **Đẩy bản mới lên GitHub** `vanphenguyen/ihuou`. Cách dễ nhất trên GitHub web: xóa repo cũ
   hoặc tạo nhánh mới, rồi upload toàn bộ thư mục này. Hoặc nhờ AI chạy `git init` và đẩy lên
   (cần token GitHub của bạn).
2. **Codemagic** chạy workflow `ios-release` → bản build lên TestFlight.
3. **Thử trên iPhone thật bằng TestFlight**, làm đủ các bước trong `docs/APP_STORE.md` mục 8.
   Đặc biệt thử: tạo hồ sơ đầu tiên (iPhone phải hiện hộp xin quyền thông báo ngay sau đó),
   đặt ảnh đại diện (bộ chọn ảnh của hệ thống, app không hỏi quyền Thư viện ảnh),
   Xuất ảnh → "Lưu hình ảnh", chia sẻ chuỗi mã sang máy khác rồi Nhận,
   đổi 3 theme sáng/tối, iPad xoay ngang.
4. **App Store Connect**: tải 36 ảnh trong `docs/app-store/screenshots/<cỡ>/<vi|en>/1..6.png`,
   dán chữ trong `docs/app-store/listing.md`, App Privacy chọn "Data Not Collected", gửi duyệt.
5. **Bộ linh vật thứ 3 cho Khu rừng nhỏ** (hiện đang mượn bộ Nhà thám hiểm). Yêu cầu gửi AI vẽ:
   cùng chú hươu, quàng khăn xanh lá nhạt, lá non trên gạc, ba lô kem; 7 tư thế
   (1 cầm sách, 2 vẫy tay, 3 nhảy vui, 4 ngồi đọc, 5 chỉ mặt, 6 nháy mắt, 7 đeo ba lô đi),
   mỗi ảnh PNG nền trong suốt 1024×1024, không chữ.
6. **Vẽ lại 2 bộ hiện có ở 1024×1024** (đo ngày 01/12: 14 ảnh, rộng 302-424 và cao 388-624 điểm ảnh, không ảnh nào đạt 1024; ảnh to sẽ hơi mờ),
   và đổi đồng phục thủy thủ của bộ Sweet Bloom thành áo sơ mi trắng, váy xanh than.
7. ~~App icon~~ **Xong 30/11.** Làm từ khuôn mặt hươu (tư thế 5, bộ Nhà thám hiểm), nền xanh lá
   Little Forest. Xem `assets/icon/icon.png`. Icon cũ sao lưu ở `D:\WORK\AI\tools\tmp\icon-backup\`.
   Khi có ảnh khuôn mặt 1024 đẹp hơn: đổi `SOURCE` trong `tool/make_app_icon.py`, chạy
   `python tool/make_app_icon.py` rồi `dart run flutter_launcher_icons`.

## 5. Việc AI còn phải làm (khi bạn mở lại workspace này)

| Việc | Chi tiết | File liên quan |
|---|---|---|
| Gắn bộ linh vật Khu rừng nhỏ | Chép 7 ảnh vào `assets/mascot/forest/`, thêm dòng vào `pubspec.yaml`, đổi `forestArtReady = true` | `lib/style/mascot.dart` |
| ~~Làm app icon mới~~ | **Xong 30/11.** 1024×1024 RGB không trong suốt, đã sinh đủ icon iOS/Android/web. Ảnh nguồn chỉ ~420px nên phóng lên hơi mềm; nên làm lại khi có ảnh mặt 1024 | `tool/make_app_icon.py`, `assets/icon/` |
| Thay ảnh linh vật 1024 | Thay ảnh trong `assets/mascot/*/1..7.png`, chụp lại ảnh store | `tool/screenshots_test.dart` |
| Chụp lại ảnh App Store | Sau mỗi lần đổi giao diện hoặc linh vật | lệnh ở mục 6 |
| ~~Số tuần học~~ | **Xong 30/11.** Đếm từ tuần khai giảng của năm học đang dùng; chưa có năm học thì vẫn dùng số tuần quốc tế. Ảnh store đã chụp lại | `SchoolYear.weekNumberOn`, `timetable_screen.dart` |
| ~~Dọn khóa dịch thừa~~ | **Xong 30/11.** Xóa 49 khóa thật sự không dùng (482 → 433). Bản sao lưu: `D:\WORK\AI\tools\tmp\arb-backup\` | `lib/l10n/*.arb` |
| `PrivacyInfo.xcprivacy` | **Đã giảm rủi ro 30/11:** gỡ gói `home_widget` (gói duy nhất dùng UserDefaults mà không có file này). Các gói còn lại dùng API cần khai báo đều tự mang file (đã kiểm từng gói). Chỉ thêm file riêng nếu Apple vẫn gửi email ITMS-91053 | `pubspec.yaml`, `lib/services/widget_bridge.dart` |
| Bật lại mã QR | Chỉ khi thêm gói quét QR (cần quyền Camera, khai báo đúng mục đích) | `share_screen.dart`, `export_screen.dart` |
| Widget màn hình chính | Để bản 1.1. Cần Mac để thêm target Xcode, **và thêm lại gói `home_widget`** (đã gỡ ở bản 1; phần tính dữ liệu trong `widget_bridge.dart` vẫn giữ) | `docs/IOS_WIDGET.md` |

## 6. Chụp lại ảnh App Store

```powershell
flutter test tool/screenshots_test.dart --update-goldens
flutter test tool/screenshots_test.dart --update-goldens --dart-define=DEVICE=ipad
$env:PYTHONIOENCODING='utf-8'
python tool/check_shots.py
python tool/make_store_shots.py
```

Ảnh ra ở `docs/app-store/screenshots/`. Ảnh gộp xem nhanh: `tool/screenshots/sheet_<cỡ>.png`.
Ngày giờ trong ảnh cố định (thứ Hai 23/11/2026, 9:50) nhờ gói `clock`.

## 7. Rủi ro Apple từ chối còn lại

| Rủi ro | Mức | Cách giảm |
|---|---|---|
| App chưa chạy trên iPhone thật lần nào | Cao | Thử kỹ bằng TestFlight trước khi gửi duyệt (mục 4.3) |
| Thiếu `PrivacyInfo.xcprivacy` | Thấp | Đã gỡ `home_widget` (mục 5). Nếu vẫn có email cảnh báo thì thêm file trên Mac |
| Ảnh store không khớp app | Thấp | Ảnh đã chụp từ app thật; chụp lại nếu đổi giao diện |
| Linh vật do AI vẽ | Thấp | Nhân vật gốc, không giống nhân vật có bản quyền. Đọc lại điều khoản công cụ vẽ |

## 8. Ghi chú kỹ thuật

- Code dùng `package:material_ui/material_ui.dart`, không dùng `flutter/material.dart` (Flutter 3.50).
- Chữ giao diện chỉ nằm trong `lib/l10n/app_vi.arb` và `app_en.arb`; sửa xong chạy `flutter gen-l10n`.
- Gói mới thêm đợt này: `file_selector`, `url_launcher`, `clock`. Gói đã gỡ: `file_picker`, `home_widget`.
- File ZIP để upload GitHub: `D:\WORK\AI\PROJECT\appstore\ihuou-github-upload.zip` (đóng lại lúc 23:10,
  có đủ thay đổi tới thời điểm này). Sửa thêm gì thì phải đóng ZIP lại.
- Test hồi quy: **không phải mọi lỗi đã sửa đều có test riêng.** Các lỗi có test (đọc tên test trong file):
  - Biểu mẫu: `test/forms_regression_test.dart` (F-03, F-04, F-05, F-09, F-10, F-11: ngày giao sau hạn nộp,
    tiết đè giờ, tắt chu kỳ tuần, chép từ ngày trống, tên môn trùng) và
    `test/forms_regression_settings_test.dart` (môn học, thay đổi lịch, năm học, hồ sơ).
  - Nút và chỗ báo lỗi: `test/form_ux_test.dart`, `test/periods_screen_test.dart`,
    `test/week_cycle_screen_test.dart`, `test/exceptions_profiles_test.dart`.
  - Bố cục: `test/layout_regression_test.dart`, `test/redesign_layout_test.dart`.
  - Quyền thông báo: `test/reminders_permission_test.dart` (3 test: không hỏi khi mở màn hình, từ chối thì
    hiện cảnh báo, máy không hỏi được thì không báo đã tắt). Chữ và lập lịch thông báo:
    `test/notifications_test.dart`, `test/reminder_plan_test.dart`.
  - **Chưa thấy test** cho việc hỏi quyền ngay sau khi tạo hồ sơ đầu tiên. Đã có test từ 01/12: `test/first_profile_permission_test.dart` (8 test: mở app không hỏi, tạo hồ sơ đầu hỏi một lần, hồ sơ sau không hỏi lại, tắt hết nhắc thì không hỏi, bị từ chối, máy không hỏi được, xem thử bằng dữ liệu mẫu).
  - Kết quả chia sẻ/sao lưu: `test/backup_share_result_test.dart`.
  - Lõi dữ liệu: `test/day_schedule_test.dart`, `test/share_codec_test.dart`, `test/store_test.dart`,
    `test/enum_names_test.dart`, `test/l10n_test.dart`.
  - **Chưa có test:** các lỗi phải thử bằng mắt trên máy thật (ví dụ nút "Lưu hình ảnh", hộp xin quyền
    của iOS) và các lỗi chữ/giao diện không có kiểm tự động. Chi tiết từng lỗi: báo cáo ở dưới.
- Báo cáo kiểm tra (để tham khảo, nằm ngoài workspace):
  `D:\WORK\AI\tools\tmp\audit\report-1.md`, `audit2\report-2.md`, `qa-forms\report.md`,
  `qa-layout\report.md`, `qa-copy\report.md`.

## 9. Đợt 01/12

Cột "Trạng thái": **Xong (tài liệu)** là phần tài liệu, cấu hình và web đã sửa xong trong đợt này.
Phần code (thư mục `lib/`, `test/`, `tool/`, file Swift) đã làm xong ngày 01/12, kiểm bằng `flutter analyze`
(sạch), `flutter test` (364 test qua) và `flutter build web` (chạy được). Mã Swift chưa được biên dịch.

| Việc | Trạng thái | Ghi chú |
|---|---|---|
| Tính năng **Ảnh đại diện hồ sơ (BR-21)**: chọn ảnh bằng bộ chọn ảnh iOS, cắt vuông/tròn, lưu 384×384 PNG, thay/xóa/khôi phục mặc định, sao lưu kèm ảnh, loại khỏi chia sẻ và xuất | Code: **xong** (Dart có test; Swift `PhotoPickerChannel` chưa biên dịch, chưa thử trên máy thật). Tài liệu: **xong** | Đặc tả ở `docs/BRD.md` mục BR-21 (BRD bản 1.2). Luật cho người làm code: `CLAUDE.md`, mục "Ảnh đại diện" |
| App xin quyền thông báo ngay sau khi tạo hồ sơ đầu tiên (báo cáo B-01) | **Xong**: `addProfile` và `loadSample` gọi `requestNotificationPermission` ở hồ sơ đầu tiên, có 8 test (`test/first_profile_permission_test.dart`). Chưa thử trên máy thật | Ghi chú người duyệt và `docs/APP_STORE.md` đã sửa theo cách này |
| `Info.plist`: thêm `ITSAppUsesNonExemptEncryption` = false, `CFBundleLocalizations` (en, vi) | **Xong (tài liệu/cấu hình)** | Không thêm khóa quyền nào. Chưa build thử trên Xcode (máy Windows) |
| Bỏ khai báo `assets/subjects/` khỏi `pubspec.yaml`, xóa file rỗng trong thư mục đó | **Xong** | `flutter build web --release` chạy được sau thay đổi này (01/12) |
| `.gitignore`: bỏ qua file Flutter tự sinh (`ios/Flutter/Generated.xcconfig`, `flutter_export_environment.sh`, `ephemeral/`, `Flutter.podspec`, `android/local.properties`) và ảnh duyệt tạm `tool/mockup/out/`, `tool/mascot/out/` | **Xong** | Codemagic chạy `flutter pub get` trước mọi lệnh build nên tự sinh lại các file đó |
| Workflow đăng trang chính sách lên GitHub Pages: `.github/workflows/pages.yml` | **Xong (chưa chạy thử)** | Chủ dự án phải bật Pages một lần: `docs/APP_STORE.md`, mục "Đăng trang chính sách lên GitHub Pages". Workflow chỉ chạy được sau khi repo GitHub có file này trên nhánh `main` |
| `web/privacy.html` viết lại đúng bản 1 (bỏ widget và QR, thêm ảnh đại diện, quyền truy cập, cách xóa dữ liệu) | **Xong** | Vẫn cần mở thử bằng trình duyệt sau khi Pages chạy |
| Sửa tài liệu lỗi thời: `CHANGELOG.md`, `README.md`, `CLAUDE.md`, `docs/dev/API.md`, `docs/IOS_WIDGET.md`, banner lưu trữ cho `docs/design/ios-liquid-glass.md` và `docs/dev/needed-strings-*.md` | **Xong** | Đã điền hết các chỗ chờ (API avatar, số test, chi tiết sửa lỗi) |
| Điền các chỗ `<điền ...>` (Copyright, họ tên, số điện thoại, email) trong `docs/app-store/listing.md` và `review-fields.md` | **Chưa**, chỉ chủ dự án biết | Không tự điền. Xem mục "Những chỗ bạn phải tự điền" trong `docs/APP_STORE.md` |
| Đẩy bản mới lên GitHub (repo ở `b0b85fe`) | Chưa | Mục 4.1 |
| Test cho các lỗi sửa đợt 01/12 | **Xong**, mỗi lỗi có test | `date_key_test` (cộng ngày), `store_test` (dữ liệu sai bị bỏ, khóa dự phòng khi dữ liệu hỏng), `share_codec_test` (giải mã chặt, không có dữ liệu cá nhân), `day_schedule_test` (tuần chẵn/lẻ, thứ tự ưu tiên ngoại lệ), `enum_names_test` (khóa tên enum), `notifications_test`, `reminder_plan_test` (tối đa 60 theo mặc định), `first_profile_permission_test`, `harness_clock_test`, và bốn file avatar (`avatar_test`, `avatar_controller_test`, `avatar_editor_test`, `avatar_crop_test`) |
| Số test cuối cùng | **364** (01/12) | Trước đợt này là 231. Đã ghi ở `README.md` và `CHANGELOG.md` |
| Ảnh App Store chụp lại | **Xong**, ảnh không đổi | 36 ảnh giống hệt bản cũ (so SHA256), vì dữ liệu mẫu không có ảnh đại diện. **Cập nhật 03/12:** chủ dự án quyết định dùng ảnh khuôn mặt của mình làm avatar trong ảnh store. 6 ảnh số 1 (3 cỡ máy × 2 ngôn ngữ) đã thay, 30 ảnh còn lại giữ nguyên. Ảnh gốc khuôn mặt vẫn nằm ngoài repo. Còn **chưa đẩy lên GitHub**, nên vẫn đổi ý được; đã đẩy rồi thì lịch sử git giữ mặt bạn vĩnh viễn |

## 10. Đợt 02/12: thời khóa biểu thật, đợt thời khóa biểu, giáo viên, mẫu giờ học

Làm theo ảnh thời khóa biểu thật của lớp 10I ("Áp dụng từ ngày 09/11/2026") và khảo sát nhỏ về giờ
học. Đặc tả: `docs/BRD.md` bản 1.3 (BR-22, BR-23, BR-24, Phụ lục A). Đối chiếu app với thực tế và các
điều chưa kiểm chứng: `docs/TKB_THUC_TE_DANH_GIA.md`. Code đã làm xong, `flutter analyze` sạch, 601 test qua. Giao diện chưa chạy trên iPhone hay iPad thật.

| Việc | Trạng thái | Ghi chú |
|---|---|---|
| BRD 1.3: thêm BR-22, BR-23, BR-24 và Phụ lục A (hai file BRD khớp nhau, bản chuẩn là `docs/BRD.md`) | **Xong (tài liệu)** | Bản cũ của file BRD ở thư mục gốc sao lưu tại `D:\WORK\AI\tools\tmp\brd-backup\` |
| `docs/TKB_THUC_TE_DANH_GIA.md` (thời khóa biểu thật, đối chiếu, trả lời "ra chơi 20 phút") | **Xong (tài liệu)** | Đã ghi các URL nguồn chính (luật, công văn, báo). URL của từng trường nằm trong báo cáo khảo sát gốc, chưa kiểm lại từng link |
| Dữ liệu mẫu theo thời khóa biểu thật (28 tiết, 15 môn, giáo viên viết tắt) | **Xong** (`lib/data/sample_data.dart`, đã chụp lại 36 ảnh store) | Chủ dự án đã đồng ý giữ đúng tên giáo viên như ảnh. Ô thứ Tư tiết 3 đọc là "GDĐP", cần bạn nhìn lại ảnh gốc |
| Đợt thời khóa biểu (BR-22) | **Xong** (`test/editions_logic_test.dart`, `test/editions_controller_test.dart`) | Đợt đầu không xóa, không đổi ngày được. Lối vào: Khác > Học tập > "Đợt thời khóa biểu". Chưa gắn đợt với học kỳ, chưa đánh số bản |
| Giáo viên theo tiết, gợi ý, dòng giáo viên ở lưới tuần, công tắc "Kèm tên giáo viên" (BR-23) | **Xong** (`test/share_teachers_test.dart`) | Công tắc mặc định tắt. `CLAUDE.md`, `web/privacy.html`, `docs/app-store/listing.md` đã sửa cho khớp |
| Mẫu giờ học, năm mẫu (BR-24), mặc định tiểu học tiết 35 phút | **Xong** (`test/period_templates_test.dart`) | Số mẫu lấy từ khảo sát nhỏ, không phải quy định. Màn "Khung giờ các tiết" có ghi chú nói rõ điều này |
| Ảnh App Store chụp lại sau khi dữ liệu mẫu đổi | **Chưa** | Dữ liệu mẫu đổi thì ảnh store phải chụp lại (mục 6). Sau đó kiểm `check_shots.py` |

### Nhắc thông báo (02/12, sau bản đánh giá độc lập)

| Việc | Trạng thái | Ghi chú |
|---|---|---|
| Nhắc cho mọi hồ sơ (BR-07) | **Xong** (`test/multi_profile_reminders_test.dart`) | Chủ dự án quyết định. 60 chỗ dùng chung cả máy. Từ hai hồ sơ, tiêu đề thông báo có tên hồ sơ |
| Thêm `UNUserNotificationCenter.delegate` vào `AppDelegate.swift` | **Xong, chưa biên dịch** | Đối chiếu với MemoMate. Thiếu dòng này thì iPhone không hiện thông báo khi app đang mở |
| Nút "Gửi thông báo thử" ở màn Nhắc nhở | **Xong** (test có dịch vụ giả) | Cách duy nhất kiểm nhắc có chạy hay không: bấm trên iPhone thật |
| Đổi ngôn ngữ máy thì xếp lại lời nhắc | **Xong** (`test/clock_watcher_test.dart`) | |
| Dữ liệu mẫu tiếng Việt ở bản tiếng Anh | **Giữ nguyên** | Chủ dự án quyết định |
| Nâng `flutter_local_notifications` 18 lên 23 như MemoMate | **Xong** (bản 23.0.4, `timezone` 0.11.2) | Chủ dự án tải giúp gói phụ `flutter_local_notifications_windows` 4.0.1 (máy này không tải được từ pub.dev). Đã đối chiếu mã SHA-256 với pub.dev. analyze sạch, 448 test qua, build web chạy được. **Chưa biên dịch iOS**: Codemagic là lần đầu |
| Thêm `flutter_timezone` như MemoMate | **Không làm** | iHuou đặt giờ theo mốc UTC. Mốc nổ thông báo giống nhau dù tính theo múi giờ nào, nên không cần thêm một gói chỉ để đọc tên múi giờ |
| Kiểm nhắc trên iPhone thật | **Chưa** | Cần Codemagic build, cài qua TestFlight, bấm "Gửi thông báo thử" |

### Icon (02/12)

| Việc | Trạng thái | Ghi chú |
|---|---|---|
| Icon ngoài màn hình chính (iOS, web) | **Đã là icon mới** từ 30/11 | `assets/icon/icon.png`, sinh bằng `tool/make_app_icon.py`. Ảnh nguồn nhỏ (~420px) nên hơi mềm, nên làm lại khi có ảnh hươu 1024 |
| Màn hình chờ lúc mở app (launch screen) | **Đã đổi sang icon mới**, chưa xem trên iPhone thật | Trước đó còn hươu trắng bản cũ. Làm lại bằng `tool/make_launch_image.py`. Nền giữ xanh lá đậm. iPhone có thể giữ màn cũ trong bộ nhớ đệm |
| Màn hình chờ Android | **Chưa làm** | Nền trắng mặc định. Android ngoài phạm vi phát hành |

### Việc AI còn phải làm (bản sau, hoặc cần quyết định)

- **Tài liệu khác còn nói "chia sẻ không mang giáo viên"**, cần sửa cho khớp công tắc "Kèm tên giáo viên"
  (mặc định tắt): `CLAUDE.md` (mục "Chia sẻ không mang dữ liệu cá nhân", dòng 74), `web/privacy.html`
  (dòng 63 bản tiếng Việt, dòng 136 bản tiếng Anh), và kiểm lại `docs/app-store/listing.md`,
  `docs/app-store/review-fields.md`. Đợt này chỉ được sửa BRD, README, CHANGELOG, VIEC_CON_DO và file
  đánh giá, nên các file trên **chưa sửa**. Chính sách riêng tư phải nói rõ tên giáo viên chỉ đi theo mã
  khi người gửi bật.
- **Tan học sớm:** tiết 5 của thứ Ba, Tư, Năm vẫn hiện "Tiết trống". Cần chốt cách hiển thị.
- **Tên viết tắt môn:** chữ trợ giúp ô này ghi "Để trống thì app tự rút gọn", nhưng code trả về tên
  đầy đủ. Cần xác nhận rồi sửa chữ hoặc sửa code.
- **Nhập thời khóa biểu từ ảnh (OCR, BR-09):** vẫn để bản sau. Không nói đã làm.
- **Chưa thử trên iPhone thật** (máy Windows, không có Xcode).
- **Hỏi chủ dự án** giờ vào học và giờ ra chơi thật của trường lớp 10I (bảng không in giờ).
- **Nhờ chủ dự án nhìn lại ảnh gốc** ô thứ Tư, tiết 3 buổi sáng (chữ "GDDP" trong ảnh chụp, đã chép là GDĐP).
