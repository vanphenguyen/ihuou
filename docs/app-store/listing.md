# Nội dung trang App Store cho iHuou

Sao chép từng ô dưới đây vào App Store Connect > app iHuou. Mỗi giá trị nằm trong một khung có nút sao
chép ở góc, bấm nút đó để chép đúng nguyên văn, đừng gõ lại tay.

Tiếng Anh là ngôn ngữ chính. Tiếng Việt thêm bằng ô chọn ngôn ngữ ở góc trên bên phải trang app >
**Add Localization** > **Vietnamese**.

Cần tra một ô cụ thể nằm ở đâu trong App Store Connect: xem [review-fields.md](review-fields.md).
Các bước thao tác với Apple và Codemagic: xem [../APP_STORE.md](../APP_STORE.md).

## Cách chọn từ khóa (đọc trước khi sửa)

Trên App Store, Apple chỉ dùng **ba ô** để xếp hạng tìm kiếm: **Name** (nặng nhất), **Subtitle** và
**Keywords**. Phần **Description không được tính vào tìm kiếm**; nó chỉ để thuyết phục người đã mở
trang app.

- Không lặp lại một từ ở cả ba ô. Apple tự ghép từ giữa các ô, lặp lại là phí chỗ. Ví dụ: "School" đã
  nằm trong Name tiếng Anh, "Timetable" và "Homework" và "Exams" đã nằm trong Subtitle, nên ô Keywords
  tiếng Anh không nhắc lại mấy từ đó nữa.
- Ô Keywords: cách nhau bằng **dấu phẩy, không có dấu cách**. Không dùng tên app khác, không dùng tên
  thương hiệu của người khác (Apple từ chối).
- Bản tiếng Việt để **từ không dấu lên trước** (`thoi khoa bieu`, `bai tap`), vì rất nhiều người gõ
  tìm kiếm không dấu. App Store không tự bỏ dấu giúp.
- `tkb` là cách viết tắt học sinh dùng thật, đáng để trong Keywords.
- Các từ dưới đây chọn theo suy luận về cách học sinh và phụ huynh tìm app, **chưa dựa trên số liệu
  lượt tìm kiếm thật**. Sau khi app lên store vài tuần, vào App Store Connect > **App Analytics** >
  **Search terms** xem người ta gõ gì rồi chỉnh lại. Keywords sửa được ở bản cập nhật sau.

## Thông tin chung (không theo ngôn ngữ)

| Mục | Giá trị |
|---|---|
| Category | Primary: **Education**. Secondary: **Productivity** |
| Price | Free, phát hành ở tất cả các nước |
| Age Rating | Trả lời **None / No** cho mọi câu hỏi, kết quả sẽ là **4+** |
| Kids Category | **Không tích.** Để ở Education 4+ (lý do ở `../APP_STORE.md`, mục Rủi ro bị từ chối) |
| App Privacy | **Data Not Collected** |
| Support URL | `https://github.com/vanphenguyen/iHuou/issues` |
| Marketing URL | để trống |
| Privacy Policy URL | `https://vanphenguyen.github.io/iHuou/privacy.html` |
| Copyright | `2026 <điền tên của bạn>` |
| Sign-in required | **No** (app không có đăng nhập) |
| Export Compliance | Đã xử lý trong bản build: `ITSAppUsesNonExemptEncryption=false` nằm trong `ios/Runner/Info.plist`. Nếu App Store Connect vẫn hỏi "Does your app use encryption?", trả lời **No** |
| Content Rights | **No third-party content.** Toàn bộ chữ, hình và biểu tượng là của bạn; không dùng nội dung của ai khác |
| Advertising Identifier (IDFA) | **No**. App không có quảng cáo, không dùng IDFA |
| In-App Purchases | Không có |
| Game Center | Không dùng |

Các giá trị cần sao chép:

Support URL

```
https://github.com/vanphenguyen/iHuou/issues
```

Privacy Policy URL

```
https://vanphenguyen.github.io/iHuou/privacy.html
```

## App Review Information

**Sign-In Information**: tích **Sign-in not required**, để trống hai ô username/password.

**Contact Information**: điền `<điền họ tên của bạn>`, `<điền số điện thoại của bạn>`,
`<điền email của bạn>`. Apple dùng để liên lạc nếu cần hỏi khi duyệt.

**Attachment**: không cần gửi gì.

**Notes** (viết bằng tiếng Anh, vì người duyệt của Apple đọc ô này). Phần này quan trọng: nó nói thẳng
app có những gì và **cái gì chưa có** để người duyệt không đi tìm rồi kết luận app chưa làm xong.

```
iHuou is an offline school timetable and homework planner for school students (grades 1 to 12) and their parents. It runs entirely on the device: no account, no sign-in, no backend, no analytics, no ads, no in-app purchases, and no network requests of any kind. All data is stored locally. The app works with the device in airplane mode.

NO DEMO ACCOUNT IS NEEDED. There is no login screen and no paid or locked content. Every feature is available immediately on first launch.

SAMPLE DATA
On first launch the app offers to load a sample timetable. Please accept it: it creates the student profile "Hoàng Thu Hương", class 10I, school "THPT Triệu Quang Phục", with a full week of subjects, homework items and upcoming exams. This is fictional data used for demonstration.

WHAT TO TRY
1. Accept the sample timetable on the first screen. The day view opens showing today's lessons with their periods and times.
2. Switch to the week view to see the whole week, morning and afternoon sessions.
3. Open a lesson and change its subject, teacher or room.
4. Record a schedule exception: pick a day, mark a single period as off, or swap two periods, or add a make-up class. The original repeating timetable is kept underneath and is shown again once the exception's date range ends.
5. Open Homework. One item is due soon; tick it off as done, then add a new one with a due date.
6. Open Exams to see the upcoming test, with the subject and what to revise.
7. Open Settings > Reminders and switch reminder groups on or off. Reminders are local notifications scheduled on the device; no push notifications are used.
8. Open Settings > Themes and switch between the 8 themes.
9. Open Settings > Backup to export a JSON backup file, and to restore from one. The file is handled by the system file picker and stays under the user's control.
10. Open Share to create an offline share: a QR code, a text code, or a file. No internet is involved.
11. Export the timetable as an image or a PDF.
12. Open Settings > Language to switch between English and Vietnamese. Both languages are complete.
13. Open Profiles to add a second student profile; each profile keeps its own timetable, subjects and settings.

ON iPAD
The app supports iPhone and iPad. On iPad the week view uses the wider screen rather than scaling up the phone layout.

NOT IN THIS VERSION
Two features are planned for a later release and are deliberately absent from this build, with no placeholder screens or disabled buttons for them:
- Importing a timetable from a photo using OCR.
- The "Smart Share" self-contained-URL preview website with Universal Links.
Offline sharing by QR code, text code and file is fully implemented and is the sharing method in this version.

PRIVACY
The app collects nothing. The student name field is optional and may be left blank or filled with a nickname. The privacy policy is at https://vanphenguyen.github.io/iHuou/privacy.html
```

---

## English (U.S.)

Ngôn ngữ chính. Bảng dưới đây là giới hạn ký tự của Apple và số ký tự thực tế đang dùng.

| Ô trên App Store Connect | Nghĩa | Giới hạn | Đang dùng |
|---|---|---|---|
| Name | Tên app | 30 ký tự | 21 |
| Subtitle | Phụ đề | 30 ký tự | 27 |
| Promotional Text | Dòng quảng bá | 170 ký tự | 140 |
| Description | Mô tả | 4000 ký tự | 1786 |
| Keywords | Từ khóa | 100 ký tự | 98 |
| What's New | Có gì mới | 4000 ký tự | 444 |

### Name

Nơi nhập: trang **App Information**.

```
iHuou: School Planner
```

### Subtitle

Nơi nhập: trang **App Information**.

```
Timetable, Homework & Exams
```

### Promotional Text

Nơi nhập: trang phiên bản. Ô này sửa được bất cứ lúc nào, không cần gửi duyệt lại.

```
Today's timetable, tomorrow's homework and the next test on one screen. No account, no internet, no ads. Everything stays on your device.
```

### Description

Nơi nhập: trang phiên bản.

```
A school week is simple until it is not. Period 4 on Thursday became a different subject, the maths homework is due tomorrow, the physics test is next week, and the English book is still in the desk drawer.

iHuou keeps all of it in one place, on the phone, with no account and no internet.

THE TIMETABLE, THE WAY SCHOOLS ACTUALLY RUN
• Day view and week view, with morning and afternoon sessions
• Set your own periods: how many, how long, when the breaks fall
• Each subject gets a colour, a teacher and a room
• A/B weeks and odd/even week cycles
• School years and terms, with last year's timetable still there to look at

WHEN THE WEEK CHANGES
A day off, a single period off, two periods swapped, a make-up class. Record the change and the original timetable stays untouched underneath, ready to come back to.

HOMEWORK AND TESTS
• Homework with a due date, ticked off when it is done
• Tests, mid-term and final exams, with the subject, the time and what to revise
• Reminders before a lesson, for tomorrow's lessons, for homework due and for a test

THE HOURS OUTSIDE CLASS
• Personal events: extra classes, clubs, sport, family plans
• A checklist of books and supplies to pack for tomorrow
• More than one student profile on the same phone, for a family with two children

YOUR DATA STAYS YOURS
• Back up to a file and restore it on a new phone
• Share a timetable with no internet, by QR code, text code or file
• Export the timetable as an image or a PDF to print and pin up
• 8 themes to switch between
• Full English and Vietnamese

PRIVATE BY DESIGN
No account. No internet. No ads. No tracking. Nothing collected. The student name is optional. Everything stays on the phone.
```

### Keywords

Nơi nhập: trang phiên bản. Cách nhau bằng dấu phẩy, không có dấu cách.

```
class schedule,student,study,lesson,period,subject,teacher,reminder,offline,bilingual,pupil
```

### What's New in This Version

Nơi nhập: trang phiên bản. Bản 1.0.0 là bản đầu tiên; App Store Connect thường chỉ hiện ô này từ bản
cập nhật thứ hai trở đi, nhưng nếu thấy ô này thì dán nội dung dưới đây.

```
First release.

• Timetable by day and by week, with your own periods and sessions
• Days off, periods off, swapped periods and make-up classes
• Homework and exams with reminders
• A/B and odd/even week cycles, school years and terms
• Supplies checklist, personal events, several student profiles
• Backup to a file, offline sharing, export to image or PDF
• 8 themes, English and Vietnamese
```

---

## Vietnamese

Chọn ngôn ngữ **Vietnamese** ở góc trên bên phải trang app rồi dán từng ô.

| Ô trên App Store Connect | Nghĩa | Giới hạn | Đang dùng |
|---|---|---|---|
| Name | Tên app | 30 ký tự | 22 |
| Subtitle | Phụ đề | 30 ký tự | 28 |
| Promotional Text | Dòng quảng bá | 170 ký tự | 164 |
| Description | Mô tả | 4000 ký tự | 1676 |
| Keywords | Từ khóa | 100 ký tự | 99 |
| What's New | Có gì mới | 4000 ký tự | 407 |

### Name

Nơi nhập: trang **App Information**, sau khi đã chọn ngôn ngữ Vietnamese.

```
iHuou: Lịch học của em
```

### Subtitle

Nơi nhập: trang **App Information**.

```
Lịch học, bài tập & kiểm tra
```

### Promotional Text

Nơi nhập: trang phiên bản. Sửa được bất cứ lúc nào, không cần duyệt lại.

```
Thời khóa biểu cả tuần, bài tập về nhà và lịch kiểm tra nằm chung một chỗ. Không cần mạng, không cần đăng nhập. Mọi dữ liệu ở ngay trên máy của bạn.
```

### Description

Nơi nhập: trang phiên bản.

```
Tuần học tưởng đơn giản, cho đến khi tiết 4 thứ Năm bị đổi môn, bài tập Toán mai phải nộp, tuần sau kiểm tra Lý, mà quyển vở tiếng Anh thì vẫn nằm trong ngăn bàn.

iHuou gom hết những thứ đó vào một chỗ, ngay trên điện thoại, không cần đăng nhập, không cần mạng.

THỜI KHÓA BIỂU ĐÚNG NHƯ TRƯỜNG ĐANG HỌC
• Xem theo ngày và theo tuần, có buổi sáng và buổi chiều
• Tự khai số tiết, thời lượng mỗi tiết, giờ ra chơi
• Mỗi môn học một màu, ghi được tên thầy cô và phòng học
• Tuần A/B và chu kỳ tuần chẵn/lẻ
• Năm học và học kỳ; lịch năm trước vẫn xem lại được

KHI LỊCH THAY ĐỔI GIỮA TUẦN
Nghỉ cả ngày, nghỉ một tiết, đổi tiết, học bù. Ghi lại thay đổi mà lịch gốc vẫn còn nguyên bên dưới, lúc nào cần là xem lại được.

BÀI TẬP VÀ KIỂM TRA
• Bài tập về nhà có hạn nộp, làm xong thì tích vào
• Lịch kiểm tra, thi giữa kỳ, cuối kỳ, ghi được phần cần ôn
• Nhắc trước tiết học, nhắc lịch học ngày mai, nhắc bài tập đến hạn, nhắc hôm có kiểm tra

CẢ NHỮNG GIỜ NGOÀI LỚP
• Lịch cá nhân: học thêm, câu lạc bộ, tập thể thao, việc của gia đình
• Danh sách sách vở và đồ dùng cần soạn cho ngày mai
• Nhiều hồ sơ học sinh trên cùng một máy, nhà có hai con vẫn dùng chung một app

DỮ LIỆU LÀ CỦA BẠN
• Sao lưu ra file, đổi máy thì khôi phục lại
• Chia sẻ thời khóa biểu không cần mạng, bằng mã QR, chuỗi mã hoặc file
• Xuất thời khóa biểu ra ảnh hoặc PDF để in dán ở góc học tập
• 8 theme đổi được tùy ý
• Đầy đủ tiếng Việt và tiếng Anh

RIÊNG TƯ
Không tài khoản. Không cần mạng. Không quảng cáo. Không theo dõi. Không thu thập gì. Tên học sinh không bắt buộc nhập. Mọi thứ nằm trên máy của bạn.
```

### Keywords

Nơi nhập: trang phiên bản. Cách nhau bằng dấu phẩy, không có dấu cách. Để từ không dấu lên trước.

```
thoi khoa bieu,tkb,bai tap,kiem tra,lich hoc,hoc sinh,mon hoc,tiet hoc,sach vo,hoc bu,nhac hoc,thpt
```

### What's New in This Version

```
Bản đầu tiên.

• Thời khóa biểu xem theo ngày và theo tuần, tự khai số tiết và buổi học
• Nghỉ học, nghỉ tiết, đổi tiết và học bù
• Bài tập về nhà, lịch kiểm tra và nhắc nhở
• Tuần A/B, tuần chẵn/lẻ, năm học và học kỳ
• Danh sách sách vở, lịch cá nhân, nhiều hồ sơ học sinh
• Sao lưu ra file, chia sẻ không cần mạng, xuất ảnh và PDF
• 8 theme, tiếng Việt và tiếng Anh
```

---

## Ảnh chụp màn hình

**Đã tạo xong 36 ảnh RGB, không nền trong suốt.** Có 6 ảnh cho mỗi ngôn ngữ ở ba kích thước. Chỉ cần
chọn một ngôn ngữ phù hợp với trang App Store Connect đang điền rồi tải đủ 6 ảnh theo thứ tự số.

| Ô trên App Store Connect | Kích thước | Tiếng Việt | English |
|---|---:|---|---|
| **iPhone 6.9" Display** | 1290 × 2796 | `docs/app-store/screenshots/1290x2796/vi/1..6.png` | `docs/app-store/screenshots/1290x2796/en/1..6.png` |
| iPhone 6.3" Display (nếu Store hỏi) | 1206 × 2622 | `docs/app-store/screenshots/1206x2622/vi/1..6.png` | `docs/app-store/screenshots/1206x2622/en/1..6.png` |
| **iPad 13" Display** | 2064 × 2752 | `docs/app-store/screenshots/2064x2752/vi/1..6.png` | `docs/app-store/screenshots/2064x2752/en/1..6.png` |

**Ô iPad là bắt buộc**, không bỏ qua được. App khai báo chạy được trên cả iPhone và iPad
(`TARGETED_DEVICE_FAMILY = 1,2`), nên App Store Connect đòi đủ cả hai ô ảnh.

Ảnh tiếng Việt tải lên trang **Vietnamese**, ảnh tiếng Anh tải lên trang **English (U.S.)**. Không trộn
hai ngôn ngữ trong cùng một bộ.

| Thứ tự | File | Nội dung |
|---:|---|---|
| 1 | `1.png` | Hôm nay: hồ sơ Hoàng Thu Hương, lớp 10I, THPT Triệu Quang Phục |
| 2 | `2.png` | Thời khóa biểu tuần, có buổi sáng và buổi chiều |
| 3 | `3.png` | Bài tập theo hạn nộp |
| 4 | `4.png` | Lịch kiểm tra, giữa kỳ và cuối kỳ |
| 5 | `5.png` | Đồ dùng cần soạn cho ngày học |
| 6 | `6.png` | Tám giao diện đổi được theo hồ sơ |

Mọi ảnh dùng cùng dữ liệu mẫu. Hai chức năng chưa có — OCR và website Smart Share — không xuất hiện
trong ảnh, mô tả hoặc ghi chú duyệt.

## App Preview (video)

Không có. Ô này không bắt buộc.
