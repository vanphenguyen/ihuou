# Lịch sử thay đổi

Ghi theo ngày, mới nhất ở trên. Số phiên bản dùng dạng `x.y.z+build`, trong đó
`build` do Codemagic tự sinh theo giờ UTC.

## Đợt 10/12/2026 (2): sửa test làm hỏng bước Check and test của Codemagic

Đặc tả: BRD 1.17 (BR-12). Nguồn: file `check_and_test.log` do chủ dự án đẩy lên GitHub (commit e21151b). Trạng thái:
đã sửa, có test trên Windows; **chưa chạy lại trên Codemagic**.

- **Lỗi:** bước "Check and test" của workflow "iOS - App Store" dừng ở đúng một test:
  `export_sheet_wrap_test.dart`, "không gãy chữ giữa từ (en, chữ x1.3)", báo `Cancelled (55.9 > 55.4)`.
  925 test còn lại qua.
- **Nguyên nhân thật (đã đo):** `_fit` thu nhỏ cỡ chữ cho từ vừa ô nhưng không thu khoảng cách giữa các chữ
  (0,5 px ở chữ nhỏ, tính bằng px nên không đổi theo cỡ chữ). Từ "Cancelled" ở chữ x1,3 vì vậy lấn 0,496 px ra
  ngoài ô và bị bẻ thành 2 dòng thật (ô cao 32 thay vì 16). Test cũ cho phép sai số 0,5 px nên máy Windows qua
  sát nút (0,496), còn máy Mac của Codemagic trượt (0,5 trở lên).
- **Sửa mã:** `lib/widgets/export_sheet.dart`, hàm `_fit`: khi phải thu nhỏ thì thu cả khoảng cách chữ cùng tỉ lệ.
  Chữ vừa ô (scale bằng 1) không đổi.
- **Sửa test:** `test/export_sheet_wrap_test.dart`: sai số từ 0,5 xuống 0,25 px. Đã thử hai chiều: test mới đỏ với
  mã cũ (`Cancelled (56.1 > 55.6)`), xanh với mã mới.
- **Đã thử để tìm lỗi:** chạy lại cả bộ test trên bản tải nguyên dạng từ GitHub với Flutter 3.50.0 (mặc định,
  song song 4 và 8 tiến trình, giả giờ máy thứ Năm 10/12/2026): đều qua cả 926 test trên Windows. Vì vậy lỗi
  chỉ hiện ở máy Mac, và đoạn log Codemagic là bằng chứng duy nhất.
- **Chưa làm:** chạy lại build trên Codemagic để xác nhận bước Check and test qua.
- **Ghi chú:** `check_and_test.log` đang nằm ở gốc repo GitHub (do upload). Đây là file log, không phải mã nguồn;
  nên xóa trên GitHub sau khi build qua.

## Đợt 10/12/2026: ảnh App Store 4 giao diện và ảnh cho phụ huynh

Đặc tả: BRD 1.16 (mục 2.3). Chỉ đổi ảnh và chữ trên trang store, không đổi chức năng của app. Trạng thái: ảnh và
chữ đã làm xong; **chưa tải lên App Store Connect, chưa kiểm trên iPhone thật**. Phần chụp ảnh và công cụ do một
phiên AI khác làm; phiên đó ngừng ghi file sau 10:31 khi chưa sửa xong tài liệu (không rõ vì sao), nên phần chữ tài liệu do phiên review hoàn tất.

- **42 ảnh chụp lại** (3 cỡ máy x 2 ngôn ngữ x 7 ảnh), đúng kích thước, hệ RGB, không kênh alpha. Dòng trạng
  thái thẻ đầu Trang chủ giờ là chữ đen (đợt HIG 2), thanh tab có icon "Khác" mới.
- **Ảnh số 2 mới: "Mỗi con một hồ sơ"** cho phụ huynh. Dùng hồ sơ bịa Hoàng Minh Khôi (lớp 4A, Tiểu học Sao Mai),
  chỉ có trong `tool/screenshots_test.dart`, không thêm vào `SampleData`. Hai hồ sơ hiện linh vật, không dùng mặt thật.
- **Ảnh chọn giao diện (nay là ảnh số 7)**: tiêu đề "Bốn giao diện" / "Four looks". Trên iPhone bốn thẻ không vừa
  một màn hình, nên công cụ chụp cuộn danh sách để đọc được tên cả bốn; thẻ Pixel Pop thấy phần đầu, hai ô xem
  trước bị cắt đáy. Trên iPad thấy đủ.
- **Khuôn mặt thật** chỉ ở ảnh số 1 (BR-21). Chưa duyệt từng ảnh trong 42 ảnh ở kích thước đầy đủ.
- **Chữ "3 giao diện" và "6 ảnh"** đã sửa thành 4 giao diện và 7 ảnh ở `docs/app-store/listing.md` (kể cả ghi chú
  cho người duyệt Apple), `review-fields.md`, `docs/APP_STORE.md`, `aso-review.md`, BRD dòng 7 và chú thích
  `lib/screens/theme_picker_screen.dart`. Đã đếm lại ký tự mô tả: EN 2369/4000, VI 2275/4000.
- **Công cụ:** `tool/screenshots_test.dart` nạp phông Tiny5 và dựng hồ sơ bịa; `tool/check_shots.py` đọc biến
  `STORE_SHOTS_RAW`; `tool/make_store_shots.py` có thứ tự 7 ảnh và không còn tạo ảnh gộp quá 2000 px.
- **Lỗi xem ảnh:** công cụ xem ảnh báo `IMAGE_DIMENSION_EXCEEDED` và làm hỏng cuộc trò chuyện nếu một cạnh ảnh
  quá 3000 px. Trong repo có ba ảnh gộp xem nhanh vượt mức này (rộng 3058, 3065 và 4885 px); chưa xác nhận
  đó là ảnh gây lỗi lần này. Nay ảnh gộp tối đa 2000 px.
- **`CLAUDE.md`:** mục "Ảnh App Store" sửa thành `1..7.png` kèm thứ tự 7 ảnh, lệnh chụp lại ghi ảnh thô ra
  ngoài repo (`RAW_DIR`, `STORE_SHOTS_RAW`) và giữ `AVATAR_SRC`; thêm mục "Xem ảnh an toàn" (không mở ảnh có
  cạnh trên 3000 px, thu nhỏ trước).
- **Script xem ảnh an toàn:** `tool/view_safe.py` (mới, trong repo). Thu nhỏ ảnh về tối đa 1600 px, ghi bản sao ra
  `D:\WORK\AI\tools\tmp\view-safe` (ngoài repo), không sửa ảnh gốc. Chạy từ thư mục gốc dự án:
  `python -X utf8 tool/view_safe.py <ảnh>`. `CLAUDE.md` trỏ tới script này. Đã chạy thử: hai ảnh thu nhỏ đúng,
  ảnh gốc không đổi (so mã băm).
- **Chưa làm:** tải ảnh và chữ lên App Store Connect; thử Pixel Pop (chữ pixel, các con số) trên iPhone thật.

## Đợt 09/12/2026 (5): theme Pixel Pop

Đặc tả: BRD 1.15 (BR-20 mục 20.5, BR-12). Trạng thái: đã làm, có test trên Windows, đã xem ảnh các màn
(Sáng và Tối), ảnh xuất và PDF (chuyển thành ảnh) bằng mắt trên máy tính. **Chưa kiểm trên iPhone thật,
chưa in ra giấy.**

- **Token hình dạng** (`lib/style/tokens.dart`): `ThemeShape` (bo góc, viền thường/nổi, bóng đặc, phông
  nhãn, nền lưới chấm, ô môn đặc), `BlockBorder` (góc vuông + bóng đặc không mờ), `inkOnColor` (chữ đen
  hoặc trắng trên ô màu). Mặc định `ThemeShape.rounded` bằng đúng giá trị cũ.
- **Theme `pixel`** thêm ở cuối `ThemeCatalog.all` (`lib/style/themes.dart`), nhóm Playful. Màu theo
  `neo_lib.py` bản 2. `primary` là màu mực để làm chữ đạt 4,5:1; vàng chỉ làm khối nền.
- **Phông pixel Tiny5** (OFL, `assets/fonts/Tiny5-Regular.ttf`, giấy phép `assets/fonts/OFL-Tiny5.txt`):
  đã kiểm cmap đủ 201/201 ký tự tiếng Việt cần dùng.
- **Màn hình**: Trang chủ (thẻ vàng, dải ngày, mỗi tiết một thẻ), Lịch học ngày và tuần, Việc cần làm,
  Khác, Chọn theme (có mô tả ngắn), các nút chọn trong form, thanh tab, ô nhập, hộp thoại. Ba theme cũ
  đi đúng đường vẽ cũ.
- **Xuất**: `ExportSheet` và `buildTimetablePdf` có kiểu khối; `ExportInk` có trường mới, mặc định giữ
  kết quả cũ. PDF nhúng Tiny5, bóng vẽ bằng hình chữ nhật lệch.
- **Linh vật**: tạm dùng bộ Brave Explorer qua `MascotArt.setByTheme` (bộ pixel chưa làm).
- **Kiểm tra**: ba theme cũ so từng điểm ảnh với ảnh gốc: 73/73 giống hệt (ảnh 4 thẻ, Chọn theme, tờ
  xuất PNG, PDF). Test mới `test/pixel_theme_test.dart`. Thêm `pixel` vào `tool/mockup/palette_check.py`
  (0 cặp trượt). Công cụ chụp ảnh mới `tool/pixel_shots_test.dart`.

## Đợt 09/12/2026 (4): ảnh xuất một ngày dùng khổ dọc

Đặc tả: BRD 1.14 (BR-12). Ảnh một ngày hẹp lại còn 380 (trước là 640 như bản tuần nên thừa chỗ trống); ảnh cả tuần giữ 640. PDF một ngày vốn đã là A4 dọc. Đã xem ảnh tiếng Việt và tiếng Anh bằng mắt; **chưa kiểm trên iPhone thật**.

## Đợt 09/12/2026 (3): sửa lỗi in thời khóa biểu

Đặc tả: BRD 1.13 (BR-12, BR-21). Trạng thái: đã làm, có test trên Windows, đã xem ảnh PNG (cả chế độ Tối)
và PDF tuần, PDF ngày bằng mắt trên máy tính. **Chưa kiểm trên iPhone thật, chưa in ra giấy.**

- **A. Bỏ công tắc "In kèm ảnh đại diện"** (thêm ở đợt 2). Ảnh và PDF không bao giờ kèm ảnh đại diện, khớp
  BR-21, `CLAUDE.md`, `web/privacy.html` và ghi chú cho người duyệt Apple. Xóa hai chuỗi khỏi `.arb`. Góc
  tờ ảnh luôn là linh vật của theme. Test khóa luật: `test/export_no_avatar_test.dart`.
- **B. Màu bản in luôn Sáng.** PDF và tờ ảnh dùng bảng màu Sáng của theme dù iPhone ở chế độ Tối (màu nhấn
  bản Tối chỉ đạt 1,8 đến 2,4:1 trên giấy trắng). Hàm `exportInkFor` ở `lib/logic/export_table.dart`. Test:
  `test/export_ink_test.dart` (3 theme, đạt 4,5:1).
- **C. Hết gãy chữ ở bản tiếng Anh.** Giờ học ghi hai dòng (bắt đầu, kết thúc), tiêu đề cột ngày hai dòng,
  từ nào không vừa cột thì thu nhỏ chữ (không đổi `_sheetWidth` 640). Test: `test/export_sheet_wrap_test.dart`
  (tiếng Anh và Việt, chữ x1 và x1,3).
- **D. Ô màu phủ kín hàng.** Ảnh dùng `TableCellVerticalAlignment.intrinsicHeight`, PDF dùng `full`.
- **Thêm:** PDF tuần ngang bị thừa một trang trắng do khoảng cách sau bảng cuối; đã bỏ. Cột đầu PDF cố định
  52pt để bảng sáng và chiều thẳng cột.
- **Công cụ xem thử** (không vào app): `tool/export_preview_test.dart` (ảnh, Sáng và Tối),
  `tool/export_pdf_preview_test.dart` (PDF).

## Đợt 09/12/2026 (2): làm lại giao diện ảnh và PDF thời khóa biểu

Đặc tả: BRD 1.12 (BR-12, BR-21). Chủ dự án chê bản xuất cũ xấu so với ảnh mẫu. Trạng thái: đã làm, có test
trên Windows; **chưa kiểm trên iPhone thật, chưa kiểm in ra giấy**.

- **Bố cục mới** (ảnh PNG và PDF giống nhau): tiêu đề lớn màu theme, nhãn lớp và tuần dạng viên thuốc, mỗi
  buổi một bảng bo góc có nhãn riêng, ô môn tô màu nhạt theo màu môn, tên giáo viên dưới tên môn, tiết nghỉ
  gạch ngang kèm chữ "Nghỉ". Nền chuyển màu nhẹ theo theme, linh vật ở góc.
- **Ảnh đại diện:** công tắc mới "In kèm ảnh đại diện", mặc định tắt, chỉ hiện khi hồ sơ có ảnh. Ảnh nằm ở
  góc phần đầu tờ, không đè lên bảng. Mã chia sẻ vẫn không có ảnh.
- **Tách file:** dữ liệu bảng ở `lib/logic/export_table.dart`, tờ vẽ ở `lib/widgets/export_sheet.dart`, PDF ở
  `lib/services/export_pdf.dart`. `export_screen.dart` chỉ còn màn hình.
- **Kiểm:** `test/export_pdf_test.dart` mới; `flutter analyze` sạch; `flutter test` 865 test qua. Công cụ xem
  thử: `tool/export_preview_test.dart`.

## Đợt 09/12/2026: ASO cho App Store Việt Nam (phụ huynh và học sinh lớp 1 đến 12)

Đặc tả: BRD 1.11 (mục 2.3). Chỉ đổi chữ trên trang store, không đổi chức năng của app. Trạng thái: đã sửa
tài liệu; **chưa dán lên App Store Connect**, chưa có số liệu tìm kiếm thật vì app chưa lên store. Phép thử
trên App Store Việt Nam ngày 09/12 (gợi ý tìm kiếm của Apple và danh sách app đứng đầu) nằm trong
[docs/app-store/aso-review.md](docs/app-store/aso-review.md).

- **Tên tiếng Việt:** `iHuou: Thời khóa biểu học sinh` (30/30), thay cho `iHuou: Lịch học của em`. Lý do:
  "thời khóa biểu" là cụm có trong gợi ý tìm kiếm của Apple, trước đó chỉ nằm ở ô từ khóa. Nếu App Store
  Connect báo quá dài thì dùng `iHuou: Thời khóa biểu` (21/30). Tên tiếng Anh giữ `iHuou: School Planner`.
- **Phụ đề tiếng Việt:** `Lịch học, bài tập, nhắc nhở` (27/30). "Kiểm tra" chuyển xuống ô từ khóa.
- **Từ khóa:** viết lại cả hai ngôn ngữ, mỗi ô 99/100 ký tự, không lặp từ với tên và phụ đề. Bản tiếng Việt
  cũ lặp 35 ký tự. Thêm "phụ huynh", "tiểu", "thcs", "thpt", "lớp"; bỏ "bilingual", "pupil".
- **Quảng bá và mô tả:** nói rõ "lớp 1 đến 12", thêm mục "Dành cho phụ huynh" (mỗi con một hồ sơ, biết
  ngày mai con học gì, không cần tài khoản của trường), thêm dòng nói có mẫu giờ học cho tiểu học, THCS, THPT.
  Mọi câu đều là chức năng đang có trong app.
- **File sửa:** `docs/app-store/listing.md`, `review-fields.md`, `docs/APP_STORE.md` (tên tiếng Việt),
  `web/privacy.html` (tên tiếng Việt trong câu mở đầu, trang này do GitHub Pages đăng). File mới:
  `docs/app-store/aso-review.md`.
- **Chưa làm:** thêm ảnh chụp "mỗi con một hồ sơ" cho phụ huynh (cần chạy lại bộ chụp ảnh).

## Đợt 08/12/2026: âm nhắc vui nhộn riêng của iHuou

Đặc tả: BRD 1.9 (BR-07). Trạng thái: code đã làm xong và có test trên Windows. Chủ dự án đã nghe thử
bản "chuông mềm" trên máy tính và chốt ngày 09/12. **Chưa chạy trên iPhone thật**: máy Windows không
kiểm được việc iOS có phát đúng file âm hay không.

- **Âm mới ("chuông mềm", chốt 09/12).** `assets/sounds/ihuou_reminder.wav`: bốn nốt Đô-Mi-Sol-Đô nối
  thong thả (C5 E5 G5 C6), chuông FM mềm, khoảng 2,1 giây, WAV 16-bit mono 44,1 kHz. Bản đầu (C6 đến C7,
  mở đầu 4 ms, có nốt "boing") bị chê đanh tai và gấp khúc, nên đã thay: quãng nốt thấp hơn một quãng tám
  (năng lượng trên 3 kHz giảm từ 4,7% xuống 0,5%), mở đầu mềm 12 ms, bỏ hài âm lệch và nốt trượt, thêm
  vang nhẹ. Tự tổng hợp bằng `tool/make_reminder_sound.py` (cần numpy; kết quả giống hệt nhau mỗi lần
  chạy; không dùng âm của Shopee hay hãng nào). Muốn đổi âm thì sửa script rồi chạy lại.
- **Chép âm sang `Library/Sounds` lúc mở app** (`lib/services/reminder_sound.dart`), vì iOS chỉ phát âm
  thông báo riêng từ gói app hoặc thư mục đó. Làm bằng Dart nên không sửa `project.pbxproj`. Chép lỗi thì
  dùng âm mặc định của iPhone, lời nhắc vẫn tới.
- **Gắn âm vào thông báo.** `lib/services/notifications.dart`: `DarwinNotificationDetails.sound` lấy tên
  file khi âm đã cài và người dùng chọn. Nút "Gửi thông báo thử" đi cùng đường nên dùng cùng âm.
- **Công tắc "Âm nhắc vui nhộn của iHuou"** ở màn Nhắc nhở, mặc định bật. Lưu ở cài đặt chung
  (`AppSettings.customReminderSound`, khóa JSON `customSound`, chỉ ghi khi tắt; dữ liệu cũ không có khóa
  thì là bật). Đổi công tắc đi qua `_commit` nên lời nhắc đã xếp được đặt lại với âm mới.
  Chuỗi mới: `remindersSoundTitle`, `remindersSoundHelp` (đủ tiếng Việt và tiếng Anh).
- **Test mới:** `test/reminder_sound_test.dart` (11 test: định dạng WAV, chép file, cài đặt).
- **Giới hạn đã biết:** âm phát một lần, bị công tắc im lặng và chế độ Tập trung chặn; người dùng không
  đổi được âm này trong Cài đặt iPhone.

## Đợt 08/12/2026: sửa giao diện theo review Apple HIG (đợt 2, đổi diện mạo)

Đặc tả: BRD 1.10 (mục 8.7). BRD 1.9 đã dùng cho âm nhắc ở đợt trên nên đợt này lấy số 1.10. Trạng thái: code
đã làm xong và có test trên Windows. `flutter analyze` sạch, 863 test qua (trước đợt này 821), `flutter build web --base-href /iHuou/` thành công.
**Chưa kiểm trên iPhone hay iPad thật**: công tắc, hộp thoại và cảm
giác chạm chỉ thấy đúng trên máy thật.

- **Màu nhấn chỉ cho thứ bấm được (2.1).** Dòng "Đang học: ..." ở thẻ Trang chủ không bấm được nên đổi từ
  màu nhấn sang màu chữ chính. Nhãn "Đang dùng" của năm học (`school_year_screen.dart`) cũng không bấm được,
  đổi sang `t.onHighlight`. Giữ nguyên: icon đầu dòng, "Đổi hồ sơ · Thêm hồ sơ" (cả thẻ bấm được), "Thêm
  tiết" ở ô trống (cả ô bấm được), nhãn "Đang học" (là nhãn trạng thái nền đặc, không phải chữ nhấn).
  Test: `test/accent_meaning_test.dart`.
- **Công tắc kiểu iOS (2.2a).** 9 `Switch` và 3 `SwitchListTile` đổi sang bản `.adaptive` (7 file trong
  `lib/screens/`). Trên iPhone vẽ kiểu iOS, nền tảng khác vẽ như cũ. `Switch.adaptive` của gói không dùng
  `switchTheme` trên iOS và mặc định tô xanh lá hệ thống, nên `themes.dart` đặt thêm
  `cupertinoOverrideTheme(applyThemeToAll: true)` để công tắc bật mang màu chủ đạo của từng theme. Đã đo
  pixel thật: track bật đúng màu chủ đạo và đạt trên 3:1 với nền thẻ ở cả 6 bảng màu. Gói
  `cupertino_ui` (đã nằm sẵn trong `pubspec.lock`, cùng phiên bản 1.1.7) được khai báo trực tiếp trong
  `pubspec.yaml`, vì `package:flutter/cupertino.dart` cũng bị khai tử từ Flutter 3.50.
  Test: `test/ios_adaptive_test.dart`.
- **Hộp xác nhận kiểu iOS (2.2b).** `confirmAction` (`lib/widgets/common.dart`) dùng `showAdaptiveDialog` và
  `AlertDialog.adaptive`. Trên iOS: nút Hủy bên trái, nút xóa màu `t.danger`, nút Hủy là nút mặc định (HIG:
  nút mặc định không được là nút xóa), chạm ra ngoài hộp là Hủy. Hộp iOS có nền bán trong suốt, nên màu nút
  được chỉnh cho đạt 4,5:1 trên nền xấu nhất của hộp. Chưa chỉnh thì "Hủy" của Little Forest sáng chỉ đạt
  4,51:1 trên trang trống và 3,93:1 khi phía sau có mảng tối. Hộp Material trên Android giữ như cũ. Hộp "Bỏ
  thay đổi?" của Đợt 1 đi qua cùng hàm này nên cũng đổi theo.
  Các hộp thoại khác **chưa chuyển** vì có ô nhập, bộ chọn giờ hoặc danh sách chọn: `bell_edit_screen.dart`
  (2 hộp), `bell_screen.dart` (chọn khung giờ), `periods_screen.dart` (chọn giờ). Test:
  `test/ios_adaptive_test.dart`, `test/ios_dialog_contrast_test.dart`.
- **Chạm không gợn sóng (2.2c).** `themes.dart` luôn dùng `NoSplash`, kèm lớp màu nhẹ khi nhấn giữ
  (`highlightColor` = 8% màu chữ). Đã đo pixel thật: nhấn giữ làm nền dòng đổi khoảng 17 trên 255 mức, chữ
  chính trên nền đang nhấn vẫn trên 11:1, chữ phụ vẫn trên 4,5:1. Tham số `reduceMotion` của `buildAppTheme` giữ lại nhưng
  không còn đổi hiệu ứng chạm. Test: `test/tap_feedback_test.dart`.
- **Icon tab "Khác" (2.3).** Rỗng khi không chọn (`pending_outlined`), đặc khi chọn (`pending`), như ba tab
  còn lại. Thay cho `more_horiz` dùng chung cho cả hai trạng thái.
- **Bo góc (2.3).** Thêm `Radii.banner = 24`. Thẻ Trang chủ dùng `Radii.banner`, ô icon ở màn Khác dùng
  `Radii.chip` (đã bằng 10). Hình nhìn thấy không đổi.
- **Test sửa cho khớp, không xóa:** `test/bell_screens_test.dart` (`byType(AlertDialog)` đổi thành
  `bySubtype<AlertDialog>`, vì `AlertDialog.adaptive` là lớp con), `test/accessibility_settings_test.dart`
  (hiệu ứng chạm luôn là `NoSplash`).
- **Giới hạn đã biết (chờ chủ dự án quyết):** (1) hộp kiểu iOS có nền bán trong suốt và làm mờ phía sau, trái
  nguyên tắc "nền đặc, không blur" (mã của dự án không thêm `BackdropFilter`, hiệu ứng nằm trong gói
  `cupertino_ui`); (2) công tắc tắt kiểu iOS rất nhạt trên nền thẻ (khoảng 1,2:1, giống công tắc thật của
  iOS), bản Material cũ có viền; (3) chữ nội dung của hộp kiểu iOS là 13pt, nhỏ hơn 16pt của hộp cũ;
  (4) hình xem trước thanh tab ở màn Chọn giao diện còn dùng `more_horiz`; (5) bộ chụp ảnh App Store
  (`tool/screenshots_test.dart`) không đặt nền tảng iOS nên công tắc trong ảnh vẫn có thể là kiểu Material.
- **Công cụ chụp ảnh trước/sau:** `tool/hig_review_shots2_test.dart` (chạy riêng, ảnh ra
  `tool/redesign_out/hig2_*.png`, đã bị `.gitignore`).


## Đợt 07/12/2026: sửa giao diện theo review Apple HIG (đợt 1)

Đặc tả: BRD 1.8 (mục 7 quy tắc 21 và 22, mục 8.7, BR-03). Nguồn: bản review giao diện của một AI khác,
mỗi phát hiện đã được kiểm lại trong mã trước khi sửa. Trạng thái: code đã làm xong, `flutter analyze`
sạch, 810 test qua, `flutter build web --base-href /iHuou/` thành công. Giao diện chưa chạy trên
iPhone hay iPad thật. Đợt 2 (đổi diện mạo) chưa làm, chờ chủ dự án duyệt.

- **Thông báo quan trọng không tự tắt (1.1).** "Chưa lưu được", "Dữ liệu đã khôi phục" và "Khung giờ
  bị bỏ" không còn là SnackBar tự tắt. Nay là dải báo cố định ở đầu màn hình, có icon, chỉ mất khi bấm
  "Đã hiểu" (cao tối thiểu 44pt, VoiceOver đọc ngay khi hiện). Nhiều thông báo thì xếp hàng, hiện lần
  lượt. Chữ của ba thông báo giữ nguyên. SnackBar xác nhận thành công ở các màn khác giữ nguyên.
  Dải báo đặt ở `builder` của `MaterialApp`, nên màn nào đẩy lên trên (Môn học, Sao lưu...) cũng
  không che được nó. File: `lib/widgets/notice_host.dart`, `lib/app.dart`. Chuỗi mới:
  `noticeAcknowledge`.
- **Ô chọn màu môn có nhãn VoiceOver (1.2).** Mỗi ô đọc tên màu và báo ô đang chọn. 11 tên màu mới
  (`subjectColorBlue` đến `subjectColorBrown`) có đủ tiếng Việt và tiếng Anh.
  File: `lib/screens/subjects_screen.dart`.
- **Bảng nhập liệu vuốt xuống để đóng được (1.3).** Bật vuốt xuống, chạm ra ngoài và phím Back. Form
  chưa sửa thì đóng ngay. Form đã sửa thì hỏi "Bỏ thay đổi?" (nút "Bỏ", "Tiếp tục sửa"). Nút Hủy chuyển
  sang bên trái, tiêu đề ở giữa. "Đã sửa" tính tự động theo các ô nhập chữ (`AppField`), nên không phải
  sửa từng form. `showFormSheet` có thêm tham số `isDirty` cho form có thay đổi không phải chữ; chưa form
  nào dùng, nên form chỉ đổi ô chọn (chip, ngày, công tắc) mà không gõ chữ thì vuốt xuống là đóng ngay,
  không hỏi. Chờ chủ dự án quyết. File: `lib/widgets/common.dart`. Chuỗi mới: `formDiscardTitle`, `formDiscardMessage`,
  `formDiscardConfirm`, `formKeepEditing`.
- **Tiêu đề trang không bị bóp nhỏ (1.4).** Đã đo thật bằng phông Nunito: "Việc cần làm" ở chữ x3 trên
  iPhone 375pt chỉ còn khoảng 39pt, trong khi chữ thân bài là 51pt. Nay: vừa một dòng thì giữ như
  cũ (cỡ chữ thường trông giống hệt bản cũ, có test khóa); chữ hệ thống lớn thì xuống 2 dòng (hiếm khi 3 dòng, ở màn 320pt với chữ x3),
  ngắt theo từ, nhiều từ thì không nhỏ hơn 20pt. Từ đơn không vừa vẫn thu nhỏ, không gãy giữa chữ
  (L-07). Còn sót: từ đơn rất dài như "Schedule" ở màn 320pt với chữ x3 vẫn nhỏ hơn chữ thân bài
  (khoảng 0,8 lần), không tệ hơn trước. File: `lib/widgets/ui_kit.dart`.
- **Tăng độ tương phản và Giảm chuyển động (1.5).** Khi máy bật "Tăng độ tương phản": viền và đường kẻ
  đậm lên, đạt từ 3,28:1 so với nền thẻ và nền trang ở cả 6 bảng màu (trước đó chỉ 1,22 đến 1,31:1);
  chữ phụ dùng màu chữ chính. Khi bật "Giảm chuyển động": đổi theme tức thì và bỏ hiệu ứng InkSparkle.
  Đọc cả hai cờ `reduceMotion` (iOS) và `disableAnimations` (Android), vì tài liệu Flutter ghi iOS chỉ
  bật cờ đầu. File: `lib/app.dart`, `lib/style/themes.dart`, `lib/style/tokens.dart`,
  `tool/mockup/palette_check.py`.
- **Test mới:** `test/clock_watcher_test.dart` (2 test dải báo), `test/notice_banner_app_test.dart`,
  `test/subject_color_semantics_test.dart`, `test/form_sheet_dismiss_test.dart`,
  `test/form_sheet_long_test.dart`, `test/page_header_scale_test.dart`,
  `test/page_header_normal_scale_test.dart`, `test/accessibility_settings_test.dart`. Bỏ hàm `expectNotDismissedByOutsideTap` trong
  `test/support/form_helpers.dart` (không ai gọi, và hành vi đã đổi theo ý muốn).
- **Ảnh trước/sau:** `tool/hig_review_shots_test.dart` (chạy riêng, ảnh ra `tool/redesign_out/hig_*.png`,
  thư mục này đã bị `.gitignore`).

## Đợt 02/12/2026: thời khóa biểu thật, đợt thời khóa biểu, giáo viên, mẫu giờ học

Đợt này làm theo ảnh thời khóa biểu thật của lớp 10I ("Áp dụng từ ngày 09/11/2026") và khảo sát nhỏ
về giờ học. Đặc tả: BRD 1.3 (BR-22, BR-23, BR-24, Phụ lục A). Đối chiếu app với thực tế và các điều
chưa kiểm chứng: [docs/TKB_THUC_TE_DANH_GIA.md](docs/TKB_THUC_TE_DANH_GIA.md).
Trạng thái: code đã làm xong, `flutter analyze` sạch, 601 test qua (trước đợt này 364). Giao diện
chưa chạy trên iPhone hay iPad thật.

- **Dữ liệu mẫu theo thời khóa biểu thật.** Hồ sơ mẫu vẫn là Hoàng Thu Hương, lớp 10I, THPT Triệu
  Quang Phục. Môn có tên viết tắt như học sinh vẫn viết (Lý, Văn, GDTC, QPAN, SHL...). Mỗi tiết có
  giáo viên viết tắt đúng như ảnh (chủ dự án đã đồng ý giữ nguyên). Bảng có 28 tiết, 15 môn.
  Thứ Ba, Tư, Năm không có tiết 5 buổi sáng (tan học sớm). Chiều chỉ có tiết thứ Ba và thứ Tư.
- **Đợt thời khóa biểu "áp dụng từ ngày" (BR-22).** Một hồ sơ có nhiều đợt, mỗi đợt một ngày bắt
  đầu; tuần cũ giữ lịch cũ. Đợt đầu tiên là "Áp dụng từ đầu": dữ liệu cũ thuộc đợt này, không xóa và
  không đổi ngày được. Màn hình ở Khác > Học tập > "Đợt thời khóa biểu". Ngoại lệ (nghỉ, đổi tiết,
  học bù) độc lập với đợt, thứ tự ưu tiên không đổi. Nhắc nhở, xuất PDF/ảnh dùng đợt của từng ngày.
  Mã chia sẻ chỉ mang đợt đang có hiệu lực hôm nay; nhận mã thì ghép vào đợt đó. Sao lưu mang mọi đợt.
- **Giáo viên theo tiết (BR-23).** Giáo viên gắn theo từng tiết, giáo viên của môn chỉ là mặc định.
  Biểu mẫu tiết có ví dụ "P.Anh" và dải gợi ý bấm để điền. Ô lưới tuần có thêm dòng giáo viên.
  Màn Chia sẻ có công tắc "Kèm tên giáo viên", **mặc định tắt**. Tắt thì mã như cũ. Bật thì mã vẫn là
  bản 1 (`IHUOU1`), app cũ đọc được và bỏ qua tên giáo viên. Tên giáo viên là ngoại lệ **duy nhất**
  của luật "chia sẻ không mang dữ liệu cá nhân", và chỉ khi người gửi tự bật.
- **Mẫu giờ học (BR-24).** Màn "Khung giờ các tiết" có ghi chú: giờ mặc định chỉ là gợi ý. Có năm
  mẫu: Mặc định, ra chơi 15 phút sau tiết 2, 30 phút sau tiết 2, 15 phút sau tiết 3, không ra chơi
  lớn. Chọn mẫu thì áp cho cả sáng và chiều, giữ giờ bắt đầu và số tiết hiện có, qua hộp xác nhận.
  Tiết 35 phút với tiểu học, 45 phút với THCS và THPT. Các con số mẫu lấy từ khảo sát nhỏ,
  **không phải quy định** của Bộ GD&ĐT.
- **Khung giờ mặc định của hồ sơ tiểu học** đổi sang tiết 35 phút (trước đây mọi cấp đều 45 phút).
  Hồ sơ đã tạo giữ giờ đã lưu.
- **Danh mục môn gợi ý** thêm Giáo dục địa phương (GDĐP), Chào cờ, Sinh hoạt lớp (SHL) cho THCS và
  THPT. Chuyên đề học tập (Sinh CĐHT, Hóa CĐHT) là môn người dùng tự thêm.
- **Tài liệu:** BRD nâng lên 1.3 (24 nhóm chức năng). File mới `docs/TKB_THUC_TE_DANH_GIA.md` trả lời
  câu hỏi "ra chơi 20 phút là văn hóa ở đâu": đó là giá trị mặc định do người viết app đặt, không phải
  quy định. Mẫu "hai tiết rồi ra chơi 15 đến 30 phút sau tiết 2" gặp ở 15 trên 17 trường công lập
  trong tập thu thập (mẫu nhỏ, nghiêng về TP.HCM).

### Sửa theo bản đánh giá độc lập (02/12/2026)

Bản đánh giá nằm ở `docs/audit/AUDIT_2026-12-02.md`. Mỗi điểm dưới đây đã đối chiếu với code
rồi mới sửa, và có test trong `test/review_fixes_test.dart`, `test/clock_watcher_test.dart`,
`test/store_test.dart`.

- **F-01 mã tiết trùng khi chép ngày.** Tiết chép ra nhận mã mới. Dữ liệu cũ đã có mã trùng
  được vá khi nạp (giữ đủ tiết, chỉ đổi mã), nên xóa một tiết không còn kéo theo tiết khác.
- **F-02 nhắc nhở cạn và màn Hôm nay đứng ở ngày cũ.** App xếp lại lời nhắc khi mở lại từ nền
  sau hơn một giờ và khi qua nửa đêm; màn Hôm nay và Lịch học tự nhảy sang ngày mới.
  iOS không cho app tự chạy ở nền, nên việc xếp lại chỉ xảy ra khi người dùng mở app.
- **F-03 nhắc kiểm tra đến sau giờ thi.** Chọn "nhắc trước 0 ngày" thì nhắc trước giờ thi 60
  phút, hoặc 6:30 nếu chưa có giờ thi, thay vì 19:00.
- **F-04, F-05 đồ cần mang.** Không hiện vào ngày nghỉ cả ngày, không hiện đồ của môn không có
  tiết hôm đó (tuần B, tiết bị nghỉ). Nút "Gợi ý" chỉ lấy môn của đợt thời khóa biểu đang dùng.
- **F-06 dữ liệu sai bị đổi thành dữ liệu khác.** Kiểu tuần, ngày cuối của ngoại lệ, loại kiểm
  tra, trạng thái bài tập, kiểu lặp: có khóa mà sai thì bỏ bản ghi. Khối lớp vẫn kẹp 1..12 (có
  chủ đích, ghi trong `CLAUDE.md`).
- **F-07 xóa dữ liệu còn sót bản dự phòng.** Xóa toàn bộ nay xóa cả `ihuou.data.v1.bak`.
- **F-08, F-09 lưu lỗi hoặc dữ liệu hỏng không báo.** Có dòng báo ở đáy màn hình.
- **F-10 file quá lớn.** Kiểm kích thước trước khi đọc: sao lưu tối đa 25 MB, mã chia sẻ 1 MB.
- **F-12 màu dấu tích khi chọn màu môn** chỉnh theo màu ô.

### Nhắc thông báo: nhắc mọi hồ sơ, kiểm lại đường đặt giờ (02/12/2026)

Chủ dự án quyết định: nhắc cho **mọi hồ sơ** (phụ huynh hay tạo hồ sơ cho nhiều con), và dữ liệu mẫu
ở bản tiếng Anh vẫn là tiếng Việt. Kèm theo là kiểm lại xem nhắc thông báo có chạy thật không, có đối
chiếu với app MemoMate của chủ dự án (đã phát hành, nhắc chạy tốt).

- **Nhắc mọi hồ sơ (BR-07).** Trước đây chỉ hồ sơ đang mở được nhắc. Nay mọi hồ sơ trên máy được nhắc
  theo cài đặt riêng của từng hồ sơ. 60 chỗ thông báo dùng chung cả máy, thứ tự ưu tiên giữ nguyên.
  Từ hai hồ sơ trở lên, tiêu đề thông báo có tên hồ sơ ("Bình · Sắp tới tiết Toán"). Màn Nhắc nhở có
  ghi chú nói rõ điều này. Một hồ sơ thì thông báo gọn như cũ.
- **Sửa lỗi thật khi đối chiếu với MemoMate:** `AppDelegate.swift` thiếu dòng đặt
  `UNUserNotificationCenter.current().delegate`. Thiếu dòng này thì iPhone **không hiện** thông báo
  khi app đang mở. MemoMate có dòng này. Đã thêm.
- **Nút "Gửi thông báo thử"** ở màn Nhắc nhở: một thông báo hiện ngay và một thông báo hẹn sau 1 phút,
  đi đúng đường đặt giờ của lời nhắc thật. Thấy cả hai nghĩa là nhắc chạy trên máy đó.
- **Đổi ngôn ngữ của máy** thì lời nhắc được xếp lại (trước đây thông báo đã xếp vẫn giữ ngôn ngữ cũ).
- **Dữ liệu mẫu tiếng Việt ở bản tiếng Anh: giữ nguyên** theo quyết định của chủ dự án (F-40).
- **Chưa kiểm chứng:** chưa có Xcode, chưa chạy trên iPhone thật. Test trên Windows chỉ chứng minh
  phần tính kế hoạch, chữ trong thông báo và việc gọi đúng hàm. Việc iPhone có hiện thông báo hay
  không chỉ biết được khi bấm nút "Gửi thông báo thử" trên máy thật.
- **Đã nâng gói thông báo** `flutter_local_notifications` từ 18.0.1 lên 23.0.4 (và `timezone` 0.10 lên
  0.11.2), cùng bản với MemoMate. Máy này không tải được gói phụ `flutter_local_notifications_windows`
  4.0.1 từ pub.dev, nên chủ dự án tải giúp; mã SHA-256 của file khớp với pub.dev. Mã gọi plugin đã sửa
  theo cách gọi mới (`initialize`, `show`, `zonedSchedule` dùng tham số có tên). Lời nhắc dùng
  `cancelAllPendingNotifications`: chỉ hủy lời nhắc chưa nổ, không xóa thông báo đã hiện mà người dùng
  chưa đọc (trước đây mỗi lần tích một bài tập là xóa hết). Bản 23 có `PrivacyInfo.xcprivacy` riêng.
  analyze sạch, 448 test qua, build web chạy được. **Chưa biên dịch iOS**: Codemagic là lần đầu.
- **Không thêm `flutter_timezone`** (MemoMate có dùng): iHuou đặt giờ theo mốc UTC nên mốc nổ thông báo
  như nhau, không cần đọc tên múi giờ của máy.

### Màn hình chờ lúc mở app đổi sang icon mới (02/12/2026)

- **Lỗi:** icon ngoài màn hình chính đã đổi sang hươu linh vật từ 30/11, nhưng **màn hình chờ lúc mở app**
  (launch screen) vẫn là hươu trắng đơn sắc của bản cũ. Hai nơi không khớp nhau.
- **Sửa:** ba ảnh `LaunchImage*.png` được làm lại từ `assets/icon/icon.png` (cùng icon mới, bo góc như icon
  iOS). Kích thước giữ nguyên 168×185 pt nên `LaunchScreen.storyboard` và `Contents.json` không đổi.
  Màu nền màn hình chờ giữ xanh lá đậm như cũ.
- Công cụ: `tool/make_launch_image.py`. Làm lại icon thì chạy `tool/make_app_icon.py` rồi chạy file này.
- **Chưa kiểm chứng:** chưa xem được trên iPhone thật. iPhone hay giữ lại màn hình chờ cũ trong bộ nhớ
  đệm: nếu sau khi cài bản mới vẫn thấy hươu trắng, xóa app rồi cài lại, hoặc khởi động lại máy.
- Android chưa làm: màn hình chờ Android vẫn là nền trắng mặc định (Android không nằm trong phạm vi phát hành).

### Ảnh App Store dùng ảnh avatar của chủ dự án (03/12/2026)

- Chủ dự án chọn dùng ảnh khuôn mặt của mình làm avatar hồ sơ mẫu trong ảnh store, và **đồng ý để ảnh
  nằm trong repo GitHub công khai**.
- 6 ảnh số 1 (iPhone 6.9", iPhone 6.3", iPad 13" × tiếng Việt, tiếng Anh) đã thay. 30 ảnh còn lại không
  đổi, vì avatar chỉ hiện ở trang chủ. `check_shots.py`: 0 lỗi.
- Avatar đi đúng đường của app (giải mã, cắt, lưu PNG 384×384), không dựng riêng cho ảnh chụp.
- `tool/screenshots_test.dart` có thêm biến `AVATAR_SRC` (và `RAW_DIR`); `tool/make_store_shots.py` có
  thêm `STORE_SHOTS_RAW`, `STORE_SHOTS_OUT`. Không đặt biến thì mọi thứ như cũ (hình linh vật).
- Ảnh gốc khuôn mặt (2048×2048) vẫn nằm ngoài repo. Ảnh thô chứa mặt nằm trong thư mục đã bị `.gitignore`.
- Bản ảnh cũ (hình linh vật) sao lưu ở `D:\WORK\AI\tools\tmp\store-shots-backup-0212\`.
- Chưa đẩy lên GitHub. Đẩy rồi thì lịch sử git giữ ảnh mặt vĩnh viễn, kể cả khi sau này xóa file.

### Trang chủ hiện tên giáo viên (03/12/2026)

- **Lỗi:** tên giáo viên (BR-23) đã hiện ở Lịch học > Ngày và ở lưới tuần, nhưng **Trang chủ > "Lịch hôm
  nay" thì chỉ có giờ và phòng**. Hai màn hiển thị cùng một tiết mà không khớp nhau.
- **Sửa:** dòng phụ của mỗi tiết ở Trang chủ nay là giờ · phòng · giáo viên (cùng thứ tự với thẻ ở Lịch
  học > Ngày). Tiết không ghi giáo viên thì không hiện gì thêm. Tên giáo viên là chữ người dùng nhập nên
  không dịch.
- Test: `test/today_teacher_test.dart` (2 test). 450 test qua.
- 6 ảnh store số 1 đã chụp lại để có tên giáo viên (30 ảnh còn lại không đổi).

### Sửa theo bản kiểm tra lại ngày 03/12/2026

Trạng thái: `flutter analyze` sạch, **601 test qua** (trước đợt này 450), `flutter build web` chạy được.
Mỗi mục ghi rõ: **đã sửa** / **đã đúng sẵn** / **chưa làm** và vì sao.

**Nhắc thông báo (nhóm A).** Không mục nào dưới đây chứng minh thông báo chạy trên iPhone. Chỉ chủ dự án
kiểm được, bằng nút "Gửi thông báo thử".

- **A1. Đã sửa.** Khôi phục sao lưu xin quyền thông báo khi có hồ sơ bật nhắc. Không hỏi nếu mọi nhắc đều tắt.
  Test: `test/permission_state_test.dart`.
- **A2. Đã sửa.** Mở app và mỗi lần app quay lại từ nền chỉ ĐỌC quyền (`checkPermissions`), không hiện hộp xin
  quyền. Màn Nhắc nhở hiện khung cảnh báo và nút "Mở Cài đặt" khi đang bật nhắc mà iPhone chưa cho phép.
  iPhone gộp "đã từ chối" và "chưa từng hỏi" thành một kết quả nên không tách được hai trường hợp; khung
  cảnh báo hiện cho cả hai. Test ba trạng thái: đã cho phép, chưa được phép, máy không đọc được.
- **A3. Đã sửa.** Lỗi đặt nhắc không còn bị nuốt im lặng: app vẫn không crash, nhưng ghi lại lần lỗi gần nhất
  (số nhắc lỗi, thông điệp lỗi đã cắt ngắn) và hiện một dòng nhỏ ở cuối màn Nhắc nhở. Dòng này chỉ có số
  lượng và thông điệp của hệ điều hành, không có tên hay nội dung của học sinh.
- **A4. Đã sửa phần tài liệu, chưa kiểm được phần mã iOS.** Đã rà mọi lệnh gọi gói thông báo 23
  (`initialize`, `show`, `zonedSchedule`, `cancelAllPendingNotifications`, `requestPermissions`,
  `checkPermissions`) và `docs/APP_STORE.md` có từng bước bấm: Codemagic `ios-check`, build TestFlight, cài,
  bấm "Gửi thông báo thử", và bảng đối chiếu kết quả (thấy hai, thấy một, không thấy). **Chưa biên dịch iOS lần
  nào**: Codemagic là lần đầu.

**Giao diện (nhóm B).**

- **B1. Đã sửa.** Thẻ ở Trang chủ ghi "Đang học: Toán, đến 10:30" khi tiết đang diễn ra, ghi "Tiếp theo: Toán lúc
  9:45" khi đang ra chơi hoặc chưa vào học. Test: `test/today_banner_test.dart` (9:50, 9:42, 6:30, 9:45, 10:30).
- **B2. Đã sửa.** Dữ liệu mẫu khớp thời khóa biểu: kiểm tra Văn thứ Ba tiết 4 lúc 9:45, kiểm tra giữa kỳ Toán thứ
  Năm tiết 4 lúc 9:45, hạn bài Lý rơi vào ngày có tiết Lý. Ngày được tính tới ngày đầu tiên môn đó có tiết, nên
  đúng với mọi ngày chạy. Test chạy với 14 "hôm nay" khác nhau: `test/sample_data_consistency_test.dart`.
- **B3. Đã sửa.** Bảng tuần có mép mờ và mũi tên ở cạnh còn cột để vuốt (`HorizontalScrollHint`), nhãn VoiceOver
  "Vuốt ngang để xem các ngày còn lại". Ảnh store số 3 của iPhone đổi câu thành "Cả tuần học, vuốt là thấy" (vi)
  và "Your whole week, just swipe" (en). iPad giữ câu cũ.
- **B4. Đã sửa.** Hóa là bình thí nghiệm, Lý là tia điện, Sinh giữ nguyên. Môn Địa không còn nhận icon của Lý
  (chữ "địa lí" chứa "lí").
- **B5. Đã sửa.** Hai nút chỉ có hình nay có chữ ngắn cạnh icon: "Chép ngày" (Lịch học) và "Lịch thi" (Việc cần
  làm). Chữ to từ 1,5 lần trở lên thì quay về nút tròn để thanh tiêu đề không tràn. Tooltip và nhãn VoiceOver
  vẫn là câu đầy đủ.
- **B6. Đã sửa.** Màn Chia sẻ: chọn cách gửi, rồi công tắc giáo viên, rồi nút "Sao chép mã" ngay bên dưới. Khối mã
  thu còn 3 dòng, có nút "Xem toàn bộ mã". Đoạn mở đầu bỏ ý riêng tư trùng với khung ổ khóa. Nội dung mã không đổi.
- **B7. Đã sửa.** Màn Chọn giao diện có ghi chú "hai ô Sáng và Tối chỉ để xem trước, app tự sáng hay tối theo cài
  đặt của iPhone", và Khu rừng nhỏ có nhãn "Mặc định".
- **B8. Đã sửa.** Bài kiểm tra có màu riêng (tím nhạt khi sáng, chàm đậm khi tối), lấy từ token theme
  (`exam`, `onExam`), không dùng chung vàng "đang học". Test tương phản ở cả 3 theme, sáng và tối.
- **B9. Đã sửa.** Ô không có tiết của bảng tuần để trống (chỉ viền nhạt), bỏ chữ "Tiết trống"; VoiceOver vẫn đọc
  "Tiết trống" và ô vẫn bấm được để thêm tiết. Ô rộng (iPad, từ 128pt) dùng chữ to hơn một cấp. iPhone SE chữ 2,0
  không tràn.

**Lỗi cũ trong audit (nhóm C).**

- **F-11, F-31, F-32, F-33. Đã sửa trong mã, CHƯA biên dịch được.** `AppDelegate.swift` (PHPicker): thu nhỏ ảnh
  thẳng từ file bằng `CGImageSourceCreateThumbnailAtIndex` (không nạp ảnh cỡ gốc), ảnh đã chọn mà không đọc được
  thì báo lỗi chứ không coi như Hủy, vuốt xuống đóng bộ chọn thì nhả trạng thái "busy", ảnh trong suốt được đặt
  lên nền trắng trước khi mã hóa JPEG. Mã Swift chưa từng được biên dịch, và máy Windows không có test cho nó:
  đây là phần phải kiểm trên Codemagic và iPhone thật.
- **F-13. Đã sửa.** `format` không phải số nguyên dương thì báo không đọc được (trước đây coi là bản 1). Thiếu
  hẳn khóa vẫn là bản 1.
- **F-14. Đã sửa.** Khôi phục ghi ảnh đại diện vào chỗ tạm, chỉ đổi thành ảnh thật sau khi dữ liệu đã lưu xong. Lưu
  lỗi thì bỏ ảnh tạm, máy giữ cả dữ liệu cũ lẫn ảnh cũ.
- **F-15. Đã sửa.** Đọc dữ liệu lỗi thì lần ghi đầu tiên đọc lại trước khi ghi: vẫn lỗi thì từ chối ghi, đọc được và
  có dữ liệu thì chép sang bản dự phòng rồi mới ghi.
- **F-16. Đã sửa.** Hai hồ sơ hoặc hai môn trùng mã khi đọc hoặc nhập thì giữ bản đầu.
- **F-17. Đã sửa.** Năm học kết thúc trước ngày bắt đầu bị bỏ, giống học kỳ.
- **F-19. Đã sửa trong mã, chưa test được phần gọi.** File sao lưu, file chia sẻ, PDF và ảnh xuất bị xóa sau khi
  bảng chia sẻ đóng (`deleteTempFile`, trong `finally`). Test khóa hàm xóa; việc ba màn hình gọi nó sau bảng chia sẻ
  thật của iPhone chỉ kiểm bằng đọc code.
- **F-28. Đã sửa.** Mã có hai tiết cùng ô thì giữ tiết đầu, nên nhập kiểu "Thay thế" không ghi đôi.
- **F-29. Đã sửa.** Mã `IHUOU2:` trở lên báo "cần cập nhật app" thay vì "chép thiếu một đoạn".
- **F-30. Đã sửa.** Giới hạn khi đọc mã: tên 100 ký tự, tên viết tắt 40, 100 môn, 100 khung giờ, 1000 tiết, 300
  giáo viên, mã tối đa 1 MB; màu phải nằm trong 32 bit. Vượt thì bỏ cả mã, không cắt.
- **F-35. Đã sửa.** Icon "đã soạn" ở Đồ cần mang dùng màu chính của theme thay cho xanh lá cố định.
- **F-36. Đã sửa.** Thanh thẻ dưới không còn cao cố định 72: lớn dần theo cỡ chữ, tối đa tới 1,3 lần như nhãn của nó.
- **F-38. Đã sửa.** Nhãn VoiceOver của nút tích bài tập và đồ dùng có tên mục; ô ngày ở Hôm nay đọc đủ ngày.

### Khung giờ mặc định có truy bài (03/12/2026)

Theo giờ học chủ dự án đưa. Đặc tả: BRD 1.5, mục 25.11. `flutter analyze` sạch, 747 test qua
(thêm `test/bell_defaults_test.dart`). Chưa chạy trên iPhone thật.

- **Khung giờ mặc định mới** cho hồ sơ THCS, THPT tạo mới: sáng truy bài 7:00, tiết 1 lúc 7:15,
  5 tiết, tan 11:30; chiều truy bài 14:00, 3 tiết, tan 16:45. Ra chơi 5 phút, riêng sau tiết 2
  buổi sáng 15 phút và sau tiết 2 buổi chiều 10 phút. Tiểu học giữ khung cũ (tiết 35 phút). Hồ
  sơ đã tạo giữ giờ đã lưu.
- **Truy bài** là phần mới của mỗi buổi, không phải tiết: không xếp môn, không nhắc, thẻ "Đang
  học" không hiện lúc truy bài. Sửa số phút ở màn sửa khung giờ; bản xem trước có dòng "Truy bài".
- **Hồ sơ mẫu và 36 ảnh App Store** dùng khung giờ này. Ảnh chụp lúc 10:00 (tiết 4 Toán
  9:55-10:40). Bản ảnh cũ sao lưu ở `D:\WORK\AI\tools\tmp\store-shots-backup-0312-bell\`.

### Sửa theo bản kiểm tra khung giờ (04/12/2026)

Đặc tả: BRD 1.6, mục 25.12. `flutter analyze` sạch, 757 test qua (thêm
`test/bell_review_fixes_test.dart`). Chưa chạy trên iPhone thật.

- **F25-01, F25-03, F25-04.** Bảng tuần, file PDF/ảnh xuất, biểu mẫu tiết và biểu mẫu ngoại lệ lấy
  số tiết từ mọi khung giờ của hồ sơ, và giờ theo khung giờ của từng ngày. Các ngày khác giờ nhau
  thì mỗi ô tự ghi giờ.
- **F25-02.** Hộp sửa tiết có dòng "Giờ bắt đầu": tự tính hoặc sửa tay, có nút "Tính lại tự động".
- **F25-05.** Lưu khung giờ hoặc đổi khung "đang dùng" mà làm tiết trong 7 ngày tới mất giờ thì hỏi trước.
- **F25-08.** Câu xác nhận "Khôi phục mặc định" nói rõ sẽ xóa các khung giờ đã tạo.
- **F25-09.** Màn chọn mẫu có nút "Tùy chỉnh".
- **F25-10.** Tiếng Anh gọi truy bài là "Pre-class review"; "Homeroom" chỉ còn là Sinh hoạt lớp.
- **F25-11.** Gõ sai số (chữ cái, ngoài khoảng) thì báo lỗi dưới ô, hộp không đóng.
- **F25-15.** Ảnh App Store chụp đúng 9:41; thẻ ghi "Đang học: Hóa học". 36 ảnh đã làm lại,
  `check_shots.py` 0 lỗi. Bản cũ sao lưu ở `D:\WORK\AI\tools\tmp\store-shots-backup-0412\`.

### Quyết định của chủ dự án về BR-25 (04/12/2026)

Đặc tả: BRD 1.7, mục 25.13. `flutter analyze` sạch, 770 test qua (thêm
`test/bell_decisions_test.dart`, 13 test). Chưa chạy trên iPhone thật.

- **F25-12. Đã làm.** Giữ cả hai tính năng. "Mẫu giờ học" đổi tên thành "Kiểu ra chơi" ("Break
  patterns"). Nút "Chọn từ mẫu" đổi thành "Chọn mẫu theo cấp, miền, mùa". Hồ sơ đang dùng Khung giờ
  theo trường thì có dòng giải thích vì sao "Kiểu ra chơi" bị ẩn.
- **F25-13. Đã làm.** Mã chia sẻ lấy giờ từ khung giờ chung (theo mốc đổi mùa, hoặc khung đang dùng),
  bỏ qua khung gán riêng cho thứ. Định dạng mã và `IHUOU1` không đổi.
- **F25-07. Đã làm.** Giữ cách bỏ cả khung giờ hỏng (kèm mốc và gán theo thứ trỏ tới nó); BRD sửa
  theo. Mở app hoặc khôi phục sao lưu mà phải bỏ khung giờ thì có dòng báo ở đáy màn hình
  (`AppNotice.bellDropped`, thêm ở cuối enum).
- **F25-06. Đã làm.** Giới hạn 30 tiết mỗi buổi và 600 phút là hằng số dùng chung khi lưu và khi
  đọc. Đủ 30 tiết thì nút "Thêm tiết" tắt, có câu giải thích.
- **F25-14. Đã làm.** `setPeriods` không ghi khi hồ sơ có khung giờ theo trường (trả `false`).
- **F25-21. Không làm, theo quyết định của chủ dự án:** lời nhắc tối hôm trước không nêu giờ truy bài.
- **Kiểm B25-L-10 (chưa sửa, chờ quyết định):** nhập mã không dùng giờ của người gửi, vì mọi hồ sơ
  đều có sẵn khung giờ. Màn Nhận không hứa nhận giờ.
- Ảnh App Store không đổi: các chữ vừa sửa không nằm trong 6 ảnh store.

### Chưa làm trong đợt này

- Nhập thời khóa biểu từ ảnh (OCR, BR-09) vẫn để bản sau.
- Tiết trống cuối buổi (tan học sớm) vẫn hiện là "Tiết trống". Chưa quyết cách hiển thị.
- Việc học sinh chụp ảnh thời khóa biểu gửi nhóm lớp chưa có nguồn kiểm chứng.

## 1.0.0 (bản gửi duyệt) — 01/12/2026

Bản đầu tiên gửi Apple duyệt. Làm theo BRD phiên bản 1.2 (Giai đoạn 1), nhưng
phạm vi bản 1 **hẹp hơn BRD**: xem mục "Chưa có trong bản này" bên dưới.

### Có gì

- **Bốn thẻ: Trang chủ, Lịch học, Việc cần làm, Khác.** Trên iPad có thanh bên
  và chia hai cột khi xoay ngang.
- **Hồ sơ học sinh (BR-01).** Nhiều hồ sơ trên cùng một máy, mỗi hồ sơ có thời
  khóa biểu, bài tập và giao diện riêng. Không bắt nhập tên thật.
- **Ảnh đại diện hồ sơ (BR-21).** Mặc định là khuôn mặt linh vật theo giao
  diện. Người dùng chọn ảnh từ thư viện bằng bộ chọn ảnh của iOS (app không xin
  quyền Thư viện ảnh, không dùng Camera), cắt khung vuông hoặc tròn, lưu 384×384
  PNG ngay trên máy. Thay, xóa (có hỏi xác nhận) và quay về ảnh mặc định bất cứ
  lúc nào. Xóa hồ sơ hoặc xóa toàn bộ dữ liệu thì xóa luôn ảnh. File sao lưu có
  thể kèm ảnh (công tắc "Kèm ảnh đại diện", mặc định bật). Mã chia sẻ, file
  chia sẻ, PDF và ảnh xuất **không bao giờ** mang ảnh đại diện.
- **Thời khóa biểu tuần (BR-02, BR-03).** Xếp môn vào từng tiết, từng buổi.
  Khung giờ sửa được theo cấp học.
- **Ngoại lệ lịch học (BR-04).** Nghỉ cả ngày, nghỉ một buổi, nghỉ một tiết,
  đổi tiết, học bù. Ngoại lệ lưu riêng, **không sửa thời khóa biểu gốc**, nên
  bỏ ngoại lệ là lịch trở lại như cũ.
- **Bài tập (BR-05).** Nằm chung với kiểm tra trong thẻ Việc cần làm, gộp theo
  hạn nộp (quá hạn, sắp đến hạn, tuần này, về sau, đã xong). Lọc được Tất cả,
  Bài tập hoặc Kiểm tra. Đánh dấu đã làm. Chưa có kiểu xem riêng theo môn.
- **Kiểm tra và thi (BR-06).** Năm loại, kèm phòng thi, giờ thi và nội dung ôn.
- **Nhắc nhở (BR-07).** Nhắc trước tiết học, lịch ngày mai, bài tập đến hạn,
  lịch kiểm tra, và khi lịch có thay đổi. Lời nhắc tạo ngay trên máy, không gửi
  gì ra Internet.
- **Chia sẻ thời khóa biểu (BR-11, BR-12).** Bằng chuỗi mã `IHUOU1:` hoặc file.
  Nội dung chia sẻ **chỉ chứa môn học, khung giờ và các tiết**; tên, lớp,
  trường, ghi chú riêng, ảnh đại diện không đi theo. Người nhận xem trước rồi
  mới xác nhận nhập.
- **Năm học và học kỳ (BR-14).**
- **Tuần A/B và tuần chẵn lẻ (BR-15).**
- **Lịch riêng (BR-17).** Học thêm, câu lạc bộ, việc cá nhân, có lặp lại.
- **Đồ dùng cần mang (BR-18).** Gắn theo môn hoặc theo thứ; dấu đã xếp tự bỏ
  khi sang ngày mới.
- **Sao lưu và phục hồi (BR-19).** Xuất ra file JSON, xem trước rồi mới nhập.
- **Ba giao diện (BR-20).** Khu rừng nhỏ (mặc định), Vườn hoa xinh, Nhà thám
  hiểm. Mỗi giao diện có bản sáng và tối theo cài đặt iPhone. Nền đặc, không có
  kính mờ. Lưu theo từng hồ sơ, không giới hạn theo giới tính hay cấp học.
- **Hai ngôn ngữ.** Tiếng Việt và tiếng Anh, khoảng 450 câu giao diện, dịch theo
  cách nói của nhà trường Việt Nam. Nội dung người dùng nhập không bị dịch.
- **Xuất PDF và ảnh thời khóa biểu.** Qua bảng chia sẻ của iPhone; nút "Lưu
  hình ảnh" cần quyền thêm ảnh vào thư viện (không đọc thư viện).

### Chưa có trong bản này

- **Widget màn hình chính (BR-08).** Không có. Mã Swift còn để trong repo cho
  bản sau, nhưng chưa gắn vào Xcode và gói `home_widget` đã gỡ.
- **Mã QR (BR-10, BR-11).** Tạm tắt ở mọi nơi vì app chưa có máy quét.
- **Chụp ảnh thời khóa biểu để app tự đọc (OCR, BR-09).** Để bản sau.
- **Trang web xem trước khi chia sẻ qua Internet (Smart Share, BR-10).** Hiện
  chỉ chia sẻ bằng chuỗi mã và file.
- **Kính mờ.** Đã bỏ hẳn, giao diện dùng nền đặc.

### Ghi chú kỹ thuật

- Flutter 3.50, dùng `package:material_ui/material_ui.dart` (Flutter 3.50 đã
  khai tử `package:flutter/material.dart`).
- Giao diện nền đặc, góc bo kiểu iOS (`RoundedSuperellipseBorder`). Không còn
  hiệu ứng kính mờ; lớp `GlassSurface` giữ tên cũ nhưng không làm mờ nữa.
- Dữ liệu lưu bằng `shared_preferences`, một khóa JSON duy nhất
  (`ihuou.data.v1`). Không tài khoản, không máy chủ.
- iOS 15.0 trở lên. Hỗ trợ cả iPhone và iPad.
- Lỗi Apple ITMS-90683 (quyền Ảnh/Camera) đã sửa: gói `file_picker` kéo theo mã
  chọn ảnh nên được thay bằng `file_selector`. `Info.plist` chỉ còn khóa
  `NSPhotoLibraryAddUsageDescription` cho nút "Lưu hình ảnh". Thêm khóa
  `ITSAppUsesNonExemptEncryption` = false và `CFBundleLocalizations` (en, vi).
- Số tuần học đếm từ ngày khai giảng của năm học đang dùng (chưa có năm học thì
  vẫn dùng số tuần quốc tế).
- Dọn khóa dịch không dùng (482 xuống 433 khóa ở thời điểm 30/11, chưa tính khóa
  của ảnh đại diện).
- 364 test tự động (01/12), trước đợt này là 231. `flutter analyze` sạch và
  `flutter build web` chạy được ở lần kiểm 01/12.
- App chưa được thử trên iPhone hay iPad thật.

### Đợt rà soát 30/11 và 01/12

Ba vòng kiểm tra độc lập về biểu mẫu, bố cục, chữ và logic dữ liệu. Tóm tắt
chung: báo lỗi ngay dưới ô sai, xin quyền thông báo đúng lúc, xóa môn thì xóa
luôn tiết của môn, chặn chép lịch từ ngày trống, kiểm tra chồng giờ, vùng bấm
tối thiểu 44pt, lịch tuần iPad đủ cột. Chi tiết xem `VIEC_CON_DO.md` mục 3.

Đợt rà soát toàn dự án ngày 01/12 tìm thêm và sửa các lỗi sau (đều có test):

- **Cộng ngày sai ở nơi có giờ mùa hè.** `DateKey.addDays` cộng 24 giờ vào giờ máy nên
  ngày chuyển giờ bị trùng hoặc mất một ngày. Giờ tính theo ngày lịch (UTC).
- **Dữ liệu sai bị đổi thành dữ liệu khác.** Loại thay đổi lịch lạ không còn bị hiểu là "nghỉ
  cả ngày". Học bù có số tiết hỏng, buổi học lạ và ngày đầu tuần ngoài 1..7 nay bị bỏ hoặc
  dùng mặc định, không còn bị kẹp thành giá trị khác.
- **Mã chia sẻ kiểm chặt hơn.** Số tiết 1..30, giờ hợp lệ, buổi và kiểu tuần sai thì bỏ tiết.
- **Tuần chẵn/lẻ sai quanh Tết Dương 2027.** Năm 2026 có 53 tuần ISO nên hai tuần liên tiếp
  cùng là "Tuần A". Giờ luân phiên liên tục từ mốc 29/12/2025.
- **Dữ liệu hỏng không còn bị ghi đè mất.** Chuỗi lưu hỏng được chép sang khóa dự phòng
  `ihuou.data.v1.bak` trước khi app mở với dữ liệu rỗng.
- **Một lời nhắc lỗi không còn làm mất cả loạt.** Mỗi lời nhắc được đặt riêng; lời nhắc "ngày
  mai" thiếu giờ không còn ghi "bắt đầu lúc .".
- **Bấm nhanh nhiều lần không làm lời nhắc bị thiếu.** Các lần ghi dữ liệu và đặt nhắc xếp
  hàng nối nhau.
- **Nút không còn kẹt khi lưu lỗi** ở màn Khôi phục và màn Nhận thời khóa biểu.
- **Hộp xin quyền thông báo** hiện ngay sau khi tạo hồ sơ đầu tiên (hoặc xem thử bằng dữ liệu
  mẫu). Trước đó hàm xin quyền có nhưng không ai gọi.
- Các test phụ thuộc ngày chạy (bị bỏ qua vào cuối tuần) nay chạy mọi ngày.

### Lỗi đã tìm thấy và sửa khi làm bản này

Ghi lại vì cả bốn đều là loại dễ lặp lại:

- **App văng ở mọi màn hình có `AppBar` khi chạy tiếng Việt.**
  `flutter gen-l10n` sinh ra danh sách bộ dịch lấy từ `flutter_localizations`,
  nhưng widget của app lấy từ `material_ui`, mà gói này khai báo kiểu
  `MaterialLocalizations` **riêng**. Hai kiểu trùng tên nhưng khác nhau nên
  không khớp. Sửa ở `lib/app.dart`.
- **Dữ liệu sai bị "kẹp" về khoảng hợp lệ thành ra tự bịa dữ liệu.** Một tiết
  lưu `weekday: 99` bị kẹp thành `7`, tức là tiết học tự nhảy sang Chủ nhật.
  Giờ sai khoảng thì bỏ bản ghi.
- **Chuỗi JSON hỏng làm app văng khi mở.** `AppStore.decode` chưa bắt lỗi của
  `jsonDecode`, trái với BRD 8.3.
- **Nhãn trạng thái tràn ra ngoài ô lịch khi chạy tiếng Anh.** Chữ tiếng Anh
  dài hơn tiếng Việt ("Cancelled" so với "Nghỉ"). Chỉ lộ ra vì bộ ảnh giới
  thiệu được chụp ở cả hai ngôn ngữ.
