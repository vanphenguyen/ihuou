# Lịch sử thay đổi

Ghi theo ngày, mới nhất ở trên. Số phiên bản dùng dạng `x.y.z+build`, trong đó
`build` do Codemagic tự sinh theo giờ UTC.

## 1.0.0 — 29/11/2026

Bản đầu tiên, làm theo BRD phiên bản 1.1 (Giai đoạn 1).

### Có gì

- **Hồ sơ học sinh (BR-01).** Nhiều hồ sơ trên cùng một máy, mỗi hồ sơ có thời
  khóa biểu, bài tập và giao diện riêng. Không bắt nhập tên thật.
- **Thời khóa biểu tuần (BR-02, BR-03).** Xếp môn vào từng tiết, từng buổi.
  Khung giờ sửa được theo cấp học.
- **Ngoại lệ lịch học (BR-04).** Nghỉ cả ngày, nghỉ một buổi, nghỉ một tiết,
  đổi tiết, học bù. Ngoại lệ lưu riêng, **không sửa thời khóa biểu gốc**, nên
  bỏ ngoại lệ là lịch trở lại như cũ.
- **Bài tập (BR-05).** Xem theo hạn nộp hoặc theo môn, đánh dấu đã làm, cảnh
  báo quá hạn.
- **Kiểm tra và thi (BR-06).** Năm loại, kèm phòng thi, giờ thi và nội dung ôn.
- **Nhắc nhở (BR-07).** Nhắc trước tiết học, lịch ngày mai, bài tập đến hạn,
  lịch kiểm tra, và khi lịch có thay đổi. Lời nhắc tạo ngay trên máy, không gửi
  gì ra Internet.
- **Widget màn hình chính (BR-08).** Xem nhanh lịch hôm nay mà không mở app.
  Cần một bước làm tay trong Xcode, xem `docs/IOS_WIDGET.md`.
- **Chia sẻ thời khóa biểu (BR-11, BR-12).** Qua mã QR hoặc file. Chuỗi chia sẻ
  **chỉ chứa môn học, khung giờ và các tiết**; tên, lớp, trường, ghi chú riêng
  không đi theo.
- **Năm học và học kỳ (BR-14).**
- **Tuần A/B và tuần chẵn lẻ (BR-15).**
- **Lịch riêng (BR-17).** Học thêm, câu lạc bộ, việc cá nhân, có lặp lại.
- **Đồ dùng cần mang (BR-18).** Gắn theo môn hoặc theo thứ; dấu đã xếp tự bỏ
  khi sang ngày mới.
- **Sao lưu và phục hồi (BR-19).** Xuất ra file JSON, xem trước rồi mới nhập.
- **Tám giao diện (BR-20).** Lưu theo từng hồ sơ. Không giới hạn theo giới tính
  hay cấp học.
- **Hai ngôn ngữ.** Tiếng Việt và tiếng Anh, 400+ câu, dịch theo cách nói của
  nhà trường Việt Nam. Nội dung người dùng nhập không bị dịch.
- **Xuất PDF thời khóa biểu.**

### Chưa có trong bản này

- **Chụp ảnh thời khóa biểu để app tự đọc (BR-09).** Để bản sau.
- **Trang web xem trước khi chia sẻ qua Internet (BR-10).** Hiện chỉ chia sẻ
  bằng mã QR và file.

### Ghi chú kỹ thuật

- Flutter 3.50, dùng `package:material_ui/material_ui.dart` (Flutter 3.50 đã
  khai tử `package:flutter/material.dart`).
- Giao diện theo kiểu iOS 26 "Liquid Glass": góc bo squircle
  (`RoundedSuperellipseBorder`), nền kính mờ tự làm, không dùng gói ngoài nào
  cho hiệu ứng kính.
- Dữ liệu lưu bằng `shared_preferences`, một khóa JSON duy nhất
  (`ihuou.data.v1`). Không tài khoản, không máy chủ.
- iOS 15.0 trở lên. Hỗ trợ cả iPhone và iPad.
- 153 test tự động. `flutter analyze` sạch.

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
