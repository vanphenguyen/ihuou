# Đưa iHuou lên App Store bằng Codemagic

Tài liệu này viết cho người **không phải lập trình viên**. Làm theo đúng thứ tự, mỗi mục nói rõ bấm vào đâu.

Codemagic là máy Mac thuê trên mạng: nó build bản iPhone/iPad và tự tải lên App Store Connect. Cấu hình
đã viết sẵn trong file `codemagic.yaml` ở gốc dự án, **bạn không phải sửa file này**.

Những việc dưới đây chỉ làm **một lần cho app này**. Tên nút trên web của Apple và Codemagic có thể đổi
chút ít theo thời gian; nếu không thấy nút đúng tên, tìm nút gần nghĩa nhất ở cùng trang.

## Cần có trước

- Tài khoản **Apple Developer Program** (99 USD mỗi năm), đã được Apple duyệt.
- Mã app: `com.phenv.ihuou`. Mã này **không đổi được** sau khi đăng ký.
- **Bản 1 không có widget.** Không cần đăng ký `com.phenv.ihuou.widget`. Widget là việc của bản sau, khi có máy Mac (xem [IOS_WIDGET.md](IOS_WIDGET.md)).
- Repo trên GitHub: `vanphenguyen/iHuou`.

## Điểm khác so với app Nhớ Ngày Giỗ (AncestryDay)

| Khác ở đâu | AncestryDay | iHuou bản phát hành đầu |
|---|---|---|
| Số mã app phải đăng ký | 1 | **1** (`com.phenv.ihuou`) |
| Số hồ sơ cấp phép phải tạo | 1 | **1** |
| Ảnh chụp màn hình | Chỉ iPhone | **iPhone và iPad, cả hai đều bắt buộc** |

iHuou chạy được cả trên iPad, nên App Store Connect bắt buộc có ảnh chụp màn hình iPad.

Bản 1 không có widget. Mã nguồn widget có sẵn trong repo để dành cho bản sau, nhưng chưa được gắn vào
project Xcode, nên IPA bản 1 không chứa widget và trang store không được nhắc tới widget.

## Quyền iPhone mà app xin (đọc để trả lời Apple nếu bị hỏi)

| Quyền | Khi nào hỏi | Vì sao |
|---|---|---|
| Thông báo | Ngay sau khi người dùng tạo hồ sơ đầu tiên bằng nút **Tạo hồ sơ của tôi** (các loại nhắc đã bật sẵn từ lúc tạo hồ sơ). Nút **Xem thử bằng dữ liệu mẫu** cũng hỏi ngay sau khi nạp (sửa code ngày 01/12, có test `test/first_profile_permission_test.dart`). Chỉ hỏi một lần, ở hồ sơ đầu tiên. Không hỏi lúc vừa mở app. Từ chối thì app vẫn dùng được, bật lại ở Cài đặt iPhone | Nhắc nhở là thông báo tạo ngay trên máy, không dùng Push |
| Ảnh đại diện (không có khóa quyền) | Không hỏi quyền nào. Khi người dùng chọn ảnh, iPhone mở **bộ chọn ảnh của hệ thống** (PHPicker), chạy ngoài app | App chỉ nhận đúng một ảnh người dùng chạm chọn, không đọc được ảnh khác. Vì vậy `Info.plist` **không** có khóa quyền Ảnh đọc hay Camera |
| Thêm ảnh vào thư viện (`NSPhotoLibraryAddUsageDescription`) | Chỉ khi người dùng xuất ảnh thời khóa biểu rồi bấm **Lưu hình ảnh** trong bảng chia sẻ của iPhone | Bảng chia sẻ của iOS có sẵn nút đó. App chỉ thêm ảnh, không đọc thư viện ảnh |

App **không** dùng camera, không xin quyền đọc Thư viện ảnh, không dùng vị trí, danh bạ hay micro. Hình
linh vật của 4 giao diện nằm sẵn trong app và là ảnh đại diện mặc định.

Ảnh đại diện hồ sơ (tùy chọn) chọn qua bộ chọn ảnh của hệ thống nên không cần khóa quyền. Ảnh chỉ lưu
trên máy, không đưa vào chuỗi mã/file chia sẻ, PDF hay ảnh xuất. Không thêm các gói `image_picker`,
`photo_manager`, `file_picker` vào app: các gói đó kéo theo mã Camera/Ảnh và làm Apple từ chối
(ITMS-90683). Chi tiết: `CLAUDE.md`, mục "Ảnh đại diện".

## Cái gì dùng lại từ app cũ, cái gì tạo mới

| Thứ | Dùng lại? | Vì sao |
|---|---|---|
| Tài khoản Apple Developer | **Dùng lại** | Một tài khoản chứa được nhiều app |
| Khóa API App Store Connect tên `codemagic` | **Dùng lại** | Khóa gắn với tài khoản, không gắn với app |
| Chứng chỉ **Apple Distribution** | **Dùng lại** | Chứng chỉ gắn với tài khoản |
| Mã app `com.phenv.ihuou` | **Tạo mới** | Mỗi app một mã |
| Mã app `com.phenv.ihuou.widget` | **Không tạo ở bản 1** | Bản 1 không có widget |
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
xong bấm nút **Quick Launch** cạnh file `.app` ở mục Artifacts. Lưu ý: cách này **không nhận được thông báo
nhắc nhở**, vì máy ảo trên trình duyệt không làm được việc đó.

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

## 2. Widget — bỏ qua ở bản 1

**Bản 1 không có widget. Bỏ qua mục này.** Chỉ cần App ID `com.phenv.ihuou` ở mục 1.

Ghi lại cho bản sau: khi có Mac và đã làm xong [IOS_WIDGET.md](IOS_WIDGET.md), mới đăng ký thêm App ID
`com.phenv.ihuou.widget` (Capability **App Groups**: `group.com.phenv.ihuou`), bật cùng App Group cho app
chính, và thêm provisioning profile cho widget vào Codemagic.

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
**Add Localization** > chọn **Vietnamese**. Tên app ở trang tiếng Việt đặt là `iHuou: Thời khóa biểu học sinh` (đúng 30 ký tự; nếu App Store Connect báo quá dài thì dùng `iHuou: Thời khóa biểu`). Lý do chọn tên, phụ đề và từ khóa: [app-store/aso-review.md](app-store/aso-review.md).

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

> Bản 1 không có widget nên không tạo hồ sơ thứ hai.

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

### Kiểm nhắc thông báo trên iPhone thật (làm đúng thứ tự)

Lý do phải làm riêng: gói thông báo vừa nâng từ bản 18 lên 23 và đoạn Swift trong `AppDelegate.swift`
(cho phép hiện thông báo khi app đang mở, chọn ảnh đại diện). **Chưa đoạn mã iOS nào được biên dịch lần nào**,
vì máy làm bản này là Windows. Máy Windows chỉ chứng minh được phần tính kế hoạch nhắc và chữ trong thông báo.
Việc iPhone có hiện thông báo hay không chỉ biết được ở các bước dưới đây.

**Bước 1. Đưa code lên GitHub** (nếu chưa). Codemagic đọc code từ GitHub, không đọc từ máy bạn.

**Bước 2. Build thử bằng Codemagic, không cần Apple.**
1. codemagic.io > app iHuou > **Start new build**.
2. Nhánh `main`, workflow **iOS - Build thử (không cần Apple)**, bấm **Start**.
3. Đợi 10 đến 15 phút. Ba bước phải xanh: **Get packages**, **Check and test**, **Build the app without signing**.
4. Đây là lần **đầu tiên** mã Swift và gói thông báo bản 23 được biên dịch. Nếu bước **Build the app without
   signing** đỏ: mở bước đó, sao chép **toàn bộ chữ đỏ** gửi cho người làm code. Đừng đi tiếp.

**Bước 3. Build bản TestFlight** (cần tài khoản Apple, làm xong mục 1 đến 6 ở trên).
1. **Start new build** > nhánh `main` > workflow **iOS - App Store** > **Start**. Mất 15 đến 25 phút.
2. Đợi thêm 10 đến 30 phút để Apple xử lý. App Store Connect > iHuou > **TestFlight**: bản build hết chữ
   "Processing" thì cài được.

**Bước 4. Cài bản thử.** Mở app **TestFlight** trên iPhone > iHuou > **Cài đặt** (hoặc **Cập nhật**).

**Bước 5. Thử nhắc.**
1. Mở iHuou. Nếu iPhone hỏi quyền gửi thông báo, chọn **Cho phép**.
2. **Khác > Nhắc nhở**. Kéo xuống cuối, bấm **Gửi thông báo thử**.
3. **Giữ app mở** và nhìn phía trên màn hình: một thông báo phải hiện ngay.
4. Vuốt về màn hình chính, **chờ đủ 1 phút**. Thông báo thứ hai phải đến.

**Bước 6. Đọc kết quả.**

| Bạn thấy | Nghĩa là | Việc cần làm |
|---|---|---|
| Cả hai thông báo (một cái ngay, một cái sau 1 phút) | Gửi được và đặt giờ được. Lời nhắc thật dùng cùng đường này nên chạy | Xong. Thử thêm một bài tập hạn ngày mai ở thẻ **Việc cần làm**, đóng app, xem tối có nhắc không |
| Chỉ thấy cái hiện ngay, **không thấy** cái sau 1 phút | Gửi được, nhưng **đặt giờ** bị lỗi. Lời nhắc thật sẽ không tới | Chụp ảnh cuối màn **Nhắc nhở**: nếu có dòng nhỏ báo lỗi, ảnh đó là thứ quan trọng nhất. Gửi cho người làm code |
| **Không thấy cái nào**, và app báo "iPhone chưa cho phép thông báo" | Quyền thông báo đang tắt | **Cài đặt iPhone > Thông báo > iHuou** > bật **Cho phép thông báo**, rồi thử lại |
| **Không thấy cái nào**, quyền đã bật | Có thể do chế độ **Tập trung / Không làm phiền** đang bật, hoặc lỗi trong mã iOS | Tắt Tập trung rồi thử lại. Vẫn không thấy thì chụp ảnh màn **Nhắc nhở** và **Cài đặt iPhone > Thông báo > iHuou**, gửi cho người làm code |
| Thấy cái hiện ngay **chỉ khi vuốt về màn hình chính**, không thấy khi app đang mở | Dòng `UNUserNotificationCenter.delegate` trong `AppDelegate.swift` không có tác dụng | Báo cho người làm code |

**Dòng nhỏ báo lỗi ở cuối màn Nhắc nhở:** chỉ hiện khi lần đặt nhắc gần nhất bị lỗi. Chữ ở đó chọn và
chép được. Không có dòng này nghĩa là lần đặt nhắc gần nhất không báo lỗi gì, **không** nghĩa là chắc chắn
thông báo sẽ tới: chỉ nút **Gửi thông báo thử** mới chứng minh được điều đó.

**Khung cảnh báo "Bạn đã tắt thông báo cho iHuou":** hiện khi đang bật một loại nhắc mà iPhone chưa cho phép
thông báo (đã từ chối, hoặc chưa từng được hỏi). iPhone không cho app phân biệt hai trường hợp này. Bấm
**Mở Cài đặt** để bật.

**Phải thử những việc sau trên máy thật**, vì máy ảo không làm được:

1. Mở app lần đầu, bấm **Xem thử bằng dữ liệu mẫu**, xem lịch của hồ sơ Hoàng Thu Hương hiện ra đúng chưa.
   Mở app lần đầu **không được** hiện hộp thoại xin quyền thông báo.
2. Cài lại app rồi bấm **Tạo hồ sơ của tôi**. Sau khi tạo hồ sơ,
   iPhone hiện hộp xin quyền gửi thông báo; hãy chọn **Cho phép**. Bấm **Xem thử bằng dữ liệu mẫu**
   cũng hiện hộp này (chỉ hỏi một lần, ở hồ sơ đầu tiên). Các loại nhắc đã bật sẵn từ lúc tạo hồ sơ. Thêm một bài
   tập đến hạn ngày mai ở thẻ **Việc cần làm**, đóng app, xem thông báo có đến không. Vào **Khác > Nhắc
   nhở** kiểm tra từng loại nhắc đang bật và tắt thử một loại.
   **Thử nhắc ngay, không phải chờ tới tối:** vào **Khác > Nhắc nhở**, kéo xuống cuối, bấm
   **Gửi thông báo thử**. Một thông báo hiện ngay (cả khi app đang mở). Vuốt về màn hình chính, chờ 1 phút
   thì thông báo thứ hai đến. Thấy cả hai nghĩa là nhắc chạy. Không thấy cái nào: kiểm **Cài đặt iPhone >
   Thông báo > iHuou** đã bật chưa, rồi báo lại cho người làm code kèm ảnh chụp màn hình.
3. Thử trên **iPad** nếu bạn có: lịch tuần phải dàn ra theo chiều ngang màn hình, không phải giao diện
   điện thoại bị kéo giãn. Đây là chỗ Apple hay bắt lỗi.
4. **Khác > Sao lưu và khôi phục**: lưu một file sao lưu, xóa app, cài lại, khôi phục từ file đó.
5. **Khác > Ngôn ngữ**: đổi sang English và ngược lại, xem có chỗ nào còn chữ sai ngôn ngữ.
6. **Khác > Xuất và in**: lưu thành ảnh và PDF, mở ra xem có đọc được không. Trong bảng chia sẻ của
   iPhone, thử bấm **Lưu hình ảnh**: iPhone hỏi quyền thêm ảnh vào thư viện, bấm cho phép, ảnh phải vào
   app Ảnh.
7. **Khác > Chia sẻ thời khóa biểu**: chọn **Chuỗi mã** > Sao chép. Rồi **Khác > Nhận thời khóa biểu** >
   **Dán chuỗi mã**, xem phần xem trước có đúng số môn, số tiết không. Thử thêm cách **File**.
8. **Khác > Giao diện**: đổi qua cả 4 giao diện (kể cả Pixel Pop: chữ pixel ở nhãn ngắn và các con số có đọc rõ không). Bật chế độ Tối của iPhone (Cài đặt > Màn hình & Độ sáng),
   app phải đổi sang bản tối theo.

9. **Khác > thẻ hồ sơ ở đầu trang > nút Sửa (hình cây bút)** > mục **Ảnh đại diện** > **Chọn ảnh** (khi đã có ảnh thì nút tên **Đổi ảnh**). iPhone mở bộ chọn ảnh của hệ thống
   (app **không** hỏi quyền Thư viện ảnh; nếu thấy hộp xin quyền Ảnh là lỗi, ghi lại). Chạm chọn một ảnh >
   chọn khung vuông hoặc tròn, kéo và thu phóng > **Lưu**. Ảnh mới phải hiện ở hồ sơ. Thử thêm: thay ảnh,
   **Xóa ảnh** (phải hỏi xác nhận, rồi quay về khuôn mặt linh vật), tạo file sao lưu có và không bật
   **Kèm ảnh đại diện** rồi khôi phục, và kiểm tra chuỗi mã chia sẻ không mang ảnh sang máy nhận.
10. Bật **VoiceOver** (Cài đặt > Trợ năng) và duyệt thử màn hình ảnh đại diện: mỗi nút phải được đọc ra tên.

> Widget không có trong bản 1, nên không có gì để thử ở màn hình chính iPhone.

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

### Đăng trang chính sách lên GitHub Pages (làm một lần, trên web GitHub)

File `.github/workflows/pages.yml` đã có trong repo. Nó tự build và đăng trang mỗi khi có thay đổi được đẩy
lên nhánh `main`. Bạn chỉ phải bật Pages một lần, rồi chạy thử:

1. Mở trình duyệt, vào `https://github.com/vanphenguyen/iHuou` và đăng nhập GitHub.
2. Bấm thẻ **Settings** (thanh ngang trên cùng của repo, bên phải cùng).
3. Ở cột bên trái, bấm **Pages** (nằm trong nhóm "Code and automation").
4. Ở mục **Build and deployment**, ô **Source**, bấm danh sách thả xuống và chọn **GitHub Actions**.
   Không cần bấm Save, GitHub tự lưu.
5. Bấm thẻ **Actions** (thanh ngang trên cùng của repo).
6. Ở cột bên trái bấm **Deploy GitHub Pages**. Nếu không thấy tên này thì file `pages.yml` chưa được đẩy
   lên nhánh `main`: đẩy lên trước rồi làm lại từ bước 5.
7. Bấm nút **Run workflow** (bên phải), giữ nhánh **main**, bấm nút xanh **Run workflow**. Đợi 3 đến 8
   phút, tới khi dòng chạy có dấu tick xanh. Nếu có dấu X đỏ, bấm vào dòng đó, chụp màn hình phần bị
   đỏ và gửi cho người làm code.
8. Mở `https://vanphenguyen.github.io/iHuou/privacy.html` bằng trình duyệt. Phải thấy chữ "Chính sách
   quyền riêng tư" và bản tiếng Anh bên dưới. Đây là đường dẫn dán vào ô **Privacy Policy URL** của
   App Store Connect.

Ghi chú:

- Lỗi thường gặp: repo ở chế độ **Private** và gói GitHub không cho Pages. Khi đó vào **Settings** >
  **General** > kéo xuống **Danger Zone** > **Change repository visibility** để đổi sang **Public**,
  hoặc nâng gói. Hãy chắc chắn không có file bí mật trong repo trước khi đổi.
- Trang chủ `https://vanphenguyen.github.io/iHuou/` là bản web của app (cùng gói build), không phải
  trang chính sách. App Store chỉ cần đường dẫn `privacy.html`.
- Mỗi lần sửa `web/privacy.html` rồi đẩy lên `main`, trang tự cập nhật sau vài phút.
- Workflow dùng Flutter 3.50.0 (kênh stable) qua `subosito/flutter-action`. Nếu bước **Cài Flutter**
  báo không tìm thấy bản này, đọc ghi chú ngay trong `pages.yml` để biết cách xử lý.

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
| Chia sẻ không cần mạng bằng chuỗi mã và file; nhận lại có xem trước | Có |
| Xuất thời khóa biểu ra ảnh và PDF | Có |
| 4 giao diện (Little Forest, Sweet Bloom, Brave Explorer, Pixel Pop), mỗi cái có bản sáng và tối theo iPhone | Có |
| Đầy đủ tiếng Việt và tiếng Anh | Có |

Không có trong bản 1 và **không được nhắc trên store**: mã QR, widget, nhập lịch từ ảnh (OCR), website
Smart Share. Bản 1 đủ chức năng học tập độc lập để đáp ứng 4.2.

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

Hai chức năng để sau là thật sự chưa làm. **Không được viết trong mô tả store rằng đã có.** Ghi chú cho
người duyệt trong `listing.md` chỉ liệt kê những gì đang có, kèm đường bấm cụ thể, nên người duyệt không
phải đi tìm chức năng nào.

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
| ☐ | Mở app lần đầu không hiện hộp xin quyền thông báo; hộp chỉ hiện sau khi tạo hồ sơ đầu tiên |
| ☐ | Đặt ảnh đại diện (Khác > thẻ hồ sơ > nút Sửa > Ảnh đại diện): bộ chọn ảnh của hệ thống mở ra, app không hỏi quyền Thư viện ảnh |
| ☐ | `Info.plist` chỉ có khóa quyền `NSPhotoLibraryAddUsageDescription` (không có khóa Ảnh đọc, không có Camera) |
| ☐ | **Khác > Chia sẻ thời khóa biểu** chỉ có **Chuỗi mã** và **File**, không có mã QR |
| ☐ | Đã mở thử trên iPad và giao diện không bị kéo giãn |
| ☐ | Đã thử xuất và khôi phục file sao lưu |
| ☐ | Mở `https://vanphenguyen.github.io/iHuou/privacy.html` bằng trình duyệt, trang hiện ra bình thường |
| ☐ | Đã tải 7 ảnh iPhone 6.9" cho tiếng Việt hoặc tiếng Anh lên App Store Connect |
| ☐ | Đã tải 7 ảnh iPad 13" cho tiếng Việt hoặc tiếng Anh lên App Store Connect |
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
| ☐ | Trong app và trên trang store không có chỗ nào nhắc đến mã QR, widget, OCR hay website Smart Share |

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

Việc còn bắt buộc trước khi gửi duyệt:

- **Chưa thử app trên máy thật.** Phải làm mục 8 trên iPhone và iPad thật trước khi Submit.
- **Ảnh đã tạo xong:** có 7 ảnh iPhone và 7 ảnh iPad cho từng ngôn ngữ trong
  `docs/app-store/screenshots/`. Chỉ còn việc chọn một bộ ngôn ngữ và tải lên App Store Connect.
- **Bản 1 không có widget và không có mã QR.** Không ghi hai thứ đó trên trang store.

Thứ tự 7 ảnh (giống nhau ở cả 3 cỡ và 2 ngôn ngữ): 1 Trang chủ, 2 Mỗi con một hồ sơ (cho phụ huynh), 3 Lịch học theo ngày (tiết đang học),
4 Lịch tuần, 5 Việc cần làm, 6 Chia sẻ thời khóa biểu (chuỗi mã, file), 7 Chọn giao diện (4 giao diện).
Chi tiết ở [listing.md](app-store/listing.md), mục "Ảnh chụp màn hình".
