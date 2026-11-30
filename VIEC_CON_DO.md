# iHuou: việc đã làm và việc còn dở

Cập nhật: 30/11/2026, 23:10. Đọc file này đầu tiên khi mở workspace `D:\WORK\AI\PROJECT\appstore\ihuou`.
Quy tắc làm việc của dự án nằm trong `CLAUDE.md` (cùng thư mục).

## 1. Thư mục này là gì

- Đây là bản đầy đủ của app iHuou, đúng cấu trúc repo GitHub `vanphenguyen/ihuou`.
- Được chép từ bản làm việc cũ `D:\WORK\AI\rot-day\ihuou-repo-fix` (bản cũ vẫn còn, không xóa).
- Không chép: `build/`, `.dart_tool/`, ảnh duyệt tạm (`tool/redesign_out/`, `tool/mockup/out/`,
  `tool/screenshots/raw/`). Các thư mục này tự sinh lại khi chạy lệnh.
- Thư mục này **chưa phải kho git**. Repo GitHub hiện vẫn là bản cũ (commit `0754eb1`).
  Muốn GitHub có bản mới thì phải đẩy lên (mục 4).

## 2. Trạng thái lúc bàn giao

Kiểm tra trên chính thư mục này, lúc 30/11, 23:08 (chạy hết khoảng 90 giây):

| Kiểm tra | Kết quả |
|---|---|
| `flutter analyze` (toàn repo) | Sạch, không lỗi |
| `flutter test` | 231/231 qua |
| `flutter build web --release --no-web-resources-cdn` | Build được |
| Ảnh App Store | 36 ảnh mới (3 cỡ × vi/en × 6), `check_shots.py` 0 lỗi |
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
   Đặc biệt thử: bật nhắc nhở (iPhone phải hỏi quyền), Xuất ảnh → "Lưu hình ảnh",
   chia sẻ chuỗi mã sang máy khác rồi Nhận, đổi 3 theme sáng/tối, iPad xoay ngang.
4. **App Store Connect**: tải 36 ảnh trong `docs/app-store/screenshots/<cỡ>/<vi|en>/1..6.png`,
   dán chữ trong `docs/app-store/listing.md`, App Privacy chọn "Data Not Collected", gửi duyệt.
5. **Bộ linh vật thứ 3 cho Khu rừng nhỏ** (hiện đang mượn bộ Nhà thám hiểm). Yêu cầu gửi AI vẽ:
   cùng chú hươu, quàng khăn xanh lá nhạt, lá non trên gạc, ba lô kem; 7 tư thế
   (1 cầm sách, 2 vẫy tay, 3 nhảy vui, 4 ngồi đọc, 5 chỉ mặt, 6 nháy mắt, 7 đeo ba lô đi),
   mỗi ảnh PNG nền trong suốt 1024×1024, không chữ.
6. **Vẽ lại 2 bộ hiện có ở 1024×1024** (ảnh hiện chỉ ~350 điểm ảnh, ảnh to sẽ hơi mờ),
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
- Test hồi quy cho mọi lỗi đã sửa: `test/forms_regression*_test.dart`, `test/layout_regression_test.dart`,
  `test/redesign_layout_test.dart`, `test/reminders_permission_test.dart` và các file khác trong `test/`.
- Báo cáo kiểm tra (để tham khảo, nằm ngoài workspace):
  `D:\WORK\AI\tools\tmp\audit\report-1.md`, `audit2\report-2.md`, `qa-forms\report.md`,
  `qa-layout\report.md`, `qa-copy\report.md`.
