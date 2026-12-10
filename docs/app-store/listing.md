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
- Bản tiếng Việt: **Tên và Phụ đề viết có dấu**, **ô Keywords viết không dấu** và không lặp lại từ nào
  đã có ở Tên hay Phụ đề. Bộ cũ lãng phí 35 ký tự cho các từ bài, tập, kiểm, tra, lịch, học đã nằm sẵn
  ở Tên và Phụ đề. Phép thử trên App Store Việt Nam ngày 09/12/2026: gõ có dấu hay không dấu đều ra
  app có tên tiếng Việt, chỉ khác thứ tự một chút; gõ "khóa" hay "khoá" ra cùng kết quả.
- Khách hàng là **phụ huynh và học sinh lớp 1 đến 12**. Cụm có trong gợi ý tìm kiếm của Apple là
  "thời khóa biểu" (kèm "học sinh", "tkb"), nên cụm này nằm trong Tên. "Nhắc nhở" nằm trong Phụ đề.
  "Phụ huynh", "tiểu" (ghép với "học" ở Phụ đề thành "tiểu học"), "thcs", "thpt" và "lớp" nằm trong
  Keywords. Chi tiết và bằng chứng: [aso-review.md](aso-review.md).
- `tkb` là cách viết tắt học sinh dùng thật, đáng để trong Keywords.
- Các từ dưới đây dựa trên gợi ý tìm kiếm của Apple và danh sách app đứng đầu ở App Store Việt Nam ngày
  09/12/2026, **chưa dựa trên số liệu lượt tìm kiếm thật** (app chưa có trên store). Sau khi app lên store vài tuần, vào App Store Connect > **App Analytics** >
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
| Export Compliance | Đã xử lý trong bản build: khóa `ITSAppUsesNonExemptEncryption` = `false` đã có trong `ios/Runner/Info.plist` (thêm ngày 01/12/2026). Nếu App Store Connect vẫn hỏi "Does your app use encryption?", trả lời **No** |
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

**Notes** (viết bằng tiếng Anh, vì người duyệt của Apple đọc ô này). Phần này chỉ người duyệt đi
từng bước qua mọi chức năng, theo đúng tên nút trong app (tên tiếng Anh, vì máy duyệt thường để tiếng
Anh). Đường dẫn dạng `More > Share your timetable` nghĩa là: bấm thẻ **More** ở thanh dưới, rồi bấm
dòng **Share your timetable**.

```
iHuou is an offline school timetable and homework planner for students (grades 1 to 12) and their parents. Everything runs on the device: no account, no sign-in, no server, no analytics, no ads, no in-app purchases. The app makes no network requests and works in airplane mode.

NO DEMO ACCOUNT IS NEEDED. There is no login and no locked content.

SAMPLE DATA
On the first screen, tap "Look around with sample data". This creates a fictional student profile, "Hoàng Thu Hương", class 10I, school "THPT Triệu Quang Phục", with a full week of lessons, homework and upcoming exams. (Tapping "Create my profile" instead starts with an empty timetable.)

The app has 4 tabs at the bottom: Home, Schedule, To do, More. On iPad the same 4 sections appear in a side bar.

STEP BY STEP
1. Home: today's lessons, the next lesson, homework due soon and the next exam.
2. Schedule: tap "Day" to see today, with the current lesson marked. Tap "Week" for the whole week. Tap a lesson to edit it, or use "Add lesson".
3. To do: homework and exams in one list, grouped by date. Tick an item to mark it done. Use the + button to add homework or an exam.
4. More > School: Subjects, School year, Period times, Week cycle (A/B or odd/even), Schedule changes (day off, period off, swap, make-up), My own schedule, What to pack. A schedule change only overlays the timetable; removing it restores the normal week.
5. More > Share your timetable: choose "Text code" and tap Copy, or choose "File" and tap Share to open the iOS share sheet. The shared data holds only subjects, period times and lessons, never the student name, class, school, notes or profile picture. Teacher names are added only if you switch on "Include teacher names" (off by default).
6. More > Receive a timetable: tap "Paste the code" (paste the code copied in step 5) or "Choose a file". A preview is shown, and nothing is saved until you confirm.
7. More > Export and print: save the timetable as an image or a PDF through the iOS share sheet.
8. More > Back up and restore: "Save a backup file" (share sheet) and "Restore from a file" (system file picker). A switch decides whether profile pictures go into the backup.
9. More > Appearance: 4 looks (Little Forest by default, Sweet Bloom, Brave Explorer, Pixel Pop), each in light and dark following the iPhone setting. Mascot pictures are bundled with the app.
10. More > Language: Same as device, Tiếng Việt or English. Both languages are complete.
11. Reminders: all types are on from the moment a profile is created. After "Create my profile", iOS shows the notification permission prompt; please tap Allow. It is not shown at launch. (The same prompt appears after "Look around with sample data", once, for the first profile.) Reminders are local notifications; no push is used.
12. The profile card at the top of More: switch profile or add a second student profile. Each profile keeps its own timetable, subjects and settings.
13. Profile picture: More > tap the profile card at the top > tap the pencil (Edit) on a profile > "Profile photo" > "Choose photo". iOS opens its own system photo picker outside the app; no Photo Library permission is requested. Tap one photo, pick a square or round crop, drag and zoom, then Save. "Remove photo" (after a confirmation) restores the mascot face. The picture stays on the device and is never in share codes, files, PDFs or images.

PERMISSIONS
- Notifications: asked once, right after the first profile is created (not at launch).
- Profile picture: iOS system photo picker (PHPicker); the app gets only the one photo tapped. No Photo Library or Camera permission, and no such keys in Info.plist.
- Photos (add only, NSPhotoLibraryAddUsageDescription): only if the user taps "Save Image" in the share sheet after exporting an image. The app never reads the library.

PRIVACY
App Privacy is "Data Not Collected". All data, including an optional profile picture, stays on the device; share codes, files, PDFs and images never contain the picture. The student name may be a nickname. Privacy policy: https://vanphenguyen.github.io/iHuou/privacy.html
```

---

## English (U.S.)

Ngôn ngữ chính. Bảng dưới đây là giới hạn ký tự của Apple và số ký tự thực tế đang dùng.

| Ô trên App Store Connect | Nghĩa | Giới hạn | Đang dùng |
|---|---|---|---|
| Name | Tên app | 30 ký tự | 21 |
| Subtitle | Phụ đề | 30 ký tự | 27 |
| Promotional Text | Dòng quảng bá | 170 ký tự | 132 |
| Description | Mô tả | 4000 ký tự | 2369 |
| Keywords | Từ khóa | 100 ký tự | 99 |
| What's New | Có gì mới | 4000 ký tự | 423 |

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
Timetable, homework and exams for students in grades 1 to 12, and their parents. Reminders on time. No account, no internet, no ads.
```

### Description

Nơi nhập: trang phiên bản.

```
A school week is simple until it is not. Period 4 on Thursday became a different subject, the maths homework is due tomorrow, the physics test is next week, and the English book is still in the desk drawer.

iHuou keeps all of it in one place, on the phone, for students in grades 1 to 12 and for the parents who keep track of the week. No account, no internet.

THE TIMETABLE, THE WAY SCHOOLS ACTUALLY RUN
• Day view and week view, with morning and afternoon sessions
• Set your own periods: how many, how long, when the breaks fall
• Each subject gets a colour, a teacher and a room
• A/B weeks and odd/even week cycles
• School years and terms, with last year's timetable still there to look at
• Starting templates for primary, lower secondary and upper secondary school hours, all editable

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

FOR PARENTS
• One profile per child on the same phone, each with its own timetable, homework, tests and look
• See at a glance what tomorrow's lessons are, what to pack and which homework is due
• No account and no link to the school. A child's name can be just a nickname

YOUR DATA STAYS YOURS
• Back up to a file and restore it on a new phone
• A profile picture for each student, or keep the mascot face. It stays on the phone and is never shared
• Share a timetable with a classmate by text code or file, no internet needed. Names and school are never included
• Export the timetable as an image or a PDF to print and pin up
• 4 looks with friendly mascots: Little Forest, Sweet Bloom, Brave Explorer and Pixel Pop, each in light and dark
• Full English and Vietnamese

PRIVATE BY DESIGN
No account. No internet. No ads. No tracking. Nothing collected. The student name is optional. Everything stays on the phone.
```

### Keywords

Nơi nhập: trang phiên bản. Cách nhau bằng dấu phẩy, không có dấu cách.

```
class schedule,student,parent,study,lesson,period,subject,reminder,offline,calendar,week,test,grade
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
• Backup to a file, sharing by text code or file, export to image or PDF
• 4 looks in light and dark, English and Vietnamese
```

---

## Vietnamese

Chọn ngôn ngữ **Vietnamese** ở góc trên bên phải trang app rồi dán từng ô.

| Ô trên App Store Connect | Nghĩa | Giới hạn | Đang dùng |
|---|---|---|---|
| Name | Tên app | 30 ký tự | 30 |
| Subtitle | Phụ đề | 30 ký tự | 27 |
| Promotional Text | Dòng quảng bá | 170 ký tự | 143 |
| Description | Mô tả | 4000 ký tự | 2275 |
| Keywords | Từ khóa | 100 ký tự | 99 |
| What's New | Có gì mới | 4000 ký tự | 399 |

### Name

Nơi nhập: trang **App Information**, sau khi đã chọn ngôn ngữ Vietnamese.

```
iHuou: Thời khóa biểu học sinh
```

### Subtitle

Nơi nhập: trang **App Information**.

```
Lịch học, bài tập, nhắc nhở
```

### Promotional Text

Nơi nhập: trang phiên bản. Sửa được bất cứ lúc nào, không cần duyệt lại.

```
Thời khóa biểu, bài tập, lịch kiểm tra cho học sinh lớp 1 đến 12 và phụ huynh. Nhắc đúng lúc. Không cần mạng, không đăng nhập, không quảng cáo.
```

### Description

Nơi nhập: trang phiên bản.

```
Tuần học tưởng đơn giản, cho đến khi tiết 4 thứ Năm bị đổi môn, bài tập Toán mai phải nộp, tuần sau kiểm tra Lý, mà quyển vở tiếng Anh thì vẫn nằm trong ngăn bàn.

iHuou gom hết những thứ đó vào một chỗ, ngay trên điện thoại, cho học sinh lớp 1 đến 12 và cho phụ huynh theo dõi lịch học của con. Không cần đăng nhập, không cần mạng.

THỜI KHÓA BIỂU ĐÚNG NHƯ TRƯỜNG ĐANG HỌC
• Xem theo ngày và theo tuần, có buổi sáng và buổi chiều
• Tự khai số tiết, thời lượng mỗi tiết, giờ ra chơi
• Mỗi môn học một màu, ghi được tên thầy cô và phòng học
• Tuần A/B và chu kỳ tuần chẵn/lẻ
• Năm học và học kỳ; lịch năm trước vẫn xem lại được
• Có sẵn mẫu giờ học tham khảo cho tiểu học, THCS, THPT, sửa lại được theo trường của bạn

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

DÀNH CHO PHỤ HUYNH
• Mỗi con một hồ sơ riêng trên cùng một điện thoại: lịch học, bài tập, kiểm tra và giao diện riêng
• Biết ngay ngày mai con học gì, cần mang gì, bài nào đến hạn
• Không cần tài khoản, không cần nhà trường kết nối. Tên con có thể chỉ là biệt danh

DỮ LIỆU LÀ CỦA BẠN
• Sao lưu ra file, đổi máy thì khôi phục lại
• Ảnh đại diện riêng cho từng hồ sơ, hoặc giữ khuôn mặt linh vật. Ảnh chỉ nằm trên máy và không bao giờ được gửi đi cùng bản chia sẻ
• Gửi thời khóa biểu cho bạn cùng lớp bằng chuỗi mã hoặc file, không cần mạng. Bản gửi đi không có tên và tên trường
• Xuất thời khóa biểu ra ảnh hoặc PDF để in dán ở góc học tập
• 4 giao diện có linh vật đáng yêu: Khu rừng nhỏ, Vườn hoa xinh, Nhà thám hiểm và Pixel Pop, đều có bản sáng và tối
• Đầy đủ tiếng Việt và tiếng Anh

RIÊNG TƯ
Không tài khoản. Không cần mạng. Không quảng cáo. Không theo dõi. Không thu thập gì. Tên học sinh không bắt buộc nhập. Mọi thứ nằm trên máy của bạn.
```

### Keywords

Nơi nhập: trang phiên bản. Cách nhau bằng dấu phẩy, không có dấu cách. Để từ không dấu lên trước.

```
tkb,phu huynh,tieu,thcs,thpt,lop,kiem tra,thi,ca nhan,quan ly,ke hoach,sach vo,mon,tiet,xep,sap,tao
```

### What's New in This Version

```
Bản đầu tiên.

• Thời khóa biểu xem theo ngày và theo tuần, tự khai số tiết và buổi học
• Nghỉ học, nghỉ tiết, đổi tiết và học bù
• Bài tập về nhà, lịch kiểm tra và nhắc nhở
• Tuần A/B, tuần chẵn/lẻ, năm học và học kỳ
• Danh sách sách vở, lịch cá nhân, nhiều hồ sơ học sinh
• Sao lưu ra file, chia sẻ bằng chuỗi mã hoặc file, xuất ảnh và PDF
• 4 giao diện có bản sáng và tối, tiếng Việt và tiếng Anh
```

---

## Ảnh chụp màn hình

**Đã tạo xong 42 ảnh RGB, không nền trong suốt.** Có 7 ảnh cho mỗi ngôn ngữ ở ba kích thước. Chỉ cần
chọn một ngôn ngữ phù hợp với trang App Store Connect đang điền rồi tải đủ 7 ảnh theo thứ tự số.

| Ô trên App Store Connect | Kích thước | Tiếng Việt | English |
|---|---:|---|---|
| **iPhone 6.9" Display** | 1290 × 2796 | `docs/app-store/screenshots/1290x2796/vi/1..7.png` | `docs/app-store/screenshots/1290x2796/en/1..7.png` |
| iPhone 6.3" Display (nếu Store hỏi) | 1206 × 2622 | `docs/app-store/screenshots/1206x2622/vi/1..7.png` | `docs/app-store/screenshots/1206x2622/en/1..7.png` |
| **iPad 13" Display** | 2064 × 2752 | `docs/app-store/screenshots/2064x2752/vi/1..7.png` | `docs/app-store/screenshots/2064x2752/en/1..7.png` |

**Ô iPad là bắt buộc**, không bỏ qua được. App khai báo chạy được trên cả iPhone và iPad
(`TARGETED_DEVICE_FAMILY = 1,2`), nên App Store Connect đòi đủ cả hai ô ảnh.

Ảnh tiếng Việt tải lên trang **Vietnamese**, ảnh tiếng Anh tải lên trang **English (U.S.)**. Không trộn
hai ngôn ngữ trong cùng một bộ.

| Thứ tự | File | Nội dung |
|---:|---|---|
| 1 | `1.png` | Trang chủ: hồ sơ Hoàng Thu Hương, lớp 10I, THPT Triệu Quang Phục |
| 2 | `2.png` | Mỗi con một hồ sơ: hai hồ sơ học sinh trên cùng một máy (dành cho phụ huynh) |
| 3 | `3.png` | Lịch học theo ngày, tiết đang học được đánh dấu |
| 4 | `4.png` | Lịch tuần, có buổi sáng và buổi chiều |
| 5 | `5.png` | Việc cần làm: bài tập và kiểm tra trong một danh sách |
| 6 | `6.png` | Chia sẻ thời khóa biểu bằng chuỗi mã hoặc file |
| 7 | `7.png` | Bốn giao diện (Little Forest, Sweet Bloom, Brave Explorer, Pixel Pop), mỗi cái có bản sáng và tối |

Mọi ảnh dùng cùng dữ liệu mẫu, ngày giờ cố định thứ Hai 23/11/2026 lúc 9:41 (đang học tiết 3 Hóa học),
giao diện mặc định Little Forest bản sáng. Ảnh chỉ có những gì app đang có thật.

Hai ghi chú về cách chụp:
- Ảnh số 2 có thêm một hồ sơ **bịa hoàn toàn** (Hoàng Minh Khôi, lớp 4A, Tiểu học Sao Mai). Hồ sơ này chỉ
  có trong công cụ chụp ảnh `tool/screenshots_test.dart`, không có trong dữ liệu mẫu của app.
- Ảnh số 7 trên iPhone cuộn xuống để đọc được tên cả bốn giao diện; thẻ Pixel Pop nằm sát đáy nên thấy
  một phần. Trên iPad thấy đủ.
- Chỉ ảnh số 1 có khuôn mặt thật của chủ dự án làm ảnh đại diện (chủ dự án đồng ý ngày 03/12). Sáu ảnh còn
  lại dùng linh vật.

## App Preview (video)

Không có. Ô này không bắt buộc.
