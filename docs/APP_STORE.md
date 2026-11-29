# Đưa iHuou lên App Store bằng Codemagic

Tài liệu này viết cho người **không phải lập trình viên**. Làm theo đúng thứ tự, mỗi mục nói rõ bấm vào đâu.

Codemagic là máy Mac thuê trên mạng: nó build bản iPhone/iPad và tự tải lên App Store Connect. Cấu hình
đã viết sẵn trong file `codemagic.yaml` ở gốc dự án, **bạn không phải sửa file này**.

Những việc dưới đây chỉ làm **một lần cho app này**. Tên nút trên web của Apple và Codemagic có thể đổi
chút ít theo thời gian; nếu không thấy nút đúng tên, tìm nút gần nghĩa nhất ở cùng trang.

## Cần có trước

- Tài khoản **Apple Developer Program** (99 USD mỗi năm), đã được Apple duyệt.
- Mã app: `com.phenv.ihuou`. Mã này **không đổi được** sau khi đăng ký.
- Widget là phần **tùy chọn ở lần phát hành đầu**. Mã Swift đã có, nhưng target widget chưa thể thêm từ Windows; chỉ đăng ký `com.phenv.ihuou.widget` sau khi đã làm theo [IOS_WIDGET.md](IOS_WIDGET.md) trên máy Mac.
- Repo trên GitHub: `vanphenguyen/iHuou`.

## Điểm khác so với app Nhớ Ngày Giỗ (AncestryDay)

| Khác ở đâu | AncestryDay | iHuou bản phát hành đầu |
|---|---|---|
| Số mã app phải đăng ký | 1 | **1** (`com.phenv.ihuou`) |
| Số hồ sơ cấp phép phải tạo | 1 | **1** |
| Ảnh chụp màn hình | Chỉ iPhone | **iPhone và iPad, cả hai đều bắt buộc** |

iHuou chạy được cả trên iPad, nên App Store Connect bắt buộc có ảnh chụp màn hình iPad.

Mã nguồn widget đã có sẵn, nhưng **target WidgetKit chưa được gắn vào project Xcode** vì máy làm bản này
là Windows. Vì vậy widget không nằm trong IPA đầu tiên. Khi có Mac, làm theo [IOS_WIDGET.md](IOS_WIDGET.md),
rồi mới đăng ký thêm App ID `com.phenv.ihuou.widget`, App Group và provisioning profile cho widget.

## Cái gì dùng lại từ app cũ, cái gì tạo mới

| Thứ | Dùng lại? | Vì sao |
|---|---|---|
| Tài khoản Apple Developer | **Dùng lại** | Một tài khoản chứa được nhiều app |
| Khóa API App Store Connect tên `codemagic` | **Dùng lại** | Khóa gắn với tài khoản, không gắn với app |
| Chứng chỉ **Apple Distribution** | **Dùng lại** | Chứng chỉ gắn với tài khoản |
| Mã app `com.phenv.ihuou` | **Tạo mới** | Mỗi app một mã |
| Mã app `com.phenv.ihuou.widget` | **Chưa cần ở bản đầu** | Chỉ tạo sau khi thêm target widget trên Mac |
| Hồ sơ cấp phép | **Tạo mới 1 hồ sơ** | Chỉ cho app chính ở bản đầu |
| App trên App Store Connect | **Tạo mới** | Đây là app khác |
| App trên Codemagic | **Tạo mới** | Trỏ vào repo `iHuou` |

Nếu đây là app đầu tiên của bạn thì làm hết, không bỏ mục nào.

---

## 0. Build thử trước (không cần tài khoản Apple)

Làm bước này trước khi mất tiền và mất thời gian với Apple. Nếu code không build được thì sửa xong hãy đi tiếp.

1. Vào codemagic.io, đăng nhập bằng GitHub.
2. Thêm app: **Add application** > chọn GitHub > chọn repo `iHuou` > chọn **Flutter App** > nếu được hỏi
   kiểu cấu hình, chọn dùng file `codemagic.yaml`.
3. Bấm **Start new build** > nhánh `main` > chọn workflow **iOS - Build thử (không cần Apple)** > Start.
4. Đợi khoảng 10 đến 15 phút. Mọi bước phải xanh.

Nếu có bước đỏ: mở bước đó, sao chép phần chữ đỏ, gửi cho người làm code. Đừng đi tiếp khi còn bước đỏ.

Muốn xem thử giao diện ngay trên trình duyệt: chạy workflow **iOS - Bản cho máy ảo iPhone (xem thử)**,
xong bấm nút **Quick Launch** cạnh file `.app` ở mục Artifacts. Lưu ý: cách này **không xem được widget**
và **không nhận được thông báo nhắc nhở**, vì máy ảo trên trình duyệt không làm được hai việc đó.

Workflow **Android - APK chỉ để kiểm tra (không phát hành)** chỉ để biết code còn build được trên
Android hay không. Giai đoạn này **không phát hành bản Android**, nên bạn có thể bỏ qua nó hoàn toàn.

---

## 1. Đăng ký mã app chính với Apple

developer.apple.com > **Account** > **Certificates, Identifiers & Profiles** > mục **Identifiers** >
bấm dấu **+** > chọn **App IDs** > Continue > chọn **App** > Continue.

- Description: `iHuou`
- Bundle ID: chọn **Explicit**, nhập đúng `com.phenv.ihuou`
- Capabilities: **không tích gì cả**. App chỉ dùng thông báo tại máy, không dùng Push Notifications.
- Bấm **Continue** rồi **Register**.

## 2. Widget — chỉ làm sau khi có Mac (không cần cho bản đầu)

**Bỏ qua toàn bộ mục này khi phát hành bản đầu.** IPA hiện tại không có target widget nên chỉ cần App ID
`com.phenv.ihuou` ở mục 1.

Khi đã có Mac, làm theo từng bước ở [IOS_WIDGET.md](IOS_WIDGET.md). Sau khi đã thêm target
`IHuouWidget` vào Xcode và commit file `ios/Runner.xcodeproj/project.pbxproj`, mới đăng ký thêm:

- Description: `iHuou Widget`
- Bundle ID: **Explicit**, nhập `com.phenv.ihuou.widget`
- Capability **App Groups**, chọn `group.com.phenv.ihuou`

App chính cũng phải bật cùng App Group đó. Khi ấy cần thêm provisioning profile cho widget vào Codemagic.

## 3. Tạo app trên App Store Connect

appstoreconnect.apple.com > **Apps** > dấu **+** > **New App**.

- Platforms: tích **iOS**
- Name: `iHuou: School Planner`
- Primary language: **English (U.S.)**
- Bundle ID: chọn `com.phenv.ihuou` (mã vừa đăng ký ở mục 1; **không** chọn mã widget)
- SKU: `ihuou`
- User Access: Full Access
- Bấm **Create**.

Sau khi tạo, thêm tiếng Việt: ở góc trên bên phải trang app có ô chọn ngôn ngữ, bấm vào đó >
**Add Localization** > chọn **Vietnamese**. Tên app ở trang tiếng Việt đặt là `iHuou: Lịch học của em`.

Toàn bộ chữ cần dán vào từng ô nằm ở [docs/app-store/listing.md](app-store/listing.md).
Bảng tra từng ô một nằm ở [docs/app-store/review-fields.md](app-store/review-fields.md).

## 4. Khóa API cho Codemagic

Nếu bạn đã tạo khóa tên `codemagic` cho app trước thì **dùng lại, không tạo mới**. Kiểm tra bằng cách:
Codemagic > **Teams** > (tài khoản của bạn) > **Integrations** > Developer Portal > Manage keys. Phải
thấy một khóa tên đúng là `codemagic`.

Nếu chưa có, tạo mới:

1. App Store Connect > **Users and Access** > tab **Integrations** > **App Store Connect API** >
   **Team Keys** > dấu **+**.
2. Name: `codemagic`. Access: **App Manager**. Bấm Generate.
3. Tải file `.p8` về máy. **Chỉ tải được một lần.** Ghi lại **Issuer ID** và **Key ID** hiện trên trang đó.
4. **Không gửi file `.p8` hay nội dung của nó cho ai, kể cả dán vào khung chat với AI.**
5. Codemagic > **Teams** > (tài khoản của bạn) > **Integrations** > Developer Portal > Manage keys >
   **Add key**. Đặt tên **đúng là `codemagic`** (file `codemagic.yaml` gọi khóa theo tên này), nhập
   Issuer ID, Key ID và tải file `.p8` lên.

## 5. Chứng chỉ ký app

Nếu đã có chứng chỉ Apple Distribution từ app trước thì **dùng lại**. Kiểm tra: Codemagic > **Teams** >
(tài khoản của bạn) > **codemagic.yaml settings** > **Code signing identities** > tab **iOS certificates**.

Nếu chưa có: ở đúng trang đó bấm **Generate certificate** > loại **Apple Distribution** > chọn khóa
`codemagic` > đặt tên tham chiếu bất kỳ > Generate. Tải file chứng chỉ về và cất giữ cùng mật khẩu mà
Codemagic hiện ra.

## 6. Hồ sơ cấp phép (provisioning profile) cho bản đầu

Hồ sơ gắn với mã app. Bản phát hành đầu chỉ có app chính, nên chỉ cần **một** hồ sơ:

developer.apple.com > **Profiles** > dấu **+** > mục Distribution > chọn **App Store Connect** > Continue.

- App ID: chọn `com.phenv.ihuou`
- Certificate: chọn chứng chỉ Apple Distribution ở mục 5
- Profile Name: `ihuou appstore`
- Bấm **Generate**

Nạp vào Codemagic: **codemagic.yaml settings** > **Code signing identities** > tab **iOS provisioning
profiles** > **Fetch profiles** > chọn hồ sơ `ihuou appstore` > lưu.

Codemagic tự tìm hồ sơ khớp với bundle ID trong `codemagic.yaml`, nên không phải nhập mã app thêm ở
giao diện Codemagic.

> Khi đã thêm widget trên Mac: tạo **một hồ sơ thứ hai** cho `com.phenv.ihuou.widget`, rồi Fetch thêm
> hồ sơ đó. Không làm sớm hơn, vì extension chưa nằm trong Xcode project thì hồ sơ widget không có gì để ký.

## 7. Chạy build phát hành

Codemagic > app iHuou > **Start new build** > nhánh `main` > workflow **iOS - App Store** > Start.

- Build mất khoảng 15 đến 25 phút.
- Xong, bản build **tự được tải lên** App Store Connect, vào mục **TestFlight**. Apple xử lý thêm
  khoảng 10 đến 30 phút nữa mới thấy nó hiện ra. Trong lúc chờ, trạng thái hiện là "Processing".
- Nếu Apple gửi email báo thiếu thứ gì, đọc email đó rồi gửi lại cho người làm code.
- Nếu build đỏ: mở bước bị đỏ, sao chép phần chữ đỏ, gửi cho người làm code.

**Số thứ tự build:** Apple chỉ nhận bản có số build lớn hơn mọi bản đã tải lên. Workflow dùng ngày giờ
lúc build (giờ UTC, dạng `YYMMDDHHMM`, ví dụ `2611290830`) làm số build, nên số này luôn tăng, không
bao giờ trùng, dù build ở tài khoản Codemagic nào. Bạn không phải nhớ hay nhập số này.

Nếu sau này ai đó build trên máy Mac thật, phải dùng đúng cách đó:

```bash
flutter build ipa --release --build-number=$(date -u +%y%m%d%H%M)
```

## 8. Thử trên iPhone và iPad bằng TestFlight

App Store Connect > app iHuou > tab **TestFlight** > **Internal Testing** > dấu **+** để tạo nhóm >
đặt tên nhóm (ví dụ `Noi bo`) > thêm Apple ID của bạn > chọn bản build vừa lên.

Cài app **TestFlight** từ App Store lên iPhone, mở ra, cài bản thử.

**Phải thử những việc sau trên máy thật**, vì máy ảo không làm được:

1. Mở app lần đầu, nhận lời mời nạp **thời khóa biểu mẫu**, xem lịch hiện ra đúng chưa.
2. Bật nhắc nhở trong Cài đặt của app, đặt một bài tập đến hạn ngày mai, đóng app, xem thông báo có đến không.
3. Thử trên **iPad** nếu bạn có: lịch tuần phải dàn ra theo chiều ngang màn hình, không phải giao diện
   điện thoại bị kéo giãn. Đây là chỗ Apple hay bắt lỗi.
4. Xuất một file sao lưu, xóa app, cài lại, khôi phục từ file đó.
5. Đổi ngôn ngữ app sang tiếng Anh và ngược lại, xem có chỗ nào còn chữ sai ngôn ngữ.
6. Xuất thời khóa biểu ra ảnh và PDF, mở ra xem có đọc được không.

> Nếu đã làm phần widget trên Mac theo [IOS_WIDGET.md](IOS_WIDGET.md), thử thêm: giữ ngón tay vào chỗ
> trống trên màn hình chính iPhone > bấm **+** > tìm **iHuou** > thêm widget > xem lịch hôm nay.

Ghi lại chỗ nào sai rồi gửi cho người làm code sửa, **trước khi** gửi duyệt.

## 9. Điền thông tin trang App Store

Mở [docs/app-store/listing.md](app-store/listing.md), mỗi ô chữ nằm trong một khung có nút sao chép.
Dán vào App Store Connect > app iHuou > tab **Distribution** (App Store).

Nếu không chắc một ô nào đó nằm ở đâu hoặc điền gì, tra bảng đầy đủ ở
[docs/app-store/review-fields.md](app-store/review-fields.md).

Những ô quan trọng nhất:

- **Ảnh chụp màn hình**: ô **iPhone 6.9"** và ô **iPad 13"**. Cả hai đều bắt buộc.
- **Privacy Policy URL**: `https://vanphenguyen.github.io/iHuou/privacy.html`.
  Trang này do GitHub tự đăng. Phải bật một lần: GitHub > repo iHuou > **Settings** > **Pages** >
  Source chọn **GitHub Actions**. Sau đó mở đường dẫn trên bằng trình duyệt để chắc là nó hiện ra chữ.
  Apple **sẽ** mở đường dẫn này; nó lỗi là bị từ chối ngay.
- **App Privacy**: chọn **Data Not Collected**.
- **Age Rating**: trả lời **None / No** cho mọi câu hỏi, kết quả ra **4+**.
- **Kids Category**: **không tích**. Lý do ở mục "Rủi ro bị từ chối" bên dưới.
- **Giá**: Free, chọn phát hành ở tất cả các nước.
- Mục **Build**: chọn bản build đã lên ở mục 7.
- **App Review Information**: dán phần ghi chú tiếng Anh viết sẵn trong `listing.md`.

## 10. Gửi duyệt

Bấm **Add for Review** rồi **Submit**. Apple thường duyệt trong 1 đến 3 ngày.

Nếu bị từ chối, Apple ghi rõ điều khoản và lý do trong hộp thư **Resolution Center** của app. Sao chép
nguyên văn phần đó gửi cho người làm code. Đừng tự sửa chữ trong mô tả và gửi lại ngay, vì phần lớn
trường hợp Apple đòi sửa app chứ không đòi sửa chữ.

---

## Rủi ro bị từ chối, và cái gì đã làm để giảm

Bốn điều khoản dưới đây là rủi ro thật của app này. Các điều khoản khác (4.3 Spam, 3.1 In-App Purchase,
5.1.2 Data Use) không áp dụng vì app không bán gì, không trùng lặp và không dùng dữ liệu của ai.

### 4.2 Minimum Functionality — app quá đơn giản

Apple từ chối app chỉ là một bảng danh sách đơn giản, hoặc app mà một trang web cũng làm được.
Phản bác: app này có nhiều chức năng thật, chạy được thật, không phải vỏ rỗng.

| Chức năng có trong bản 1.0.0 | Tình trạng |
|---|---|
| Nhiều hồ sơ học sinh trên một máy, chuyển qua lại được | Có |
| Thời khóa biểu xem theo ngày và theo tuần | Có |
| Quản lý môn học, giáo viên, phòng học | Có |
| Lịch học đặc biệt: nghỉ cả ngày, nghỉ buổi, nghỉ tiết, đổi tiết, học bù | Có |
| Bài tập về nhà, có hạn hoàn thành và trạng thái | Có |
| Lịch kiểm tra và thi | Có |
| Nhắc nhở bằng thông báo tại máy, bật tắt từng nhóm | Có |
| Lịch tuần A/B và tuần chẵn/lẻ | Có |
| Năm học và học kỳ, xem lại được năm cũ | Có |
| Lịch cá nhân ngoài giờ học | Có |
| Danh sách sách vở, đồ dùng cần chuẩn bị | Có |
| Sao lưu và khôi phục bằng file JSON | Có |
| Chia sẻ ngoại tuyến bằng QR, chuỗi mã và file | Có |
| Xuất thời khóa biểu ra ảnh và PDF | Có |
| 8 theme đổi được | Có |
| Đầy đủ tiếng Việt và tiếng Anh | Có |
| Widget ngoài màn hình chính (lịch hôm nay / tiết tiếp theo) | **Để bản cập nhật sau**; mã đã chuẩn bị nhưng target Xcode chưa gắn |

Bản đầu vẫn có đủ chức năng học tập độc lập để đáp ứng 4.2. Widget sẽ là điểm cộng thêm sau khi đã được
thêm và thử trên máy Mac, không được mô tả là đã có trong App Store của bản đầu.

### 2.1 App Completeness — app chưa làm xong

Apple từ chối app có màn hình trống, nút bấm không chạy, chữ "coming soon", hay chức năng báo lỗi.

| Việc | Tình trạng |
|---|---|
| Không có màn hình nào trống hoặc chỉ có chữ "đang làm" | Phải giữ đúng như vậy |
| Không có nút nào bấm vào không xảy ra gì | Phải giữ đúng như vậy |
| Hai chức năng để sau (quét thời khóa biểu từ ảnh bằng OCR; website Smart Share tự chứa dữ liệu kèm Universal Links) **không xuất hiện trong app** dưới bất kỳ dạng nào: không menu mờ, không nút xám, không dòng "sắp có" | Phải giữ đúng như vậy |
| Biểu tượng app riêng, không để icon mặc định của Flutter | Người làm code xác nhận |
| Màn hình chờ riêng, không mở ra màn trắng | Người làm code xác nhận |
| Mô tả trên store chỉ nói những chức năng đang có | Xong, ở `listing.md` |
| Có dữ liệu mẫu nạp được ngay khi mở lần đầu, để người duyệt không thấy app trống | Có (hồ sơ Hoàng Thu Hương, lớp 10I) |

Hai chức năng để sau là thật sự chưa làm. **Không được viết trong mô tả store rằng đã có.** Phần ghi chú
cho người duyệt trong `listing.md` nói thẳng là chúng chưa có trong bản này, để người duyệt không đi tìm.

### 5.1.1 Data Collection and Storage, phần liên quan trẻ em

App dành cho học sinh, nên Apple soi kỹ phần dữ liệu trẻ em.

| Việc | Tình trạng |
|---|---|
| Không thu thập dữ liệu nào | Có |
| Không có tài khoản, không đăng nhập | Có |
| Không có quảng cáo, không có mã nhận dạng quảng cáo (IDFA) | Có |
| Không có đo lường, thống kê, theo dõi | Có |
| Không có thư viện bên thứ ba nhận dữ liệu | Có |
| Ô tên học sinh **không bắt buộc**, có thể để trống hay dùng biệt danh | Có |
| App Privacy khai **Data Not Collected** | Phải chọn đúng như vậy |
| Có trang chính sách quyền riêng tư mở được, nói đúng sự thật | Có, `web/privacy.html` |
| Không có nội dung do người dùng khác tạo, không chat, không mạng xã hội | Có |

**Về câu hỏi "app này có hướng tới trẻ em không":** nếu tích vào **Kids Category** trong App Store
Connect, app sẽ bị xét theo bộ luật khắt khe hơn nhiều: cấm hẳn liên kết ra ngoài, cấm phân tích dữ
liệu, phải có cổng kiểm tra người lớn trước mọi liên kết, và thời gian duyệt dài hơn.

**Khuyến nghị: không tích Kids Category.** Để app ở danh mục **Education** với độ tuổi **4+**. App vẫn
dành cho học sinh và phụ huynh dùng được, vẫn hiện trong tìm kiếm bình thường, nhưng không phải chịu
bộ luật của Kids Category. Nếu người duyệt hỏi, câu trả lời đúng và trung thực là: app dành cho học
sinh **và phụ huynh**, không nhắm riêng vào trẻ em dưới 13 tuổi, và dù sao cũng không thu thập dữ liệu
của bất kỳ ai.

Nếu sau này muốn vào Kids Category, phải đọc lại luật Kids trước, đừng tích vào rồi gửi duyệt.

### 4.0 Design — giao diện iPad

App khai báo chạy được trên cả iPhone và iPad (`TARGETED_DEVICE_FAMILY = 1,2`). Apple sẽ mở app trên
iPad thật. Nếu thấy giao diện điện thoại bị kéo giãn ra cho đầy màn hình, app bị từ chối theo mục Design.

| Việc | Tình trạng |
|---|---|
| Lịch tuần trên iPad dàn theo chiều ngang, tận dụng màn hình rộng | Người làm code xác nhận |
| Không có chữ hay nút nào bị kéo giãn méo | Người làm code xác nhận |
| Xoay ngang màn hình iPad vẫn dùng được | Người làm code xác nhận |
| Đã tải ảnh chụp màn hình **iPad 13"** lên App Store Connect | Bạn phải làm |
| Đã thử thật trên iPad qua TestFlight | **Chưa làm** |

**Cảnh báo thật:** tới thời điểm viết tài liệu này, app **chưa được thử trên máy thật nào**, iPhone
hay iPad. Mục 8 là lúc phải thử. Đừng gửi duyệt khi chưa mở app trên một chiếc iPad thật hoặc ít nhất
là Simulator iPad trên máy Mac.

### Bảng tự kiểm trước khi bấm Submit

Tích hết bảng này rồi hãy bấm **Add for Review**.

| | Việc |
|---|---|
| ☐ | App ID `com.phenv.ihuou` đã đăng ký và một provisioning profile đã Fetch vào Codemagic |
| ☐ | Workflow **iOS - App Store** chạy xanh, bản build đã hiện ở TestFlight |
| ☐ | Đã cài bản TestFlight và mở thử trên iPhone thật |
| ☐ | Đã nhận được một thông báo nhắc nhở thật |
| ☐ | Nếu đã làm widget trên Mac: App Group, App ID widget và profile widget đều đã cấu hình; widget hiện đúng lịch |
| ☐ | Đã mở thử trên iPad và giao diện không bị kéo giãn |
| ☐ | Đã thử xuất và khôi phục file sao lưu |
| ☐ | Mở `https://vanphenguyen.github.io/iHuou/privacy.html` bằng trình duyệt, trang hiện ra bình thường |
| ☐ | Đã tải 6 ảnh iPhone 6.9" cho tiếng Việt hoặc tiếng Anh lên App Store Connect |
| ☐ | Đã tải 6 ảnh iPad 13" cho tiếng Việt hoặc tiếng Anh lên App Store Connect |
| ☐ | Biểu tượng app 1024x1024, không có nền trong suốt |
| ☐ | Category: Education (chính), Productivity (phụ) |
| ☐ | Age Rating đã trả lời hết, kết quả hiện ra là 4+ |
| ☐ | **Kids Category: không tích** |
| ☐ | App Privacy: Data Not Collected |
| ☐ | Export Compliance: trả lời **No** cho câu hỏi về mã hóa |
| ☐ | Content Rights: không dùng nội dung của bên thứ ba |
| ☐ | IDFA: No |
| ☐ | Sign-In Information: để trống, đã tích "Sign-in not required" |
| ☐ | App Review Notes: đã dán phần tiếng Anh từ `listing.md` |
| ☐ | Copyright: đã điền tên thật của bạn |
| ☐ | Contact Information: đã điền tên, số điện thoại, email của bạn |
| ☐ | Trong app không còn chỗ nào nhắc đến OCR hay website Smart Share |

---

## Mỗi lần ra bản mới

1. Người làm code tăng `version` trong `pubspec.yaml` và cập nhật `CHANGELOG.md`, đẩy lên `main`.
2. Bạn chạy lại workflow **iOS - App Store** (mục 7).
3. App Store Connect > app iHuou > bên trái bấm dấu **+** cạnh **iOS App** để tạo phiên bản mới.
4. Điền ô **What's New in This Version** (chữ viết sẵn ở `listing.md`), chọn bản build mới.
5. **Add for Review** > **Submit**.

Mã app, chứng chỉ, khóa API và hồ sơ cấp phép **không phải làm lại**.

---

## Những chỗ bạn phải tự điền, tài liệu không đoán hộ được

Tài liệu này để trống đúng những chỗ chỉ bạn biết. Điền hết trước khi gửi duyệt:

| Chỗ cần điền | Ở đâu | Ghi gì |
|---|---|---|
| `<điền tên của bạn>` | Ô **Copyright** trên App Store Connect | Tên thật hoặc tên công ty, ghi cùng năm: ví dụ `2026 Nguyễn Văn A`. Apple đối chiếu với tên trên tài khoản Developer, nên phải khớp. |
| `<điền Apple Team ID của bạn>` | Chỉ cần khi người làm code hỏi, hoặc khi phải sửa tay trong Xcode | Lấy ở developer.apple.com > Account > **Membership details**, dòng **Team ID** (10 ký tự chữ và số) |
| `<điền họ tên, điện thoại, email của bạn>` | **App Review Information > Contact Information** | Apple dùng để gọi/gửi mail nếu cần hỏi khi duyệt. Phải là số và email bạn đọc được thật. |
| Tên App Group của widget | Chỉ khi làm widget trên Mac | Ghi đúng `group.com.phenv.ihuou` theo `IOS_WIDGET.md` |

Việc còn bắt buộc trước khi gửi duyệt:

- **Chưa thử app trên máy thật.** Phải làm mục 8 trên iPhone và iPad thật trước khi Submit.
- **Ảnh đã tạo xong:** có 6 ảnh iPhone và 6 ảnh iPad cho từng ngôn ngữ trong
  `docs/app-store/screenshots/`. Chỉ còn việc chọn một bộ ngôn ngữ và tải lên App Store Connect.
- **Widget không thuộc IPA đầu.** Không ghi widget trong phần mô tả store, cho tới khi làm xong
  `IOS_WIDGET.md` và đã thử thật trên iPhone.
