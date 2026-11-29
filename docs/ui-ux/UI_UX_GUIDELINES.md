# iHuou — UI/UX Design Guidelines

> Tài liệu định hướng thiết kế lại giao diện và trải nghiệm người dùng cho iHuou.
> **Đọc cùng:** `docs/BRD/BRD.md` (nguồn yêu cầu nghiệp vụ chuẩn) và `docs/APP_STORE.md` (phạm vi phát hành hiện tại).
> **Mục tiêu:** làm mới toàn bộ visual UI/UX, nhận diện mascot và hệ thống theme; không viết lại hoặc làm mất các chức năng nghiệp vụ đã có.

- Sản phẩm: iHuou — School Planner / Thời khóa biểu
- Nền tảng ưu tiên: iOS, hỗ trợ iPhone và iPad
- Ngôn ngữ: Tiếng Việt và English
- Đối tượng: học sinh lớp 1–12 và phụ huynh
- Trạng thái: Design baseline cho AI Developer và QA

---

## 1. Mục tiêu thiết kế

iHuou là một người bạn đồng hành học tập gần gũi, giúp học sinh và phụ huynh quản lý lịch học, bài tập, kỳ thi và các hoạt động học tập hằng ngày.

Giao diện phải đạt đồng thời các mục tiêu:

1. **Đáng yêu nhưng không trẻ con hóa toàn bộ sản phẩm:** mascot hươu là điểm nhận diện thân thiện; giao diện vẫn đủ hiện đại, chỉn chu để học sinh THCS, THPT và phụ huynh sử dụng.
2. **Cá nhân hóa thực chất:** MVP phát hành với 3 theme có cá tính thị giác rõ ràng; kiến trúc phải sẵn sàng bổ sung theme trong các bản cập nhật mà không phải viết lại giao diện.
3. **Dễ nhìn, dễ thao tác:** lịch hôm nay, tiết tiếp theo, bài tập sắp đến hạn và lịch kiểm tra phải được nhận biết nhanh.
4. **Nhất quán:** mọi theme dùng chung cấu trúc điều hướng, quy tắc tương tác và phân cấp thông tin.
5. **Đúng nghiệp vụ:** thiết kế không được làm thay đổi dữ liệu, quy tắc lịch, quyền riêng tư hoặc phạm vi tính năng trong BRD.
6. **Responsive:** bố cục được thiết kế riêng cho iPhone và iPad, không kéo giãn giao diện điện thoại trên màn hình lớn.

### Cảm giác thương hiệu

- Thân thiện, ấm áp, tích cực, thông minh, có sức sống.
- Hiện đại, gọn gàng, có chiều sâu vừa phải.
- Có chất riêng của một ứng dụng giáo dục, không giống dashboard quản trị doanh nghiệp.
- Không dùng phong cách kinh dị, quái vật, fantasy u tối hoặc mascot có vẻ hung dữ.
- Không biến tất cả màn hình thành tranh minh họa; nội dung lịch và dữ liệu vẫn là trọng tâm.

---

## 2. Quy chuẩn linh vật và logo iHuou

### 2.1. Hình tượng bắt buộc

Linh vật là **một chú hươu con dễ thương, hiền lành và thân thiện**. Người nhìn phải nhận ra ngay đó là hươu, không phải quái vật, thú dữ hay sinh vật fantasy.

Đặc điểm tạo hình:

- Đầu hơi lớn hơn thân theo tỷ lệ nhân vật hoạt hình dễ thương.
- Mặt tròn hoặc oval mềm, má nhẹ, mõm nhỏ.
- Đôi mắt to vừa phải, long lanh, ánh nhìn hiền và vui vẻ; không dùng mắt đỏ, mắt phát sáng đáng sợ hoặc ánh nhìn dữ.
- Tai hươu mềm, bo tròn, cân đối hai bên.
- Gạc nhỏ, ngắn, bo tròn như gạc hươu con; không nhọn dài, không giống sừng quỷ.
- Mũi nhỏ, miệng cười nhẹ; biểu cảm tích cực.
- Chân và thân cân đối, đường nét tròn mềm.
- Có thể dùng màu nâu hạt dẻ, kem, be, caramel hoặc màu pastel phù hợp theme.
- Phong cách ưu tiên: **premium cute 2D/3D mascot**, clean vector hoặc soft 3D toy-like; không dùng photorealistic.

### 2.2. Những điều tuyệt đối tránh

- Không tạo hươu có răng nanh, móng vuốt, cơ bắp, miệng há rộng hoặc biểu cảm gầm gừ.
- Không gạc dài, nhọn, phân nhánh phức tạp như quái vật.
- Không mắt đen sâu, mắt phát sáng, hốc mắt tối, mặt méo hoặc tỷ lệ giải phẫu đáng sợ.
- Không thêm gai, vảy, sừng phụ, cánh, giáp hoặc yếu tố quỷ/demon.
- Không dùng nền tối, khói lửa hoặc ánh sáng kinh dị cho logo chính.
- Không thay đổi loài vật hoặc silhouette đến mức không còn nhận ra mascot iHuou.
- Không tự ý tạo nhiều linh vật khác nhau cho từng theme.

### 2.3. Biến thể biểu cảm

Tạo một bộ biểu cảm từ cùng một nhân vật gốc:

- Default: mỉm cười, đứng/ngồi thân thiện.
- Greeting: giơ chân chào.
- Studying: đọc sách hoặc đeo ba lô.
- Success: vui mừng khi hoàn thành bài tập.
- Reminder: biểu cảm chú ý nhẹ khi có lịch sắp tới.
- Empty state: ngồi cạnh quyển vở, động viên người dùng.
- Celebration: vui vẻ nhưng không quá phấn khích.

Biểu cảm chỉ là asset trang trí/trạng thái, không được che khuất thông tin hoặc làm chậm thao tác.

### 2.4. Quy tắc logo và app icon

- Tạo logo chính có thể dùng trên màn hình chào, trang giới thiệu theme và tài liệu marketing.
- App icon phải nhận diện được ở kích thước nhỏ: ưu tiên đầu chú hươu hoặc khuôn mặt chú hươu, silhouette đơn giản, nền sạch, tương phản tốt.
- Không nhồi chữ iHuou, slogan, nhiều vật thể hoặc chi tiết nhỏ vào app icon.
- Chuẩn bị asset nền sáng và nền tối nếu cần; không tự thêm viền giả khi hệ điều hành đã xử lý mask icon.
- Asset App Store phải đúng yêu cầu nền tảng; icon iOS 1024×1024, không có alpha/transparency.
- Các theme có thể thay trang phục, phụ kiện hoặc bối cảnh minh họa của mascot nhưng phải giữ nguyên khuôn mặt, hình dáng đầu, đôi tai và nhận diện cốt lõi.

---

## 3. Đối tượng người dùng và định hướng trải nghiệm

Không được mặc định giới tính hoặc tuổi quyết định người dùng bắt buộc phải chọn theme nào. Nhóm dưới đây là **persona để định hướng phong cách**, không phải quy tắc khóa theme.

| Persona | Nhu cầu chính | Cảm giác giao diện |
|---|---|---|
| Phụ huynh | Xem nhanh lịch của một/nhiều con, theo dõi bài tập và kỳ thi | Điềm tĩnh, rõ ràng, tin cậy, ít trang trí |
| Học sinh tiểu học | Nhận biết tiết học và nhiệm vụ bằng hình ảnh, thao tác đơn giản | Tươi sáng, vui nhộn, thân thiện |
| Học sinh thích phong cách dễ thương | Cá nhân hóa không gian học tập | Pastel, mềm mại, sticker/illustration tinh tế |
| Học sinh thích phong cách năng động | Xem lịch nhanh, cảm giác chủ động và thành tích | Mạnh mẽ, thể thao, khám phá, màu sắc có năng lượng |
| Học sinh THCS/THPT | Quản lý nhiều môn, deadline, lịch thi | Hiện đại, gọn, cá tính, ít cảm giác trẻ con |

Một người dùng bất kỳ được chọn bất kỳ theme nào. Không tự động đổi theme theo giới tính, tên, lớp hoặc hồ sơ.

---

## 4. Hệ thống theme và lộ trình phát hành

### 4.1. Nguyên tắc

Theme là hệ thống cá nhân hóa đầy đủ, không chỉ đổi màu. Mỗi theme (bao gồm theme MVP và theme bổ sung về sau) phải có:

- Bảng màu riêng: primary, secondary, background, surface, text, border, success, warning, error.
- Typography và cấp độ chữ phù hợp.
- Bộ icon/illustration phù hợp.
- Phong cách card, button, chip, tab và navigation.
- Họa tiết hoặc background trang trí ở mức vừa phải.
- Phong cách mascot/ảnh preview riêng nhưng vẫn giữ nhận diện iHuou.
- Trạng thái pressed, selected, disabled, loading, empty và error.
- Độ tương phản và khả năng đọc đạt yêu cầu.

### 4.2. Bộ theme theo từng giai đoạn

**Phạm vi MVP — chỉ triển khai 3 theme:**

1. **Little Forest (mặc định):** khu rừng sáng, xanh lá non, kem, vàng nắng; hươu con và lá cây. Đây là diện mạo nhận diện mặc định của iHuou.
2. **Sweet Bloom:** hồng phấn, lavender, kem; hoa nhỏ và sticker tinh tế, mềm mại, dễ thương.
3. **Brave Explorer:** navy, xanh cobalt, cam hoặc vàng; cảm giác khám phá, năng động, huy hiệu/bản đồ và mascot đeo ba lô.

**Định hướng tương lai — không triển khai trong MVP:**

| # | Theme | Giai đoạn | Định hướng hình ảnh |
|---|---|---|---|
| 1 | Little Forest | MVP | Khu rừng sáng, xanh lá non, kem, vàng nắng; hươu con và lá cây |
| 2 | Sweet Bloom | MVP | Hồng phấn, lavender, kem; hoa nhỏ, nơ/sticker tinh tế, mascot đáng yêu |
| 3 | Brave Explorer | MVP | Navy, xanh cobalt, cam hoặc vàng; huy hiệu, bản đồ, hành trình, mascot đeo ba lô |
| 4 | Teen Minimal | Tương lai | Trắng/ghi, xanh hoặc tím nhấn; typography rõ, ít họa tiết, card gọn |
| 5 | Midnight Focus | Tương lai | Nền xanh đen/tím than, điểm nhấn neon tiết chế; tương phản cao, không cyberpunk rối mắt |
| 6 | Parent Calm | Tương lai | Xanh sage, be, trắng ngà; bố cục chững chạc, sạch, ưu tiên dữ liệu |
| 7 | Elegant Study | Tương lai | Navy, ivory, champagne hoặc plum; đường nét tinh tế, khoảng trắng rộng |
| 8 | Nature Classic | Tương lai | Xanh rừng, nâu gỗ, kem; texture giấy/thiên nhiên rất nhẹ |

**Lưu ý:** tên theme có thể được bản địa hóa khi hiển thị. Không dùng nhãn như “theme dành riêng cho bé trai/bé gái” để giới hạn quyền chọn. Có thể dùng mô tả “phong cách năng động”, “phong cách dễ thương” thay cho định kiến giới.

### 4.3. Theme preview

Màn hình chọn theme phải có:

- Thumbnail đủ lớn để nhìn ra cá tính theme.
- Tên và mô tả ngắn.
- Preview thực tế gồm ít nhất: header trang chủ, một card thời khóa biểu, một card bài tập và một thành phần điều hướng.
- Trạng thái theme đang áp dụng.
- Nút áp dụng rõ ràng; có thể xem thử trước khi xác nhận.
- Lưu lựa chọn theo từng hồ sơ học sinh như yêu cầu nghiệp vụ đã được xác minh.
- Không làm thay đổi dữ liệu hoặc nội dung nghiệp vụ khi đổi theme.

Trong MVP, không chấp nhận 3 ô preview chỉ khác nhau ở màu nền trong khi card, icon, typography và minh họa giống hệt nhau. Khi bổ sung theme, áp dụng cùng tiêu chuẩn này.

---

## 5. Design system chung

### 5.1. Bố cục và khoảng cách

- Thiết kế mobile-first nhưng phải có layout riêng cho iPad.
- Dùng lưới và spacing nhất quán; ưu tiên khoảng trắng, tránh nhồi nhiều card.
- Nội dung quan trọng nằm ở vùng dễ nhìn, không phụ thuộc thao tác khó với tới.
- Bo góc mềm, có hệ thống; không bo mọi thành phần quá mức.
- Bóng đổ nhẹ và có chủ đích; tránh hiệu ứng nổi dày đặc.
- Nền chính nên dịu, bề mặt nội dung đủ tương phản.
- Không dùng gradient, texture, sticker hoặc animation ở mọi nơi cùng lúc.

### 5.2. Typography

- Chọn font sans-serif hiện đại, hỗ trợ tiếng Việt đầy đủ và hiển thị tốt trên iOS.
- Phân cấp rõ: page title, section title, card title, body, caption, metadata.
- Không dùng font viết tay hoặc display font cho dữ liệu lịch, deadline và nội dung dài.
- Không dùng chữ quá mảnh trên nền màu.
- Kiểm tra dấu tiếng Việt, chữ hoa, số, ký hiệu và chuỗi tiếng Anh dài.
- Không cố định chiều cao khiến chữ bị cắt khi tăng cỡ chữ hệ thống.

### 5.3. Màu và trạng thái

- Mỗi môn học có thể có màu nhận diện, nhưng màu phải được phân biệt bằng nhãn/tên/icon, không chỉ dựa vào màu.
- Trạng thái bài tập: chưa hoàn thành, đã hoàn thành, quá hạn (nếu nghiệp vụ hiện tại hỗ trợ).
- Trạng thái lịch: lịch thường, lịch đổi, nghỉ, học bù, tiết trống phải phân biệt rõ.
- Warning/error/success phải nhất quán trên mọi theme.
- Kiểm tra tương phản chữ/nền; không hy sinh khả năng đọc để giữ màu trang trí.

### 5.4. Component

Thiết kế thành component dùng lại, tối thiểu:

- App bar / page header.
- Bottom navigation hoặc navigation rail phù hợp thiết bị.
- Profile switcher.
- Theme card và theme preview.
- Subject chip.
- Timetable lesson card.
- Date/week selector.
- Homework/task card.
- Exam/event card.
- Reminder setting row.
- Empty state / error state / loading state.
- Confirmation dialog / bottom sheet.
- Primary, secondary, text và destructive button.
- Form field, dropdown, checkbox, toggle và search field.

Các component dùng chung hành vi và cấu trúc giữa các theme; theme chỉ cung cấp token và asset tương ứng.

---

## 6. Kiến trúc thông tin và điều hướng

AI phải khảo sát app hiện tại và đối chiếu BRD trước khi thay đổi navigation. Đề xuất cấu trúc cấp cao:

1. **Hôm nay / Home:** tổng quan lịch hôm nay, tiết tiếp theo, bài tập gần hạn và lịch kiểm tra gần nhất.
2. **Thời khóa biểu:** xem ngày/tuần, chuyển tuần, lịch A/B hoặc chẵn/lẻ, thêm/sửa tiết và xem lịch ngoại lệ.
3. **Nhiệm vụ:** bài tập, deadline, lịch kiểm tra/thi và lịch cá nhân.
4. **Chuẩn bị:** sách vở/đồ dùng cần mang theo nếu module hiện tại có.
5. **Cài đặt / More:** hồ sơ, năm học, môn học, nhắc nhở, theme, ngôn ngữ, import/share/export, backup/restore và cài đặt.

Đây là gợi ý nhóm điều hướng, không phải yêu cầu xóa hoặc gộp chức năng hiện tại. AI phải giữ mọi chức năng thuộc baseline BRD và chọn cách tổ chức ít tầng, dễ tìm.

### 6.1. Trang Home

Thứ tự ưu tiên nội dung:

1. Chào người dùng và hiển thị hồ sơ đang chọn; chuyển hồ sơ dễ tìm.
2. Ngày hiện tại và thông tin ngắn gọn.
3. Lịch hôm nay hoặc tiết tiếp theo.
4. Bài tập sắp đến hạn.
5. Lịch kiểm tra/sự kiện sắp tới.
6. Lối tắt đến thao tác thường dùng.

Không để mascot chiếm phần lớn màn hình Home. Mascot chỉ tạo cảm xúc và hỗ trợ nhận diện; dữ liệu học tập phải nổi bật hơn.

### 6.2. Màn hình thời khóa biểu

- Có chuyển đổi ngày/tuần trực quan.
- Ngày hiện tại được nhận diện rõ.
- Thể hiện giờ bắt đầu/kết thúc, môn học và thông tin liên quan.
- Phân biệt lịch gốc với lịch thay đổi/ngoại lệ.
- Tiết trống và ngày nghỉ không được gây hiểu nhầm là dữ liệu bị thiếu.
- Thao tác thêm/sửa tiết dễ tiếp cận nhưng không che lịch.
- Trên màn hình rộng, tận dụng không gian theo chiều ngang thay vì phóng to một cột điện thoại.

### 6.3. Form và thao tác nhập liệu

- Chia form dài thành nhóm có tiêu đề.
- Đặt nhãn bên ngoài field, không chỉ dùng placeholder.
- Báo lỗi cạnh trường liên quan bằng ngôn ngữ dễ hiểu.
- Giữ dữ liệu người dùng đã nhập khi có lỗi.
- Các thao tác xóa, thay thế, restore hoặc import diện rộng cần xác nhận rõ.
- Không dùng dialog liên tiếp nếu có thể dùng một màn hình/bottom sheet hợp lý.

---

## 7. UX theo nhóm tuổi và phụ huynh

### Tiểu học (lớp 1–5)

- Nút và vùng chạm lớn, nhãn ngắn, từ ngữ đơn giản.
- Dùng icon minh họa hỗ trợ nhận biết nhưng luôn có text.
- Màu tươi sáng, phân nhóm rõ; không dùng quá nhiều màu cạnh tranh.
- Các thao tác thường dùng ít bước.
- Có thể dùng mascot để chào, động viên và minh họa empty/success state.
- Không đặt nội dung quan trọng chỉ bằng hình ảnh hoặc biểu tượng.

### THCS (lớp 6–9)

- Giao diện cân bằng giữa sinh động và gọn gàng.
- Có thể cá nhân hóa theme, màu môn học và phong cách.
- Deadline, lịch thi và thay đổi thời khóa biểu phải dễ nhận biết.
- Tránh hình ảnh quá giống ứng dụng dành cho trẻ nhỏ.

### THPT (lớp 10–12)

- Ưu tiên tốc độ, mật độ thông tin hợp lý và khả năng xem nhanh.
- Theme tối giản, hiện đại, dark mode hoặc cá tính.
- Lịch thi, bài tập, deadline và lịch tuần phải rõ ràng.
- Hạn chế mascot lớn hoặc sticker xuất hiện thường xuyên.

### Phụ huynh

- Tập trung vào lịch, nhiệm vụ và các mốc sắp tới của từng con.
- Chuyển hồ sơ con nhanh, luôn hiển thị rõ hồ sơ hiện tại để tránh sửa nhầm.
- Thông tin quan trọng dễ quét; không yêu cầu phụ huynh phải hiểu ký hiệu khó.
- Phong cách mặc định nên chững chạc, tin cậy; vẫn được chọn theme cute/năng động nếu muốn.
- Không thiết kế một dashboard phụ huynh riêng nếu điều đó làm phát sinh luồng nghiệp vụ chưa có trong BRD.

---

## 8. Responsive: iPhone và iPad

### iPhone

- Ưu tiên một cột, điều hướng dễ chạm.
- Bottom navigation chỉ chứa các khu vực cấp cao; chức năng phụ nằm trong màn hình phù hợp.
- Không để nội dung chính bị che bởi safe area, bàn phím hoặc bottom navigation.
- Các card lịch phải đủ rộng để đọc môn học và giờ học.

### iPad

- Có layout thích ứng riêng, không phóng to nguyên màn hình iPhone.
- Có thể dùng sidebar/navigation rail kết hợp vùng nội dung chính.
- Lịch tuần tận dụng chiều ngang; các cột ngày có độ rộng hợp lý.
- Form có thể chia hai cột khi phù hợp, nhưng không kéo dài field quá rộng.
- Modal/popover đặt trong vùng hợp lý, không che toàn bộ ngữ cảnh.
- Hỗ trợ portrait và landscape.
- Kiểm tra split view/resize nếu ứng dụng hiện hỗ trợ.
- Mọi theme đều phải hoạt động tốt ở kích thước iPad.

---

## 9. Localization: Vietnamese và English

- Tất cả UI text phải đi qua hệ thống localization hiện có.
- Không hardcode chuỗi mới trong widget/component.
- Không dịch hoặc thay đổi nội dung do người dùng tự nhập.
- Kiểm tra độ dài chuỗi tiếng Việt và tiếng Anh; không cắt dấu, tràn, đè icon hoặc vỡ layout.
- Định dạng ngày/giờ tuân theo locale và quy tắc ứng dụng.
- Tên theme, mô tả theme, accessibility label, empty/error state và nội dung onboarding đều phải có đủ hai ngôn ngữ.
- Không dùng ảnh chứa chữ cố định nếu chữ cần thay đổi theo ngôn ngữ.

---

## 10. Motion, illustration và micro-interaction

- Animation ngắn, nhẹ, có mục đích phản hồi hành động.
- Có thể dùng chuyển động nhỏ khi hoàn thành bài tập hoặc đổi theme.
- Không chạy animation liên tục ở Home.
- Không dùng hiệu ứng nhấp nháy, rung lắc mạnh hoặc chuyển động gây mất tập trung.
- Tôn trọng Reduce Motion nếu nền tảng/hệ thống hiện có hỗ trợ.
- Mọi trạng thái tương tác phải có phản hồi: tapped, selected, saved, failed, loading.
- Không để animation cản trở thao tác hoặc làm chậm hiển thị dữ liệu lịch.

---

## 11. Empty, loading, error và confirmation states

Không để màn hình trống hoặc chỉ có một khoảng trắng.

- **Empty:** giải thích vì sao chưa có dữ liệu và đưa ra hành động tiếp theo phù hợp; mascot có thể xuất hiện nhỏ.
- **Loading:** skeleton/progress phù hợp với tác vụ; tránh spinner vô hạn.
- **Error:** nói rõ vấn đề và cách xử lý; không chỉ hiển thị mã lỗi kỹ thuật.
- **Success:** xác nhận thao tác đã hoàn tất, không phô trương quá mức.
- **Destructive action:** nêu rõ dữ liệu bị ảnh hưởng và yêu cầu xác nhận.
- **Import/restore preview:** trình bày nguồn dữ liệu, hồ sơ đích và ảnh hưởng trước khi người dùng xác nhận.

Nội dung và hành vi các trạng thái phải tuân thủ BRD; không tự tạo tính năng hoặc dữ liệu giả để lấp chỗ trống.

---

## 12. Accessibility và chất lượng thị giác

- Vùng chạm đủ lớn, khoảng cách giữa các hành động tránh bấm nhầm.
- Tương phản chữ và nền tốt ở cả 3 theme MVP; theme mới phải đạt cùng tiêu chuẩn trước khi phát hành.
- Không truyền đạt trạng thái chỉ bằng màu.
- Có semantic/accessibility label cho icon button và control.
- Hỗ trợ Dynamic Type/cỡ chữ hệ thống trong giới hạn layout.
- Nội dung có thứ tự đọc hợp lý cho VoiceOver.
- Không dùng chữ nhỏ cho giờ học, deadline hoặc thông tin quan trọng.
- Dark theme phải được thiết kế riêng, không chỉ đảo màu tự động.

---

## 13. Giới hạn phạm vi — những điều AI không được tự ý làm

1. Không thay đổi hoặc xóa chức năng nghiệp vụ đã có trong BRD.
2. Không tự thêm backend, tài khoản, login, cloud sync, quảng cáo, analytics hoặc dịch vụ tập trung.
3. Không thay đổi quy tắc local-first và chia sẻ serverless đã chốt.
4. Không biến Smart Share thành backup hoặc mô tả Preview Only như một cơ chế bảo mật.
5. Không làm mất dữ liệu, theme preference hoặc hồ sơ hiện có khi migration giao diện.
6. Không tự thêm tính năng chưa có vào UI dưới dạng nút giả, menu disabled hoặc “Coming soon”.
7. Không tự giới hạn theme theo giới tính, tuổi hoặc cấp học.
8. Không tạo mascot kinh dị/quái vật hoặc thay đổi nhận diện hươu.
9. Không hy sinh khả năng đọc để đổi lấy trang trí.
10. Không chỉ làm đẹp Home mà bỏ qua các màn hình chức năng, form, dialog, import/export và cài đặt.

Nếu phát hiện BRD, code hiện tại và tài liệu này mâu thuẫn, hãy ghi rõ vấn đề và đề xuất phương án; không tự ý thay đổi quyết định sản phẩm.

---

## 14. Quy trình AI phải thực hiện

**Không sửa code ngay khi vừa đọc tài liệu.** Thực hiện theo từng giai đoạn và báo cáo kết quả.

### Giai đoạn A — Audit hiện trạng

1. Đọc tài liệu BRD tại đúng đường dẫn đã được xác minh, tài liệu UI/UX này và các tài liệu liên quan; nếu đường dẫn BRD trong tài liệu không tồn tại, tìm đúng file và báo lại, không tự giả định nội dung.
2. Kiểm tra source code, route/navigation, toàn bộ màn hình, component, theme, asset và localization.
3. Kiểm kê theme hiện tại: ID, tên, token, asset và nơi đang được sử dụng; phân loại 3 theme MVP và các theme ngoài phạm vi MVP. Không xóa dữ liệu/lựa chọn theme cũ nếu chưa được chủ sản phẩm chấp thuận.
4. Liệt kê các màn hình hiện có và chức năng tương ứng; đánh dấu màn hình chưa có hoặc đang lỗi.
5. Xác định mascot/logo hiện tại và các asset cần thay.
6. Lập bảng đối chiếu chức năng hiện tại với BRD để bảo đảm không mất tính năng.

**Đầu ra:** `docs/ui-ux/UI_UX_AUDIT.md`.

### Giai đoạn B — Đề xuất thiết kế

1. Đề xuất design system và token chung.
2. Đề xuất tạo hình mascot, app icon và bộ biểu cảm.
3. Đề xuất chi tiết 3 theme MVP với palette, typography, icon/illustration, card/button/navigation và preview riêng; ghi nhận 5 theme tương lai ở mức định hướng, không tạo asset hoặc triển khai chúng trong MVP.
4. Thiết kế user flow và screen inventory cho các chức năng hiện có.
5. Thiết kế riêng Home, timetable, task, exam, profile switcher và theme gallery.
6. Có phương án responsive iPhone/iPad và song ngữ Việt/Anh.

**Đầu ra:** bản thiết kế/mô tả screen-by-screen và danh sách asset cần tạo. Nếu môi trường hỗ trợ hình ảnh, tạo mockup trước khi code.

### Giai đoạn C — Duyệt mẫu trước khi triển khai toàn bộ

Tạo prototype hoặc mockup tối thiểu cho:

- Home — Little Forest.
- Home — Sweet Bloom.
- Home — Brave Explorer.
- Timetable — áp dụng cho 3 theme MVP.
- Theme gallery — preview 3 theme MVP; có thể ghi chú trong tài liệu roadmap về các theme tương lai nhưng không hiển thị lựa chọn chưa được triển khai.
- Một layout iPad cho timetable.

Không được lấy một màn hình rồi chỉ đổi màu để giả lập 8 theme. Chờ chủ sản phẩm duyệt hướng thiết kế trước khi áp dụng toàn bộ.

### Giai đoạn D — Triển khai

1. Xây design tokens và theme engine theo kiến trúc hiện có.
2. Tạo mascot/assets theo quy chuẩn Mục 2.
3. Refactor component dùng chung.
4. Áp dụng UI mới cho toàn bộ màn hình; giữ nguyên logic nghiệp vụ.
5. Hoàn thiện responsive, localization và accessibility.
6. Bảo toàn dữ liệu và lựa chọn theme của người dùng.
7. Không thêm dependency lớn nếu chưa giải thích lý do và tác động.

### Giai đoạn E — QA và nghiệm thu

Kiểm tra tối thiểu:

- Tất cả chức năng cũ vẫn hoạt động.
- Đủ 3 theme MVP, mỗi theme có cá tính riêng và preview đúng.
- Kiến trúc cho phép bổ sung theme mới bằng cách thêm token/asset/đăng ký theme; không cần sửa logic nghiệp vụ hoặc viết lại từng màn hình.
- Mascot luôn là hươu con hiền lành, dễ thương, nhất quán.
- Không có màn hình trống, chữ tràn, nút bị che hoặc trạng thái không rõ.
- iPhone và iPad đều có layout phù hợp.
- Tiếng Việt và tiếng Anh không vỡ layout.
- Dark/light theme có tương phản tốt.
- Đổi theme không làm thay đổi dữ liệu.
- Chuyển hồ sơ không làm hiển thị nhầm dữ liệu.
- Import/share/export/backup/restore và thông báo vẫn hoạt động như trước.

**Đầu ra:** `docs/ui-ux/UI_UX_QA_CHECKLIST.md` và báo cáo các vấn đề còn tồn tại.

---

## 15. Definition of Done

Chỉ xem việc thiết kế lại hoàn tất khi:

- [ ] Mascot/logo đúng hình tượng hươu con dễ thương, thân thiện; không còn tạo hình quái vật.
- [ ] Có bộ asset mascot nhất quán và app icon rõ ở kích thước nhỏ.
- [ ] MVP có đúng 3 theme khác biệt thực sự về phong cách, không chỉ đổi màu.
- [ ] Kiến trúc theme có thể mở rộng để bổ sung theme sau này mà không phải viết lại màn hình hoặc nghiệp vụ.
- [ ] Người dùng được tự do chọn bất kỳ theme nào.
- [ ] Theme preference được lưu đúng theo hồ sơ.
- [ ] Home ưu tiên thông tin học tập, mascot không lấn át nội dung.
- [ ] Toàn bộ màn hình nghiệp vụ đã được rà soát và thiết kế lại nhất quán.
- [ ] iPhone và iPad đều có bố cục phù hợp.
- [ ] Tiếng Việt và tiếng Anh hiển thị đầy đủ.
- [ ] Accessibility, empty/loading/error/success states được xử lý.
- [ ] Không mất hoặc thay đổi chức năng nghiệp vụ so với BRD.
- [ ] Không có nút giả, màn hình placeholder hoặc chức năng “Coming soon” trái phạm vi.
- [ ] QA hoàn tất trên các theme và kích thước màn hình mục tiêu.

---

## 16. Chỉ dẫn cuối cùng cho AI Developer

Hãy coi tài liệu này là **baseline thiết kế bắt buộc**, BRD là **baseline nghiệp vụ** và source code hiện tại là **cơ sở để bảo toàn chức năng**.

Ưu tiên số một là sửa đúng nhận diện iHuou: một chú hươu con đáng yêu, hiền lành và dễ nhận ra. Ưu tiên số hai là hoàn thiện 3 theme MVP có cá tính rõ ràng (Little Forest, Sweet Bloom, Brave Explorer), đồng thời xây kiến trúc mở rộng để bổ sung các theme khác trong bản cập nhật tương lai. Ưu tiên số ba là làm cho các tác vụ học tập hằng ngày dễ nhìn, dễ hiểu và nhanh thao tác.

**Không tự ý code lại toàn bộ app, không thay đổi nghiệp vụ và không triển khai đại trà trước khi có audit và mockup được duyệt.**
