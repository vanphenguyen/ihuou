# Thời khóa biểu thực tế và đối chiếu với iHuou

Lập ngày 02/12/2026, cập nhật 03/12/2026. Đi kèm BRD 1.4 ([BRD.md](BRD.md): BR-22, BR-23,
BR-24, BR-25, Phụ lục A).

Hai nguồn dữ liệu, cả hai đều nhỏ:

- **Ảnh thời khóa biểu lớp 10I** do chủ dự án gửi. Đây là một lớp, một trường. Chủ dự án đã
  đồng ý giữ đúng tên giáo viên viết tắt như trong ảnh, ở dữ liệu mẫu, test, BRD và demo.
- **Khảo sát giờ học và quy định** tra cứu ngày 02/12/2026: 19 mẫu trường. Mẫu nhỏ, nghiêng về
  TP.HCM (10 trên 17 mẫu công lập), chỉ gồm trường có đăng thông báo trên mạng. Không phải mẫu
  ngẫu nhiên. Chỉ dùng để chọn giá trị mặc định hợp lý, **không phải quy định**.

## 1. Thời khóa biểu thật: lớp 10I, áp dụng từ 09/11/2026

Ô "—" là không có tiết. Ảnh không in giờ vào tiết: giờ học là của trường, không nằm trên bảng.

**Buổi sáng (5 tiết)**

| Tiết | Thứ 2 | Thứ 3 | Thứ 4 | Thứ 5 | Thứ 6 |
|---|---|---|---|---|---|
| 1 | Chào cờ - N.Dung | Địa - Đinh | Sinh - T.Hương | Anh - N.Dung | Lý - K.Anh |
| 2 | Lý - K.Anh | Sinh - T.Hương | QPAN - Tuyền | Anh - N.Dung | GDTC - N.Hào |
| 3 | Hóa - Hà | Văn - D.Hiếu | GDĐP - Q.Vân | Địa - Đinh | Hóa - Hà |
| 4 | Toán - P.Anh | Văn - D.Hiếu | Toán - Điền | Toán - P.Anh | Sinh - N.Hiếu |
| 5 | Toán - P.Anh | — | — | — | SHL - N.Dung |

**Buổi chiều (khung 5 tiết, chỉ dùng tối đa 3)**

| Tiết | Thứ 2 | Thứ 3 | Thứ 4 | Thứ 5 | Thứ 6 |
|---|---|---|---|---|---|
| 1 | — | Sinh CĐHT - T.Hương | Hóa CĐHT - Hà | — | — |
| 2 | — | Văn - D.Hiếu | HĐTN - Thi | — | — |
| 3 | — | GDTC - N.Hào | Anh - N.Dung | — | — |
| 4 | — | — | — | — | — |
| 5 | — | — | — | — | — |

Đếm lại từ bảng: 22 tiết buổi sáng, 6 tiết buổi chiều, tổng 28 tiết, 15 môn hoặc hoạt động.

Điều rút ra:

- Mỗi ô ghi "Môn - Giáo viên".
- Toán có hai giáo viên (P.Anh, Điền). Sinh có hai giáo viên (T.Hương, N.Hiếu).
- N.Dung dạy Anh, Chào cờ và SHL. T.Hương dạy Sinh và Sinh CĐHT. Hà dạy Hóa và Hóa CĐHT.
- Chào cờ, SHL, HĐTN không phải môn học thường. CĐHT là chuyên đề học tập.
- Thứ 3, 4, 5 không có tiết 5 buổi sáng: học sinh tan học sớm.
- Buổi chiều chỉ có tiết thứ 3 và thứ 4.

## 2. Đối chiếu từng điểm giữa thực tế và app

"App trước đợt này" là app bản 1.0.0 (01/12/2026), đã đọc lại từ code. Cột "Đã sửa / sẽ sửa" ghi
theo quyết định thiết kế đã chốt trong BRD 1.3 và 1.4. Code của đợt 02/12 và khung giờ theo trường
(BR-25, 03/12) đã làm xong và có test: lần kiểm 03/12, `flutter analyze` sạch, 733 test qua. Giao
diện chưa chạy trên iPhone hay iPad thật.

| Điểm | Thực tế học sinh dùng | App trước đợt này | Đã sửa / sẽ sửa | Còn thiếu |
|---|---|---|---|---|
| Môn gắn giáo viên | Ô ghi "Môn - Giáo viên" | Có giáo viên theo tiết (`Lesson.teacher`) và giáo viên mặc định của môn (`Subject.teacher`). Thẻ ngày hiện giáo viên. Ô lưới tuần không hiện. Ô nhập không có gợi ý | Ô nhập có ví dụ "P.Anh" và dải gợi ý bấm điền nhanh. Ô lưới tuần thêm dòng giáo viên (BR-23) | Không có danh sách giáo viên riêng: đổi tên một giáo viên phải sửa từng tiết |
| Một môn nhiều giáo viên | Toán: P.Anh và Điền. Sinh: T.Hương và N.Hiếu | Làm được, vì giáo viên gắn theo tiết. Nhưng mặc định của môn chỉ chứa một tên | Gợi ý theo môn gồm mọi giáo viên đã dùng cho môn đó (BR-23) | Giáo viên mặc định của môn vẫn chỉ một tên |
| Viết tắt môn | Lý, Văn, Anh, Địa, GDTC, QPAN, GDĐP, SHL, CĐHT | Có ô "Tên viết tắt" của môn. Dữ liệu mẫu cũ dùng tên đầy đủ | Dữ liệu mẫu dùng đúng tên viết tắt như bảng (Phụ lục A) | App không tự gợi ý tên viết tắt. Dòng chữ trợ giúp ô này từng ghi "Để trống thì app tự rút gọn" nhưng code trả về tên đầy đủ; đã sửa chữ thành "Để trống thì ô lịch hiện tên đầy đủ" |
| Chào cờ, SHL, HĐTN, CĐHT | Nằm trong bảng như một môn | Danh mục gợi ý có Hoạt động trải nghiệm. GDĐP, Chào cờ, SHL là môn mới của đợt này (theo yêu cầu thiết kế của lead; tôi không có bản code trước đợt để đối chiếu) | Danh mục gợi ý THCS, THPT thêm GDĐP, Chào cờ, SHL. CĐHT là môn người dùng tự thêm (BR-03) | CĐHT không có trong danh mục. Chưa phân biệt "môn" với "hoạt động" khi hiển thị |
| Tan học sớm | Cuối buổi không có tiết nghĩa là về sớm | Ngày có tiết nào đó thì mọi tiết còn lại của buổi hiện "Tiết trống" kể cả sau tiết cuối. Buổi không có tiết nào thì ẩn buổi (ở xem ngày). Ô lưới tuần hiện "Tiết trống" ở mọi ô | Chưa sửa | Vẫn hiện "Tiết trống" ở tiết 5 của thứ 3, 4, 5. Cần quyết định hiển thị ("Tan học" hoặc ẩn). Để bản sau |
| Chiều chỉ vài tiết | Khung 5 tiết chiều, dùng 3 tiết, chỉ thứ 3 và thứ 4 | Khung giờ là của hồ sơ, sửa được. Xem ngày: ngày không có tiết chiều thì ẩn buổi chiều. Mặc định THPT chiều 4 tiết | Số tiết đã xếp tách khỏi số tiết của khung (BR-24). Từ 03/12, hồ sơ mẫu dùng bản sao của mẫu THPT miền Bắc mùa đông (BR-25): sáng 5 tiết (thêm tiết 5 cho khớp bảng), chiều 3 tiết | Khung chiều 3 tiết của hồ sơ mẫu khớp số tiết đang dùng, nhưng khác khung 5 tiết in trên bảng thật. Hồ sơ người dùng tạo mới vẫn có khung mặc định chiều 4 tiết. Lưới tuần hiện cả tiết trống thừa của khung |
| Áp dụng từ ngày, nhiều đợt | Bảng ghi "Áp dụng từ ngày 09/11/2026". Trường đổi bảng nhiều lần trong năm | Chỉ một thời khóa biểu cho mỗi hồ sơ. Muốn đổi phải sửa đè, các tuần cũ cũng đổi theo | Đợt thời khóa biểu (BR-22): mỗi đợt có ngày bắt đầu, tuần cũ giữ lịch cũ | Chưa đánh số bản ("02-HK1"). Đợt chưa gắn với học kỳ. Mã chia sẻ chỉ mang đợt hôm nay |
| Giờ học và ra chơi | Bảng không in giờ. Giờ là của trường, khác nhau giữa trường | Mặc định 7:00, tiết 45 phút, nghỉ 5 phút, ra chơi 20 phút sau tiết 2 buổi sáng, 15 phút sau tiết 2 buổi chiều. Sửa từng tiết được. Chưa nói rõ đây chỉ là gợi ý ở chỗ đặt giờ (chỉ có câu "Mỗi trường một khung giờ khác nhau") | Ghi chú nói rõ mặc định chỉ là gợi ý. Mục "Mẫu giờ học" gồm 5 mẫu (BR-24). Thêm "Khung giờ theo trường": 12 mẫu theo cấp, miền, mùa, xem trước cả ngày học, đổi mùa theo ngày, gán theo thứ (BR-25) | Chưa biết giờ thật của trường lớp 10I (bảng không ghi). 12 mẫu của BR-25 lấy từ yêu cầu ngày 03/12, khảo sát ở mục 3 không xác nhận được các mốc theo miền và mùa |
| Tiết 35 và 45 phút | Tiểu học 35 phút. THCS, THPT 45 phút (Chương trình GDPT 2018) | Mặc định mọi cấp đều 45 phút, kể cả tiểu học (`PeriodSlot.defaultsFor`) | Mặc định tiểu học đổi sang tiết 35 phút. Mẫu giờ học cũng dùng 35 phút cho tiểu học (BR-24) | Hồ sơ tiểu học tạo trước đợt này giữ giờ cũ đã lưu, không tự đổi |
| Chia sẻ cho cả lớp | Cả lớp thường chung thầy cô, nên gửi kèm giáo viên rất tiện | Mã chia sẻ không mang giáo viên (luật chia sẻ không mang dữ liệu cá nhân) | Công tắc "Kèm tên giáo viên" ở màn Chia sẻ, mặc định tắt. Tắt thì mã như cũ. Bật thì mã vẫn là bản 1, app cũ đọc được và bỏ qua giáo viên. Màn xem trước nói rõ "có kèm tên giáo viên" (BR-23) | Mã chỉ mang đợt hôm nay. Chưa có trang web xem trước (Smart Share). Chưa thử trên iPhone thật |
| Chụp ảnh gửi nhóm lớp | **CHƯA KIỂM CHỨNG.** Giả định học sinh chụp ảnh bảng gửi nhóm Zalo hoặc Messenger | Có xuất ảnh và PDF thời khóa biểu của hồ sơ (BR-12) | Không đổi | Chưa có nguồn độc lập cho thói quen này. Nhập thời khóa biểu từ ảnh (OCR, BR-09) **chưa làm**, để bản sau |

## 3. Câu hỏi của chủ dự án: "app đang để học liền 2 môn ra chơi 20 phút là văn hóa ở đâu vậy?"

**Trả lời.** Khung giờ mặc định trong code là **giá trị mặc định do người viết app đặt ra từ đầu**:
bắt đầu 7:00, tiết 45 phút, nghỉ 5 phút giữa các tiết, ra chơi 20 phút sau tiết 2 buổi sáng, 15 phút
sau tiết 2 buổi chiều. Comment trong `PeriodSlot.defaultsFor` ghi: "Chỉ là điểm bắt đầu để người
dùng sửa, không phải khung chuẩn". Nó **không phải quy định**.

Khảo sát 17 trường công lập cho thấy mẫu "hai tiết cách nhau 5 phút rồi ra chơi lớn 15 đến 30
phút **sau tiết 2**" gặp ở **15 trên 17** mẫu công lập. Đây là mẫu phổ biến nhất trong tập thu
thập được. Nhưng độ dài và vị trí ra chơi, nhất là buổi chiều, khác nhau theo trường và địa
phương. Hai trường tư thục ra chơi sau tiết 3. **Không tìm thấy quy định số phút nghỉ.**

**Kết luận thiết kế (đã chốt).** Giữ mặc định, vì nó nằm trong khoảng 15 đến 30 phút quan sát
được. App phải nói rõ đó là gợi ý và có mục "Mẫu giờ học" để chọn nhanh (BR-24).

Hai điều cần nói thẳng:

- Phần **buổi chiều** (15 phút sau tiết 2) có ít căn cứ nhất. Khảo sát ghi buổi chiều không thống
  nhất: ra chơi lớn có thể sau tiết 1, 2 hoặc 3, và có trường không có.
- Bảng thời khóa biểu của chủ dự án không in giờ, nên **chưa biết** trường lớp 10I ra chơi lúc nào.

**Bảng thống kê rút gọn** (từ bản tóm tắt khảo sát; bản tóm tắt không ghi số mẫu cho từng dòng):

| Cấp, nơi | Ra chơi lớn buổi sáng | Ghi chú |
|---|---|---|
| THPT Hà Nội (Ba Vì), Đà Nẵng, Quảng Trị, Huế | 15 phút sau tiết 2 | Tiết 1 lúc 07:00 hoặc 07:15, tiết 45 phút, nghỉ 5 đến 10 phút giữa tiết |
| THPT TP.HCM | 20 phút (hai mẫu, một mẫu đọc từ ảnh), 30 phút (một mẫu), sau tiết 2 | Mẫu 30 phút: tiết 1 bắt đầu lúc 07:30 |
| THPT chuyên TP.HCM (năm học 2023-24) | 20 phút sau tiết 1 | Không có ra chơi lớn buổi chiều |
| THCS Hà Nội (Thống Nhất) | 15 phút sau tiết 2 | |
| THCS TP.HCM | 20 đến 35 phút sau tiết 2 | Một trường 25 phút |
| THCS Hà Nội (Mai Đình, giờ mùa hè) | Không có | Chỉ nghỉ 5 phút giữa các tiết |
| Tiểu học TP.HCM (2 mẫu) | 30 phút sau tiết 2 | Tiết 35 phút. Chiều ra chơi 30 đến 40 phút sau tiết 1 |
| Tư thục (Ngô Thời Nhiệm) | 15 phút (THPT, THCS), 25 phút (tiểu học), sau tiết 3 | Tiết liền nhau không nghỉ |

Ngoài ra: giờ vào học buổi sáng 07:00 đến 07:30. Buổi chiều thường 3 đến 5 tiết, vào lớp 13:00
đến 13:30. Dòng THCS TP.HCM ghi tới 35 phút, cao hơn mức 30 phút trong kết luận "15 đến 30". Bản
tóm tắt không nói mẫu 35 phút có nằm trong 15 trên 17 hay không.

**Quy định và tin có nguồn** (ba mục đầu là quy định về số tiết, số phút của tiết và giờ vào lớp, không nói về giờ nghỉ; mục cuối là tin báo, không phải quy định):

- Tiểu học: không quá 7 tiết một ngày, mỗi tiết 35 phút. THCS và THPT: mỗi buổi không quá 5 tiết,
  mỗi tiết 45 phút. Chương trình GDPT 2018, Thông tư 32/2018/TT-BGDĐT, Phần IV.
- Công văn 4567/BGDĐT-GDPT (05/8/2025) về học hai buổi mỗi ngày: THCS, THPT tối thiểu 5 ngày một
  tuần, tối đa 11 buổi một tuần, không quá 7 tiết một ngày, mỗi tiết 45 phút.
- TP.HCM (báo Tuổi Trẻ, 12/9/2025): buổi sáng bắt đầu từ 7 đến 8 giờ, không kết thúc trước 10:30;
  buổi chiều bắt đầu 13:00 đến 13:30, kết thúc 16:00 đến 17:00.
- Trường đổi thời khóa biểu nhiều lần trong năm: báo Giáo dục Việt Nam, 23/11/2025 (có trường THCS
  đổi không dưới 20 lần mỗi năm từ khi dùng Chương trình 2018).

**Nguồn chính** (đường dẫn lấy từ báo cáo khảo sát ngày 02/12/2026, chưa kiểm lại từng link):

- Chương trình giáo dục phổ thông 2018, Thông tư 32/2018/TT-BGDĐT, Phần IV (tiết 35 và 45 phút, tối đa
  5 tiết mỗi buổi THCS và THPT): https://luatvietnam.vn/giao-duc/thong-tu-32-2018-tt-bgddt-ban-hanh-chuong-trinh-giao-duc-pho-thong-moi-169745-d1.html
- Công văn 4567/BGDĐT-GDPT (05/8/2025), học 2 buổi một ngày, không quá 7 tiết một ngày:
  https://luatvietnam.vn/giao-duc/cong-van-4567-bgddt-gdpt-cua-bo-giao-duc-va-dao-tao-ve-viec-huong-dan-to-chuc-day-hoc-2-buoi-ngay-doi-voi-giao-duc-pho-thong-nam-hoc-2025-2026-407376-d6.html
- Khung giờ học ở TP.HCM, Tuổi Trẻ 12/09/2025: https://tuoitre.vn/saigontimes/tphcm-quy-dinh-khung-gio-hoc-hoc-sinh-khong-ra-ve-truoc-16-gio-1061133585.htm
- Thời khóa biểu đổi nhiều lần trong năm, báo Giáo dục Việt Nam 23/11/2025:
  https://giaoduc.net.vn/truong-toi-tuan-nao-cung-phai-thay-doi-thoi-khoa-bieu-post256115.gd
- Giờ học của từng trường (THPT Ngô Quyền Ba Vì, THPT Quang Trung Đà Nẵng, THPT Phan Đăng Lưu Huế,
  THCS Thống Nhất Hà Nội, THCS Võ Trường Toản, TH Lê Văn Sĩ...): đường dẫn đầy đủ nằm trong báo cáo
  khảo sát gốc, mục (b).

## 4. Những điều chưa kiểm chứng

1. Điều khoản số phút của tiết học trong Điều lệ trường (không đọc được văn bản gốc).
2. Quy định số phút nghỉ giữa tiết và ra chơi: không tìm thấy.
3. Ví dụ tiểu học ngoài TP.HCM, và ví dụ THPT Hà Nội thứ hai.
4. Mẫu thời khóa biểu "Môn - Giáo viên" công khai ngoài ảnh của chủ dự án. Hai thời khóa biểu lớp
   10 công khai tìm được (THPT Thanh Lộc TP.HCM, THPT Mỹ Hào Hưng Yên) chỉ ghi môn, không ghi giáo
   viên. Vì vậy chưa biết kiểu "Môn - Giáo viên" phổ biến đến đâu.
5. Một số bảng giờ đọc từ ảnh hoặc PDF quét, chưa đối chiếu bản gốc (đánh dấu * trong bản khảo sát).
6. Việc học sinh chụp ảnh thời khóa biểu gửi nhóm Zalo hoặc Messenger: chưa có nguồn độc lập.
7. "11 trên 13 mốc áp dụng rơi vào thứ Hai" và "khoảng 29 tiết một tuần ở lớp 10": hai số này do
   người tra cứu tự tính, không có nguồn.
8. Ảnh thời khóa biểu chụp màn hình xoay ngang, chữ nhỏ. Ô thứ 4, tiết 3 đọc được "GDDP"; đã chép
   là GDĐP (Giáo dục địa phương). Nên nhờ chủ dự án nhìn lại ảnh gốc.
9. Mẫu nhỏ và nghiêng về TP.HCM (10 trên 17 mẫu công lập). Trường chỉ đăng thông báo trên mạng mới
   có mặt trong mẫu.

## 5. Việc còn lại cho bản sau

- **Nhập thời khóa biểu từ ảnh (OCR, BR-09): chưa làm.** Để bản sau. Không được nói là đã làm.
- **Trang web xem trước khi chia sẻ (Smart Share, BR-10): chưa làm.**
- **Tan học sớm:** quyết định cách hiển thị tiết trống cuối buổi ("Tan học" hoặc ẩn đi).
- **Tên viết tắt môn:** gợi ý sẵn khi chọn môn từ danh mục. Xem lại câu chữ "tự rút gọn".
- **Danh sách giáo viên riêng** để đổi tên một lần cho mọi tiết. Chưa quyết có làm hay không.
- **Đợt thời khóa biểu:** đánh số bản, gắn với học kỳ, mã chia sẻ mang nhiều đợt. Chưa quyết.
- **Giờ học thật: đã có (03/12/2026).** Chủ dự án đưa giờ học của trường mình: truy bài 7:00,
  tiết 1 lúc 7:15, ra chơi giữa buổi 15 phút sau tiết 2, chiều truy bài 14:00. Đây là khung giờ
  mặc định của hồ sơ THCS, THPT mới và của hồ sơ mẫu (BRD mục 25.11). Đây là giờ của một trường,
  không phải quy định.
- **12 mẫu khung giờ theo trường (BR-25):** giờ lấy từ yêu cầu ngày 03/12, chưa có nguồn khảo sát
  xác nhận các mốc theo miền và mùa. Mẫu miền Nam giống hệt mẫu miền Bắc mùa hè.
- **Khảo sát thêm:** trường ngoài TP.HCM, tiểu học, và đọc bản gốc Điều lệ trường.
- **Thử trên iPhone thật** (máy làm bản này là Windows, không có Xcode): chưa làm. Mọi thứ trong
  file này mới qua `flutter analyze`, test tự động và `flutter build web`.
- **Tài liệu khác từng nói "chia sẻ không mang giáo viên":** `CLAUDE.md`, `web/privacy.html` và
  `docs/app-store/listing.md` đã sửa cho khớp công tắc "Kèm tên giáo viên" (mặc định tắt).
