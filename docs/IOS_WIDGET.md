# Widget màn hình chính trên iPhone — các bước phải làm bằng tay

> **Widget KHÔNG có trong bản 1 (1.0.0).** File này là kế hoạch cho bản sau. Trang App Store, ảnh
> chụp và ghi chú cho người duyệt của bản 1 không được nhắc tới widget.

Phần Dart và Swift đã viết xong. Nhưng **widget chỉ chạy sau khi thêm một
"target" mới trong Xcode**, và việc đó không thể làm bằng code từ máy Windows.
File này ghi từng bước bấm.

Cần: một máy Mac có Xcode. Nếu không có Mac, xem mục
["Không có Mac thì sao"](#không-có-mac-thì-sao) ở cuối.

---

## Vì sao phải làm tay

Widget trên iPhone là **một app con** nằm trong app chính. Nó có mã riêng,
chứng chỉ riêng, và chạy trong một tiến trình riêng. File
`ios/Runner.xcodeproj/project.pbxproj` quyết định những target nào được build;
sửa file đó bằng tay rất dễ làm hỏng cả project, nên Apple muốn ta thêm target
qua giao diện Xcode.

Những file đã có sẵn trong repo, **không phải tạo lại**:

| File | Việc của nó |
| --- | --- |
| `ios/IHuouWidget/IHuouWidget.swift` | Vẽ widget |
| `ios/IHuouWidget/Info.plist` | Khai báo đây là widget |
| `ios/IHuouWidget/IHuouWidget.entitlements` | Khai báo App Group |
| `ios/IHuouWidget/vi.lproj/Localizable.strings` | Chữ tiếng Việt |
| `ios/IHuouWidget/en.lproj/Localizable.strings` | Chữ tiếng Anh |
| `lib/services/widget_bridge.dart` | App tính sẵn dữ liệu rồi ghi cho widget |

---

## Phần 1 — Trên trang web của Apple

Làm trước, vì Xcode cần những thứ này.

### 1.1 Tạo App Group

App và widget là hai app khác nhau, nên mặc định **không đọc được dữ liệu của
nhau**. App Group là cái "ngăn chung" cho hai bên.

1. Vào <https://developer.apple.com/account/resources/identifiers/list>
2. Bấm **+** (xanh, cạnh chữ "Identifiers")
3. Chọn **App Groups** → **Continue**
4. Description: `iHuou shared data`
5. Identifier: `group.com.phenv.ihuou`
6. **Continue** → **Register**

> Chuỗi `group.com.phenv.ihuou` phải **đúng từng chữ**. Nó đã được ghi cứng ở
> ba nơi: `lib/services/widget_bridge.dart`,
> `ios/IHuouWidget/IHuouWidget.entitlements`, và `ios/IHuouWidget/IHuouWidget.swift`.
> Sai một ký tự thì widget hiện trống mà không báo lỗi gì.

### 1.2 Tạo App ID cho widget

Widget cần mã app riêng, không dùng chung với app chính.

1. Vẫn ở trang **Identifiers**, bấm **+**
2. Chọn **App IDs** → **Continue** → chọn **App** → **Continue**
3. Description: `iHuou Widget`
4. Bundle ID: chọn **Explicit**, điền `com.phenv.ihuou.widget`
5. Kéo xuống danh sách **Capabilities**, tích **App Groups**
6. **Continue** → **Register**

### 1.3 Bật App Group cho app chính

App chính cũng phải vào được ngăn chung đó.

1. Ở trang **Identifiers**, bấm vào `com.phenv.ihuou` (app chính)
2. Tìm **App Groups**, tích vào
3. Bấm **Edit** cạnh App Groups → tích `group.com.phenv.ihuou` → **Continue**
4. **Save**

### 1.4 Làm lại cho App ID của widget

1. Bấm vào `com.phenv.ihuou.widget`
2. **Edit** cạnh App Groups → tích `group.com.phenv.ihuou` → **Continue**
3. **Save**

> Sau khi sửa App ID, **provisioning profile cũ hết hiệu lực**. Codemagic tự
> tạo lại profile mới nếu dùng `app_store_connect` integration như trong
> `codemagic.yaml`, nên không phải làm gì thêm.

---

## Phần 2 — Trong Xcode (cần máy Mac)

### 2.1 Mở project

> **Làm trước:** gói `home_widget` đã bị **gỡ khỏi `pubspec.yaml`** ở bản 1 (để tránh
> thiếu `PrivacyInfo.xcprivacy`). Phải thêm lại gói này vào mục `dependencies` của
> `pubspec.yaml` trước (dùng bản mới nhất tương thích), rồi mới chạy `flutter pub get`.
> Không thêm lại thì `flutter pub get` không kéo plugin về và bước dưới không có tác dụng.
>
> Trong `lib/services/widget_bridge.dart`, phần tính dữ liệu (`buildPayload`) vẫn còn, nhưng
> `push()` chỉ tính rồi bỏ, `init()` để trống (không khai báo App Group). Sau khi thêm lại gói,
> phải viết lại phần ghi dữ liệu và khai báo App Group `group.com.phenv.ihuou` trong hai hàm đó.

```bash
cd ihuou
# (đã thêm home_widget vào pubspec.yaml như ghi chú ở trên)
flutter pub get          # bắt buộc, để có plugin home_widget
open ios/Runner.xcworkspace
```

> Mở **`Runner.xcworkspace`**, KHÔNG phải `Runner.xcodeproj`. Mở sai file thì
> thiếu toàn bộ plugin Flutter và build sẽ lỗi hàng loạt.

### 2.2 Thêm target widget

1. Menu **File → New → Target…**
2. Chọn tab **iOS**, tìm **Widget Extension** → **Next**
3. Điền:
   - Product Name: `IHuouWidget` (đúng chữ này, vì Dart gọi widget theo tên)
   - Team: chọn team của bạn
   - **BỎ TÍCH** "Include Live Activity"
   - **BỎ TÍCH** "Include Configuration App Intent"
4. **Finish**
5. Xcode hỏi "Activate scheme IHuouWidget?" → bấm **Cancel** (giữ scheme Runner)

Xcode vừa tạo một thư mục `IHuouWidget` với mã mẫu. Bước sau sẽ thay bằng mã
thật trong repo.

### 2.3 Thay mã mẫu bằng mã trong repo

1. Trong khung bên trái, mở thư mục **IHuouWidget**
2. Chọn hết các file Xcode vừa tạo (`IHuouWidget.swift`,
   `IHuouWidgetBundle.swift`, `AppIntent.swift` nếu có), bấm **Delete** →
   **Move to Trash**
3. Chuột phải thư mục **IHuouWidget** → **Add Files to "Runner"…**
4. Chọn đúng 5 file trong `ios/IHuouWidget/`:
   - `IHuouWidget.swift`
   - `Info.plist`
   - `IHuouWidget.entitlements`
   - `vi.lproj/Localizable.strings`
   - `en.lproj/Localizable.strings`
5. Trong hộp thoại, phần **Add to targets**: chỉ tích **IHuouWidget**,
   **bỏ tích Runner**
6. **BỎ TÍCH** "Copy items if needed" (file đã nằm đúng chỗ rồi)
7. **Add**

> Nếu tích cả Runner thì app chính cũng cố build mã widget và sẽ báo lỗi
> `@main` bị trùng.

### 2.4 Trỏ Info.plist cho đúng

1. Chọn project **Runner** ở trên cùng khung bên trái
2. Cột TARGETS, chọn **IHuouWidget**
3. Tab **Build Settings**, ô tìm kiếm gõ `Info.plist`
4. Sửa **Info.plist File** thành `IHuouWidget/Info.plist`

### 2.5 Bật App Group cho cả hai target

Làm **hai lần**: một cho `Runner`, một cho `IHuouWidget`.

1. Chọn target **Runner** → tab **Signing & Capabilities**
2. Bấm **+ Capability** (góc trên bên trái của khung)
3. Gõ `App Groups`, bấm đúp
4. Bấm **+** trong ô App Groups vừa hiện
5. Điền `group.com.phenv.ihuou` → **OK**, rồi tích vào nó
6. **Lặp lại từ bước 1 cho target `IHuouWidget`**

### 2.6 Đặt phiên bản iOS tối thiểu

1. Target **IHuouWidget** → tab **General**
2. **Minimum Deployments** → iOS: chọn **17.0**

> Widget dùng `containerBackground(for:)`, chỉ có từ iOS 17. App chính vẫn chạy
> được từ iOS 15; iPhone cũ hơn chỉ là không có widget.

### 2.7 Thử ngay trên máy thật

1. Cắm iPhone vào Mac
2. Chọn scheme **Runner** và thiết bị là iPhone của bạn
3. Bấm **▶** (Run)
4. **Mở app iHuou, tạo hồ sơ hoặc nạp dữ liệu mẫu, rồi thoát ra**

   Quan trọng: widget chỉ có dữ liệu sau khi app chạy ít nhất một lần. Chưa mở
   app thì widget hiện "Mở app iHuou để xem lịch học".

5. Về màn hình chính, nhấn giữ chỗ trống → bấm **+** góc trên
6. Tìm `iHuou`, chọn cỡ, bấm **Add Widget**

---

## Kiểm tra: widget hiện gì là đúng

| Trường hợp | Widget phải hiện |
| --- | --- |
| Chưa mở app lần nào | "Mở app iHuou để xem lịch học" |
| Hôm nay có tiết | Giờ và tên môn của các tiết |
| Hôm nay hết tiết | "Không có tiết" và lịch ngày mai |
| Đã đánh dấu nghỉ cả ngày | "Được nghỉ" |
| Đổi máy sang tiếng Anh | Chữ đổi sang tiếng Anh |

Nếu widget **trống hoặc toàn chữ "Mở app"** dù đã mở app rồi, gần như chắc chắn
là App Group sai. Kiểm tra lại: chuỗi `group.com.phenv.ihuou` ở Phần 1.1, ở
mục 2.5 cho **cả hai** target, và trong
`ios/IHuouWidget/IHuouWidget.entitlements`.

---

## Sau khi làm xong, nhớ commit

Xcode đã sửa `ios/Runner.xcodeproj/project.pbxproj` và
`ios/Runner/Runner.entitlements`. **Phải commit hai file này**, nếu không
Codemagic build lại sẽ không có widget.

```bash
git add ios/
git commit -m "Thêm target widget cho iOS"
```

---

## Không có Mac thì sao

Codemagic build được app chính mà **không cần** target widget: app vẫn chạy
bình thường, chỉ là không có widget để thêm vào màn hình chính.
`lib/services/widget_bridge.dart` bắt mọi lỗi và bỏ qua, nên app không văng.

Nên:

- **Phát hành bản đầu không có widget.** Hoàn toàn được, App Store không bắt
  phải có widget.
- Khi nào có Mac (mượn, hoặc thuê Mac theo giờ) thì làm Phần 2, commit, build
  lại và cập nhật app.

Đừng cố sửa `project.pbxproj` bằng tay để "thêm widget từ Windows". File đó dài
mấy nghìn dòng với mã băm liên kết chéo; sửa sai là cả project không mở được
nữa, và lỗi rất khó tìm.

---

## Giới hạn đã biết

- **Chưa chạy thử trên iPhone thật.** Máy làm bản này là Windows, không có
  Xcode, nên phần Swift mới chỉ được viết đúng theo tài liệu WidgetKit, chưa
  được biên dịch lần nào. Lỗi cú pháp Swift (nếu có) sẽ lộ ra ở lần build đầu
  trong Xcode.
- Widget tự vẽ lại mỗi 30 phút, và mỗi lần dữ liệu trong app đổi. iOS có thể
  giãn thời gian này ra để tiết kiệm pin, nên "tiết tiếp theo" đôi khi chậm
  vài phút.
- Widget **chỉ đọc**, không bấm để đánh dấu xong được. Bấm vào widget là mở app.
