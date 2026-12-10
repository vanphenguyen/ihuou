# Bảng tra mọi ô App Store Connect hỏi — app iHuou

Bảng này liệt kê **mọi ô** App Store Connect hỏi khi phát hành bản 1.0.0, giá trị chính xác phải điền,
và ô đó nằm ở đâu trên web của Apple.

Chữ dài để sao chép (mô tả, từ khóa, ghi chú cho người duyệt) nằm ở [listing.md](listing.md).
Các bước thao tác theo thứ tự nằm ở [../APP_STORE.md](../APP_STORE.md).

Cách đọc cột "Ở đâu trong ASC": `ASC` là App Store Connect. Đường dẫn ghi theo dạng
`trang > tab > mục`, bắt đầu từ sau khi bạn đã mở app iHuou.

## 1. Thông tin app, không theo ngôn ngữ

| Ô | Giá trị phải điền | Ở đâu trong ASC |
|---|---|---|
| Platform | **iOS** | Lúc tạo app: Apps > + > New App > Platforms |
| Bundle ID | `com.phenv.ihuou` | Lúc tạo app: New App > Bundle ID (chọn từ danh sách, không gõ tay) |
| SKU | `ihuou` | Lúc tạo app: New App > SKU. Chỉ bạn thấy, Apple không hiện ra ngoài |
| Primary Language | **English (U.S.)** | Lúc tạo app, và sửa sau ở App Information > Localizable Information |
| User Access | **Full Access** | Lúc tạo app: New App > User Access |
| Category — Primary | **Education** | App Information > General Information > Category |
| Category — Secondary | **Productivity** | App Information > General Information > Category (ô thứ hai, không bắt buộc nhưng nên điền) |
| Content Rights | **Không tích** ô "Contains third-party content" | App Information > Content Rights. App không dùng chữ, hình, nhạc, font hay dữ liệu của ai khác |
| Age Rating | **4+** (do trả lời bảng hỏi, không chọn trực tiếp) | App Information > Age Rating > Edit. Xem mục 3 bên dưới |
| Kids Category | **KHÔNG tích** | App Information > Age Rating > câu "Made for Kids". Xem mục 3 bên dưới để biết vì sao |
| Privacy Policy URL | `https://vanphenguyen.github.io/iHuou/privacy.html` | App Information > App Privacy, hoặc trang App Privacy riêng. Bắt buộc. Apple sẽ mở thử |
| Privacy Choices URL | để trống | Cùng chỗ với Privacy Policy URL. Chỉ cần khi app cho người dùng chọn mức thu thập dữ liệu; app này không thu thập gì |
| License Agreement | Dùng mặc định của Apple (**Apple's Standard EULA**) | App Information > License Agreement. Không cần soạn hợp đồng riêng |

## 2. Giá và nơi phát hành

| Ô | Giá trị phải điền | Ở đâu trong ASC |
|---|---|---|
| Price | **Free** (Price Schedule: Free) | Pricing and Availability > Price Schedule |
| Availability | **All countries and regions** | Pricing and Availability > Availability |
| Pre-Orders | **Không bật** | Pricing and Availability > Pre-Orders |
| Distribution on Apple Vision Pro | **Không** (app chưa làm cho Vision Pro) | Pricing and Availability > Distribution |
| App Store Promotions / Custom Product Pages | Không dùng ở bản 1.0.0 | Mục riêng bên trái, bỏ qua |

## 3. Bảng hỏi độ tuổi (Age Rating)

Mở: **App Information > Age Rating > Edit**. Trả lời hết rồi bấm Done; Apple tự tính ra kết quả **4+**.

| Nhóm câu hỏi | Câu trả lời |
|---|---|
| Cartoon or Fantasy Violence | **None** |
| Realistic Violence | **None** |
| Prolonged Graphic or Sadistic Realistic Violence | **None** |
| Profanity or Crude Humor | **None** |
| Mature/Suggestive Themes | **None** |
| Horror/Fear Themes | **None** |
| Medical/Treatment Information | **None** |
| Alcohol, Tobacco, or Drug Use or References | **None** |
| Sexual Content or Nudity | **None** |
| Graphic Sexual Content and Nudity | **None** |
| Gambling (simulated) | **None** |
| Contests | **None** |
| Unrestricted Web Access | **No** (app không có trình duyệt nhúng, không mở web tùy ý) |
| Gambling and Contests (real) | **No** |
| Made for Kids / Kids Category | **No — không tích** |
| Age Verification required | **No** |

**Vì sao không tích Kids Category:** tích vào là app bị xét theo bộ luật khắt khe hơn hẳn. Kids Category
cấm liên kết ra ngoài app nếu chưa có cổng kiểm tra người lớn, cấm mọi dạng phân tích dữ liệu, và thời
gian duyệt dài hơn. App này đã không thu thập gì nên không có lợi ích gì khi vào Kids Category, chỉ
thêm rủi ro bị từ chối. Để ở **Education, 4+** là đủ: học sinh và phụ huynh vẫn tìm và dùng bình thường.

Nếu người duyệt hỏi "app này có nhắm vào trẻ em không", trả lời đúng sự thật: app dành cho học sinh phổ
thông **và phụ huynh**, không nhắm riêng vào trẻ dưới 13 tuổi, và không thu thập dữ liệu của bất kỳ ai.

## 4. App Privacy

Mở: trang **App Privacy** (mục riêng ở cột bên trái).

| Ô | Giá trị phải điền | Ghi chú |
|---|---|---|
| Data Collection | **"No, we do not collect data from this app"** | Chọn đúng câu này. App không gửi gì ra khỏi máy |
| Data Types | **Không có.** Sau khi chọn "we do not collect data", Apple không hỏi loại dữ liệu nữa; bảng Data Types để trống hoàn toàn | Không tích bất kỳ loại nào: không Contact Info, không Identifiers, không Usage Data, không Diagnostics |
| Tracking | **Không.** App không theo dõi người dùng qua app/web khác | Không có App Tracking Transparency, không xin quyền theo dõi |
| Privacy Policy URL | `https://vanphenguyen.github.io/iHuou/privacy.html` | Bắt buộc, kể cả khi không thu thập gì |
| Kết quả hiện trên App Store | Nhãn **"Data Not Collected"** | Kiểm tra lại nhãn này đúng trước khi Publish |

**Phải nhất quán:** nếu sau này thêm bất kỳ thư viện quảng cáo, thống kê hay crash reporting nào, khai
báo này thành sai sự thật và Apple có thể gỡ app. Đừng thêm.

## 5. Chữ theo từng ngôn ngữ

Mỗi ngôn ngữ phải điền riêng. Đổi ngôn ngữ bằng ô chọn ở **góc trên bên phải** trang app.
Chữ đầy đủ để sao chép: [listing.md](listing.md).

| Ô | Giới hạn | English (U.S.) | Vietnamese | Ở đâu trong ASC |
|---|---|---|---|---|
| Name | 30 | `iHuou: School Planner` (21) | `iHuou: Thời khóa biểu học sinh` (30) | App Information > Localizable Information. Bản tiếng Việt dùng đủ 30 ký tự; nếu App Store Connect báo quá dài thì dùng `iHuou: Thời khóa biểu` (21), xem [aso-review.md](aso-review.md) |
| Subtitle | 30 | `Timetable, Homework & Exams` (27) | `Lịch học, bài tập, nhắc nhở` (27) | App Information > Localizable Information |
| Promotional Text | 170 | 132 ký tự, xem listing.md | 143 ký tự, xem listing.md | Trang phiên bản (1.0.0) > Promotional Text. Sửa được bất cứ lúc nào, không cần duyệt lại |
| Description | 4000 | 2369 ký tự | 2275 ký tự | Trang phiên bản > Description. Apple không tính ô này vào tìm kiếm |
| Keywords | 100 | 99 ký tự | 99 ký tự | Trang phiên bản > Keywords. Dấu phẩy, không dấu cách. Người dùng không thấy ô này. Không lặp từ đã có ở Name và Subtitle |
| What's New in This Version | 4000 | 423 ký tự | 399 ký tự | Trang phiên bản. Bản 1.0.0 thường không hiện ô này; nếu hiện thì dán nội dung "First release" |
| Support URL | — | `https://github.com/vanphenguyen/iHuou/issues` | cùng giá trị | Trang phiên bản > Support URL. Bắt buộc |
| Marketing URL | — | **để trống** | **để trống** | Trang phiên bản > Marketing URL. Không bắt buộc |

## 6. Phiên bản và bản quyền

| Ô | Giá trị phải điền | Ở đâu trong ASC |
|---|---|---|
| Version | `1.0.0` | Trang phiên bản > Version. Phải khớp với `version` trong `pubspec.yaml` |
| Build | Bản build Codemagic vừa tải lên, số build dạng `YYMMDDHHMM` | Trang phiên bản > Build > bấm vào ô để chọn. Chỉ hiện sau khi Apple xử lý xong (10 đến 30 phút) |
| Copyright | `2026 <điền tên của bạn>` | Trang phiên bản > Copyright. Tên thật hoặc tên công ty, phải khớp tên trên tài khoản Developer |
| Version Release | **Manually release this version** | Trang phiên bản > Version Release. Chọn cách này để bạn tự quyết lúc nào app lên store sau khi Apple duyệt xong |
| Phased Release for Automatic Updates | Không cần bật ở bản đầu tiên | Trang phiên bản > Phased Release |
| Routing App Coverage File | **N/A — không có.** Ô này chỉ dành cho app bản đồ/chỉ đường | Trang phiên bản > Routing App Coverage File. Để trống |

## 7. App Review Information

Mở: trang phiên bản, kéo xuống mục **App Review Information**.

| Ô | Giá trị phải điền |
|---|---|
| Sign-In required | **Tích "Sign-in not required"** |
| Username | để trống (ô này biến mất khi đã tích Sign-in not required) |
| Password | để trống |
| Contact — First Name | `<điền tên của bạn>` |
| Contact — Last Name | `<điền họ của bạn>` |
| Contact — Phone Number | `<điền số điện thoại của bạn>`, có mã quốc gia `+84` |
| Contact — Email | `<điền email của bạn>`, phải là email bạn đọc được thật |
| Notes | Dán nguyên văn phần **App Review Information > Notes** trong [listing.md](listing.md). Viết bằng tiếng Anh |
| Attachment | **Không có.** Không cần gửi file, ảnh hay video kèm theo |

Phần Notes nói rõ ba việc, nên đừng cắt ngắn: app chạy hoàn toàn ngoại tuyến và không cần tài khoản;
cách nạp dữ liệu mẫu ở màn hình đầu (nút "Look around with sample data": Hoàng Thu Hương, 10I, THPT
Triệu Quang Phục); và đường bấm để thử từng chức năng qua 4 thẻ Home, Schedule, To do, More, kể cả
chia sẻ bằng chuỗi mã/file, lúc iPhone hỏi quyền thông báo (ngay sau khi tạo hồ sơ) và cách đặt ảnh đại diện
bằng bộ chọn ảnh của hệ thống (app không xin quyền Thư viện ảnh). Notes chỉ nói những gì app đang có.

## 8. Export Compliance và IDFA

| Ô | Giá trị phải điền | Ở đâu trong ASC |
|---|---|---|
| "Does your app use encryption?" | **No** | Hỏi khi chọn build, hoặc ở TestFlight > bản build > Export Compliance |
| Export Compliance Documentation | **Không cần** | Không phải tải lên gì |
| Cách đã xử lý sẵn | Khóa `ITSAppUsesNonExemptEncryption` = `false` (kiểu boolean) đã có trong `ios/Runner/Info.plist` (thêm ngày 01/12/2026) | Nhờ khóa này, App Store Connect thường **không hỏi** câu trên nữa. Nếu vẫn hỏi, trả lời **No** |
| "Does this app use the Advertising Identifier (IDFA)?" | **No** | Hỏi lúc gửi duyệt (Submit for Review). App không có quảng cáo, không có SDK quảng cáo, không đọc IDFA |

## 9. Những mục không áp dụng cho app này

Điền đúng là "không", đừng để trống nửa vời rồi Apple hỏi lại.

| Mục | Giá trị | Ghi chú |
|---|---|---|
| In-App Purchases | **Không có** | App miễn phí hoàn toàn, không bán gì thêm, không có đăng ký thuê tháng |
| Subscriptions | **Không có** | |
| Game Center | **N/A, không bật** | Mục Game Center ở cột bên trái: bỏ qua. App không phải game, không có bảng xếp hạng hay thành tích |
| App Clip | **Không có** | Mục App Clip: bỏ qua |
| App Preview (video) | **Không có** | Ô này không bắt buộc. Chỉ tải ảnh tĩnh |
| Routing App Coverage File | **N/A** | Chỉ dành cho app chỉ đường |
| Content License / nội dung bên thứ ba | **Không có** | Toàn bộ chữ, hình, biểu tượng do bạn làm. Nếu dùng font Nunito thì font này giấy phép OFL, cho phép dùng thương mại và **không** tính là "third-party content" theo nghĩa Apple hỏi; file giấy phép đã kèm trong `assets/fonts/OFL.txt` |
| Sign in with Apple | **Không dùng** | App không có đăng nhập nào nên không bị luật "phải có Sign in with Apple" |
| Account Deletion | **Không áp dụng** | Luật này chỉ áp dụng với app có tài khoản. App không có tài khoản |
| Third-Party SDK / Required Reason API | Không có SDK nhận dữ liệu | Nếu sau này thêm thư viện cần khai `PrivacyInfo.xcprivacy`, hỏi người làm code |

## 10. Ảnh và biểu tượng

| Ô | Yêu cầu | Ở đâu trong ASC |
|---|---|---|
| App Icon | **1024 x 1024 px**, PNG, **không có kênh alpha** (không có nền trong suốt), **không bo góc sẵn** (Apple tự bo), không có bóng đổ | Nằm trong bản build, lấy từ `ios/Runner/Assets.xcassets/AppIcon.appiconset`. Không tải lên tay trên ASC |
| Screenshots — iPhone 6.9" | **1290 x 2796 px**, 7 ảnh, mỗi ngôn ngữ một bộ. **Bắt buộc** | Trang phiên bản > App Previews and Screenshots > tab iPhone 6.9" |
| Screenshots — iPad 13" | **2064 x 2752 px**, 7 ảnh, mỗi ngôn ngữ một bộ. **Bắt buộc**, vì app khai báo chạy trên iPad (`TARGETED_DEVICE_FAMILY = 1,2`) | Trang phiên bản > App Previews and Screenshots > tab iPad 13" |
| Các cỡ iPhone/iPad khác | Không cần. Apple tự co lại từ cỡ lớn nhất | |
| App Previews (video) | Không có | Cùng chỗ với screenshots |

Ảnh đã đặt ở `docs/app-store/screenshots/<kích thước>/<vi|en>/1..7.png`. Nội dung từng ảnh: xem mục
"Ảnh chụp màn hình" trong [listing.md](listing.md). Ảnh đã đóng khung, đúng kích thước và ở RGB
(không kênh alpha).

## 11. TestFlight (không phải điều kiện để gửi duyệt, nhưng nên làm)

| Ô | Giá trị |
|---|---|
| Test Information > What to Test | `Check the week view on both iPhone and iPad, confirm that a homework reminder arrives while the app is closed, then export a backup file and restore it. Set a profile picture (More > profile card > pencil Edit > Profile photo; the system photo picker opens and no Photo Library permission is requested). Switch the app between English and Vietnamese.` |
| Beta App Description | Dùng lại đoạn đầu phần Description tiếng Anh |
| Beta App Feedback Email | `<điền email của bạn>` |
| Beta App Review | Không cần, nếu chỉ phát cho **Internal Testing** (tối đa 100 người trong tài khoản của bạn) |

## 12. Thứ tự điền để không bị kẹt

1. **App Information**: Name, Subtitle, Category, Content Rights, Age Rating, Privacy Policy URL.
2. **Pricing and Availability**: Free, tất cả các nước.
3. **App Privacy**: Data Not Collected.
4. Chạy build ở Codemagic, đợi bản build hiện ở **TestFlight**.
5. **Trang phiên bản 1.0.0**: ảnh chụp màn hình, Promotional Text, Description, Keywords, Support URL,
   Version, Copyright, chọn Build, App Review Information.
6. Trả lời **Export Compliance** (No) nếu được hỏi.
7. **Add for Review** > trả lời **IDFA: No** > **Submit**.

Ô nào Apple bắt buộc mà còn trống thì nút Submit sẽ không bấm được, và Apple hiện dấu chấm than vàng
ngay cạnh ô đó. Lần theo dấu chấm than là tìm được chỗ còn thiếu.
