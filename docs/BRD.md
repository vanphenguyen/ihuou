# BUSINESS REQUIREMENTS DOCUMENT (BRD)

## Ứng dụng quản lý thời khóa biểu và học tập cho học sinh phổ thông

> **Phạm vi bản 1 (1.0.0) trên App Store hẹp hơn tài liệu này.** BRD mô tả mục tiêu dài hạn. Bản 1
> **không có**: mã QR (tạo hay quét), widget, nhập lịch từ ảnh (OCR), website Smart Share. Chia sẻ ở
> bản 1 chỉ bằng chuỗi mã và file. Bản 1 có đúng 4 giao diện và có ảnh đại
> diện hồ sơ (BR-21). Nội dung trang store theo `docs/app-store/listing.md`,
> không theo BRD.
>
> **BRD 1.3 (02/12/2026)** thêm BR-22 (đợt thời khóa biểu), BR-23 (giáo viên theo
> tiết và theo môn), BR-24 (mẫu giờ học). Trạng thái trong bản 1.0.0 và giao diện:
> Code của ba mục này đã làm xong ngày 02/12/2026 và có test (601 test qua).
> Mã Swift mở bộ chọn ảnh và giao diện chưa chạy trên iPhone hay iPad thật.
>
> **BRD 1.4 (03/12/2026)** thêm BR-25 (khung giờ học của trường: 12 mẫu theo cấp,
> miền và mùa). Giờ trong các mẫu chỉ để tham khảo, không phải quy định. Giao
> diện của BR-25 chưa chạy trên iPhone hay iPad thật.
>
> **BRD 1.5 (03/12/2026)** thêm mục 25.11: khung giờ mặc định có truy bài, theo
> giờ học do chủ sản phẩm đưa.
>
> **BRD 1.6 (04/12/2026)** thêm mục 25.12: sửa theo bản kiểm tra khung giờ
> (giờ và số tiết theo từng ngày, sửa tay giờ tiết, báo trước tiết mất giờ).
>
> **BRD 1.7 (04/12/2026)** thêm mục 25.13: quyết định của chủ sản phẩm về
> F25-12 (đổi tên "Mẫu giờ học" thành "Kiểu ra chơi"), F25-13 (mã chia sẻ dùng
> khung giờ chung), F25-07 (báo khi bỏ khung giờ hỏng), F25-21 (không làm).
>
> **BRD 1.8 (07/12/2026)** thêm 5 yêu cầu giao diện theo bản review Apple HIG
> (đợt 1): thông báo quan trọng không tự tắt, nhãn VoiceOver cho ô chọn màu môn,
> bảng nhập liệu đóng được bằng vuốt xuống và hỏi xác nhận khi đã sửa, tiêu đề
> trang không bị bóp nhỏ khi chữ hệ thống lớn, đáp ứng "Tăng độ tương phản" và
> "Giảm chuyển động" của iOS. Xem mục 7 (quy tắc 21, 22), 8.7 và BR-03. Code đã
> làm và có test trên máy Windows. **Chưa kiểm trên iPhone hay iPad thật.**
>
> **BRD 1.9 (08/12/2026)** thêm âm nhắc vui nhộn riêng của iHuou cho lời nhắc
> (BR-07), kèm công tắc quay về âm mặc định của iPhone. Âm "chuông mềm" đã được
> chủ dự án nghe và chốt ngày 09/12/2026. Code và test đã làm trên máy Windows.
> **Chưa kiểm trên iPhone thật.**
>
> **BRD 1.10 (08/12/2026)** thêm 5 yêu cầu giao diện theo bản review Apple HIG
> (đợt 2): màu nhấn chỉ dùng cho thứ bấm được, công tắc và hộp xác nhận kiểu iOS,
> chạm không gợn sóng, icon tab "Khác" đặc khi chọn. Xem mục 8.7. Code đã làm và
> có test trên máy Windows. **Chưa kiểm trên iPhone hay iPad thật.**
>
> **BRD 1.17 (10/12/2026)** sửa lỗi nhỏ ở bản xuất thời khóa biểu (BR-12): chữ bị thu nhỏ cho vừa ô
> nhưng khoảng cách giữa các chữ không thu theo, nên từ "Cancelled" ở bản tiếng Anh, chữ hệ thống x1,3,
> lấn 0,5 px ra ngoài ô và bị bẻ thành 2 dòng. Đã sửa, test khóa chặt hơn. Lỗi này làm hỏng bước
> "Check and test" của Codemagic ngày 10/12 (máy Windows qua sát nút, máy Mac trượt). Xem BR-12.
>
> **BRD 1.16 (10/12/2026)** bộ ảnh App Store làm lại cho khớp app có 4 giao diện: 7 ảnh mỗi bộ,
> thêm ảnh số 2 "Mỗi con một hồ sơ" cho phụ huynh (dùng hồ sơ bịa, không dùng mặt thật), ảnh chọn
> giao diện có Pixel Pop. Chữ trên trang store nói 4 giao diện. Xem mục 2.3 và
> `docs/app-store/aso-review.md`. **Chưa tải lên App Store Connect, chưa kiểm trên iPhone thật.**
>
> **BRD 1.15 (09/12/2026)** thêm theme thứ tư "Pixel Pop" (Neo-brutalism + chữ pixel):
> góc vuông, viền đậm, bóng đổ đặc, nền kem có lưới chấm, ô môn màu đặc. Áp dụng cho mọi
> màn hình (Sáng và Tối) và cho ảnh, PDF xuất thời khóa biểu. Ba theme cũ giữ nguyên từng
> điểm ảnh. Xem BR-20 (mục 20.5) và BR-12. Code đã làm và có test trên máy Windows.
> **Chưa kiểm trên iPhone thật, chưa in ra giấy.** Bộ linh vật pixel và bộ icon pixel
> chưa làm.
>
> **BRD 1.14 (09/12/2026)** ảnh xuất một ngày dùng khổ dọc, hẹp hơn bản tuần. Xem BR-12.
>
> **BRD 1.13 (09/12/2026)** sửa 4 lỗi ở bản xuất thời khóa biểu: bỏ công tắc "In kèm ảnh đại diện"
> (ảnh và PDF không bao giờ kèm ảnh đại diện, khớp BR-21 và trang chính sách), PDF và tờ ảnh luôn
> dùng bảng màu Sáng, hết gãy chữ ở bản tiếng Anh, ô màu phủ kín hàng. Xem BR-12. Code đã làm và có
> test trên máy Windows. **Chưa kiểm PDF trên iPhone thật, chưa in ra giấy.**
>
> **BRD 1.12 (09/12/2026)** làm lại giao diện bản xuất thời khóa biểu (ảnh và PDF) theo ảnh
> mẫu của chủ dự án: mỗi buổi một bảng bo góc, ô môn có màu nhạt theo môn, có tên giáo viên.
> Bản 1.12 có thêm công tắc "In kèm ảnh đại diện"; **bản 1.13 đã bỏ công tắc này.** Xem BR-12.
>
> **BRD 1.11 (09/12/2026)** viết lại tên, phụ đề, từ khóa và mô tả trên App Store theo
> đánh giá ASO cho phụ huynh và học sinh lớp 1 đến 12 ở Việt Nam. Đây là thay đổi chữ
> trên trang store, không đổi chức năng. Xem mục 2.3 và `docs/app-store/aso-review.md`.

  -----------------------------------------------------------------------
  Thuộc tính                          Giá trị
  ----------------------------------- -----------------------------------
  Tên tài liệu                        Business Requirements Document --
                                      BRD

  Sản phẩm                            Ứng dụng quản lý thời khóa biểu và
                                      học tập

  Phiên bản                           1.17 -- Giai đoạn 1

  Trạng thái                          Baseline cập nhật: thương hiệu, song ngữ
                                      và dữ liệu demo UI/UX

  Ngày lập                            29/11/2026

  Cập nhật gần nhất                   10/12/2026 (phiên bản 1.17)

  Đối tượng bàn giao                  BA, Product Designer, AI Developer,
                                      QA

  Nền tảng định hướng                 iOS-first; kiến trúc cần tránh khóa
                                      chặt vào một nền tảng
  -----------------------------------------------------------------------

------------------------------------------------------------------------

## Lịch sử thay đổi

| Phiên bản | Ngày | Nội dung thay đổi |
|---|---|---|
| 1.17 | 10/12/2026 | Sửa lỗi bản xuất thời khóa biểu (BR-12). Khi từ quá dài so với ô, bản xuất thu nhỏ chữ cho vừa nhưng không thu khoảng cách giữa các chữ (0,5 px ở chữ nhỏ), nên ở bản tiếng Anh với chữ hệ thống x1,3 từ "Cancelled" lấn 0,496 px ra ngoài ô và bị bẻ thành 2 dòng. Nay thu cả khoảng cách chữ, từ nằm vừa ô. Test `test/export_sheet_wrap_test.dart` siết sai số từ 0,5 xuống 0,25 px: test cũ qua sát nút trên Windows (0,496 nhỏ hơn 0,5) nhưng trượt trên máy Mac của Codemagic (55,9 lớn hơn 55,4), làm hỏng bước Check and test ngày 10/12; test mới đỏ với mã cũ và xanh với mã mới. Trạng thái: đã làm, có test trên Windows; **chưa chạy lại trên Codemagic**. |
| 1.16 | 10/12/2026 | Bộ ảnh App Store làm lại cho khớp app hiện tại (BR-20, mục 2.3). Mỗi bộ có 7 ảnh (trước là 6): 42 ảnh cho 3 cỡ máy và 2 ngôn ngữ. Thêm ảnh số 2 "Mỗi con một hồ sơ" cho phụ huynh, dùng một hồ sơ bịa (Hoàng Minh Khôi, lớp 4A) chỉ có trong công cụ chụp ảnh, không có trong dữ liệu mẫu của app. Ảnh chọn giao diện có đủ 4 giao diện kể cả Pixel Pop; trên iPhone cuộn để đọc được tên cả bốn. Chữ trên trang store (`listing.md`, ghi chú cho người duyệt Apple, `APP_STORE.md`, `review-fields.md`) nói 4 giao diện và 7 ảnh. Khuôn mặt thật của chủ dự án vẫn chỉ ở ảnh số 1 (BR-21). Công cụ tạo ảnh gộp xem nhanh không còn tạo ảnh quá 2000 px. Trạng thái: đã làm, đã xem một phần ảnh bằng mắt ở kích thước thu nhỏ; **chưa tải lên App Store Connect, chưa kiểm trên iPhone thật**. |
| 1.15 | 09/12/2026 | Thêm theme thứ tư "Pixel Pop", mã `pixel` (BR-20: mục 20.5 mới; BR-12: thêm gạch đầu dòng bản xuất theo theme `pixel`). Phong cách Neo-brutalism + chữ pixel theo ảnh mẫu bản 2 của chủ dự án: góc vuông, viền dày 2,5pt màu chữ chính cho phần cần nổi (tiết đang học, ngày đang chọn, thẻ đầu Trang chủ, nút chính, tab đang chọn), viền mảnh 1,4pt cho phần còn lại, bóng đổ đặc lệch 4pt không mờ chỉ ở phần viền dày, nền kem có lưới chấm 24pt, ô môn là khối màu đặc (không đổi màu môn đã lưu), nhãn ngắn viết hoa bằng phông pixel Tiny5 (OFL, đủ dấu tiếng Việt). Ảnh và PDF xuất theo cùng phong cách, vẫn luôn dùng bảng màu Sáng và không bao giờ kèm ảnh đại diện. Thêm ở cuối danh sách theme; theme mặc định không đổi; ba theme cũ giữ nguyên từng điểm ảnh (đã so 73 ảnh và PDF). Trạng thái: đã làm, có test trên Windows, đã xem ảnh và PDF bằng mắt trên máy tính; **chưa kiểm trên iPhone thật, chưa in ra giấy**. **Chưa làm:** bộ linh vật pixel riêng (tạm dùng bộ Brave Explorer), bộ icon pixel (giữ icon hiện có). |
| 1.14 | 09/12/2026 | BR-12: ảnh xuất một ngày dùng khổ dọc (bề ngang 380) thay vì chung bề ngang 640 với bản tuần, vì bản ngày chỉ có một cột nên thừa nhiều chỗ trống. PDF một ngày vốn đã là A4 dọc. Trạng thái: đã làm, đã xem ảnh bằng mắt trên máy tính; **chưa kiểm trên iPhone thật**. |
| 1.13 | 09/12/2026 | Sửa 4 lỗi ở bản xuất thời khóa biểu (BR-12, BR-21, quy tắc 10 mục 21.6, AC-21.29 và AC-21.31). (1) **Bỏ công tắc "In kèm ảnh đại diện"** thêm ở 1.12: PDF và ảnh xuất không bao giờ kèm ảnh đại diện, khớp BR-21, `CLAUDE.md`, trang chính sách `web/privacy.html` và ghi chú cho người duyệt Apple (`docs/app-store/listing.md`); công tắc từng trái các chỗ này và chưa có yêu cầu của chủ dự án. Góc phải tờ ảnh luôn là linh vật của theme. (2) PDF và tờ ảnh luôn dùng bảng màu Sáng của theme, dù máy ở chế độ Tối: màu nhấn bản Tối chỉ đạt 1,8 đến 2,4:1 trên giấy trắng, bản Sáng đạt từ 5,1:1. (3) Bản tiếng Anh hết gãy chữ giữa từ ("N.Dun/g", "Cancel/led"): giờ học ghi hai dòng, tiêu đề cột ngày hai dòng, từ nào không vừa cột thì thu nhỏ chữ. (4) Ô môn tô màu cao bằng cả hàng, không so le. Trạng thái: đã làm, có test trên Windows, đã xem ảnh PNG (cả chế độ Tối) và PDF tuần, PDF ngày bằng mắt trên máy tính; **chưa kiểm trên iPhone thật, chưa in ra giấy**. |
| 1.12 | 09/12/2026 | Làm lại giao diện bản xuất thời khóa biểu (BR-12, BR-21, quy tắc 10 mục 21.6). Chủ dự án chê bản cũ xấu so với ảnh mẫu. Bản mới: tiêu đề lớn màu theme, nhãn lớp và tuần dạng viên thuốc, mỗi buổi một bảng bo góc có nhãn riêng, ô môn tô màu nhạt theo màu môn, ghi tên giáo viên dưới tên môn (theo tiết, không có thì theo môn), tiết nghỉ gạch ngang và ghi chữ "Nghỉ". Ảnh xuất và PDF cùng bố cục. Ảnh đại diện: thêm công tắc "In kèm ảnh đại diện" ở màn Xuất và in, **mặc định tắt**, chỉ hiện khi hồ sơ có ảnh; khi bật, ảnh nằm ở góc phần đầu tờ, không bao giờ đè lên bảng. Khi tắt (mặc định) ảnh và PDF vẫn dùng linh vật của theme ở ảnh, không có ảnh ở PDF. Mã chia sẻ, file chia sẻ vẫn loại trừ ảnh. Trạng thái: đã làm, có test trên Windows; **chưa kiểm trên iPhone thật, chưa kiểm in ra giấy**. |
| 1.11 | 09/12/2026 | ASO cho App Store Việt Nam (khách hàng: phụ huynh và học sinh lớp 1 đến 12). Mục 2.3: tên tiếng Việt đổi từ `iHuou - Lịch học của em` sang `iHuou: Thời khóa biểu học sinh` (30/30), phụ đề tiếng Việt đổi sang `Lịch học, bài tập, nhắc nhở` (27/30), bộ từ khóa viết lại không lặp từ với tên và phụ đề (bộ cũ lãng phí 35 ký tự), thêm mục "Dành cho phụ huynh" vào mô tả, dòng quảng bá nói rõ "lớp 1 đến 12". Chỉ đổi chữ trên store và `web/privacy.html`, không đổi chức năng. Bằng chứng và điểm số: `docs/app-store/aso-review.md`. Trạng thái: **đã sửa tài liệu, chưa dán lên App Store Connect, chưa có số liệu tìm kiếm thật** (app chưa lên store). |
| 1.10 | 08/12/2026 | Thêm 5 yêu cầu giao diện theo bản review Apple HIG, đợt 2. Mục 8.7: (1) màu nhấn chỉ dùng cho thứ bấm được, dòng trạng thái "Đang học..." ở thẻ Trang chủ và nhãn "Đang dùng" của năm học không dùng màu nhấn; (2) công tắc dùng bản thích ứng theo nền tảng, trên iPhone và iPad vẽ kiểu iOS, vẫn mang màu chủ đạo của theme; (3) hộp xác nhận (xóa, thay thế, khôi phục) dùng bản thích ứng, trên iPhone và iPad vẽ kiểu iOS, luôn có nút Hủy bên trái, chữ nút đạt 4,5:1; (4) chạm không có gợn sóng kiểu Android, thay bằng lớp màu nhẹ khi nhấn giữ; (5) icon tab "Khác" rỗng khi không chọn, đặc khi chọn. Trạng thái: đã làm, có test trên Windows; **chưa kiểm trên iPhone hay iPad thật**. Không làm: đổi nhãn tab "Việc cần làm", nối "đã sửa" cho form chỉ có ô chọn. |
| 1.9 | 08/12/2026 | BR-07: thêm âm nhắc vui nhộn riêng của iHuou (chuông mềm khoảng 2,1 giây, chọn ngày 09/12/2026 sau khi bản đầu bị chê đanh tai; tự tạo, không dùng âm của hãng khác) thay cho âm mặc định của iPhone, kèm công tắc "Âm nhắc vui nhộn của iHuou" ở màn Nhắc nhở (mặc định bật; tắt thì dùng âm mặc định của iPhone). Cài đặt của cả máy, lưu trong cài đặt chung. Nút "Gửi thông báo thử" dùng cùng âm. Trạng thái: đã làm, có test trên Windows; chủ dự án đã nghe thử trên máy tính; **chưa kiểm trên iPhone thật**. |
| 1.8 | 07/12/2026 | Thêm 5 yêu cầu giao diện theo bản review Apple HIG, đợt 1. Mục 7: thêm quy tắc 21 (thông báo quan trọng không tự tắt, xếp hàng, chỉ mất khi bấm "Đã hiểu") và quy tắc 22 (bảng nhập liệu đóng được bằng vuốt xuống, chạm ngoài, nút Hủy bên trái, phím Back; đã sửa thì hỏi "Bỏ thay đổi?"). Mục 8.7: thêm nhãn VoiceOver cho ô chọn màu môn (cũng ghi ở BR-03), tiêu đề nhiều từ không bị bóp nhỏ hơn chữ thân bài (thường xuống 2 dòng, hiếm khi 3 dòng ở màn 320pt với chữ x3), đáp ứng "Tăng độ tương phản" (viền >= 3:1) và "Giảm chuyển động". Trạng thái: đã làm, có test trên Windows; **chưa kiểm trên iPhone hay iPad thật**. Đợt 2 (đổi diện mạo) chưa làm, chờ chủ dự án duyệt. |
| 1.7 | 04/12/2026 | Thêm mục 25.13 (quyết định của chủ sản phẩm). F25-12: BR-24 đổi tên thành "Kiểu ra chơi", ghi chú ở đầu BR-24 và mục 25.0 (thêm điểm 9) rằng BR-24 bị ẩn khi hồ sơ có khung giờ BR-25; sửa tên ở BR-02, BR-13, 24.4, 24.6, AC-24.01, quy tắc 17 mục 7, tiêu chí 20 mục 10, mục 11, mục 12. F25-13: sửa quy tắc 25.6.7 (mã chia sẻ dùng khung giờ chung). F25-07: sửa 25.11 quy tắc 4 và AC-25.18 (bỏ cả khung giờ, có báo). F25-21: ghi "không làm". F25-06, F25-14: ghi trong 25.13. Ghi kết quả kiểm B25-L-10 (chưa quyết). |
| 1.6 | 04/12/2026 | Thêm mục 25.12: sửa theo bản kiểm tra BR-25 (F25-01 đến F25-05, F25-08 đến F25-11, F25-15): số tiết và giờ theo từng ngày ở bảng tuần, file xuất và biểu mẫu; sửa tay giờ bắt đầu tiết; báo trước tiết mất giờ; câu xác nhận khôi phục; nút Tùy chỉnh; tên tiếng Anh của truy bài; báo lỗi số nhập sai; ảnh App Store khớp đồng hồ 9:41. |
| 1.5 | 03/12/2026 | Thêm mục 25.11 (khung giờ mặc định theo giờ học của chủ sản phẩm, có truy bài đầu mỗi buổi; dùng cho hồ sơ THCS, THPT mới, hồ sơ mẫu và ảnh App Store). Sửa mục 25.10. |
| 1.4 | 03/12/2026 | Thêm BR-25 (Khung giờ học của trường: 12 mẫu theo cấp, miền và mùa, tùy chỉnh, nhiều khung giờ, đổi mùa theo ngày, gán theo thứ), kèm mục 25.0 đánh giá yêu cầu đầu vào. Nhắc tới BR-25 trong BR-02, BR-13, mục 7 (thêm quy tắc 18), 8.7, 10 (thêm tiêu chí 21), 11 và 12. Số nhóm chức năng Giai đoạn 1 tăng từ 24 lên 25. Ghi bổ sung các yêu cầu đã làm ngày 02/12 và 03/12 mà BRD chưa có: thẻ "Đang học"/"Tiếp theo", giáo viên ở "Lịch hôm nay", bảng tuần vuốt ngang và ô trống (BR-02); icon môn (BR-03); giờ nhắc kiểm tra "0 ngày" và màu kiểm tra (BR-06); quyền thông báo và báo lỗi đặt nhắc (BR-07); màn Chia sẻ và giới hạn đọc mã (BR-11); đồ cần mang theo lịch thật (BR-18); giới hạn file, ảnh tạm, xóa file tạm (BR-19); ghi chú theme và màn hình chờ (BR-20); dữ liệu mẫu khớp lịch và ảnh store số 1 (mục 2.3); quy tắc 19, 20 ở mục 7; mục 8.3 và 8.7. |
| 1.3 | 02/12/2026 | Thêm BR-22 (Đợt thời khóa biểu, "áp dụng từ ngày"), BR-23 (Giáo viên theo tiết và theo môn, chia sẻ kèm giáo viên khi người gửi bật) và BR-24 (Mẫu giờ học và khung tiết). Sửa BR-02, BR-03, BR-07, BR-10, BR-11, BR-12, BR-13, BR-19, mục 2.3, quy tắc 7 và 8 ở mục 7 (thêm quy tắc 15 đến 17), mục 8.4, 8.7, 10, 11 và 12. Thêm Phụ lục A (thời khóa biểu mẫu chuẩn lớp 10I). Số nhóm chức năng Giai đoạn 1 tăng từ 21 lên 24. Căn cứ: ảnh thời khóa biểu thật và khảo sát nhỏ ở `docs/TKB_THUC_TE_DANH_GIA.md`. |
| 1.2 | 01/12/2026 | Thêm BR-21 (Quản lý ảnh đại diện hồ sơ). Sửa quy tắc 1, 2, 7, 8 ở mục 7 và thêm quy tắc 13, 14. Nhắc tới ảnh đại diện trong BR-01, BR-10, BR-11, BR-12, BR-19, mục 8.4, 8.7, 10 và 11. Số nhóm chức năng Giai đoạn 1 tăng từ 20 lên 21. |
| 1.1 | 29/11/2026 | Baseline cập nhật: thương hiệu, song ngữ và dữ liệu demo UI/UX. |

## 1. Mục đích tài liệu

Tài liệu xác định mục tiêu sản phẩm, đối tượng người dùng, phạm vi
nghiệp vụ, nhóm chức năng và các quyết định sản phẩm đã thống nhất cho
Giai đoạn 1. Đây là cơ sở để AI team tiếp tục xây dựng PRD/SRS, UI/UX
Specification, Data Model, Technical Design và Test Specification.

BRD mô tả **cần cung cấp năng lực nghiệp vụ gì và vì sao**; không thay
thế đặc tả kỹ thuật chi tiết.

## 2. Tổng quan sản phẩm

Ứng dụng hỗ trợ học sinh phổ thông và phụ huynh quản lý thời khóa biểu,
hoạt động học tập và các thông tin liên quan trong một ứng dụng duy
nhất.

### 2.1. Đối tượng sử dụng

-   Học sinh tiểu học: lớp 1--5.
-   Học sinh THCS: lớp 6--9.
-   Học sinh THPT: lớp 10--12.
-   Phụ huynh quản lý thời khóa biểu và hoạt động học tập cho một hoặc
    nhiều con.

### 2.2. Định hướng sản phẩm

-   Một ứng dụng phục vụ cả ba cấp học, không tách thành ba ứng dụng
    riêng.
-   Trải nghiệm và cách trình bày phù hợp với nhiều độ tuổi, phong cách
    và nhóm người dùng.
-   Hỗ trợ một thiết bị quản lý nhiều hồ sơ học sinh.
-   Ưu tiên local-first: dữ liệu nghiệp vụ được lưu trên thiết bị.
-   Không yêu cầu tài khoản người dùng hoặc đăng nhập để sử dụng các
    chức năng cốt lõi.
-   Hỗ trợ nhập, xuất, chia sẻ, sao lưu và chuyển dữ liệu.
-   Có hệ thống theme có khả năng mở rộng để bổ sung phong cách giao
    diện trong các phiên bản sau.

### 2.3. Thương hiệu, ngôn ngữ và dữ liệu demo

**Thương hiệu sản phẩm đã thống nhất: iHuou.** Định hướng nhận diện là
một thương hiệu thân thiện, hiện đại, dễ mở rộng từ thời khóa biểu sang
các công cụ quản lý học tập khác.

| Thành phần | Tiếng Việt | English |
|---|---|---|
| App Name đề xuất | iHuou: Thời khóa biểu học sinh | iHuou: School Planner |
| Subtitle đề xuất | Lịch học, bài tập, nhắc nhở | Timetable, Homework & Exams |
| Tagline | Bạn học nhỏ – Lịch học thông minh | Learn · Plan · Grow |

Các tên hiển thị trên là định hướng metadata sản phẩm cho từng ngôn ngữ;
trước khi phát hành cần kiểm tra giới hạn ký tự, quy định App Store và
khả năng sử dụng tên/thương hiệu. Không được hiểu việc chốt định hướng
này là xác nhận đã đăng ký hoặc được bảo hộ nhãn hiệu.

**Ngôn ngữ ứng dụng:** Giai đoạn 1 hỗ trợ đầy đủ tiếng Việt và tiếng Anh.
Người dùng có thể chọn ngôn ngữ trong ứng dụng; cần có ngôn ngữ mặc định
và quy tắc fallback rõ ràng. Không hardcode chuỗi giao diện trong mã
nghiệp vụ. Nội dung do người dùng nhập (tên hồ sơ, môn học, ghi chú, bài
tập...) không được tự động dịch hoặc thay đổi khi chuyển ngôn ngữ.

**Mascot:** sử dụng hình tượng hươu làm linh vật nhận diện. Phong cách
thân thiện, hiện đại, không quá trẻ con; có thể biến thể theo theme và
nhóm tuổi nhưng vẫn giữ nhận diện nhất quán. Không mặc định giới hạn
mascot/theme theo giới tính.

**Dữ liệu hồ sơ mẫu dùng cho demo và screenshot:**

- Họ tên: Hoàng Thu Hương
- Lớp: 10I
- Trường: THPT Triệu Quang Phục

Đây là dữ liệu giả lập phục vụ thiết kế, prototype, demo và ảnh giới
thiệu; không được coi là dữ liệu người dùng thật. Các dữ liệu minh họa
khác (môn học, giờ học, bài tập, lịch kiểm tra) phải nhất quán giữa các
screenshot trong cùng một bộ ảnh.

Từ bản 1.3, môn học và tiết học của hồ sơ mẫu lấy theo thời khóa biểu
thật của một lớp 10, áp dụng từ 09/11/2026, kể cả tên giáo viên viết tắt
đúng như trên bảng (Phụ lục A). Chủ sản phẩm đã đồng ý giữ nguyên các tên
viết tắt này trong dữ liệu mẫu, test, BRD và demo. Hồ sơ mẫu vẫn là Hoàng
Thu Hương, lớp 10I, THPT Triệu Quang Phục (DEC-13).

Dữ liệu mẫu phải khớp với thời khóa biểu mẫu: hạn bài tập và ngày kiểm tra
rơi vào ngày môn đó có tiết, giờ kiểm tra đúng giờ của tiết. Điều này phải
đúng với mọi ngày chạy app, không chỉ ngày chụp ảnh.

Dữ liệu mẫu ở bản tiếng Anh vẫn là tiếng Việt (quyết định của chủ sản
phẩm), vì đây là nội dung người dùng nhập, không phải nhãn giao diện.

Ảnh App Store số 1 (mỗi cỡ máy, mỗi ngôn ngữ) dùng ảnh khuôn mặt thật của
chủ sản phẩm làm ảnh đại diện hồ sơ mẫu. Chủ sản phẩm đồng ý ngày
03/12/2026, kể cả việc ảnh nằm trong repo công khai. Ảnh gốc giữ ngoài
repo. Ảnh đại diện chỉ hiện ở Trang chủ, nên các ảnh store khác không có
nó. Hồ sơ mẫu trong app (nút xem thử) vẫn dùng ảnh mặc định là khuôn mặt
linh vật.

## 3. Mục tiêu nghiệp vụ

1.  Giúp học sinh và phụ huynh tạo, xem và cập nhật thời khóa biểu thuận
    tiện.
2.  Quản lý được các biến động thực tế của lịch học, không chỉ lịch tuần
    cố định.
3.  Tập trung các thông tin học tập cơ bản như bài tập, kiểm tra, lịch
    cá nhân và đồ dùng cần chuẩn bị.
4.  Giảm thao tác nhập liệu bằng các phương thức import và chia sẻ.
5.  Cho phép chia sẻ thời khóa biểu cho người khác, kể cả khi người nhận
    chưa cài ứng dụng.
6.  Bảo vệ quyền riêng tư bằng cách hạn chế dữ liệu cá nhân trong nội
    dung chia sẻ.
7.  Giúp người dùng không mất dữ liệu khi đổi thiết bị hoặc cài đặt lại
    ứng dụng thông qua cơ chế backup/restore phù hợp.
8.  Tạo trải nghiệm giao diện hấp dẫn, có thể cá nhân hóa theo phong
    cách và độ tuổi.

## 4. Nguyên tắc và quyết định sản phẩm đã chốt

  -----------------------------------------------------------------------
  ID                      Quyết định              Nội dung
  ----------------------- ----------------------- -----------------------
  DEC-01                  Phạm vi giáo dục        Hỗ trợ lớp 1--12 trong
                                                  một ứng dụng

  DEC-02                  Nhiều hồ sơ             Một thiết bị có thể
                                                  quản lý nhiều hồ sơ học
                                                  sinh

  DEC-03                  Lưu trữ                 Local-first; dữ liệu
                                                  nghiệp vụ lưu trên
                                                  thiết bị

  DEC-04                  Tài khoản               Không bắt buộc tài
                                                  khoản/login

  DEC-05                  Smart Share             Không sử dụng backend,
                                                  central database hoặc
                                                  Share API tập trung

  DEC-06                  Phương thức chia sẻ     Hỗ trợ cả Smart Share
                                                  và Offline Share

  DEC-07                  Smart Share expiration  NEVER -- không hết hạn
                                                  theo logic ứng dụng

  DEC-08                  Smart Share privacy     PREVIEW_ONLY -- người
                                                  nhận chỉ xem trước,
                                                  phải chủ động xác nhận
                                                  khi nhập

  DEC-09                  Theme                   Có Theme &
                                                  Personalization; kiến
                                                  trúc cho phép bổ sung
                                                  theme mới

  DEC-10                  Nền tảng                Ưu tiên iOS ở giai đoạn
                                                  đầu; không thiết kế
                                                  nghiệp vụ phụ thuộc
                                                  riêng iOS

  DEC-11                  Ngôn ngữ                Hỗ trợ tiếng Việt và
                                                  tiếng Anh trong Giai
                                                  đoạn 1

  DEC-12                  Thương hiệu             iHuou; tagline và App
                                                  Store metadata song
                                                  ngữ theo Mục 2.3

  DEC-13                  Demo data               Hoàng Thu Hương, lớp
                                                  10I, THPT Triệu Quang
                                                  Phục là hồ sơ mẫu cho
                                                  demo/screenshot
  -----------------------------------------------------------------------

### 4.1. Làm rõ giới hạn của kiến trúc chia sẻ không backend

-   Smart Share sử dụng URL tự chứa payload và website tĩnh để hiển thị
    bản xem trước.
-   Không có dịch vụ trung tâm để lưu, cập nhật hoặc thu hồi một bản
    chia sẻ.
-   NEVER có nghĩa là ứng dụng không đặt thời hạn hết hạn cho payload;
    khả năng truy cập thực tế vẫn phụ thuộc domain, hosting và website
    còn hoạt động.
-   Không thể thu hồi từ xa một URL đã được phát hành.
-   PREVIEW_ONLY là quy tắc trải nghiệm nhập liệu, không phải cơ chế bảo
    mật hoặc kiểm soát người xem. Người nhận vẫn có thể chụp màn hình
    hoặc sao chép nội dung hiển thị.
-   Dữ liệu nằm trong URL có thể được người dùng chuyển tiếp. Không đưa
    thông tin cá nhân nhạy cảm vào payload chia sẻ.

## 5. Phạm vi chức năng Giai đoạn 1

Giai đoạn 1 gồm 25 nhóm chức năng nghiệp vụ dưới đây. Đây là các nhóm
chức năng trong phạm vi BRD, chưa khẳng định mỗi nhóm phải là một module
code độc lập.

### BR-01. Quản lý hồ sơ học sinh

-   Tạo, xem, sửa và xóa hồ sơ học sinh.
-   Khai báo cấp học, khối/lớp, trường và năm học.
-   Hỗ trợ nhiều hồ sơ học sinh trên một thiết bị.
-   Chuyển đổi hồ sơ đang sử dụng.
-   Dữ liệu và cấu hình nghiệp vụ của từng hồ sơ phải được phân tách.
-   Mỗi hồ sơ có thể có ảnh đại diện riêng, không bắt buộc. Ảnh là dữ
    liệu cá nhân, chỉ lưu trên thiết bị (xem BR-21).
-   Có thể quản lý hồ sơ cho con dưới góc nhìn phụ huynh.
-   Không bắt buộc nhập tên thật; các trường dữ liệu cá nhân cần được
    cân nhắc theo nguyên tắc tối thiểu hóa dữ liệu.

### BR-02. Quản lý thời khóa biểu

-   Tạo và quản lý thời khóa biểu theo hồ sơ học sinh.
-   Xem theo ngày và theo tuần.
-   Hiển thị buổi học, tiết học, giờ bắt đầu/kết thúc.
-   Hiển thị môn học và các thông tin bổ trợ như giáo viên, phòng học
    nếu có. Giáo viên gắn theo từng tiết (xem BR-23).
-   Hỗ trợ cấu hình số tiết, thời lượng tiết, giờ nghỉ và buổi học. Có
    các "Kiểu ra chơi" để chọn nhanh (xem BR-24) và "Khung giờ theo trường"
    gồm 12 mẫu theo cấp, miền, mùa (xem BR-25).
-   Một hồ sơ có thể có nhiều đợt thời khóa biểu, mỗi đợt "áp dụng từ
    ngày" nhất định; mỗi tiết học thuộc đúng một đợt (xem BR-22).
-   Cho phép thêm, sửa, xóa hoặc di chuyển tiết học.
-   Hỗ trợ sao chép lịch giữa các ngày/tuần khi phù hợp.
-   Thể hiện rõ tiết trống, tiết nghỉ và lịch đã thay đổi.
-   Không giả định mọi trường đều có cùng số tiết hoặc cùng khung giờ.
-   Trang chủ có thẻ tiết hiện tại. Khi tiết đang diễn ra, thẻ ghi "Đang
    học: [môn], đến [giờ kết thúc]" (ví dụ "Đang học: Toán, đến 10:30").
    Khi đang ra chơi hoặc chưa vào học, thẻ ghi "Tiếp theo: [môn] lúc [giờ
    bắt đầu]" (ví dụ "Tiếp theo: Toán lúc 9:45").
-   Mục "Lịch hôm nay" ở Trang chủ hiện mỗi tiết với giờ · phòng · giáo
    viên, cùng thứ tự với Lịch học > Ngày. Thiếu thông tin nào thì bỏ phần
    đó, không hiện chỗ trống.
-   Bảng tuần trên iPhone không đủ chỗ cho mọi ngày: cạnh còn cột để vuốt
    có mép mờ và mũi tên, kèm nhãn VoiceOver "Vuốt ngang để xem các ngày
    còn lại".
-   Ô không có tiết ở bảng tuần để trống (chỉ có viền nhạt), không ghi chữ
    "Tiết trống". VoiceOver vẫn đọc "Tiết trống" và ô vẫn chạm được để thêm
    tiết. Trên iPad, ô rộng từ 128 pt dùng chữ to hơn một cấp.
-   Chưa quyết: ở xem ngày, tiết trống cuối buổi (học sinh tan học sớm) vẫn
    hiện "Tiết trống".

### BR-03. Quản lý môn học

-   Có danh sách môn học gợi ý theo cấp học. Danh mục gợi ý có cả các ô
    không phải môn học nhưng nằm trong thời khóa biểu thật: Giáo dục địa
    phương (GDĐP), Chào cờ, Sinh hoạt lớp (SHL), Hoạt động trải nghiệm.
-   Cho phép thêm môn học tùy chỉnh. Môn như chuyên đề học tập (ví dụ Sinh
    CĐHT, Hóa CĐHT) không có trong danh mục gợi ý; người dùng tự thêm.
-   Sửa tên, màu nhận diện và thông tin môn học. Môn có thể có tên viết
    tắt như học sinh vẫn viết trên bảng (Lý, Văn, GDTC, QPAN...).
-   Có thể khai báo giáo viên và phòng học cho môn. Giáo viên của môn chỉ
    là mặc định, dùng khi tiết học không ghi giáo viên riêng (xem BR-23).
-   Một môn học có thể được sử dụng ở nhiều tiết học.
-   Không khóa cứng danh mục môn học theo một chương trình duy nhất.
-   Môn có icon gợi ý theo tên môn (ví dụ Hóa là bình thí nghiệm, Lý là tia
    điện). Cách nhận tên không được nhầm môn có tên chứa tên môn khác: "Địa
    lí" không được nhận icon của "lí".
-   Mỗi ô chọn màu nhận diện có nhãn VoiceOver là tên màu (11 màu: xanh
    dương, chàm, xanh lơ, bạc hà, xanh lá, vàng, cam, đỏ, hồng, tím, nâu)
    và báo ô nào đang được chọn. Tên màu là nhãn giao diện nên có đủ tiếng
    Việt và tiếng Anh; tên môn do người dùng nhập thì không dịch (BRD 1.8).

### BR-04. Quản lý lịch học đặc biệt

-   Nghỉ học theo ngày, buổi hoặc tiết.
-   Đổi tiết, đổi môn, đổi giáo viên hoặc phòng học.
-   Học bù.
-   Thay đổi lịch trong một ngày hoặc khoảng thời gian xác định.
-   Ghi nhận hoạt động học thêm nếu người dùng muốn quản lý trong lịch.
-   Lịch ngoại lệ phải có phạm vi áp dụng rõ ràng và không vô tình làm
    thay đổi lịch lặp lại gốc.
-   Người dùng có thể xem lịch gốc và lịch sau điều chỉnh theo cách dễ
    phân biệt.

### BR-05. Quản lý bài tập và nhiệm vụ học tập

-   Tạo bài tập/nhiệm vụ gắn với môn học.
-   Ghi nội dung, ngày giao và hạn hoàn thành.
-   Trạng thái tối thiểu: chưa hoàn thành và đã hoàn thành.
-   Xem theo ngày, hạn hoàn thành hoặc môn học.
-   Chỉnh sửa và xóa nhiệm vụ.
-   Có thể liên kết bài tập với tiết học hoặc ngày học tương ứng.

### BR-06. Quản lý kiểm tra và thi cử

-   Tạo lịch kiểm tra, thi giữa kỳ, cuối kỳ và các kỳ đánh giá khác.
-   Ghi môn học, ngày giờ và nội dung cần chuẩn bị.
-   Có thể ghi phòng thi hoặc thông tin bổ sung.
-   Xem lịch kiểm tra theo ngày/tuần.
-   Có thể tạo nhắc nhở trước thời điểm kiểm tra. Chọn "nhắc trước 0
    ngày" thì nhắc trước giờ thi 60 phút, hoặc lúc 6:30 nếu chưa có giờ
    thi. Lời nhắc không được đến sau giờ thi.
-   Bài kiểm tra có màu riêng lấy từ token của theme, khác màu "đang học",
    đủ tương phản ở mọi theme sáng và tối. Màu luôn đi kèm chữ hoặc icon.

### BR-07. Nhắc nhở và thông báo

-   Nhắc tiết học sắp diễn ra.
-   Nhắc lịch học ngày hôm sau.
-   Nhắc bài tập sắp đến hạn.
-   Nhắc lịch kiểm tra/thi.
-   Nhắc lịch học bù hoặc thay đổi lịch.
-   Nhắc nhở dùng đợt thời khóa biểu có hiệu lực vào ngày của lời nhắc
    (xem BR-22).
-   Lời nhắc được gửi cho **mọi hồ sơ** trên máy, không chỉ hồ sơ đang mở
    (phụ huynh thường tạo hồ sơ cho nhiều con). Mỗi hồ sơ dùng cài đặt nhắc
    riêng. Khi máy có từ hai hồ sơ, tiêu đề thông báo mang tên hồ sơ. Giới hạn
    60 thông báo và thứ tự ưu tiên áp dụng chung cho cả máy.
-   Lời nhắc được xếp lại khi app mở lại sau hơn một giờ, khi qua nửa đêm
    lúc app đang mở và khi ngôn ngữ máy đổi. iOS không cho app tự chạy ở nền,
    nên việc xếp lại chỉ xảy ra khi người dùng mở app.
-   Nút "Gửi thông báo thử" ở màn Nhắc nhở: một thông báo hiện ngay và một
    thông báo hẹn sau 1 phút, để người dùng tự kiểm tra máy có nhận được nhắc
    hay không mà không phải chờ tới giờ nhắc thật.
-   Quyền thông báo: mở app và mỗi lần app quay lại từ nền chỉ đọc trạng
    thái quyền, không hiện hộp xin quyền. Khi đang bật nhắc mà iPhone chưa
    cho phép, màn Nhắc nhở hiện khung cảnh báo và nút "Mở Cài đặt". iOS gộp
    "đã từ chối" và "chưa từng hỏi" nên khung cảnh báo hiện cho cả hai.
-   Khôi phục sao lưu xin quyền thông báo nếu có hồ sơ bật nhắc; không hỏi
    nếu mọi nhắc đều tắt.
-   Lỗi đặt nhắc không được bỏ qua im lặng: app không crash, ghi lại lần lỗi
    gần nhất (số nhắc lỗi và thông điệp lỗi đã cắt ngắn của hệ điều hành) và
    hiện một dòng nhỏ ở cuối màn Nhắc nhở. Dòng này không chứa tên hay nội
    dung của học sinh.
-   **Âm nhắc vui nhộn (BRD 1.9, chốt âm "chuông mềm" ngày 09/12/2026).** Lời
    nhắc kêu một tiếng chuông ngắn riêng của iHuou (bốn nốt Đô-Mi-Sol-Đô nối
    thong thả, khoảng 2,1 giây, quãng nốt thấp và mở đầu mềm để không đanh tai;
    file `assets/sounds/ihuou_reminder.wav`, tạo bằng
    `tool/make_reminder_sound.py`, không dùng âm của app hay hãng khác)
    thay cho âm mặc định của iPhone. Công tắc "Âm nhắc vui nhộn của iHuou" ở
    màn Nhắc nhở, mặc định bật; tắt thì dùng âm mặc định của iPhone. Công tắc
    là cài đặt của cả máy, vì 60 thông báo dùng chung mọi hồ sơ. Quy tắc:
    -   Âm đi kèm thông báo, không dùng chế độ chạy nền hay phát nhạc nền để
        giả làm báo thức (Apple có thể từ chối).
    -   Âm chỉ phát một lần, tối đa 30 giây, theo công tắc im lặng, chế độ Tập
        trung và âm lượng chuông của máy. App không có quyền Critical Alerts.
    -   Lúc mở app, chép file âm sang `Library/Sounds` của app (không sửa
        `project.pbxproj`). Chép không được thì dùng âm mặc định, lời nhắc vẫn
        tới.
    -   Nút "Gửi thông báo thử" dùng cùng âm, nên nghe được thử là nghe đúng âm
        của lời nhắc thật.
    -   Chủ dự án đã nghe bản "chuông mềm" trên máy tính và chọn. **Chưa kiểm
        trên iPhone thật** (âm qua loa iPhone và qua iOS có thể khác).
-   Cho phép bật/tắt từng nhóm nhắc nhở.
-   Cho phép cấu hình thời gian nhắc trước.
-   Nội dung nhắc phải dựa trên dữ liệu hiện có và tôn trọng cài đặt
    thông báo của hệ điều hành.

### BR-08. Widget và thông tin nhanh

-   Widget thời khóa biểu hôm nay.
-   Widget tiết học tiếp theo.
-   Widget lịch ngày mai hoặc nội dung phù hợp khác.
-   Nội dung ngắn gọn, dễ đọc.
-   Cập nhật khi dữ liệu lịch thay đổi, trong giới hạn cơ chế cập nhật
    widget của nền tảng.

### BR-09. Nhập thời khóa biểu

-   Nhập thủ công.
-   Nhập từ file theo định dạng được ứng dụng hỗ trợ.
-   Nhập từ ảnh bằng OCR nếu được triển khai trong phạm vi phiên bản.
-   Cho phép người dùng rà soát và sửa dữ liệu OCR trước khi lưu.
-   Kiểm tra dữ liệu thiếu, sai định dạng hoặc mâu thuẫn.
-   Nhập dữ liệu được chia sẻ qua Smart Share hoặc Offline Share.
-   Không tự động ghi đè dữ liệu đang có nếu chưa có xác nhận rõ ràng
    của người dùng.

### BR-10. Smart Share -- chia sẻ thông minh qua Internet

-   Tạo payload chia sẻ từ thời khóa biểu.
-   Loại bỏ các trường dữ liệu riêng tư không được phép chia sẻ. Ảnh đại
    diện luôn bị loại trừ khỏi payload (xem BR-21). Tên giáo viên chỉ đi
    kèm khi người gửi tự bật (xem BR-23).
-   Tạo URL tự chứa payload và QR Code tương ứng.
-   Website tĩnh đọc payload từ URL và hiển thị bản xem trước.
-   Người nhận chưa cài ứng dụng có thể xem preview trên website và truy
    cập liên kết tải ứng dụng.
-   Người nhận đã cài ứng dụng có thể mở ứng dụng để xem trước và nhập
    dữ liệu.
-   Hỗ trợ xuất ảnh/PDF có QR để chia sẻ hoặc in.
-   Expiration: NEVER.
-   Privacy: PREVIEW_ONLY.
-   Không có tài khoản, backend, central database, Share API hoặc cơ chế
    thu hồi từ xa.
-   Nếu payload vượt giới hạn an toàn/khả năng xử lý, phải hướng người
    dùng sang phương thức file phù hợp; không cắt cụt payload.
-   Website không được yêu cầu người dùng cung cấp thông tin cá nhân để
    xem preview.

### BR-11. Offline Share -- chia sẻ ngoại tuyến

-   Chia sẻ bằng QR chứa dữ liệu.
-   Chia sẻ bằng chuỗi mã tự chứa dữ liệu.
-   Xuất file dữ liệu để gửi qua AirDrop, ứng dụng nhắn tin hoặc phương
    tiện khác.
-   Nhập từ QR, chuỗi mã hoặc file.
-   Không yêu cầu Internet đối với quá trình tạo và đọc nội dung chia sẻ
    ngoại tuyến.
-   Có kiểm tra tính toàn vẹn, định dạng và phiên bản dữ liệu.
-   Chuỗi mã, QR và file chia sẻ không chứa ảnh đại diện (xem BR-21).
-   Chuỗi mã và file chỉ mang đợt thời khóa biểu đang có hiệu lực vào ngày
    chia sẻ (xem BR-22). Tên giáo viên chỉ đi kèm khi người gửi bật công
    tắc "Kèm tên giáo viên", mặc định tắt (xem BR-23).
-   Nếu nội dung vượt khả năng QR, ứng dụng phải đề xuất file hoặc
    phương thức khác; không giả định mọi thời khóa biểu đều vừa trong
    một QR.
-   Màn Chia sẻ xếp theo thứ tự: chọn cách gửi, công tắc "Kèm tên giáo
    viên", rồi nút "Sao chép mã" ngay bên dưới. Khối mã thu gọn còn 3 dòng,
    có nút "Xem toàn bộ mã".
-   Giới hạn khi đọc mã: mã tối đa 1 MB, tên 100 ký tự, tên viết tắt 40 ký
    tự, 100 môn, 100 khung giờ, 1000 tiết, 300 giáo viên, màu nằm trong 32
    bit. Vượt giới hạn thì từ chối cả mã, không cắt bớt.
-   Mã có hai tiết cùng ô thì giữ tiết đầu. Mã từ phiên bản định dạng mới
    hơn (`IHUOU2:` trở lên) báo "cần cập nhật app", không báo "chép thiếu".

### BR-12. Xuất và in thời khóa biểu

-   Xuất PNG/JPG.
-   Xuất PDF.
-   Chọn phạm vi xuất theo ngày/tuần hoặc phạm vi được hỗ trợ.
-   Bố cục phù hợp màn hình và in giấy.
-   Hiển thị rõ môn học, tiết học và giờ học.
-   Có tùy chọn đưa QR chia sẻ vào ảnh/PDF.
-   Nội dung xuất phải phản ánh đúng lịch đã điều chỉnh và hồ sơ đang
    chọn.
-   Ảnh/PDF xuất KHÔNG BAO GIỜ kèm ảnh đại diện (xem BR-21), kể cả khi hồ sơ
    có ảnh. Màn Xuất và in không có công tắc nào về ảnh đại diện. Góc phải
    phần đầu tờ ảnh luôn là linh vật của theme; PDF không có hình.
-   Ảnh xuất một ngày (từ 1.14) dùng khổ dọc, bề ngang 380; ảnh cả tuần giữ 640.
-   Màu bản in (từ 1.13): ảnh và PDF luôn dùng bảng màu SÁNG của theme đang
    chọn, dù máy ở chế độ Tối, vì giấy và ảnh gửi người khác nền trắng. Màu
    nhấn và chữ trên nền nhấn đạt tối thiểu 4,5:1 trên nền trắng ở cả 3 theme.
-   Chữ trên tờ không bị bẻ giữa từ (từ 1.13): giờ học ghi hai dòng (bắt đầu,
    kết thúc), từ nào không vừa cột thì thu nhỏ chữ. Ô môn tô màu cao bằng cả
    hàng, không so le.
-   Theme Pixel Pop (từ 1.15, xem 20.5): ảnh và PDF cùng phong cách khối:
    nền giấy kem sáng, góc vuông, khung bảng và nhãn buổi viền đen dày có
    bóng đặc (PDF vẽ bóng bằng hình chữ nhật đen lệch 4pt), ô viền mảnh, ô
    môn là khối màu đặc với chữ đen hoặc trắng tự chọn, nhãn ngắn chữ pixel
    viết hoa. PDF nhúng Nunito và Tiny5 (đủ dấu tiếng Việt). Vẫn luôn dùng
    bảng màu Sáng và không bao giờ kèm ảnh đại diện; góc tờ là linh vật của
    theme. Bản ngày (khổ dọc) và bản tuần (khổ ngang) đều đúng phong cách. Ba
    theme cũ ra PNG và PDF giống hệt bản 1.14. Trạng thái: đã xem PNG và PDF
    (chuyển thành ảnh) bằng mắt trên máy tính; **chưa in ra giấy, chưa kiểm
    trên iPhone thật**.
-   Bố cục (từ 1.12): tiêu đề lớn màu theme, nhãn lớp và tuần dạng viên thuốc,
    mỗi buổi một bảng bo góc có nhãn riêng, ô môn tô màu nhạt theo màu môn, có
    tên giáo viên dưới tên môn, tiết nghỉ gạch ngang kèm chữ "Nghỉ". Ảnh và
    PDF cùng bố cục. Màu chỉ là dấu phụ, trạng thái luôn có chữ (mục 8.7).
-   Nội dung xuất dùng đợt thời khóa biểu có hiệu lực của ngày hoặc tuần
    được xuất (xem BR-22).

### BR-13. Cài đặt và tùy chỉnh chung

-   Cấu hình ngày đầu tuần.
-   Cấu hình buổi học và tiết học, gồm việc chọn nhanh một "Kiểu ra chơi"
    (xem BR-24), hoặc một khung giờ theo trường, đổi theo mùa hay theo thứ
    (xem BR-25).
-   Quản lý các đợt thời khóa biểu của hồ sơ (xem BR-22).
-   Cấu hình thông báo.
-   Cấu hình hiển thị phù hợp.
-   Quản lý dữ liệu và tùy chọn của từng hồ sơ.
-   Khôi phục các thiết lập mặc định khi người dùng yêu cầu.
-   Phân biệt thiết lập cấp ứng dụng và thiết lập riêng từng hồ sơ.

### BR-14. Quản lý năm học và học kỳ

-   Tạo và quản lý năm học.
-   Quản lý học kỳ I, học kỳ II hoặc cấu trúc học kỳ tùy cấu hình.
-   Khai báo ngày bắt đầu/kết thúc năm học và học kỳ.
-   Gắn thời khóa biểu, bài tập, lịch kiểm tra với đúng năm học/học kỳ
    khi phù hợp.
-   Hỗ trợ chuyển sang năm học mới mà không làm mất dữ liệu năm học cũ.
-   Cho phép xem lại dữ liệu các năm học trước.
-   Không mặc định mọi trường có cùng lịch năm học.

### BR-15. Lịch tuần A/B, tuần chẵn/lẻ và chu kỳ luân phiên

-   Hỗ trợ thời khóa biểu theo tuần A/B.
-   Hỗ trợ chu kỳ tuần chẵn/lẻ nếu người dùng chọn.
-   Cho phép cấu hình tuần bắt đầu hoặc mốc xác định chu kỳ.
-   Hiển thị rõ tuần hiện tại đang áp dụng mẫu lịch nào.
-   Hỗ trợ ngoại lệ cho ngày nghỉ, học bù hoặc thay đổi lịch.
-   Quy tắc xác định tuần phải nhất quán để tránh áp dụng nhầm lịch.

### BR-16. Quản lý ngày nghỉ lễ và nghỉ đột xuất

-   Ghi nhận ngày nghỉ lễ/nghỉ học.
-   Cho phép người dùng tự thêm ngày nghỉ theo lịch trường.
-   Hỗ trợ nghỉ cả ngày, buổi hoặc tiết.
-   Cho phép khai báo lịch học bù hoặc lịch thay thế.
-   Không tự suy diễn lịch nghỉ chính thức nếu chưa có nguồn dữ liệu
    đáng tin cậy.
-   Ngày nghỉ phải được phối hợp với lịch tuần A/B và các ngoại lệ lịch
    học.

### BR-17. Lịch cá nhân ngoài giờ học

-   Tạo hoạt động cá nhân ngoài thời khóa biểu chính.
-   Ví dụ: học thêm, câu lạc bộ, thể thao, sinh hoạt, lịch gia đình.
-   Khai báo tên hoạt động, thời gian, địa điểm và ghi chú tùy chọn.
-   Hỗ trợ hoạt động một lần hoặc lặp lại nếu được cấu hình.
-   Hiển thị cùng lịch học nhưng phân biệt trực quan với tiết học chính
    khóa.
-   Cho phép sửa/xóa hoạt động mà không làm thay đổi thời khóa biểu
    chính.

### BR-18. Quản lý sách vở và đồ dùng cần chuẩn bị

-   Tạo danh sách sách, vở, dụng cụ học tập.
-   Gắn đồ dùng với môn học hoặc ngày học.
-   Xem danh sách cần chuẩn bị cho ngày hôm sau/ngày được chọn.
-   Đánh dấu đã chuẩn bị.
-   Hỗ trợ ghi chú hoặc số lượng nếu cần.
-   Có thể dùng dữ liệu môn học và thời khóa biểu để đề xuất danh sách;
    người dùng phải có khả năng chỉnh sửa.
-   Không tự khẳng định học sinh cần mang một vật dụng nếu người dùng
    chưa khai báo hoặc cấu hình chưa xác định.
-   Không hiện đồ cần mang vào ngày nghỉ cả ngày, và không hiện đồ của môn
    không có tiết hôm đó (tuần B, tiết bị nghỉ). Nút "Gợi ý" chỉ lấy môn
    của đợt thời khóa biểu đang dùng.

### BR-19. Sao lưu, khôi phục và chuyển thiết bị

-   Cho phép xuất bản sao dữ liệu ứng dụng/hồ sơ theo định dạng được hỗ
    trợ.
-   Cho phép nhập/khôi phục từ bản sao lưu.
-   Hỗ trợ chuyển dữ liệu sang thiết bị khác thông qua file hoặc cơ chế
    chia sẻ dữ liệu phù hợp.
-   Phạm vi dữ liệu cần xem xét gồm hồ sơ, môn học, thời khóa biểu, lịch
    ngoại lệ, bài tập, lịch kiểm tra, lịch cá nhân, danh sách đồ dùng,
    cấu hình, theme preference và ảnh đại diện hồ sơ (tùy chọn, theo
    công tắc "Kèm ảnh đại diện", xem BR-21). Sao lưu mang mọi đợt thời
    khóa biểu và tên giáo viên của từng tiết (xem BR-22, BR-23).
-   Có bước xem trước nội dung và xác nhận trước khi khôi phục/nhập.
-   Có phương án xử lý trùng lặp và xung đột dữ liệu.
-   Không tự ghi đè toàn bộ dữ liệu hiện có khi chưa được người dùng xác
    nhận.
-   Phân biệt rõ backup/restore toàn bộ dữ liệu với Smart Share chỉ chia
    sẻ thời khóa biểu.
-   Vì không có backend đồng bộ, người dùng chịu trách nhiệm lưu giữ
    file backup ở nơi an toàn.
-   File sao lưu tối đa 25 MB; kiểm kích thước trước khi đọc.
-   Khôi phục ghi ảnh đại diện vào chỗ tạm, chỉ đổi thành ảnh thật sau khi
    dữ liệu đã lưu xong. Lưu lỗi thì bỏ ảnh tạm; máy giữ cả dữ liệu cũ lẫn
    ảnh cũ.
-   File sao lưu, file chia sẻ, PDF và ảnh xuất tạo tạm để gửi đi phải bị
    xóa sau khi bảng chia sẻ của hệ điều hành đóng.
-   "Xóa toàn bộ dữ liệu" xóa cả bản dự phòng của dữ liệu hỏng.

### BR-20. Theme & Personalization

Đây là hệ thống cá nhân hóa giao diện, không chỉ là chức năng đổi màu.

#### 20.1. Chọn và áp dụng theme

-   Xem danh sách theme.
-   Xem trước theme trước khi áp dụng.
-   Chọn, đổi hoặc khôi phục theme mặc định.
-   Lưu lựa chọn theme theo từng hồ sơ học sinh.
-   Có thể có theme mặc định cấp ứng dụng cho khu vực chưa gắn với hồ sơ
    cụ thể.

#### 20.2. Phân loại theme

Theme có thể được gợi ý theo đối tượng và phong cách, ví dụ:

-   Tiểu học: Cute, Cartoon, Animal, Colorful.
-   THCS: Pastel, Playful, Dynamic, Minimal.
-   THPT: Modern, Minimal, Dark, Gaming.
-   Phụ huynh: Elegant, Professional, Simple.
-   Phong cách khác: Nature, Space, Sport, Art, Seasonal hoặc các bộ sưu
    tập mới.

Phân loại chỉ nhằm hỗ trợ khám phá và gợi ý. Không giới hạn theme theo
giới tính hoặc độ tuổi; mọi người dùng được tự do chọn bất kỳ theme nào.

#### 20.3. Phạm vi thể hiện của theme

Một theme có thể định nghĩa:

-   Bảng màu và màu trạng thái.
-   Typography: font, kích thước, độ đậm.
-   Icon set.
-   Background và hình minh họa/trang trí.
-   Kiểu card, button, tab, navigation và các component.
-   Một số hiệu ứng chuyển động nếu phù hợp khả năng thiết bị và
    accessibility.
-   Ảnh preview và thông tin giới thiệu.

#### 20.4. Khả năng mở rộng

-   Theme phải được quản lý theo định danh và phiên bản.
-   Có theme mặc định/fallback để ứng dụng không lỗi khi theme không hợp
    lệ hoặc không tương thích.
-   Không hardcode toàn bộ danh sách theme vào logic nghiệp vụ.
-   Có thể bổ sung theme mới trong tương lai mà không phải thay đổi dữ
    liệu nghiệp vụ hoặc viết lại các chức năng chính.
-   Theme không được thay đổi nội dung hoặc logic dữ liệu.
-   Ưu tiên theme dạng cấu hình và tài nguyên đóng gói trong ứng dụng ở
    giai đoạn đầu.
-   Nếu sau này phân phối theme từ xa, chỉ tải tài nguyên và cấu hình
    theo cơ chế được kiểm soát; không thực thi mã tùy ý từ nguồn bên
    ngoài.
-   Đảm bảo khả năng đọc, độ tương phản, trạng thái tương tác và
    accessibility trên mọi theme.
-   Màn chọn giao diện ghi rõ hai ô Sáng và Tối chỉ để xem trước; app tự
    sáng hay tối theo cài đặt của iPhone. Theme mặc định (Khu rừng nhỏ) có
    nhãn "Mặc định".
-   Màn hình chờ lúc mở app dùng cùng icon với icon trên màn hình chính.
    Đổi icon thì phải làm lại ảnh màn hình chờ.

#### 20.5. Theme Pixel Pop (từ 1.15)

Mục tiêu: thêm một lựa chọn vui, kiểu trò chơi điện tử xưa, cho học sinh
thích phong cách mạnh. Không đổi theme mặc định.

Quy tắc:

-   Mã `pixel`, tên hiển thị "Pixel Pop" (giữ nguyên ở cả hai ngôn ngữ),
    nhóm gợi ý Playful. Thêm ở CUỐI danh sách theme. Bản app cũ gặp mã
    `pixel` thì dùng theme mặc định (quy tắc 20.4).
-   Hình dạng là một phần của theme (token): bo góc, độ dày viền, bóng đặc,
    phông nhãn, kiểu nền. Ba theme cũ giữ đúng giá trị cũ ở mọi token.
-   Góc vuông cho thẻ, nút, ô ngày, nhãn, khung avatar vuông.
-   Viền dày 2,5pt màu chữ chính cho phần cần nổi: tiết đang học, ngày đang
    chọn, thẻ đầu Trang chủ, nút chính, tab đang chọn, nút Ngày/Tuần đang
    chọn. Viền mảnh 1,4pt cho mọi thẻ và nút khác.
-   Bóng đổ đặc lệch 4pt sang phải và xuống dưới, không mờ, CHỈ ở phần viền
    dày. Không có kính mờ.
-   Nền kem (Tối: tím than) có lưới chấm thưa 24pt, rất nhạt (dưới 1,3:1
    so với nền), chỉ để trang trí.
-   Màu môn là dữ liệu người dùng: không đổi màu đã lưu. Theme chỉ vẽ ô môn
    thành khối màu đặc có viền; chữ trên ô tự chọn đen hoặc trắng cho đủ
    4,5:1.
-   Màu nào dùng làm chữ phải đạt 4,5:1, icon và viền đạt 3:1. Vàng và hồng
    chỉ dùng làm nền khối có viền, không làm màu chữ trên nền kem.
-   Nhãn ngắn viết hoa ("ĐANG HỌC", "BUỔI SÁNG", "XEM TUẦN", tên thứ) dùng
    phông pixel Tiny5 (giấy phép OFL, đã kiểm đủ dấu tiếng Việt), nhỏ nhất
    13pt; VoiceOver đọc chữ thường gốc. Tên môn, giờ, tên người, tiêu đề
    lớn và chữ dưới thanh tab giữ Nunito.
-   "Tăng độ tương phản" của iOS vẫn áp dụng. Vùng chạm tối thiểu 44pt.
    Không đặt chiều cao cố định cho chỗ có chữ.
-   Linh vật: theme cần bộ ảnh linh vật pixel riêng (7 tư thế), cũng là ảnh
    đại diện mặc định. **Chưa làm**: hiện tạm dùng bộ Brave Explorer.
-   Icon: giữ bộ icon hiện có. Bộ icon pixel **chưa làm**.

Tiêu chí chấp nhận:

-   **AC-20.5.1.** Given hồ sơ chọn Pixel Pop, When mở bất kỳ màn hình nào ở
    chế độ Sáng hoặc Tối, Then mọi thẻ và nút góc vuông, phần nổi có viền dày
    và bóng đặc, chữ đạt 4,5:1.
-   **AC-20.5.2.** Given chọn một theme cũ, Then giao diện, ảnh xuất và PDF
    giống hệt bản 1.14 (so từng điểm ảnh).
-   **AC-20.5.3.** Given chữ hệ thống cỡ 2,0, Then không chữ nào bị cắt.

Trạng thái: đã làm, có test trên Windows. **Chưa kiểm trên iPhone thật.**

### BR-21. Quản lý ảnh đại diện hồ sơ (Profile Avatar Management)

Mã yêu cầu: **BR-21**. Thêm vào BRD ở phiên bản 1.2 (01/12/2026).

#### 21.1. Mục tiêu

-   Cho phép gắn một ảnh đại diện riêng cho từng hồ sơ học sinh, để nhận
    ra hồ sơ nhanh khi một thiết bị có nhiều hồ sơ.
-   Không bắt buộc có ảnh. Khi chưa có ảnh, ứng dụng dùng khuôn mặt linh
    vật theo theme làm ảnh mặc định và vẫn dùng đầy đủ mọi chức năng.
-   Giữ ảnh hoàn toàn trên thiết bị: không tải lên đâu, không đưa vào nội
    dung chia sẻ.
-   Không xin quyền truy cập Thư viện ảnh và không dùng Camera.

#### 21.2. Tác nhân

-   Học sinh hoặc phụ huynh: người đặt, thay và xóa ảnh.
-   Bộ chọn ảnh của hệ điều hành (iOS PHPicker): chạy ngoài ứng dụng, chỉ
    trả về đúng một ảnh mà người dùng chạm chọn.
-   Ứng dụng iHuou: cắt ảnh, lưu file, hiển thị ảnh.

#### 21.3. Tiền điều kiện

-   Đã có ít nhất một hồ sơ học sinh.

#### 21.4. Luồng chính: đặt ảnh đại diện

1.  Người dùng vào Khác \> thẻ hồ sơ ở đầu trang, chạm nút Sửa (hình cây
    bút) của hồ sơ cần đổi ảnh.
2.  Biểu mẫu sửa hồ sơ có mục "Ảnh đại diện" ở trên cùng, hiện ảnh hiện tại
    (hoặc khuôn mặt linh vật). Luôn có nút "Chọn ảnh". Khi hồ sơ đang có ảnh,
    nút đổi thành "Đổi ảnh" và có thêm "Xóa ảnh". Mọi thay đổi ảnh được lưu
    ngay, không cần chạm Lưu của biểu mẫu.
3.  Người dùng chọn "Chọn ảnh". Hệ điều hành mở bộ chọn ảnh
    của hệ thống, nằm ngoài ứng dụng.
4.  Người dùng chạm chọn đúng một ảnh. Ứng dụng chỉ nhận ảnh đó và không
    đọc được các ảnh khác trong thư viện.
5.  Ứng dụng mở màn hình cắt ảnh. Người dùng chọn khung vuông hoặc khung
    tròn, kéo và thu phóng ảnh trong khung.
6.  Người dùng chạm Lưu. Ứng dụng cắt ảnh, lưu kết quả 384×384 điểm ảnh,
    định dạng PNG, thành một file trong thư mục dữ liệu riêng của ứng
    dụng và gắn file đó với hồ sơ.
7.  Ảnh mới hiện ngay ở mọi nơi hiển thị ảnh đại diện của hồ sơ.

#### 21.5. Luồng phụ

-   **Thay ảnh:** lặp lại luồng chính. Ảnh cũ chỉ bị thay sau khi ảnh mới
    đã lưu thành công.
-   **Xóa ảnh và khôi phục ảnh mặc định:** người dùng chọn "Xóa ảnh". Ứng
    dụng hỏi xác nhận. Khi đồng ý, ứng dụng xóa file ảnh và hồ sơ quay về
    ảnh mặc định (khuôn mặt linh vật theo theme). Khi không đồng ý, giữ
    nguyên ảnh.
-   **Hủy ở bộ chọn ảnh:** không có gì thay đổi.
-   **Hủy ở màn hình cắt ảnh:** bỏ ảnh tạm, giữ nguyên ảnh đang dùng.
-   **Ảnh không đọc được, định dạng không hỗ trợ hoặc ảnh hỏng:** ứng dụng
    báo lỗi rõ ràng, giữ nguyên ảnh đang dùng.
-   **Không lưu được file (ví dụ bộ nhớ đầy):** ứng dụng báo lỗi, giữ
    nguyên ảnh đang dùng và không để lại file dở dang.
-   **Đổi theme:** ảnh mặc định đổi theo theme. Ảnh do người dùng chọn giữ
    nguyên.
-   **Xóa hồ sơ:** xóa luôn file ảnh đại diện của hồ sơ đó.
-   **Xóa toàn bộ dữ liệu:** xóa mọi file ảnh đại diện.
-   **Sao lưu:** có công tắc "Kèm ảnh đại diện", mặc định bật. Khi bật, file
    sao lưu chứa ảnh đại diện của các hồ sơ có ảnh. Khi tắt, file sao lưu
    không có ảnh.
-   **Khôi phục:** nếu file sao lưu có ảnh, ứng dụng nạp lại ảnh cho đúng
    hồ sơ. Nếu ảnh trong file bị hỏng, ứng dụng bỏ riêng ảnh đó, khôi phục
    các dữ liệu còn lại và báo cho người dùng biết.
-   **Chia sẻ và xuất:** mã chia sẻ `IHUOU1`, file chia sẻ, Smart Share
    (khi có), PDF và ảnh thời khóa biểu luôn loại trừ ảnh đại diện.

#### 21.6. Quy tắc nghiệp vụ

1.  Ảnh đại diện là tùy chọn. Mọi chức năng dùng được khi không có ảnh.
2.  Ảnh mặc định là khuôn mặt linh vật theo theme, có sẵn trong ứng dụng,
    không cần ảnh của người dùng.
3.  Ứng dụng chỉ nhận ảnh qua bộ chọn ảnh của hệ điều hành. Ứng dụng
    không xin quyền Thư viện ảnh, không dùng Camera, không liệt kê hay đọc
    các ảnh khác.
4.  Màn hình cắt cho chọn khung vuông hoặc tròn, kéo và thu phóng. Kết quả
    lưu là ảnh 384×384 điểm ảnh, định dạng PNG.
5.  Mỗi hồ sơ có ảnh độc lập. Đổi ảnh của hồ sơ này không ảnh hưởng hồ sơ
    khác.
6.  Ảnh lưu thành file trong thư mục dữ liệu riêng của ứng dụng trên máy.
    Không tải lên máy chủ hay dịch vụ nào.
7.  Người dùng thay ảnh, xóa ảnh và quay về ảnh mặc định được bất cứ lúc
    nào. Xóa ảnh luôn có bước xác nhận.
8.  Xóa hồ sơ xóa luôn file ảnh. "Xóa toàn bộ dữ liệu" xóa mọi ảnh.
9.  Ảnh chỉ vào file sao lưu khi người dùng bật "Kèm ảnh đại diện"
    (mặc định bật). Khôi phục từ file có ảnh thì nạp ảnh về đúng hồ sơ.
10. Ảnh đại diện không bao giờ nằm trong mã chia sẻ, file chia sẻ, Smart
    Share, PDF hay ảnh thời khóa biểu xuất ra. Không có tùy chọn bật việc
    này. (BRD 1.12 từng thêm công tắc "In kèm ảnh đại diện"; BRD 1.13 đã bỏ
    vì trái trang chính sách quyền riêng tư và ghi chú cho người duyệt Apple.)
11. Dữ liệu ảnh là dữ liệu cá nhân của học sinh và phải được ghi trong
    chính sách quyền riêng tư.

#### 21.7. Yêu cầu phi chức năng

-   **Hiệu năng cắt ảnh:** kéo và thu phóng ảnh trong khung phải mượt, không
    giật rõ rệt với ảnh chụp từ iPhone. Bước lưu không làm treo giao
    diện. Mục tiêu đề xuất: từ lúc chạm Lưu đến lúc thấy ảnh mới không quá
    2 giây với ảnh thông thường. Ngưỡng chính thức do SRS chốt; mục tiêu
    này chưa đo trên iPhone thật.
-   **Kích thước lưu:** 384×384 điểm ảnh, PNG, một file cho mỗi hồ sơ. Dung
    lượng thực của file cần đo trong kiểm thử; BRD không đặt ngưỡng.
-   **Không cần mạng:** chọn, cắt, lưu, hiển thị, sao lưu và khôi phục ảnh
    đều chạy khi không có Internet.
-   **Độ tin cậy:** ghi file không để lại ảnh dở dang. Lỗi không làm mất ảnh
    đang dùng.
-   **VoiceOver:** ảnh đại diện, nút chọn ảnh, nút xóa ảnh, lựa chọn khung
    vuông/tròn và nút Lưu, Hủy đều có nhãn truy cập bằng tiếng Việt và
    tiếng Anh. Nhãn ảnh đại diện nêu rõ ảnh của hồ sơ nào. Màn hình cắt
    phải dùng được với VoiceOver: có thao tác thay thế cho kéo và thu phóng
    (ví dụ nút phóng to, thu nhỏ, dịch khung), hoặc cho lưu với khung căn
    giữa mặc định.
-   **Vùng chạm:** mọi phần tử tương tác của chức năng này tối thiểu 44×44
    pt.
-   **Dynamic Type:** chữ ở các lựa chọn, hộp xác nhận và màn hình cắt co
    giãn theo cỡ chữ hệ thống, không bị cắt và không chồng lên nhau.
-   **Ngôn ngữ:** mọi chữ giao diện có đủ tiếng Việt và tiếng Anh.

#### 21.8. Tiêu chí chấp nhận (Given/When/Then)

**Ảnh mặc định và tính tùy chọn**

-   **AC-21.01.** Given hồ sơ chưa có ảnh do người dùng chọn, When mở Khác
    \> Hồ sơ, Then ứng dụng hiện khuôn mặt linh vật của theme đang dùng và
    mọi chức năng dùng bình thường.
-   **AC-21.02.** Given hồ sơ đang dùng ảnh mặc định, When người dùng đổi
    theme, Then ảnh mặc định đổi theo theme.
-   **AC-21.03.** Given hồ sơ có ảnh do người dùng chọn, When người dùng đổi
    theme, Then ảnh đó giữ nguyên.

**Chọn ảnh và quyền**

-   **AC-21.04.** Given người dùng đang ở mục "Ảnh đại diện" của biểu mẫu sửa hồ sơ, When chạm "Chọn ảnh", Then bộ chọn ảnh của hệ điều hành mở ra và ứng dụng không
    hiện hộp xin quyền Thư viện ảnh hay Camera.
-   **AC-21.05.** Given bộ chọn ảnh đang mở, When người dùng chạm chọn một
    ảnh, Then ứng dụng nhận đúng ảnh đó và không đọc được ảnh nào khác.
-   **AC-21.06.** Given bộ chọn ảnh đang mở, When người dùng hủy, Then ảnh
    đại diện không đổi.
-   **AC-21.07.** Given bản dựng phát hành, When kiểm tra `Info.plist`, Then
    không có khóa quyền Ảnh đọc hay Camera. Khóa
    `NSPhotoLibraryAddUsageDescription` đã có từ trước, chỉ phục vụ nút
    "Lưu hình ảnh" khi xuất ảnh thời khóa biểu.

**Cắt ảnh và lưu**

-   **AC-21.08.** Given màn hình cắt ảnh, When người dùng chọn khung vuông
    hoặc khung tròn, Then khung đổi đúng hình dạng đã chọn.
-   **AC-21.09.** Given màn hình cắt ảnh, When người dùng kéo và thu phóng,
    Then vùng ảnh nằm trong khung thay đổi theo ngay, không giật rõ rệt.
-   **AC-21.10.** Given đã cắt xong, When người dùng chạm Lưu, Then ứng
    dụng lưu một file PNG 384×384 điểm ảnh trong thư mục dữ liệu riêng của
    ứng dụng và hiện ảnh mới.
-   **AC-21.11.** Given màn hình cắt ảnh, When người dùng chạm Hủy, Then ảnh
    tạm bị bỏ và ảnh đang dùng không đổi.
-   **AC-21.12.** Given ảnh không đọc được hoặc không lưu được file, When
    người dùng chạm Lưu, Then ứng dụng báo lỗi rõ ràng, giữ nguyên ảnh cũ
    và không để file dở dang.

**Thay, xóa, khôi phục mặc định**

-   **AC-21.13.** Given hồ sơ đang có ảnh, When người dùng chọn ảnh khác và
    lưu, Then ảnh cũ được thay bằng ảnh mới.
-   **AC-21.14.** Given hồ sơ đang có ảnh, When người dùng chọn "Xóa ảnh",
    Then ứng dụng hỏi xác nhận trước khi xóa.
-   **AC-21.15.** Given hộp xác nhận xóa ảnh đang hiện, When người dùng đồng
    ý, Then file ảnh bị xóa và hồ sơ quay về ảnh mặc định.
-   **AC-21.16.** Given hộp xác nhận xóa ảnh đang hiện, When người dùng không
    đồng ý, Then ảnh được giữ nguyên.

**Lưu cục bộ, không mạng**

-   **AC-21.17.** Given thiết bị không có Internet, When người dùng đặt, thay
    hoặc xóa ảnh, Then các thao tác vẫn hoàn tất.
-   **AC-21.18.** Given người dùng đặt ảnh đại diện, When theo dõi lưu
    lượng mạng của ứng dụng, Then ứng dụng không gửi ảnh đi đâu.

**Độc lập theo hồ sơ, xóa dữ liệu**

-   **AC-21.19.** Given hai hồ sơ A và B, When đặt ảnh cho A, Then B giữ ảnh
    của mình (hoặc ảnh mặc định).
-   **AC-21.20.** Given hồ sơ có ảnh, When người dùng xóa hồ sơ, Then file ảnh
    của hồ sơ đó bị xóa khỏi thư mục dữ liệu của ứng dụng.
-   **AC-21.21.** Given nhiều hồ sơ có ảnh, When người dùng chọn "xóa toàn bộ
    dữ liệu", Then mọi file ảnh đại diện bị xóa.

**Sao lưu và khôi phục**

-   **AC-21.22.** Given màn hình sao lưu, When mở lần đầu, Then công tắc "Kèm
    ảnh đại diện" đang bật.
-   **AC-21.23.** Given công tắc "Kèm ảnh đại diện" bật, When tạo file sao
    lưu, Then file chứa ảnh của các hồ sơ có ảnh.
-   **AC-21.24.** Given công tắc "Kèm ảnh đại diện" tắt, When tạo file sao
    lưu, Then file không chứa ảnh.
-   **AC-21.25.** Given file sao lưu có ảnh, When người dùng khôi phục, Then
    mỗi ảnh hiện ở đúng hồ sơ của nó.
-   **AC-21.26.** Given file sao lưu có một ảnh bị hỏng, When người dùng khôi
    phục, Then ứng dụng khôi phục dữ liệu còn lại, hồ sơ đó dùng ảnh mặc định
    và người dùng được báo.

**Chia sẻ và xuất loại trừ ảnh**

-   **AC-21.27.** Given hồ sơ có ảnh, When tạo mã chia sẻ `IHUOU1`, Then mã
    không chứa dữ liệu ảnh.
-   **AC-21.28.** Given hồ sơ có ảnh, When xuất file chia sẻ, Then file không
    chứa dữ liệu ảnh.
-   **AC-21.29.** Given hồ sơ có ảnh, When xuất PDF hoặc ảnh thời khóa biểu,
    Then nội dung xuất không có ảnh đại diện.
-   **AC-21.31.** Given hồ sơ có ảnh, When mở màn Xuất và in, Then màn không
    có công tắc nào về ảnh đại diện và tờ xuất không chứa ảnh đại diện. Test
    khóa luật: `test/export_no_avatar_test.dart`.
-   **AC-21.30.** Given Smart Share được triển khai ở bản sau, When tạo
    payload cho hồ sơ có ảnh, Then payload không chứa ảnh đại diện.

**Truy cập được**

-   **AC-21.31.** Given VoiceOver bật, When người dùng duyệt các phần tử của
    chức năng ảnh đại diện, Then mỗi phần tử được đọc bằng một nhãn rõ nghĩa,
    ảnh đại diện nêu tên hồ sơ.
-   **AC-21.32.** Given VoiceOver bật, When người dùng ở màn hình cắt ảnh,
    Then người dùng cắt và lưu được mà không cần cử chỉ kéo hay chụm.
-   **AC-21.33.** Given mọi phần tử tương tác của chức năng này, When đo vùng
    chạm, Then mỗi vùng tối thiểu 44×44 pt.
-   **AC-21.34.** Given cỡ chữ hệ thống lớn nhất của Dynamic Type, When mở các
    màn hình của chức năng này, Then chữ không bị cắt và không chồng lên
    nhau.

**Quyền riêng tư**

-   **AC-21.35.** Given chính sách quyền riêng tư của ứng dụng, When đọc mục
    dữ liệu thu thập, Then có nêu ảnh đại diện chỉ lưu trên thiết bị và không
    nằm trong nội dung chia sẻ.

#### 21.9. Điểm cần chú ý về quyền riêng tư

-   Ảnh đại diện có thể là khuôn mặt thật của học sinh, nên được coi là dữ
    liệu cá nhân của học sinh.
-   Ảnh chỉ nằm trong thư mục dữ liệu riêng của ứng dụng. Ứng dụng không tải
    ảnh lên và không có máy chủ nhận ảnh.
-   Dùng bộ chọn ảnh của hệ điều hành để ứng dụng chỉ nhận đúng một ảnh
    người dùng chọn. Ứng dụng không có quyền xem các ảnh còn lại.
-   Mã chia sẻ, file chia sẻ và Smart Share luôn loại trừ ảnh đại diện, nên
    người nhận không thấy ảnh. PDF và ảnh xuất cũng luôn loại trừ ảnh.
-   File sao lưu kèm ảnh chứa ảnh cá nhân. Công tắc "Kèm ảnh đại diện" cho
    phép bỏ ảnh khỏi file; người dùng tự giữ file sao lưu ở nơi an toàn.
-   Xóa ảnh, xóa hồ sơ, xóa toàn bộ dữ liệu hoặc gỡ ứng dụng đều xóa ảnh khỏi
    thiết bị. Ảnh nằm trong file sao lưu đã xuất ra ngoài ứng dụng thì người
    dùng tự xóa file đó.
-   Không thêm gói chọn ảnh hay chọn file nào kéo theo mã Camera hoặc Ảnh vào
    ứng dụng. Gói như vậy từng làm Apple từ chối bản dựng với cảnh báo
    ITMS-90683.

### BR-22. Đợt thời khóa biểu "áp dụng từ ngày" (Timetable Editions)

Mã yêu cầu: **BR-22**. Thêm vào BRD ở phiên bản 1.3 (02/12/2026).

Căn cứ: thời khóa biểu thật của học sinh ghi "Áp dụng từ ngày 09/11/2026".
Khảo sát nhỏ (`docs/TKB_THUC_TE_DANH_GIA.md`, mục 3 và 4) cho thấy trường
thường ghi mốc "áp dụng từ ngày" và đổi thời khóa biểu nhiều lần trong năm.
Trong các mốc thu thập được, 11 trên 13 rơi vào thứ Hai (số này do người tra
cứu tự tính, chưa đối chiếu bản gốc). Đây là mẫu nhỏ, không phải quy định.

#### 22.1. Mục tiêu

-   Cho một hồ sơ có nhiều bản thời khóa biểu nối tiếp nhau theo ngày bắt
    đầu áp dụng, để tuần đã qua vẫn hiện đúng lịch cũ và tuần sắp tới hiện
    đúng lịch mới.
-   Người dùng nhập thời khóa biểu mới của trường mà không phải xóa bản cũ.
-   Nhắc nhở, xuất PDF/ảnh và chia sẻ luôn dùng đúng bản có hiệu lực của
    ngày liên quan.

#### 22.2. Tác nhân

-   Học sinh hoặc phụ huynh: thêm, đổi ngày, xóa đợt và sửa tiết trong từng
    đợt.
-   Ứng dụng iHuou: chọn đợt có hiệu lực cho từng ngày khi hiển thị, nhắc
    nhở, xuất và chia sẻ.

#### 22.3. Tiền điều kiện

-   Đã có ít nhất một hồ sơ học sinh. Hồ sơ nào cũng có sẵn đợt đầu tiên
    (có thể chưa có tiết nào).

#### 22.4. Khái niệm

-   **Đợt:** một bản thời khóa biểu, có một ngày bắt đầu áp dụng.
-   **Đợt đầu tiên:** không có ngày bắt đầu, hiển thị là "Áp dụng từ đầu".
    Dữ liệu cũ (tạo trước bản 1.3) thuộc đợt này.
-   **Mỗi tiết học thuộc đúng một đợt.** Ngoại lệ (nghỉ, đổi tiết, học
    bù) không thuộc đợt nào.
-   **Đợt có hiệu lực của một ngày:** đợt có ngày bắt đầu lớn nhất mà không
    sau ngày đó. Ngày nằm trước mọi đợt có ngày thì dùng đợt đầu tiên.
-   **Trạng thái đợt** (so với hôm nay): "Đang dùng" (đợt có hiệu lực hôm
    nay), "Sắp áp dụng" (ngày bắt đầu sau hôm nay), "Đã qua" (còn lại).

#### 22.5. Luồng chính: thêm đợt mới

1.  Người dùng vào Khác \> Học tập \> "Đợt thời khóa biểu". Màn hình liệt
    kê các đợt, đợt mới nhất ở trên. Mỗi dòng ghi "Áp dụng từ 09/11/2026" hoặc "Áp dụng
    từ đầu", số tiết của đợt và nhãn trạng thái.
2.  Người dùng chạm "Thêm đợt mới".
3.  Biểu mẫu hiện ô "Ngày bắt đầu" (gợi ý sẵn là thứ Hai kế tiếp) và hai
    lựa chọn: "Chép từ thời khóa biểu đang dùng" (mặc định) hoặc "Bắt đầu
    với bảng trống".
4.  Người dùng chạm Lưu. Ứng dụng tạo đợt mới. Nếu chọn chép, mọi tiết của
    đợt đang có hiệu lực vào **ngày bắt đầu của đợt mới** được sao chép sang
    đợt mới (mỗi tiết một mã mới). Nhãn trên màn hình vẫn là "Chép từ thời
    khóa biểu đang dùng". Đợt cũ không bị sửa.
5.  Người dùng sang màn Lịch học, đổi đến tuần của đợt mới và sửa tiết.

#### 22.6. Luồng phụ

-   **Đổi ngày áp dụng:** chạm một đợt \> "Đổi ngày áp dụng". Chỉ các đợt
    có ngày bắt đầu mới đổi được. Đợt đầu tiên ("Áp dụng từ đầu") không đổi
    ngày được. Ngày mới không được trùng ngày của đợt khác.
-   **Xóa đợt:** chạm một đợt \> "Xóa đợt này". Chỉ các đợt có ngày bắt đầu
    mới xóa được. Đợt đầu tiên không xóa được, nên các ngày trước mọi đợt
    luôn có đợt để dùng. Ứng dụng hỏi xác nhận và nói rõ số tiết sẽ mất. Các
    ngày của đợt bị xóa dùng đợt đứng trước.
-   **Trùng ngày:** nếu ngày bắt đầu trùng đợt khác, ứng dụng báo lỗi chữ
    đỏ ngay dưới ô ngày và không lưu.
-   **Sửa tiết ở màn Lịch học:** thao tác thêm, sửa, xóa tiết áp dụng cho
    đợt đang có hiệu lực ở tuần đang xem. Muốn sửa đợt khác thì đổi sang
    tuần của đợt đó. Khi hồ sơ có từ hai đợt, đầu tuần có dòng phụ "Áp dụng
    từ ...".
-   **Tuần giao nhau giữa hai đợt:** mỗi ngày trong tuần dùng đúng đợt của
    nó. Ví dụ đợt mới bắt đầu thứ Tư thì thứ Hai, thứ Ba theo đợt cũ, từ thứ
    Tư theo đợt mới.
-   **Đợt chưa có tiết:** vẫn tồn tại như một đợt. Ngày thuộc đợt đó hiện
    lịch trống, không lấy tiết của đợt khác.
-   **Dữ liệu cũ:** hồ sơ tạo trước bản 1.3 mở bình thường, mọi tiết thuộc
    đợt đầu tiên.
-   **Sao lưu và khôi phục:** mang mọi đợt, kể cả đợt chưa có tiết.
-   **Chia sẻ:** chỉ mang đợt đang có hiệu lực hôm nay (xem 22.7).
-   **Nhận mã chia sẻ:** các tiết trong mã được ghép vào đợt đang có hiệu
    lực hôm nay của hồ sơ nhận. "Thay thế" chỉ thay các tiết của đợt đó, các
    đợt khác giữ nguyên. "Gộp" chỉ thêm vào chỗ trống của đợt đó. Mã không
    tạo đợt mới và không mang ngày áp dụng.

#### 22.7. Quy tắc nghiệp vụ

1.  Một hồ sơ có một hoặc nhiều đợt. Đợt đầu tiên không có ngày bắt đầu.
    Các đợt sau có ngày bắt đầu.
2.  Mỗi tiết học thuộc đúng một đợt.
3.  Một ngày dùng đợt có ngày bắt đầu lớn nhất mà không sau ngày đó. Ngày
    trước mọi đợt có ngày thì dùng đợt đầu tiên.
4.  Không cho hai đợt cùng ngày bắt đầu.
5.  Tuần chứa ngày đổi đợt: mỗi ngày dùng đúng đợt của nó.
6.  Xóa một đợt xóa luôn các tiết của đợt đó. Các ngày của đợt bị xóa dùng
    đợt đứng trước. Ứng dụng phải hỏi xác nhận và nói rõ số tiết sẽ mất.
    Đợt đầu tiên không xóa được và không đổi ngày được; chỉ các đợt có ngày
    bắt đầu mới đổi ngày hoặc xóa được.
7.  Ngoại lệ lịch học (nghỉ, đổi tiết, học bù) độc lập với đợt, vẫn phủ
    lên kết quả của đợt có hiệu lực. Thứ tự ưu tiên giữa các ngoại lệ không
    đổi: nghỉ cả ngày, nghỉ buổi, nghỉ tiết, đổi tiết, học bù.
8.  Nhắc nhở, widget (khi có), xuất PDF/ảnh và mã chia sẻ dùng đợt có
    hiệu lực của ngày liên quan.
9.  Mã chia sẻ chỉ mang đợt có hiệu lực **hôm nay**. File sao lưu mang mọi
    đợt. Khi nhận mã, các tiết được ghép vào đợt có hiệu lực hôm nay của hồ
    sơ nhận; "Thay thế" và "Gộp" chỉ tác động lên đợt đó.
10. Dữ liệu: mỗi tiết có thể mang ngày bắt đầu của đợt (khóa `from`, ngày
    ISO); thiếu khóa nghĩa là đợt đầu tiên. Hồ sơ có thể mang danh sách ngày
    của các đợt (khóa `editions`), kể cả đợt chưa có tiết. Tập đợt của hồ sơ
    là hợp của danh sách này và mọi ngày `from` của tiết.
11. Dữ liệu sai không được biến thành dữ liệu khác: tiết có khóa `from`
    nhưng không đọc được thì bị bỏ, không đoán thành đợt đầu tiên.
12. Dữ liệu tạo trước bản 1.3 (không có `from`) vẫn mở được và thuộc đợt
    đầu tiên. Không đổi tên enum nào đã phát hành.

#### 22.8. Yêu cầu phi chức năng

-   **Không cần mạng:** mọi thao tác về đợt chạy khi không có Internet.
-   **Toàn vẹn dữ liệu:** thêm, đổi ngày, xóa đợt không làm thay đổi
    ngoại lệ và không làm mất tiết của đợt khác.
-   **Hiệu năng:** chọn đợt có hiệu lực cho một ngày không làm chậm
    màn hình Lịch học với dữ liệu thông thường. Ngưỡng chính thức do SRS
    chốt.
-   **Nhắc nhở:** tổng số lời nhắc vẫn bị giới hạn như hiện nay (xem
    `CLAUDE.md`, mục Nhắc nhở và widget); đợt không làm tăng giới hạn đó.
-   **VoiceOver, vùng chạm, Dynamic Type:** các dòng đợt, nhãn trạng thái,
    nút "Thêm đợt mới" và các hộp thoại có nhãn truy cập, vùng chạm tối thiểu
    44×44 pt, chữ không bị cắt khi cỡ chữ lớn. Trạng thái đợt không chỉ
    phân biệt bằng màu.
-   **Ngôn ngữ:** mọi chữ giao diện có đủ tiếng Việt và tiếng Anh. Ngày
    hiển thị theo định dạng của ngôn ngữ đang chọn.

#### 22.9. Tiêu chí chấp nhận (Given/When/Then)

**Chọn đợt có hiệu lực**

-   **AC-22.01.** Given hồ sơ có đợt đầu và đợt bắt đầu 09/11/2026, When xem
    ngày 10/11/2026, Then ứng dụng hiện tiết của đợt 09/11/2026.
-   **AC-22.02.** Given cùng hồ sơ, When xem ngày 06/11/2026, Then ứng dụng
    hiện tiết của đợt đầu.
-   **AC-22.03.** Given hồ sơ có đợt bắt đầu 09/11/2026 và 04/01/2027, When
    xem ngày 03/01/2027, Then dùng đợt 09/11/2026; When xem ngày 04/01/2027,
    Then dùng đợt 04/01/2027.
-   **AC-22.04.** Given đợt mới bắt đầu thứ Tư, When xem tuần chứa ngày đó,
    Then thứ Hai và thứ Ba theo đợt cũ, từ thứ Tư theo đợt mới.
-   **AC-22.05.** Given ngày nằm trước mọi đợt có ngày bắt đầu, When xem
    ngày đó, Then dùng đợt đầu tiên.

**Dữ liệu cũ**

-   **AC-22.06.** Given dữ liệu tạo trước bản 1.3 (tiết không có `from`),
    When mở ứng dụng, Then mở được bình thường và mọi tiết thuộc đợt đầu
    tiên, hiển thị "Áp dụng từ đầu".
-   **AC-22.07.** Given một tiết có `from` không đọc được, When ứng dụng đọc
    dữ liệu, Then bỏ tiết đó, giữ các tiết còn lại và không đoán thành đợt
    đầu tiên.
-   **AC-22.08.** Given hồ sơ có đợt chưa có tiết nào (chỉ có trong
    `editions`), When lưu rồi mở lại, Then đợt đó vẫn còn.

**Màn hình Đợt thời khóa biểu**

-   **AC-22.09.** Given hồ sơ có ba đợt, When mở Khác \> Học tập \> "Đợt
    thời khóa biểu", Then danh sách xếp đợt mới nhất ở trên, mỗi dòng có ngày áp dụng (hoặc
    "Áp dụng từ đầu"), số tiết và nhãn trạng thái.
-   **AC-22.10.** Given hôm nay là 02/12/2026 và có các đợt 09/11/2026,
    04/01/2027, When xem danh sách, Then đợt 09/11/2026 có nhãn "Đang dùng",
    đợt 04/01/2027 có nhãn "Sắp áp dụng", đợt đầu có nhãn "Đã qua".
-   **AC-22.11.** Given màn hình "Thêm đợt mới", When mở, Then ngày gợi ý là
    thứ Hai kế tiếp và lựa chọn mặc định là "Chép từ thời khóa biểu đang
    dùng".
-   **AC-22.12.** Given chọn "Chép từ thời khóa biểu đang dùng", When lưu,
    Then đợt mới có cùng các tiết với đợt đang có hiệu lực vào ngày bắt đầu
    của đợt mới, và sửa đợt mới không làm đổi đợt cũ.
-   **AC-22.13.** Given chọn "Bắt đầu với bảng trống", When lưu, Then đợt mới
    không có tiết nào.
-   **AC-22.14.** Given ngày nhập trùng ngày bắt đầu của đợt khác, When chạm
    Lưu, Then ứng dụng báo lỗi chữ đỏ ngay dưới ô ngày và không lưu.
-   **AC-22.15.** Given chạm đợt đầu tiên ("Áp dụng từ đầu"), When xem các
    lựa chọn, Then không có "Đổi ngày áp dụng" và không có "Xóa đợt này". Với
    đợt có ngày bắt đầu thì có cả hai.
-   **AC-22.16.** Given chạm "Xóa đợt này" ở một đợt có ngày, When hộp xác nhận hiện, Then hộp
    nói rõ số tiết sẽ mất; When người dùng đồng ý, Then đợt và các tiết của
    đợt bị xóa, và các ngày của đợt đó dùng đợt đứng trước; When người dùng
    không đồng ý, Then không có gì thay đổi.

**Sửa tiết trong màn Lịch học**

-   **AC-22.17.** Given hồ sơ có từ hai đợt, When mở màn Lịch học, Then đầu
    tuần có dòng phụ "Áp dụng từ ..." của đợt đang có hiệu lực ở tuần đang
    xem. Hồ sơ chỉ có một đợt thì không hiện dòng này.
-   **AC-22.18.** Given đang xem tuần của đợt A, When người dùng thêm, sửa
    hoặc xóa một tiết, Then thay đổi chỉ áp dụng cho đợt A; các đợt khác giữ
    nguyên.
-   **AC-22.19.** Given người dùng muốn sửa đợt B, When đổi sang tuần thuộc
    đợt B, Then thao tác sửa áp dụng cho đợt B.

**Ngoại lệ độc lập với đợt**

-   **AC-22.20.** Given một ngoại lệ nghỉ tiết vào ngày thuộc đợt B, When xem
    ngày đó, Then tiết của đợt B bị nghỉ đúng như cũ và danh sách tiết của
    đợt B không bị sửa.
-   **AC-22.21.** Given hai ngoại lệ cùng ngày, When xem ngày đó, Then thứ tự
    ưu tiên không đổi: nghỉ cả ngày, nghỉ buổi, nghỉ tiết, đổi tiết, học bù.
-   **AC-22.22.** Given người dùng bỏ một ngoại lệ, When xem ngày đó, Then lịch
    trở về đúng tiết của đợt có hiệu lực.

**Nhắc nhở**

-   **AC-22.23.** Given nhắc tiết học bật và hồ sơ có đợt đổi vào thứ Tư,
    When ứng dụng xếp lời nhắc, Then lời nhắc của thứ Ba lấy tiết của đợt cũ,
    lời nhắc của thứ Tư lấy tiết của đợt mới.
-   **AC-22.24.** Given nhắc "lịch học ngày mai" bật, When ngày mai thuộc đợt
    khác hôm nay, Then nội dung nhắc dựa trên đợt của ngày mai.
-   **AC-22.25.** Given người dùng xóa hoặc đổi ngày một đợt, When lưu, Then
    các lời nhắc được xếp lại theo dữ liệu mới.

**Chia sẻ, xuất, sao lưu**

-   **AC-22.26.** Given hồ sơ có nhiều đợt, When tạo mã chia sẻ `IHUOU1`, Then
    mã chỉ mang các tiết của đợt có hiệu lực hôm nay và không có ngày áp
    dụng của đợt khác.
-   **AC-22.27.** Given người nhận mở mã đó, When nhập, Then ứng dụng cho xem
    trước và xác nhận trước khi ghi (theo BR-11), và các tiết nhập vào được
    ghép vào đợt đang có hiệu lực hôm nay của hồ sơ nhận.
-   **AC-22.27a.** Given hồ sơ nhận có nhiều đợt và người nhận chọn "Thay
    thế", When nhập xong, Then chỉ các tiết của đợt đang có hiệu lực hôm nay
    bị thay bằng tiết trong mã; các đợt khác giữ nguyên.
-   **AC-22.27b.** Given người nhận chọn "Gộp", When nhập xong, Then các tiết
    trong mã chỉ được thêm vào chỗ trống của đợt đang có hiệu lực hôm nay;
    tiết đã có giữ nguyên và các đợt khác không đổi.
-   **AC-22.28.** Given xuất PDF hoặc ảnh cho một tuần, When tuần đó thuộc đợt
    nào, Then nội dung xuất dùng đúng đợt của từng ngày trong tuần.
-   **AC-22.29.** Given hồ sơ có nhiều đợt, When tạo file sao lưu rồi khôi phục
    sang máy khác, Then mọi đợt, kể cả đợt chưa có tiết, đều có mặt đúng
    ngày áp dụng.

#### 22.10. Điểm cần chú ý về quyền riêng tư

-   Đợt thời khóa biểu không chứa dữ liệu cá nhân mới. Ngày áp dụng và các
    tiết đều là dữ liệu lịch học của hồ sơ.
-   Mã chia sẻ chỉ mang đợt đang có hiệu lực hôm nay, nên người nhận không
    nhận được lịch sử các bản cũ hay bản sắp áp dụng của người gửi.
-   File sao lưu mang mọi đợt, vì sao lưu là bản sao đầy đủ của hồ sơ.

### BR-23. Giáo viên theo tiết và theo môn (Teachers per Lesson and per Subject)

Mã yêu cầu: **BR-23**. Thêm vào BRD ở phiên bản 1.3 (02/12/2026).

Căn cứ: thời khóa biểu thật của học sinh ghi "Môn - Giáo viên" (ví dụ
"Toán - P.Anh"). Trong cùng một lớp, Toán do hai giáo viên dạy (P.Anh và
Điền), Sinh do hai giáo viên dạy (T.Hương và N.Hiếu). Một giáo viên dạy
nhiều môn hoặc hoạt động (N.Dung dạy Anh, Chào cờ và Sinh hoạt lớp). Hai
thời khóa biểu lớp 10 công khai trong khảo sát nhỏ chỉ ghi môn, không ghi
giáo viên, nên đây là mẫu từ ảnh của chủ sản phẩm, chưa kiểm chứng rộng.

#### 23.1. Mục tiêu

-   Ghi được giáo viên của từng tiết đúng như bảng của trường, kể cả khi một
    môn có nhiều giáo viên.
-   Điền nhanh tên giáo viên, vì cả bảng thường lặp lại vài tên.
-   Cho người gửi chọn có kèm tên giáo viên khi chia sẻ hay không. Mặc
    định không kèm.

#### 23.2. Tác nhân

-   Học sinh hoặc phụ huynh: nhập, sửa tên giáo viên; bật hoặc tắt "Kèm tên
    giáo viên" khi chia sẻ.
-   Người nhận mã chia sẻ: xem trước và quyết định nhập.
-   Ứng dụng iHuou: gợi ý tên, hiển thị, mã hóa và đọc bảng giáo viên trong
    mã chia sẻ.

#### 23.3. Tiền điều kiện

-   Đã có hồ sơ và ít nhất một môn học.

#### 23.4. Luồng chính: ghi giáo viên cho một tiết

1.  Người dùng mở biểu mẫu thêm hoặc sửa tiết ở màn Lịch học.
2.  Ô "Giáo viên" có chữ ví dụ "P.Anh".
3.  Ngay dưới ô là dải gợi ý bấm để điền nhanh. Dải gồm các giáo viên đã
    dùng cho môn đang chọn (lấy từ các tiết khác của hồ sơ) và giáo viên
    mặc định của môn nếu có.
4.  Người dùng chạm một gợi ý hoặc tự gõ tên, rồi Lưu.
5.  Tên giáo viên hiện ở thẻ ngày và, dưới tên môn, ở ô lưới tuần.

#### 23.5. Luồng phụ

-   **Tiết không ghi giáo viên:** dùng giáo viên mặc định của môn (nếu có).
    Hành vi này đã có và được giữ.
-   **Đổi môn trong biểu mẫu:** dải gợi ý đổi theo môn mới.
-   **Chia sẻ có kèm giáo viên:** ở màn Chia sẻ, người dùng bật công tắc
    "Kèm tên giáo viên". Mã chia sẻ khi đó có thêm một bảng giáo viên và mỗi
    tiết có thêm một trường chỉ tới bảng này (xem 23.6).
-   **Chia sẻ không kèm giáo viên (mặc định):** mã giống hệt như trước bản
    1.3, không có giáo viên.
-   **Nhận mã có giáo viên:** màn xem trước nói rõ "có kèm tên giáo viên".
    Người dùng xác nhận mới nhập.
-   **Ứng dụng bản cũ nhận mã có giáo viên:** vẫn đọc được mã và bỏ qua tên
    giáo viên.
-   **Sao lưu:** mang tên giáo viên của từng tiết và của môn.

#### 23.6. Quy tắc nghiệp vụ

1.  Giáo viên gắn theo **tiết** (mỗi tiết có thể có giáo viên riêng). Giáo
    viên của **môn** chỉ là mặc định, dùng khi tiết không ghi riêng.
2.  Một môn có thể có nhiều giáo viên trong cùng một lớp. Một giáo viên có
    thể xuất hiện ở nhiều môn hoặc hoạt động. Ứng dụng không giả định quan
    hệ một môn một giáo viên.
3.  Tên giáo viên là nội dung người dùng nhập, giữ nguyên chữ viết tắt như
    trên bảng của trường ("P.Anh", "T.Hương", "Điền"), không tự dịch, không
    tự sửa.
4.  Gợi ý trong biểu mẫu chỉ lấy từ dữ liệu của chính hồ sơ: giáo viên đã
    dùng cho môn đang chọn và giáo viên mặc định của môn. Ứng dụng không có
    danh sách giáo viên dựng sẵn.
5.  Hiển thị tên giáo viên ở thẻ ngày (đã có) và ở ô lưới tuần (mới: một dòng
    dưới tên môn, nếu có).
6.  Công tắc "Kèm tên giáo viên" ở màn Chia sẻ **mặc định tắt**. Tắt thì mã
    chia sẻ hoàn toàn như trước bản 1.3.
7.  Bật công tắc thì mã chia sẻ có thêm một bảng giáo viên, và mỗi tiết có
    thêm một trường chỉ tới bảng đó. Mã vẫn là bản 1 (`IHUOU1`). Ứng dụng
    bản cũ nhận mã này vẫn đọc được và bỏ qua tên giáo viên. Cách mã hóa
    chi tiết do SRS và tài liệu kỹ thuật chốt.
8.  Tên giáo viên là ngoại lệ **duy nhất** của nguyên tắc "chia sẻ không
    mang dữ liệu cá nhân", và chỉ khi người gửi tự bật. Dù bật công tắc,
    chia sẻ vẫn không mang tên học sinh, lớp, trường, ghi chú, phòng học,
    bài tập, kiểm tra, lịch riêng và ảnh đại diện.
9.  Màn xem trước khi nhận mã có giáo viên phải nói rõ "có kèm tên giáo
    viên", để người nhận biết trước khi nhập.
10. Nếu chỉ số giáo viên của một tiết hỏng (trỏ tới mục không có trong
    bảng, hoặc bảng giáo viên bị hỏng), ứng dụng **giữ tiết đó** và chỉ bỏ
    tên giáo viên của tiết. Không bỏ cả tiết, không đoán tên.
11. Sao lưu mang tên giáo viên của từng tiết và của môn, như mọi dữ liệu
    khác của hồ sơ.

#### 23.7. Yêu cầu phi chức năng

-   **Không cần mạng:** gợi ý, mã hóa và đọc bảng giáo viên chạy ngoài
    mạng.
-   **Tương thích:** mã chia sẻ không kèm giáo viên có nội dung như mã trước
    bản 1.3 (không thêm trường nào). Mã có giáo viên vẫn là bản 1.
    Đã khóa bằng test `test/share_teachers_test.dart`: năm cột đầu của mỗi
    tiết và hai phần môn, khung giờ giữ nguyên; bật kèm giáo viên mà không
    tiết nào có giáo viên thì mã giống hệt mã tắt.
-   **Kích thước mã:** bảng giáo viên chỉ chứa mỗi tên một lần. Nếu mã vượt
    giới hạn an toàn thì áp dụng quy tắc có sẵn ở BR-10, BR-11: hướng người
    dùng sang file, không cắt cụt.
-   **VoiceOver, vùng chạm, Dynamic Type:** các gợi ý có vùng chạm tối
    thiểu 44×44 pt và nhãn truy cập đọc ra tên giáo viên; công tắc "Kèm tên
    giáo viên" có nhãn và mô tả; dòng giáo viên ở ô lưới tuần co giãn theo
    cỡ chữ, không cắt chữ.
-   **Ngôn ngữ:** mọi nhãn giao diện mới có đủ tiếng Việt và tiếng Anh. Tên
    giáo viên không dịch.

#### 23.8. Tiêu chí chấp nhận (Given/When/Then)

**Nhập và gợi ý**

-   **AC-23.01.** Given biểu mẫu thêm tiết, When mở ô "Giáo viên", Then ô có
    chữ ví dụ "P.Anh".
-   **AC-23.02.** Given môn Toán đã có tiết với "P.Anh" và "Điền", When người
    dùng chọn môn Toán trong biểu mẫu tiết mới, Then dải gợi ý có "P.Anh" và
    "Điền".
-   **AC-23.03.** Given môn Toán có giáo viên mặc định của môn, When mở dải
    gợi ý của môn Toán, Then giáo viên mặc định có trong dải.
-   **AC-23.04.** Given dải gợi ý, When người dùng chạm "Điền", Then ô giáo
    viên được điền "Điền".
-   **AC-23.05.** Given người dùng đổi từ môn Toán sang môn Sinh, When xem dải
    gợi ý, Then dải đổi theo môn Sinh.
-   **AC-23.06.** Given môn chưa có tiết nào và không có giáo viên mặc định,
    When mở dải gợi ý, Then dải không hiện hoặc trống, không có tên bịa.

**Một môn nhiều giáo viên, một giáo viên nhiều môn**

-   **AC-23.07.** Given hồ sơ mẫu, When xem thứ Hai và thứ Tư, Then tiết Toán
    ở thứ Hai ghi "P.Anh" và tiết Toán ở thứ Tư ghi "Điền".
-   **AC-23.08.** Given hồ sơ mẫu, When xem thứ Hai, thứ Năm và thứ Sáu, Then
    "N.Dung" xuất hiện ở Chào cờ, Anh và Sinh hoạt lớp.
-   **AC-23.09.** Given tiết không ghi giáo viên và môn có giáo viên mặc
    định, When xem thẻ ngày, Then hiện giáo viên của môn.
-   **AC-23.10.** Given tiết ghi giáo viên riêng và môn cũng có giáo viên
    mặc định, When xem thẻ ngày, Then hiện giáo viên của tiết, không phải của
    môn.

**Hiển thị**

-   **AC-23.11.** Given tiết có giáo viên, When xem lưới tuần, Then ô của tiết
    có thêm một dòng giáo viên dưới tên môn.
-   **AC-23.12.** Given tiết không có giáo viên nào (cả tiết và môn), When xem
    lưới tuần, Then ô không có dòng giáo viên thừa.
-   **AC-23.13.** Given cỡ chữ hệ thống lớn nhất, When xem lưới tuần, Then
    chữ giáo viên không bị cắt và không đè lên tên môn.

**Chia sẻ**

-   **AC-23.14.** Given màn Chia sẻ, When mở lần đầu, Then công tắc "Kèm tên
    giáo viên" đang tắt.
-   **AC-23.15.** Given công tắc tắt, When tạo mã chia sẻ, Then mã không chứa
    tên giáo viên nào, và giống mã tạo trước bản 1.3 từ cùng dữ liệu.
-   **AC-23.16.** Given công tắc bật, When tạo mã chia sẻ, Then mã vẫn bắt đầu
    bằng `IHUOU1:` và chứa bảng giáo viên cùng một trường chỉ tới bảng cho mỗi
    tiết có giáo viên.
-   **AC-23.17.** Given công tắc bật, When đọc ngược mã đã tạo, Then trong mã
    không có tên học sinh, lớp, trường, ghi chú, phòng học, bài tập, kiểm
    tra, lịch riêng hay ảnh đại diện. Chỉ có tên giáo viên là thêm so với
    mã tắt.
-   **AC-23.18.** Given mã có giáo viên, When người nhận mở màn xem trước, Then
    màn hình nói rõ "có kèm tên giáo viên".
-   **AC-23.19.** Given người nhận xác nhận nhập mã có giáo viên, When nhập
    xong, Then mỗi tiết có đúng giáo viên của tiết đó như người gửi.
-   **AC-23.20.** Given ứng dụng bản trước 1.3, When nhận mã có giáo viên,
    Then đọc được các môn, khung giờ và tiết, và bỏ qua tên giáo viên.
-   **AC-23.21.** Given mã có giáo viên mà một tiết trỏ tới mục không có trong
    bảng, When đọc mã, Then tiết đó vẫn nhập được không có giáo viên và các
    tiết khác không bị ảnh hưởng.

**Sao lưu**

-   **AC-23.22.** Given hồ sơ có giáo viên theo tiết, When sao lưu rồi khôi
    phục, Then mỗi tiết còn đúng giáo viên của nó.

#### 23.9. Điểm cần chú ý về quyền riêng tư

-   Tên giáo viên là thông tin của người khác, không phải của học sinh. Vì
    vậy mặc định không gửi.
-   Lý do vẫn có công tắc: cả lớp thường chung thầy cô, nên gửi kèm tên rất
    tiện cho người nhận cùng lớp. Người gửi tự quyết, mỗi lần chia sẻ.
-   Tên giáo viên là ngoại lệ duy nhất của quy tắc "chia sẻ không mang dữ
    liệu cá nhân". Không thêm ngoại lệ nào khác nếu chưa có quyết định mới.
-   Tên giáo viên viết tắt vẫn có thể nhận ra một người cụ thể. Màn Chia sẻ
    phải nói rõ rằng bật công tắc là gửi tên giáo viên cho người nhận và
    cho bất kỳ ai người nhận chuyển tiếp.
-   Chính sách quyền riêng tư của ứng dụng phải ghi: tên giáo viên chỉ lưu
    trên máy, và chỉ đi theo mã chia sẻ khi người dùng bật.

### BR-24. Kiểu ra chơi và khung tiết (Break Patterns)

Mã yêu cầu: **BR-24**. Thêm vào BRD ở phiên bản 1.3 (02/12/2026).

> **Tên trên giao diện (04/12/2026, F25-12):** năm mẫu của BR-24 tên là **"Kiểu
> ra chơi"** (tiếng Anh "Break patterns"), vì chúng chỉ đổi chỗ và độ dài ra
> chơi, giữ giờ vào học và số tiết. Trước đây gọi là "Mẫu giờ học". Màn chung
> vẫn là "Khung giờ các tiết"; BR-25 là "Khung giờ theo trường".
>
> **"Kiểu ra chơi" bị ẩn khi hồ sơ đang dùng Khung giờ theo trường (BR-25).**
> Lý do: giờ thật khi đó do khung giờ BR-25 quyết định (theo mùa, theo thứ);
> áp "Kiểu ra chơi" lên khung giờ cũ không có tác dụng và làm người dùng tưởng
> giờ đã đổi. Màn "Khung giờ các tiết" hiện một dòng giải thích và chỉ cho xem
> giờ. Hồ sơ chưa có khung giờ BR-25 (ví dụ hồ sơ tiểu học mới) vẫn thấy và
> dùng "Kiểu ra chơi" như trước. Chủ sản phẩm quyết định giữ cả hai tính năng,
> không gộp (04/12/2026).

Căn cứ: khảo sát nhỏ về giờ học (`docs/TKB_THUC_TE_DANH_GIA.md`, mục 3) cho
thấy không trường nào giống trường nào. Hai tiết liền nhau (nghỉ 5 phút) rồi
ra chơi lớn 15 đến 30 phút sau tiết 2 là mẫu gặp nhiều nhất (15 trên 17 mẫu
công lập thu thập được), nhưng độ dài và vị trí ra chơi, nhất là buổi chiều,
khác nhau theo trường và địa phương. Không tìm thấy quy định số phút nghỉ
giữa tiết hay ra chơi. **Các con số mẫu dưới đây lấy từ khảo sát nhỏ, nghiêng
về TP.HCM, không phải quy định của Bộ Giáo dục và Đào tạo.**

#### 24.1. Mục tiêu

-   Người dùng đặt khung giờ giống trường của mình nhanh, không phải sửa
    từng tiết từ đầu.
-   Nói rõ với người dùng rằng khung giờ mặc định chỉ là gợi ý.
-   Giữ nguyên nguyên tắc BR-02: không giả định mọi trường có cùng số tiết
    hoặc cùng khung giờ.

#### 24.2. Tác nhân

-   Học sinh hoặc phụ huynh: chọn mẫu, sửa từng tiết.
-   Ứng dụng iHuou: áp mẫu, hiển thị khung giờ và dòng "Ra chơi N phút".

#### 24.3. Tiền điều kiện

-   Đã có hồ sơ. Mỗi hồ sơ có khung giờ riêng (dữ liệu của hồ sơ).

#### 24.4. Luồng chính: chọn một kiểu ra chơi

1.  Người dùng vào màn "Khung giờ các tiết". Đầu màn có ghi chú rằng giờ
    mặc định chỉ là gợi ý, và có mục "Kiểu ra chơi" (chỉ khi hồ sơ chưa
    dùng Khung giờ theo trường, xem ghi chú đầu BR-24).
2.  Mục "Kiểu ra chơi" liệt kê năm mẫu:
    -   Mặc định: buổi sáng ra chơi 20 phút sau tiết 2, buổi chiều ra chơi
        15 phút sau tiết 2.
    -   Ra chơi 15 phút sau tiết 2.
    -   Ra chơi 30 phút sau tiết 2.
    -   Ra chơi 15 phút sau tiết 3.
    -   Không ra chơi lớn (chỉ nghỉ 5 phút giữa các tiết).
3.  Người dùng chạm một mẫu. Hộp xác nhận nói rõ giờ hiện tại của cả buổi
    sáng và buổi chiều sẽ bị thay bằng giờ của mẫu.
4.  Người dùng đồng ý. Ứng dụng áp mẫu cho **cả buổi sáng và buổi chiều**.
    Mẫu giữ nguyên giờ bắt đầu của tiết đầu mỗi buổi và số tiết hiện có của
    từng buổi. Thời lượng mỗi tiết là 45 phút với THCS và THPT, 35 phút với
    tiểu học. Giữa hai tiết liền nhau nghỉ 5 phút, trừ chỗ ra chơi lớn của
    mẫu.
5.  Người dùng vẫn sửa được từng tiết sau khi áp mẫu.

#### 24.5. Luồng phụ

-   **Không đồng ý ở hộp xác nhận:** khung giờ giữ nguyên.
-   **Tiết học đã xếp:** không bị ảnh hưởng, vì tiết học gắn theo buổi và số
    tiết, không gắn theo giờ. Đổi giờ chỉ đổi giờ hiển thị.
-   **Ngoại lệ, nhắc nhở:** theo khung giờ mới sau khi áp mẫu. Lời nhắc
    được xếp lại theo giờ mới.
-   **Dòng "Ra chơi N phút" ở màn Lịch học:** hiện khi khoảng cách giữa hai
    tiết liền nhau từ 10 phút trở lên (đã có từ trước, giữ nguyên).
-   **Mẫu "Không ra chơi lớn":** khoảng cách giữa các tiết đều 5 phút nên
    không có dòng "Ra chơi N phút".
-   **Sửa từng tiết sau khi áp mẫu:** khung giờ khác mọi mẫu vẫn hợp lệ.
    Quy tắc kiểm tra chồng giờ giữa các tiết đã có vẫn áp dụng.

#### 24.6. Quy tắc nghiệp vụ

1.  Khung giờ là dữ liệu của từng hồ sơ, không phải hằng số của ứng dụng.
2.  Khung giờ mặc định khi tạo hồ sơ (bắt đầu 7:00 với THCS và THPT, 7:30
    với tiểu học; tiết 45 phút với THCS và THPT, 35 phút với tiểu học; nghỉ
    5 phút giữa các tiết; ra chơi 20 phút sau tiết 2 buổi sáng, 15 phút sau
    tiết 2 buổi chiều) là **giá trị mặc định do người viết ứng dụng đặt
    ra**. Nó không phải quy định và không phải khung chuẩn. Ứng dụng phải
    nói rõ điều này trong màn "Khung giờ các tiết". Từ bản 1.3, hồ sơ tiểu
    học mặc định tiết 35 phút (trước đó mọi cấp đều 45 phút). Hồ sơ đã tạo
    trước đó giữ nguyên giờ đã lưu. Đã xác nhận theo code: tiểu học bắt đầu
    7:30, sáng 4 tiết, chiều 3 tiết (`test/period_templates_test.dart`).
3.  Các kiểu ra chơi là gợi ý chọn nhanh, lấy từ khảo sát nhỏ. Không ghi
    trong ứng dụng hay tài liệu là "quy định" hay "chuẩn của Bộ".
4.  Chọn mẫu áp cho cả hai buổi, giữ nguyên số tiết mỗi buổi và giờ bắt
    đầu của tiết đầu mỗi buổi.
5.  Thời lượng tiết trong mẫu: 45 phút (THCS, THPT), 35 phút (tiểu học), theo
    Chương trình giáo dục phổ thông 2018 (Thông tư 32/2018/TT-BGDĐT). Quy
    định này nói về số phút của tiết, không nói về giờ nghỉ.
6.  Chọn mẫu luôn qua hộp xác nhận, vì thay giờ của cả hai buổi.
7.  Tiết học gắn theo buổi và số tiết. Đổi khung giờ không di chuyển tiết
    học.
8.  Giá trị người dùng tự sửa luôn được giữ cho đến khi người dùng chọn mẫu
    khác.

#### 24.7. Yêu cầu phi chức năng

-   **Không cần mạng.**
-   **Toàn vẹn dữ liệu:** áp mẫu không làm mất hoặc đổi chỗ tiết học,
    ngoại lệ, bài tập hay kiểm tra.
-   **VoiceOver, vùng chạm, Dynamic Type:** mỗi mẫu là một dòng chạm được, có
    nhãn đọc rõ tên mẫu; vùng chạm tối thiểu 44×44 pt; chữ co giãn theo cỡ
    chữ hệ thống.
-   **Ngôn ngữ:** tên mẫu và ghi chú có đủ tiếng Việt và tiếng Anh.

#### 24.8. Tiêu chí chấp nhận (Given/When/Then)

-   **AC-24.01.** Given màn "Khung giờ các tiết", When mở, Then có ghi chú nói
    rõ giờ mặc định chỉ là gợi ý và có mục "Kiểu ra chơi" với đủ năm mẫu
    (Mặc định; 15 phút sau tiết 2; 30 phút sau tiết 2; 15 phút sau tiết 3;
    không ra chơi lớn).
-   **AC-24.02.** Given hồ sơ THPT có 5 tiết sáng và 4 tiết chiều, When chọn
    "Ra chơi 15 phút sau tiết 2" và đồng ý, Then ở cả hai buổi khoảng cách
    giữa tiết 2 và tiết 3 là 15 phút, các khoảng cách khác là 5 phút, và mỗi
    tiết dài 45 phút.
-   **AC-24.03.** Given hồ sơ tiểu học, When chọn bất kỳ mẫu nào và đồng ý,
    Then mỗi tiết dài 35 phút.
-   **AC-24.03a.** Given hồ sơ THCS hoặc THPT, When chọn bất kỳ mẫu nào và
    đồng ý, Then mỗi tiết dài 45 phút.
-   **AC-24.03b.** Given bất kỳ mẫu nào, When áp, Then giờ bắt đầu của tiết đầu
    mỗi buổi và số tiết hiện có của từng buổi giữ nguyên.
-   **AC-24.03c.** Given mẫu "Mặc định", When áp, Then buổi sáng ra chơi 20
    phút sau tiết 2 và buổi chiều ra chơi 15 phút sau tiết 2.
-   **AC-24.03d.** Given tạo hồ sơ tiểu học mới, When xem "Khung giờ các
    tiết", Then mỗi tiết dài 35 phút. Hồ sơ đã có trước bản 1.3 giữ nguyên giờ
    đã lưu.
-   **AC-24.04.** Given mẫu "Ra chơi 15 phút sau tiết 3", When áp, Then ra chơi
    lớn nằm giữa tiết 3 và tiết 4 ở cả hai buổi, các khoảng cách khác 5 phút.
-   **AC-24.05.** Given mẫu "Không ra chơi lớn", When áp, Then mọi khoảng cách
    giữa hai tiết liền nhau là 5 phút.
-   **AC-24.06.** Given người dùng chạm một mẫu, When hộp xác nhận hiện, Then
    hộp nói rõ giờ hiện tại của buổi sáng và buổi chiều sẽ bị thay.
-   **AC-24.07.** Given hộp xác nhận, When người dùng không đồng ý, Then khung
    giờ không đổi.
-   **AC-24.08.** Given hồ sơ đã xếp tiết học, When áp một mẫu, Then số tiết
    học, môn, giáo viên và ngoại lệ không đổi; chỉ giờ hiển thị đổi.
-   **AC-24.09.** Given đã áp một mẫu, When người dùng sửa giờ của một tiết,
    Then thay đổi được lưu và các tiết khác giữ nguyên.
-   **AC-24.10.** Given khoảng cách giữa hai tiết liền nhau là 20 phút, When
    xem màn Lịch học, Then hiện dòng "Ra chơi 20 phút". Given khoảng cách 5
    phút, Then không hiện.
-   **AC-24.11.** Given khung giờ vừa áp mẫu, When ứng dụng xếp nhắc nhở, Then
    lời nhắc dùng giờ mới.
-   **AC-24.12.** Given tài liệu và ứng dụng, When đọc mô tả các mẫu, Then
    không có chỗ nào nói đây là quy định hay khung chuẩn của Bộ Giáo dục và
    Đào tạo.

#### 24.9. Điểm cần chú ý

-   Tính năng này không đụng tới dữ liệu cá nhân và không đưa gì vào mã chia
    sẻ ngoài khung giờ đã có từ trước (mã `IHUOU1` vốn đã mang khung giờ).
-   Mẫu khảo sát nghiêng về TP.HCM và gồm trường có đăng thông báo lên mạng;
    người dùng ở địa phương khác có thể thấy mẫu không khớp. Vì thế mới có
    sửa từng tiết.

### BR-25. Khung giờ học của trường (School Bell Schedule)

Mã yêu cầu: **BR-25**. Thêm vào BRD ở phiên bản 1.4 (03/12/2026). Mở rộng
BR-13 và BR-24, không thay thế: khung giờ hiện có của hồ sơ và năm mẫu
"ra chơi" của BR-24 vẫn dùng được như cũ.

#### 25.0. Đánh giá yêu cầu đầu vào (03/12/2026)

Yêu cầu gốc là một bản đặc tả kèm bảng giờ của 12 mẫu. Sau khi đối chiếu với
mã nguồn, các điểm dưới đây được chốt. Điểm nào lệch với bản đặc tả gốc đều
nêu rõ lý do.

1.  **Giờ trong 12 mẫu là mẫu tham khảo, không phải quy định.** Bản đặc tả
    gốc ghi rõ như vậy. Khảo sát ở BR-24 (`docs/TKB_THUC_TE_DANH_GIA.md`) không
    xác nhận được các mốc theo miền và theo mùa này: không tìm thấy văn bản
    nào quy định giờ vào học hay giờ ra chơi, và mẫu khảo sát nghiêng về
    TP.HCM. Vì thế ứng dụng và tài liệu không được viết "quy định", "chuẩn
    của Bộ" hay "giờ chính thức" ở bất kỳ chỗ nào.
2.  **Đánh số tiết.** Bảng gốc đánh số liên tục trong ngày (buổi chiều là
    Tiết 5, 6, 7). Dữ liệu hiện có gắn tiết theo **buổi và số thứ tự trong
    buổi** (Chiều, Tiết 1). Đổi sang đánh số liên tục sẽ làm mọi tiết học
    đã xếp trỏ sai ô, nên **giữ nguyên cách đánh số theo buổi**. Giờ bắt
    đầu và kết thúc từng tiết đúng như bảng gốc; chỉ nhãn "Tiết 5" của
    bảng gốc hiện là "Chiều, Tiết 1".
3.  **Số tiết mặc định khác BR-24.** Bảng gốc: sáng 4 tiết, chiều 3 tiết.
    Khung mặc định của hồ sơ mới theo BR-24 là sáng 5 tiết, chiều 4 tiết. Để
    không đổi giờ của hồ sơ đã có và hồ sơ mới, **khung mặc định của BR-24
    giữ nguyên**; 12 mẫu của BR-25 là lựa chọn thêm, chọn mới áp dụng.
4.  **Mẫu gốc bất biến, bản sao của người dùng nằm trong hồ sơ.** Ứng dụng
    không có máy chủ hay cơ sở dữ liệu trung tâm (DEC-03, DEC-04). Vì vậy 12
    mẫu là dữ liệu cố định đóng gói trong ứng dụng, có mã định danh và
    phiên bản, không ghi xuống máy và không sửa được. Khi người dùng chọn
    hoặc tùy chỉnh, ứng dụng tạo **bản sao** lưu trong hồ sơ (cùng file dữ
    liệu và sao lưu của hồ sơ).
5.  **THCS và THPT cùng giờ.** Bảng gốc cho hai cấp này cùng giờ ở cả 12 mẫu.
    Vẫn tạo đủ mẫu riêng cho từng cấp theo yêu cầu, để mỗi cấp sửa độc lập.
6.  **Nghỉ trưa là khoảng trống giữa hai buổi**, tính từ giờ kết thúc tiết
    cuối buổi sáng đến giờ bắt đầu tiết đầu buổi chiều. Đổi giờ vào học
    buổi chiều là đổi nghỉ trưa. Không lưu một con số riêng để tránh hai số
    mâu thuẫn nhau.
7.  **Tự đổi mùa theo ngày do người dùng đặt.** Không dùng GPS, không tự
    đoán miền hay mùa. Ứng dụng không có sẵn ngày đổi mùa nào: người dùng
    tự đặt mốc (ngày, tháng) và cấu hình áp từ mốc đó.
8.  **Phạm vi không làm:** máy chủ, tài khoản, đồng bộ nhiều máy, tự tải mẫu
    mới từ mạng, quy đổi theo vị trí. Không thêm thư viện mới.
9.  **BR-24 bị ẩn khi hồ sơ có khung giờ BR-25 (bổ sung 04/12/2026, F25-12).**
    Câu "năm mẫu ra chơi của BR-24 vẫn dùng được như cũ" ở đầu mục này chỉ
    đúng với hồ sơ chưa có khung giờ BR-25. Hồ sơ THCS, THPT mới luôn có
    khung giờ mặc định (25.11), nên "Kiểu ra chơi" bị ẩn và có dòng giải
    thích. Lý do xem BR-24.

#### 25.1. Mục tiêu

-   Người dùng chọn nhanh một khung giờ gần với trường của mình theo cấp học,
    miền và mùa, thấy ngay toàn bộ ngày học, rồi sửa cho khớp trường thật.
-   Hỗ trợ trường học một buổi hoặc hai buổi, nhiều lần ra chơi, tiết dài
    ngắn khác nhau, và khung giờ khác nhau theo mùa hoặc theo thứ.
-   Không phá thời khóa biểu, ngoại lệ, nhắc nhở hay dữ liệu đã có.

#### 25.2. Tác nhân

-   Học sinh hoặc phụ huynh: chọn mẫu, tạo bản sao, sửa, đổi mùa, gán khung
    giờ theo thứ.
-   Ứng dụng iHuou: tính giờ từng tiết, kiểm tra hợp lệ, hiển thị bản xem
    trước, áp khung giờ đúng ngày cho lịch, widget và nhắc nhở.

#### 25.3. Khái niệm và mô hình dữ liệu

Phân biệt ba thứ, không được trộn:

1.  **Khung giờ của trường** (School Schedule Profile): các buổi, số tiết,
    thời lượng, giờ nghỉ. Là dữ liệu của hồ sơ.
2.  **Tiết học trong thời khóa biểu** (Timetable Entry): môn nào học ở buổi
    nào, tiết thứ mấy. Không đổi khi đổi khung giờ (BR-24, quy tắc 7).
3.  **Giờ thực tế** (Actual Time): giờ của một tiết vào một ngày cụ thể, tính
    khi hiển thị từ khung giờ có hiệu lực vào ngày đó.

Các thành phần của một khung giờ:

-   **Buổi** (School Session): sáng, chiều hoặc tối. Có giờ bắt đầu và danh sách
    tiết. Một khung giờ có từ một đến ba buổi, mỗi loại buổi tối đa một.
-   **Tiết** (School Period): thời lượng (phút), khoảng nghỉ sau tiết (phút),
    khoảng nghỉ đó là "chuyển tiết" hay "ra chơi", và giờ bắt đầu sửa tay
    (tùy chọn). Tiết không sửa tay thì bắt đầu ngay sau khoảng nghỉ của tiết
    trước.
-   **Ra chơi** (School Break): suy ra từ các khoảng nghỉ được đánh dấu "ra
    chơi". Một buổi có thể có nhiều lần ra chơi, dài ngắn khác nhau.
-   **Quy tắc đổi mùa** (Season Rule): từ mốc (ngày, tháng) trở đi dùng một
    khung giờ nhất định, lặp lại hằng năm.

Hồ sơ lưu: danh sách khung giờ, khung giờ đang dùng, danh sách quy tắc đổi
mùa kèm cờ "tự đổi mùa", và khung giờ gán theo từng thứ trong tuần.

#### 25.4. Luồng chính: chọn một mẫu

1.  Người dùng vào Khác, Khung giờ các tiết, rồi "Khung giờ theo trường".
2.  Chọn cấp học (tiểu học, THCS, THPT). Mặc định là cấp của hồ sơ.
3.  Chọn miền (Bắc, Trung, Nam) hoặc "Không chọn". Chọn Bắc thì hỏi mùa
    (hè, đông) hoặc "Không chọn mùa". Có thể bỏ qua cả miền lẫn mùa: khi đó
    liệt kê mọi mẫu của cấp học đã chọn.
4.  Danh sách mẫu khớp hiện ra. Chọn một mẫu thì hiện ngay **toàn bộ ngày
    học**: từng tiết, chuyển tiết, ra chơi, nghỉ trưa và giờ tan học.
5.  Người dùng bấm "Dùng mẫu này" hoặc "Tùy chỉnh".
6.  Ứng dụng tạo bản sao trong hồ sơ. Nếu việc áp làm một số tiết học đã xếp
    không còn khung giờ (ví dụ mẫu có ít tiết hơn), hộp xác nhận nói rõ số
    tiết bị ảnh hưởng trước khi áp. Tiết học không bị xóa.

#### 25.5. Luồng phụ

-   **Tùy chỉnh:** sửa tên, giờ bắt đầu từng buổi, số tiết, thời lượng chung
    hoặc riêng từng tiết, thời gian chuyển tiết, vị trí và độ dài ra chơi, bỏ
    hoặc thêm buổi. Sửa tay giờ bắt đầu của một tiết thì các tiết sau không
    sửa tay tự dịch theo. Bản xem trước cập nhật ngay.
-   **Chồng lấn:** hai tiết chồng giờ, tiết có giờ kết thúc không sau giờ bắt
    đầu, hay giờ vượt quá 23:59 thì ứng dụng báo từng lỗi bằng chữ và không
    cho lưu. Ứng dụng không tự sửa số liệu của người dùng.
-   **Nhiều khung giờ:** tạo, đổi tên, nhân bản, xóa, chọn "đang dùng".
    Xóa khung giờ đang được gán theo mùa hoặc theo thứ thì gỡ gán, có báo.
-   **Đổi mùa thủ công:** chọn khung giờ khác làm "đang dùng".
-   **Đổi mùa tự động:** bật "Tự đổi theo ngày", thêm các mốc (ngày, tháng,
    khung giờ). Ngày nằm trước mốc đầu tiên của năm dùng khung giờ của mốc
    cuối cùng của năm trước.
-   **Theo thứ:** mỗi thứ trong tuần chọn "Theo cấu hình chung" hoặc một khung
    giờ riêng. Thứ có khung giờ riêng thì bỏ qua đổi mùa vào thứ đó.
-   **Một buổi:** khung giờ chỉ có buổi sáng là hợp lệ.

#### 25.6. Quy tắc nghiệp vụ

1.  Không viết cứng giờ học vào logic nghiệp vụ. Giờ nằm trong dữ liệu mẫu và
    dữ liệu hồ sơ.
2.  12 mẫu là dữ liệu khởi tạo, bất biến, có mã định danh cố định. Sửa mẫu là
    sửa bản sao.
3.  Mã định danh mẫu không đổi sau khi phát hành, vì bản sao ghi nhớ mẫu gốc.
4.  Hồ sơ chưa có khung giờ nào của BR-25 vẫn dùng khung giờ cũ (BR-13, BR-24)
    đúng như trước. Đây là cơ chế tương thích ngược, không có bước chuyển
    dữ liệu bắt buộc.
5.  Tiết học gắn theo buổi và số tiết. Đổi khung giờ không di chuyển hay xóa
    tiết học, ngoại lệ, bài tập, kiểm tra, và không xóa thông báo đã hiện.
    Lời nhắc chưa nổ được xếp lại theo giờ mới.
6.  Dữ liệu sai thì bỏ, không đổi thành dữ liệu khác: khung giờ có mã trùng,
    quy tắc trỏ tới khung giờ không tồn tại, thứ ngoài 1..7 đều bị bỏ.
7.  Mã chia sẻ mang giờ các tiết của khung giờ **chung** có hiệu lực hôm nay:
    khung theo mốc đổi mùa nếu bật "Tự đổi theo ngày", nếu không thì khung
    "đang dùng". Mã **không** dùng khung gán riêng cho thứ hôm nay (ví dụ thứ
    Bảy rút gọn), vì người nhận dùng giờ này cho cả tuần (F25-13, quyết định
    của chủ sản phẩm ngày 04/12/2026). Định dạng mã và phiên bản `IHUOU1`
    không đổi. Mã không mang tên khung giờ, quy tắc đổi mùa, gán theo thứ hay
    truy bài.
8.  Sao lưu mang đầy đủ mọi khung giờ, quy tắc và phép gán.

#### 25.7. Yêu cầu phi chức năng

-   **Không cần mạng**, không máy chủ.
-   **Giao diện:** dùng theme và token hiện có, không viết cứng màu. Phân
    biệt tiết, chuyển tiết, ra chơi và nghỉ trưa bằng chữ và icon, không chỉ
    bằng màu.
-   **VoiceOver, vùng chạm, Dynamic Type:** vùng chạm tối thiểu 44×44 pt; chữ
    co giãn; không đặt chiều cao cố định cho chỗ có chữ; chữ cỡ 2,0 trên
    iPhone SE không tràn.
-   **Ngôn ngữ:** mọi chữ giao diện có đủ tiếng Việt và tiếng Anh. Tên khung
    giờ do người dùng đặt thì không dịch.
-   **Hiệu năng:** tính khung giờ của một ngày không đáng kể so với một lần
    vẽ màn hình.

#### 25.8. Tiêu chí chấp nhận (Given/When/Then)

-   **AC-25.01.** Given ứng dụng, When đọc danh sách mẫu, Then có đúng 12 mẫu
    (3 cấp × Bắc hè, Bắc đông, Trung, Nam), mã định danh khác nhau.
-   **AC-25.02.** Given mỗi mẫu, When tính giờ, Then giờ bắt đầu và kết thúc
    từng tiết, ra chơi, nghỉ trưa và giờ tan học đúng bảng ở 25.9.
-   **AC-25.03.** Given mẫu Bắc đông, When so với mẫu Bắc hè cùng cấp, Then
    toàn bộ buổi sáng muộn hơn 30 phút, buổi chiều không đổi.
-   **AC-25.04.** Given tiểu học, When tính giờ, Then mỗi tiết 35 phút; Given
    THCS hoặc THPT, Then mỗi tiết 45 phút.
-   **AC-25.05.** Given một mẫu, When người dùng tùy chỉnh và lưu, Then mẫu
    gốc không đổi, bản sao mang các giá trị mới.
-   **AC-25.06.** Given người dùng đổi giờ bắt đầu, số tiết, thời lượng,
    chuyển tiết hoặc vị trí ra chơi, When xem bản xem trước, Then toàn bộ
    timeline tính lại đúng.
-   **AC-25.07.** Given hai tiết chồng giờ hoặc tiết có kết thúc không sau
    bắt đầu, When lưu, Then ứng dụng báo lỗi bằng chữ và không lưu.
-   **AC-25.08.** Given nhiều khung giờ và "Tự đổi theo ngày", When ngày nằm
    sau mốc đổi mùa, Then lịch, widget và nhắc nhở dùng khung giờ của mốc đó.
-   **AC-25.09.** Given khung giờ gán riêng cho một thứ, When xem thứ đó,
    Then dùng khung giờ riêng; các thứ khác dùng cấu hình chung.
-   **AC-25.10.** Given hồ sơ cũ chưa có khung giờ BR-25, When mở bản mới, Then
    giờ và lịch hiển thị giống hệt bản trước.
-   **AC-25.11.** Given sao lưu rồi khôi phục, Then mọi khung giờ, quy tắc
    đổi mùa và phép gán theo thứ trở lại đúng.
-   **AC-25.12.** Given đổi khung giờ, Then tiết học, ngoại lệ, bài tập và
    kiểm tra không đổi; chỉ giờ hiển thị đổi.
-   **AC-25.13.** Given tài liệu và ứng dụng, When đọc mô tả mẫu, Then không có
    chỗ nào nói đây là quy định hay giờ chính thức.

#### 25.9. Bảng giờ của 12 mẫu (nguồn: yêu cầu ngày 03/12/2026)

Mọi mẫu: sáng 4 tiết, chiều 3 tiết, chuyển tiết 5 phút, ra chơi 20 phút sau
tiết thứ hai của mỗi buổi. Số tiết đánh số theo buổi (xem 25.0, mục 2).
Giờ ghi dạng bắt đầu đến kết thúc.

| Mẫu | Cấp | Sáng: tiết 1, 2, ra chơi, 3, 4 | Nghỉ trưa | Chiều: tiết 1, 2, ra chơi, 3 |
|---|---|---|---|---|
| Bắc hè, Nam | Tiểu học | 07:30-08:05, 08:10-08:45, 08:45-09:05, 09:05-09:40, 09:45-10:20 | 10:20-13:30 | 13:30-14:05, 14:10-14:45, 14:45-15:05, 15:05-15:40 |
| Bắc hè, Nam | THCS, THPT | 07:15-08:00, 08:05-08:50, 08:50-09:10, 09:10-09:55, 10:00-10:45 | 10:45-13:30 | 13:30-14:15, 14:20-15:05, 15:05-15:25, 15:25-16:10 |
| Bắc đông | Tiểu học | 08:00-08:35, 08:40-09:15, 09:15-09:35, 09:35-10:10, 10:15-10:50 | 10:50-13:30 | như Bắc hè |
| Bắc đông | THCS, THPT | 07:45-08:30, 08:35-09:20, 09:20-09:40, 09:40-10:25, 10:30-11:15 | 11:15-13:30 | như Bắc hè |
| Trung | Tiểu học | 07:00-07:35, 07:40-08:15, 08:15-08:35, 08:35-09:10, 09:15-09:50 | 09:50-13:00 | 13:00-13:35, 13:40-14:15, 14:15-14:35, 14:35-15:10 |
| Trung | THCS, THPT | 07:00-07:45, 07:50-08:35, 08:35-08:55, 08:55-09:40, 09:45-10:30 | 10:30-13:00 | 13:00-13:45, 13:50-14:35, 14:35-14:55, 14:55-15:40 |

Bảng Bắc đông tính từ bảng Bắc hè bằng cách dời buổi sáng 30 phút. Các giờ
Bắc đông tiểu học và THCS/THPT ở trên là giá trị suy ra đó; kiểm thử đối
chiếu từng giá trị với bảng này.

#### 25.10. Điểm cần chú ý

-   Từ 03/12/2026, dữ liệu mẫu của ảnh giới thiệu (hồ sơ Hoàng Thu Hương, lớp
    10I) dùng khung giờ mặc định ở mục 25.11, không còn dùng bản tùy chỉnh của
    mẫu THPT miền Bắc mùa đông.
-   Mã nguồn chưa chạy trên iPhone thật; hiển thị và nhắc nhở theo khung giờ
    mới cần được thử trên máy thật.

#### 25.11. Khung giờ mặc định và truy bài (03/12/2026)

Yêu cầu của chủ sản phẩm ngày 03/12/2026: dùng giờ học của trường chủ sản
phẩm làm khung giờ mặc định, và dùng nó cho hồ sơ mẫu, ảnh App Store. Đây là
giá trị mặc định để người dùng sửa, không phải quy định.

| Buổi | Truy bài | Tiết 1 | Tiết 2 | Tiết 3 | Tiết 4 | Tiết 5 |
|---|---|---|---|---|---|---|
| Sáng | 07:00-07:15 | 07:15-08:00 | 08:05-08:50 | 09:05-09:50 | 09:55-10:40 | 10:45-11:30 |
| Chiều | 14:00-14:15 | 14:15-15:00 | 15:05-15:50 | 16:00-16:45 | | |

Ra chơi buổi sáng: 5 phút sau tiết 1, 15 phút sau tiết 2 (ra chơi giữa buổi),
5 phút sau tiết 3 và tiết 4. Buổi chiều: 5 phút sau tiết 1, 10 phút sau tiết
2. Mọi khoảng nghỉ giữa hai tiết đều gọi là "ra chơi", đúng như chủ sản phẩm
gọi. Nghỉ trưa từ 11:30 đến 14:00 (đầu truy bài buổi chiều). Tan học 16:45.

Quy tắc:

1.  **Phạm vi.** Hồ sơ THCS và THPT tạo mới dùng khung giờ này. Hồ sơ tiểu
    học giữ khung cũ (tiết 35 phút), vì tiết 45 phút không hợp với tiểu học.
    Hồ sơ đã tạo giữ nguyên giờ đã lưu, không tự đổi. "Khôi phục mặc định"
    của hồ sơ THCS, THPT đưa về khung giờ này.
2.  **Truy bài là một phần của buổi, không phải tiết học.** Mỗi buổi có số
    phút truy bài (0 là không có, tối đa 120), nằm ngay trước tiết 1. Không
    xếp môn vào truy bài, không có lời nhắc tiết cho truy bài, và thẻ "Đang
    học" ở Trang chủ không hiện trong giờ truy bài. Giờ của tiết 1 là giờ
    vào học, nên thêm, bỏ hay đổi số phút truy bài không làm dịch giờ của
    tiết nào.
3.  **Hiển thị.** Bản xem trước khung giờ hiện dòng "Truy bài 7:00 đến 7:15"
    trước tiết 1, có icon và chữ riêng. Màn sửa khung giờ có dòng "Truy bài"
    ở mỗi buổi để đổi số phút.
4.  **Dữ liệu.** Khung giờ mặc định có mã cố định `default-bell`, không đổi
    sau khi phát hành. Tên lưu rỗng để giao diện hiện "Khung giờ mặc định"
    theo ngôn ngữ của máy; người dùng đặt tên thì tên đó không dịch. Dữ
    liệu cũ không có khóa truy bài nghĩa là không có truy bài. Có khóa mà
    giá trị sai (không phải số nguyên 0..120) thì **bỏ cả khung giờ đó**,
    kèm mốc đổi mùa và phép gán theo thứ trỏ tới nó, không kẹp. Lý do: bỏ
    riêng một buổi thì các tiết của buổi đó mất giờ mà người dùng không biết.
    Khi phải bỏ khung giờ, app hiện dòng báo ở đáy màn hình (F25-07, xem
    25.13). Truy bài bắt đầu trước 00:00 là lỗi, báo bằng chữ và không cho lưu.
5.  **Chia sẻ.** Mã chia sẻ vẫn chỉ mang giờ các tiết như trước, không mang
    truy bài.

Tiêu chí chấp nhận:

-   **AC-25.14.** Given hồ sơ THPT mới, When xem thứ Hai, Then tiết 1 buổi
    sáng là 07:15-08:00 và tiết 3 buổi chiều kết thúc 16:45.
-   **AC-25.15.** Given hồ sơ tiểu học mới, Then dùng khung cũ, tiết 35 phút.
-   **AC-25.16.** Given lúc 7:05 ngày có học, When mở Trang chủ, Then thẻ ghi
    "Tiếp theo: [môn tiết 1] lúc 7:15", không ghi "Đang học".
-   **AC-25.17.** Given đổi số phút truy bài, Then giờ của mọi tiết không đổi.
-   **AC-25.18.** Given dữ liệu có truy bài sai kiểu hoặc ngoài 0..120, When
    đọc, Then bỏ cả khung giờ đó (kèm mốc đổi mùa và gán theo thứ trỏ tới
    nó), các khung giờ khác còn nguyên, và app báo cho người dùng.

Đã cân nhắc và quyết định **không làm** (04/12/2026, F25-21): lời nhắc tối
hôm trước ("lịch ngày mai") không nêu giờ truy bài, vẫn chỉ nêu giờ tiết 1.
Lý do của chủ sản phẩm: ngày nào cũng có truy bài, thêm vào thì lời nhắc lặp
lại vô ích. Không đề xuất lại việc này.

Trạng thái: code đã làm ngày 03/12/2026, có test (`test/bell_defaults_test.dart`),
chưa chạy trên iPhone thật.

#### 25.12. Sửa theo bản kiểm tra ngày 04/12/2026

Các quy tắc dưới đây bổ sung cho 25.5 và 25.6. Test: `test/bell_review_fixes_test.dart`.

1.  **Số tiết lấy từ mọi khung giờ của hồ sơ (F25-01, F25-03, F25-04).** Một
    thứ có khung giờ riêng nhiều tiết hơn khung "đang dùng" thì tiết thừa vẫn
    có mặt ở bảng tuần, file PDF/ảnh xuất ra, biểu mẫu thêm tiết và biểu mẫu
    ngoại lệ. Ví dụ: thứ Tư có 6 tiết sáng thì chọn được tiết 6.
2.  **Giờ theo đúng ngày (F25-01, F25-03).** Bảng tuần và file xuất lấy giờ
    của từng ngày theo khung giờ có hiệu lực ngày đó. Mọi ngày cùng giờ thì
    giờ ghi ở cột trái như trước. Giờ khác nhau giữa các ngày thì cột trái chỉ
    ghi số tiết, và mỗi ô có tiết tự ghi giờ của ngày đó.
3.  **Sửa tay giờ bắt đầu một tiết (F25-02).** Hộp sửa tiết có dòng "Giờ bắt
    đầu": mặc định tự tính theo tiết trước, chạm để sửa tay, có nút "Tính lại
    tự động". Các tiết sau không sửa tay thì tự dịch theo.
4.  **Báo trước tiết mất giờ (F25-05).** Lưu một khung giờ, đổi khung "đang
    dùng" hoặc tùy chỉnh từ mẫu mà làm tiết học trong 7 ngày tới mất giờ (khung
    mới ít tiết hơn, thiếu buổi) thì hỏi trước, nói rõ số tiết. Tiết mất giờ
    không hiện ở Trang chủ và không được nhắc, nhưng không bị xóa.
5.  **Khôi phục mặc định (F25-08).** Câu xác nhận nói rõ mọi khung giờ người
    dùng đã tạo hoặc sửa, kể cả mốc đổi mùa và khung giờ theo thứ, sẽ bị xóa.
6.  **Nút "Tùy chỉnh" ở màn chọn mẫu (F25-09).** Mở màn sửa với bản sao của mẫu.
    Bản sao chỉ vào hồ sơ khi bấm Lưu, và thành khung giờ đang dùng.
7.  **Tên tiếng Anh của truy bài (F25-10).** "Pre-class review". "Homeroom"
    chỉ dùng cho môn Sinh hoạt lớp.
8.  **Số nhập sai thì báo, không đóng hộp (F25-11).** Thời lượng tiết 1 đến
    600 phút, nghỉ sau tiết 0 đến 600 phút, truy bài 0 đến 120 phút. Gõ chữ
    hoặc số ngoài khoảng thì hiện lỗi ngay dưới ô, hộp vẫn mở, không đoán và
    không kẹp.
9.  **Ảnh App Store khớp đồng hồ (F25-15).** Ảnh chụp đúng 9:41, giờ in trên
    thanh trạng thái. Lúc đó thẻ ghi "Đang học: Hóa học" (tiết 3, 9:05-9:50).

Trạng thái: code đã sửa ngày 04/12/2026, chưa chạy trên iPhone thật.

#### 25.13. Quyết định của chủ sản phẩm ngày 04/12/2026

Test: `test/bell_decisions_test.dart`.

1.  **F25-12: giữ cả BR-24 và BR-25, đặt lại tên (đã làm).** Màn chung "Khung
    giờ các tiết"; BR-25 "Khung giờ theo trường"; BR-24 "Kiểu ra chơi" (tiếng
    Anh "Break patterns"). Nút mở 12 mẫu trong màn Khung giờ theo trường đổi
    từ "Chọn từ mẫu" thành "Chọn mẫu theo cấp, miền, mùa" ("Pick by level,
    region, season"), để không trùng nghĩa với "Kiểu ra chơi". Hồ sơ đang
    dùng Khung giờ theo trường thì ẩn "Kiểu ra chơi" và hiện dòng giải thích.
2.  **F25-13: mã chia sẻ gửi khung giờ chung (đã làm).** Xem quy tắc 25.6.7.
3.  **F25-21: không làm.** Xem ghi chú sau AC-25.18.
4.  **F25-07: sửa BRD theo code, và báo khi bỏ khung giờ hỏng (đã làm).** Xem
    25.11 quy tắc 4 và AC-25.18. Báo bằng dòng ở đáy màn hình khi mở app hoặc
    khôi phục sao lưu mà phải bỏ ít nhất một khung giờ: "Một khung giờ bị lỗi
    nên đã bỏ. Kiểm tra lại Khung giờ theo trường."
5.  **F25-06: tối đa 30 tiết mỗi buổi (đã làm).** Cùng một giới hạn khi lưu
    và khi đọc (30 tiết mỗi buổi, 600 phút mỗi tiết hay khoảng nghỉ). Đủ 30
    tiết thì nút "Thêm tiết" tắt và ghi lý do bằng chữ.
6.  **F25-14: khung giờ cũ không ghi khi có BR-25 (đã làm).** Hồ sơ đang dùng
    Khung giờ theo trường thì việc sửa khung giờ cũ (BR-13, BR-24) không ghi
    gì.

**Chưa quyết (kiểm ngày 04/12/2026, B25-L-10):** nhập mã chia sẻ không dùng
giờ học của người gửi. Giờ của người gửi chỉ được lấy khi hồ sơ nhận chưa có
khung giờ nào, mà mọi hồ sơ tạo trong app đều có sẵn khung giờ (THCS, THPT có
khung giờ mặc định 25.11, tiểu học có khung cũ). Vì vậy trên thực tế người
nhận luôn giữ giờ của mình. Màn Nhận không hứa nhận giờ: màn xem trước chỉ nêu
số tiết, số môn và có kèm tên giáo viên hay không. Có thêm lựa chọn "Dùng giờ
học của người gửi" hay không là việc chủ sản phẩm chưa quyết; chưa làm.

Trạng thái: code đã làm ngày 04/12/2026, chưa chạy trên iPhone thật.

## 6. Luồng nghiệp vụ tổng quát

### 6.1. Bắt đầu sử dụng

1.  Người dùng mở ứng dụng.
2.  Tạo hồ sơ học sinh hoặc chọn hồ sơ đã có.
3.  Khai báo cấp học, lớp và năm học.
4.  Chọn theme hoặc sử dụng theme mặc định.
5.  Tạo thời khóa biểu thủ công hoặc nhập từ nguồn được hỗ trợ.
6.  Sử dụng lịch, bài tập, kiểm tra và các chức năng liên quan.

### 6.2. Cập nhật thời khóa biểu

1.  Người dùng mở hồ sơ cần cập nhật.
2.  Chọn ngày/tuần hoặc mẫu lịch cần sửa.
3.  Thêm/sửa/xóa tiết hoặc tạo ngoại lệ.
4.  Ứng dụng kiểm tra dữ liệu và các xung đột cơ bản.
5.  Người dùng xác nhận lưu.
6.  Các màn hình, widget và nhắc nhở liên quan cập nhật theo dữ liệu
    mới.

### 6.3. Nhận thời khóa biểu được chia sẻ

1.  Người nhận quét QR, mở URL, nhập mã hoặc chọn file.
2.  Ứng dụng/website nhận diện phương thức và phiên bản dữ liệu.
3.  Kiểm tra định dạng, tính toàn vẹn và tính hợp lệ.
4.  Hiển thị preview.
5.  Người dùng chọn hồ sơ đích và phương án nhập phù hợp.
6.  Người dùng xác nhận.
7.  Ứng dụng nhập dữ liệu; không tự ghi đè ngoài lựa chọn đã xác nhận.

### 6.4. Sao lưu và chuyển thiết bị

1.  Người dùng chọn backup/export dữ liệu.
2.  Ứng dụng tạo file dữ liệu có phiên bản và kiểm tra toàn vẹn.
3.  Người dùng lưu/chuyển file sang thiết bị mới.
4.  Thiết bị đích kiểm tra file và hiển thị preview.
5.  Người dùng chọn khôi phục vào ứng dụng.
6.  Ứng dụng xử lý trùng lặp/xung đột theo quy tắc được đặc tả ở SRS.

## 7. Quy tắc nghiệp vụ và ràng buộc chung

1.  Dữ liệu phải được phân tách theo hồ sơ học sinh, kể cả ảnh đại diện:
    mỗi hồ sơ có ảnh riêng.
2.  Xóa một hồ sơ phải có xác nhận và cảnh báo về dữ liệu liên quan. Xóa
    hồ sơ xóa luôn file ảnh đại diện của hồ sơ đó.
3.  Dữ liệu của năm học cũ không bị xóa chỉ vì tạo năm học mới.
4.  Lịch ngoại lệ phải có phạm vi áp dụng; không làm thay đổi mẫu lịch
    gốc ngoài ý muốn.
5.  Tuần A/B và tuần chẵn/lẻ phải có mốc xác định rõ ràng.
6.  Import phải có bước kiểm tra và preview trước khi ghi dữ liệu.
7.  Các chức năng chia sẻ chỉ xuất đúng trường dữ liệu được cho phép. Ảnh
    đại diện không bao giờ nằm trong các trường được phép. Tên giáo viên
    là ngoại lệ duy nhất: chỉ đi kèm khi người gửi tự bật công tắc "Kèm tên
    giáo viên" (mặc định tắt, xem BR-23). Chia sẻ vẫn không mang tên học
    sinh, lớp, trường, ghi chú, phòng học, bài tập, kiểm tra, lịch riêng
    và ảnh đại diện.
8.  Smart Share không đưa thông tin nhận diện cá nhân của học sinh vào
    payload, kể cả ảnh đại diện. Tên giáo viên là thông tin của người
    khác, nên chỉ được gửi khi người gửi chủ động bật (BR-23).
9.  Preview Only không đồng nghĩa với mã hóa hoặc bảo mật dữ liệu.
10. Theme chỉ ảnh hưởng cách trình bày, không ảnh hưởng nghiệp vụ hoặc
    dữ liệu.
11. Các thao tác xóa, thay thế hoặc khôi phục dữ liệu diện rộng phải có
    xác nhận.
12. Ứng dụng phải xử lý được dữ liệu không hợp lệ, file hỏng và phiên
    bản dữ liệu không được hỗ trợ bằng thông báo rõ ràng.
13. Ảnh đại diện là dữ liệu cá nhân của học sinh, chỉ lưu trên thiết bị
    và chỉ nhận qua bộ chọn ảnh của hệ điều hành. Ứng dụng không xin
    quyền Thư viện ảnh và không dùng Camera.
14. Sao lưu chỉ kèm ảnh đại diện khi người dùng bật công tắc "Kèm ảnh đại
    diện" (mặc định bật). "Xóa toàn bộ dữ liệu" xóa luôn mọi ảnh đại
    diện.
15. Một hồ sơ có một hoặc nhiều đợt thời khóa biểu. Mỗi tiết học thuộc
    đúng một đợt. Một ngày dùng đợt có ngày bắt đầu lớn nhất mà không sau
    ngày đó; trước mọi đợt thì dùng đợt đầu. Ngoại lệ lịch học độc lập với
    đợt (BR-22).
16. Giáo viên gắn theo từng tiết. Giáo viên của môn chỉ là mặc định khi
    tiết không ghi riêng (BR-23).
17. Khung giờ là dữ liệu của hồ sơ. Mặc định và các kiểu ra chơi chỉ là
    gợi ý, không phải quy định; tiết học gắn theo buổi và số tiết, không
    gắn theo giờ (BR-24).
18. Một hồ sơ có thể có nhiều khung giờ theo trường. Giờ của một ngày lấy
    theo thứ tự: khung giờ gán riêng cho thứ đó, rồi mốc đổi mùa (nếu bật
    "Tự đổi theo ngày"), rồi khung giờ đang dùng. Hồ sơ chưa có khung giờ
    nào của BR-25 dùng khung giờ cũ. 12 mẫu là dữ liệu cố định, chỉ để tham
    khảo; sửa mẫu là sửa bản sao trong hồ sơ (BR-25).
19. Dữ liệu sai không được biến thành dữ liệu khác. Giá trị nằm ngoài
    khoảng cho phép (thứ, số tiết, loại ngoại lệ, kiểu tuần, loại kiểm tra,
    trạng thái bài tập, kiểu lặp) thì bỏ bản ghi; thiếu hẳn khóa (dữ liệu
    cũ) thì dùng mặc định. Hai ngoại lệ có chủ đích: khối lớp ngoài 1..12
    kẹp về 1 hoặc 12, và số phút nhắc trước kẹp trong khoảng cho phép.
20. Hai hồ sơ hoặc hai môn trùng mã thì giữ bản đầu. Hai tiết trùng mã
    trong dữ liệu cũ được cấp mã mới khi nạp, giữ đủ tiết. Năm học hoặc học
    kỳ có ngày kết thúc trước ngày bắt đầu thì bỏ.
21. Thông báo quan trọng (lưu chưa được, dữ liệu cũ không đọc được, khung
    giờ hỏng đã bị bỏ) hiện thành một dải báo cố định ở đầu màn hình, kèm
    icon và nút "Đã hiểu" cao tối thiểu 44pt. Dải báo không tự tắt, chỉ mất
    khi người dùng bấm nút. VoiceOver đọc ngay khi dải báo hiện. Nhiều thông
    báo cùng lúc thì xếp hàng và hiện lần lượt, không bỏ thông báo nào. Không
    dùng hộp thoại lúc mở app. Các SnackBar xác nhận thành công ("Đã xuất",
    "Đã đổi giao diện"...) giữ nguyên vì không mang thông tin quan trọng
    (BRD 1.8).
22. Bảng nhập liệu đóng được bằng nút Hủy (đặt bên trái), vuốt xuống, chạm
    ra ngoài và phím Back. Mọi cách đóng đi qua cùng một chỗ: form chưa sửa
    thì đóng ngay; form đã sửa thì hỏi "Bỏ thay đổi?" với hai nút "Bỏ" và
    "Tiếp tục sửa". Chọn "Tiếp tục sửa" thì bảng còn nguyên chữ đã gõ. "Đã
    sửa" tính theo các ô nhập chữ trong form; form có thay đổi không phải
    chữ (chọn ngày, công tắc) có thể khai báo thêm (BRD 1.8). Hiện chưa
    form nào khai báo thêm: nếu người dùng chỉ đổi ô chọn mà không gõ chữ
    rồi vuốt xuống thì bảng đóng ngay, không hỏi. Chờ chủ dự án quyết có
    nối thêm hay không.

## 8. Yêu cầu phi chức năng cấp BRD

Các ngưỡng định lượng cụ thể sẽ được xác định trong SRS/NFR
Specification.

### 8.1. Usability

-   Các thao tác thường xuyên như xem lịch hôm nay, chuyển ngày/tuần và
    thêm tiết phải dễ tiếp cận.
-   Giao diện phù hợp nhiều độ tuổi.
-   Theme phải duy trì khả năng đọc và phân biệt trạng thái.
-   Ngôn ngữ, định dạng ngày giờ và tuần phải nhất quán.

### 8.2. Performance

-   Mở và chuyển màn hình lịch phải phản hồi nhanh với dữ liệu thông
    thường.
-   Tác vụ tạo QR, import, export và backup không được làm treo giao
    diện.
-   Tác vụ nặng cần có trạng thái tiến trình và xử lý lỗi.

### 8.3. Reliability và data integrity

-   Không mất dữ liệu khi ứng dụng đóng bất thường trong thao tác ghi.
-   Import/restore cần có cơ chế tránh ghi dữ liệu dở dang.
-   File và payload phải được kiểm tra trước khi sử dụng.
-   Có khả năng xử lý dữ liệu từ phiên bản định dạng cũ theo chính sách
    migration.
-   Dữ liệu lưu bị hỏng thì chép sang bản dự phòng trước khi app mở với dữ
    liệu rỗng, và báo người dùng bằng một dòng ở đáy màn hình. Lưu lỗi cũng
    phải báo, không im lặng.
-   Nếu lần đọc dữ liệu bị lỗi, lần ghi đầu tiên phải đọc lại trước: vẫn
    lỗi thì từ chối ghi; đọc được và có dữ liệu thì chép sang bản dự phòng
    rồi mới ghi.
-   Lời nhắc và màn Hôm nay phải tự cập nhật khi qua nửa đêm và khi app mở
    lại từ nền sau hơn một giờ.

### 8.4. Privacy và security

-   Thu thập và lưu trữ dữ liệu ở mức tối thiểu cần thiết.
-   Không yêu cầu tài khoản cho các chức năng cốt lõi.
-   Không đưa dữ liệu cá nhân không cần thiết vào payload chia sẻ.
-   Ảnh đại diện chỉ lưu trên thiết bị, không tải lên đâu và không nằm
    trong payload chia sẻ hay nội dung xuất.
-   Tên giáo viên là thông tin của người khác: mặc định không nằm trong
    payload chia sẻ; chỉ đi kèm khi người gửi bật công tắc (BR-23).
-   Kiểm tra dữ liệu nhập, giới hạn kích thước và bảo vệ trước
    file/payload lỗi.
-   Không tự động mở URL hoặc thực thi nội dung nhúng từ dữ liệu import.
-   Backup có thể chứa dữ liệu đầy đủ hơn Smart Share; cần cảnh báo
    người dùng và xác định phương án bảo vệ file trong SRS. Backup kèm
    ảnh đại diện chứa ảnh cá nhân; người dùng phải có công tắc để bỏ ảnh
    khỏi file.
### 8.5. Maintainability và extensibility

-   Có thể mở rộng danh mục môn học, loại hoạt động và theme.
-   Có versioning cho định dạng dữ liệu import/export/share.
-   Tách biệt logic nghiệp vụ khỏi presentation/theme.
-   Có khả năng mở rộng sang nền tảng khác mà không phải thiết kế lại
    toàn bộ nghiệp vụ.

### 8.6. Localization và internationalization

- Hỗ trợ đầy đủ tiếng Việt và tiếng Anh trong toàn bộ luồng chức năng
  thuộc Giai đoạn 1, bao gồm onboarding, hồ sơ, lịch, import/export,
  chia sẻ, cài đặt, thông báo và các trạng thái lỗi/rỗng.
- Tách chuỗi giao diện khỏi mã nguồn; sử dụng resource/localization
  catalog có cấu trúc và quy trình bổ sung ngôn ngữ mới.
- Không ghép chuỗi bằng cách nối các đoạn dịch tùy tiện; hỗ trợ plural,
  định dạng ngày/giờ, số và thứ tự hiển thị theo locale.
- Khi chuyển ngôn ngữ, dữ liệu do người dùng nhập phải được giữ nguyên.
- Các chuỗi dài ở tiếng Việt/tiếng Anh phải được kiểm tra tràn chữ,
  xuống dòng và co giãn trên các kích thước màn hình được hỗ trợ.
- Ngôn ngữ nội dung thông báo và widget phải tuân theo lựa chọn ngôn ngữ
  ứng dụng hoặc quy tắc được đặc tả rõ trong SRS.

### 8.7. Accessibility

-   Đảm bảo độ tương phản và kích thước chữ phù hợp.
-   Không dùng màu sắc làm tín hiệu duy nhất để phân biệt môn học/trạng
    thái.
-   Hỗ trợ cỡ chữ hệ thống trong giới hạn thiết kế.
-   Các thành phần tương tác có nhãn truy cập phù hợp.
-   Vùng chạm tối thiểu 44×44 pt. Chức năng ảnh đại diện (BR-21) phải
    dùng được với VoiceOver và Dynamic Type. Các màn hình mới của BR-22,
    BR-23, BR-24, BR-25 cũng phải đạt vùng chạm này, có nhãn VoiceOver và co giãn
    theo Dynamic Type.
-   Nút ở thanh tiêu đề có chữ ngắn cạnh icon khi đủ chỗ (ví dụ "Chép
    ngày", "Lịch thi"). Chữ to từ 1,5 lần trở lên thì quay về nút chỉ có
    icon để thanh tiêu đề không tràn; tooltip và nhãn VoiceOver vẫn là câu
    đầy đủ.
-   Thanh thẻ dưới không đặt chiều cao cố định: cao dần theo cỡ chữ, tối
    đa 1,3 lần như nhãn của nó.
-   Nhãn VoiceOver của nút tích (bài tập, đồ dùng) có tên mục được tích.
    Ô ngày ở màn Hôm nay đọc đủ ngày.
-   Tiêu đề trang (Lịch học, Việc cần làm, Khác) không bị bóp nhỏ hơn chữ
    thân bài khi chữ hệ thống lớn. Thứ tự: vừa một dòng thì giữ 30pt; thu
    nhẹ để giữ một dòng, không dưới 26pt (ở cỡ chữ thường tiêu đề trông
    giống hệt bản cũ); chữ lớn thì xuống 2 dòng (hiếm khi 3 dòng, ở màn 320pt với chữ x3), ngắt theo từ, tiêu
    đề nhiều từ không nhỏ hơn 20pt (trước khi nhân hệ số chữ hệ thống),
    luôn lớn hơn chữ thân bài 17pt. Chỉ khi một từ đơn không vừa chiều
    ngang thì mới thu nhỏ dưới mức đó, và không gãy giữa chữ. Đo ở màn rộng
    320, 375, 430pt và chữ x1, x2, x3, x3,12 (BRD 1.8). Còn sót: từ đơn rất
    dài như "Schedule" ở màn 320pt với chữ x3 vẫn nhỏ hơn chữ thân bài
    (khoảng 0,8 lần), vì không được gãy giữa chữ. Không tệ hơn bản cũ.
-   Khi máy bật "Tăng độ tương phản": đường kẻ và viền thẻ đậm lên, đạt
    ít nhất 3:1 so với cả nền thẻ và nền trang ở cả 3 theme, sáng và tối;
    chữ phụ dùng màu chữ chính. Các màu còn lại của theme giữ nguyên.
    Khi máy bật "Giảm chuyển động": đổi theme tức thì (không chuyển mượt).
    (Hiệu ứng lấp lánh khi chạm đã bỏ hẳn ở BRD 1.10, không còn phụ thuộc
    cài đặt này.) Hai cài đặt này được đọc lại khi người dùng đổi lúc app
    đang mở (BRD 1.8).
-   Màu nhấn của theme chỉ dùng cho thứ bấm được (tab đang chọn, nút, chữ
    liên kết như "Xem tuần"). Chữ trạng thái không bấm được, như dòng
    "Đang học: ..." ở thẻ Trang chủ hay nhãn "Đang dùng" của năm học, dùng
    màu chữ thường. Không dùng một màu cho hai nghĩa khác nhau (BRD 1.10).
-   Công tắc (Switch) và hộp xác nhận (xóa, thay thế, khôi phục) thích ứng
    theo nền tảng: iPhone và iPad vẽ kiểu iOS, nền tảng khác vẽ kiểu
    Material. Công tắc bật trên iOS vẫn mang màu chủ đạo của theme (đạt 3:1
    so với nền thẻ). Hộp xác nhận kiểu iOS luôn có nút Hủy bên trái, nút xóa
    không phải nút mặc định, chạm ra ngoài hộp là Hủy; chữ hai nút đạt 4,5:1
    trên nền xấu nhất của hộp (nền hộp iOS bán trong suốt và làm mờ phía sau, trái nguyên tắc "nền đặc, không blur"; chờ chủ sản phẩm quyết). Hộp có ô nhập,
    bộ chọn giờ hoặc danh sách chọn vẫn là hộp Material (BRD 1.10).
-   Chạm không có hiệu ứng gợn sóng kiểu Android. Phản hồi khi nhấn giữ là
    một lớp màu nhẹ (8% màu chữ) phủ lên dòng đang nhấn; chữ trên lớp phủ
    vẫn đạt 4,5:1 ở cả 6 bảng màu (BRD 1.10).
-   Icon tab "Khác" rỗng khi không chọn, đặc khi chọn, như ba tab còn lại
    (BRD 1.10).

## 9. Ngoài phạm vi đã chốt của Giai đoạn 1

Các nội dung sau không được mặc định là có trong phạm vi nếu chưa có
quyết định bổ sung:

-   Backend tập trung để lưu trữ hoặc đồng bộ dữ liệu.
-   Central database cho Smart Share.
-   Tài khoản người dùng và đăng nhập bắt buộc.
-   Đồng bộ tự động nhiều thiết bị qua cloud.
-   Thu hồi hoặc cập nhật từ xa một Smart Share URL đã phát hành.
-   Quản lý trường học/lớp học tập trung hoặc cổng quản trị giáo viên.
-   Mạng xã hội, chat hoặc cộng đồng người dùng.
-   Hệ thống quản lý học tập đầy đủ (LMS).
-   Chấm điểm tự động hoặc tích hợp hệ thống điểm của trường.
-   Phân tích học lực nâng cao.
-   Mua bán theme hoặc marketplace theme.
-   Tải và thực thi code giao diện tùy ý từ Internet.

Các nội dung này có thể được xem xét cho giai đoạn sau, nhưng không tự
động nằm trong baseline Giai đoạn 1.

## 10. Tiêu chí nghiệm thu cấp nghiệp vụ

Giai đoạn 1 chỉ được xem là đáp ứng BRD khi các nhóm năng lực sau được
triển khai và kiểm thử theo SRS đã được phê duyệt:

1.  Người dùng tạo và quản lý được hồ sơ cho các cấp học lớp 1--12.
2.  Người dùng tạo, xem và chỉnh sửa được thời khóa biểu theo ngày/tuần.
3.  Ứng dụng xử lý đúng lịch ngoại lệ, tuần A/B hoặc chẵn/lẻ, ngày nghỉ
    và lịch học bù theo cấu hình.
4.  Người dùng quản lý được bài tập, kiểm tra và lịch cá nhân.
5.  Người dùng quản lý được danh sách sách vở/đồ dùng cần chuẩn bị.
6.  Người dùng cấu hình được nhắc nhở và xem thông tin nhanh qua widget
    trong phạm vi nền tảng hỗ trợ.
7.  Người dùng nhập được dữ liệu từ các phương thức đã được đặc tả, có
    preview và xác nhận.
8.  Smart Share tạo được URL/QR tự chứa payload và website tĩnh hiển thị
    preview theo chính sách đã chốt.
9.  Offline Share hỗ trợ QR, chuỗi mã và file theo giới hạn kỹ thuật đã
    đặc tả.
10. Người dùng xuất được ảnh/PDF phục vụ xem và in.
11. Người dùng backup, restore và chuyển được dữ liệu theo phạm vi dữ
    liệu đã xác định.
12. Người dùng chọn và áp dụng được theme; lựa chọn theme được lưu đúng
    phạm vi hồ sơ.
13. Người dùng có thể sử dụng đầy đủ giao diện tiếng Việt và tiếng Anh;
    chuyển ngôn ngữ không làm thay đổi dữ liệu nghiệp vụ đã nhập.
14. Bộ demo/screenshot sử dụng thống nhất hồ sơ Hoàng Thu Hương, lớp 10I,
    THPT Triệu Quang Phục và nhận diện thương hiệu iHuou.
15. Có thể bổ sung theme mới bằng cấu hình/tài nguyên theo kiến trúc đã
    thiết kế mà không làm thay đổi logic nghiệp vụ.
16. Các thao tác import, restore, thay thế và xóa dữ liệu đều có xác
    nhận phù hợp và không gây mất dữ liệu ngoài ý muốn.
17. Người dùng đặt, thay và xóa được ảnh đại diện riêng cho từng hồ sơ
    qua bộ chọn ảnh của hệ điều hành, không cần cấp quyền Thư viện ảnh.
    Ảnh chỉ lưu trên thiết bị, đi theo file sao lưu khi người dùng bật
    công tắc, và không bao giờ có trong nội dung chia sẻ hay xuất
    (BR-21).
18. Người dùng có nhiều đợt thời khóa biểu "áp dụng từ ngày" trong một hồ
    sơ; mỗi ngày hiển thị, nhắc nhở và xuất đúng đợt có hiệu lực của
    ngày đó (BR-22).
19. Người dùng ghi giáo viên theo từng tiết, kể cả một môn có nhiều giáo
    viên; chia sẻ chỉ kèm tên giáo viên khi người gửi bật (BR-23).
20. Người dùng chọn nhanh một kiểu ra chơi và vẫn sửa được từng tiết
    (BR-24), khi hồ sơ chưa dùng Khung giờ theo trường.
21. Người dùng chọn được một trong 12 mẫu khung giờ theo cấp, miền và mùa,
    xem trước cả ngày học, tùy chỉnh bản sao, đổi mùa theo ngày và gán khung
    giờ riêng cho từng thứ; tiết học đã xếp không bị đổi (BR-25).

## 11. Các điểm cần AI team làm rõ trong tài liệu tiếp theo

BRD này xác lập phạm vi nghiệp vụ, nhưng một số quy tắc cần được chốt ở
PRD/SRS trước khi code:

  -----------------------------------------------------------------------
  Chủ đề                              Nội dung cần đặc tả
  ----------------------------------- -----------------------------------
  Lịch học                            Quy tắc lặp, tuần A/B, tuần
                                      chẵn/lẻ, mốc tính tuần và xung đột
                                      lịch

  Năm học                             Chuyển lớp, chuyển năm học, lưu trữ
                                      và xem dữ liệu lịch sử

  Lịch ngoại lệ                       Thứ tự ưu tiên giữa lịch gốc, ngày
                                      nghỉ, học bù và thay đổi một phần

  Môn học                             Danh mục mặc định theo cấp học và
                                      khả năng tùy biến

  OCR                                 Định dạng ảnh hỗ trợ, chất lượng
                                      nhận diện, xử lý kết quả không chắc
                                      chắn

  Smart Share                         Schema payload, giới hạn URL/QR,
                                      website tĩnh, Universal Links và
                                      fallback

  Offline Share                       Giới hạn QR, mã dài, định dạng file
                                      và tương thích phiên bản

  Backup/restore                      Phạm vi dữ liệu, merge/replace, mã
                                      hóa file và xử lý xung đột

  Theme                               Token hệ thống, cấu trúc theme
                                      package, font/icon/asset, fallback
                                      và version compatibility

  Notification                        Quy tắc lịch nhắc, múi giờ, quyền
                                      thông báo và xử lý thay đổi lịch

  Widget                              Nội dung, kích thước và giới hạn
                                      cập nhật theo nền tảng

  Localization                        Quy tắc chọn ngôn ngữ, fallback,
                                      locale cho ngày/giờ, plural và
                                      nội dung thông báo/widget

  Brand/UI assets                     Quy chuẩn mascot iHuou, logo,
                                      cách dùng tagline và bộ screenshot
                                      theo từng ngôn ngữ

  Ảnh đại diện hồ sơ                  Khung cắt, chất lượng ảnh, xử lý
                                      ảnh lỗi, ảnh trong file sao lưu,
                                      quy tắc loại trừ khỏi chia sẻ

  Đợt thời khóa biểu                  Cách chọn đợt có hiệu lực cho một
                                      ngày, tuần giao nhau giữa hai đợt,
                                      xóa đợt, nhắc nhở và chia sẻ theo
                                      đợt, khóa dữ liệu `from` và
                                      `editions`, tương thích dữ liệu cũ

  Giáo viên theo tiết                 Bảng giáo viên trong mã chia sẻ,
                                      tương thích với ứng dụng bản cũ,
                                      gợi ý tên, nội dung màn xem trước
                                      khi mã có giáo viên

  Kiểu ra chơi                        Danh sách mẫu, cách áp cho cả hai
                                      buổi, nhắc nhở sau khi đổi giờ,
                                      câu chữ nói rõ đây là gợi ý

  Khung giờ theo trường               Thứ tự chọn khung giờ của một ngày
                                      (theo thứ, theo mùa, đang dùng),
                                      mốc đổi mùa qua năm mới, tiết đã
                                      xếp không còn giờ khi áp mẫu ít tiết
  -----------------------------------------------------------------------

AI team không được tự ý thay đổi các quyết định đã chốt tại Mục 4. Nếu
phát hiện mâu thuẫn hoặc yêu cầu không khả thi, phải ghi nhận thành câu
hỏi/đề xuất thay đổi để chủ sản phẩm phê duyệt.

## 12. Hướng dẫn bàn giao cho AI team

Dựa trên BRD này, AI team thực hiện theo thứ tự:

1.  Rà soát tính đầy đủ và nhất quán của BRD; lập danh sách ambiguity,
    dependency, risk và câu hỏi cần chủ sản phẩm quyết định.
2.  Xây dựng PRD và phân loại MVP/Phase 1.1/Phase 2 nếu cần, nhưng không
    tự loại bỏ chức năng khỏi phạm vi BRD.
3.  Xây dựng SRS với FR/NFR có mã định danh, precondition, trigger, main
    flow, alternate flow, exception flow và acceptance criteria.
4.  Xây dựng UI/UX Specification, user journey, screen inventory và
    design system; đặc biệt phải thể hiện nhiều nhóm tuổi/đối tượng, hệ thống theme mở
    rộng, song ngữ Việt/Anh và bộ screenshot demo dùng hồ sơ Hoàng Thu
    Hương -- 10I -- THPT Triệu Quang Phục.
5.  Xây dựng Data Model và Data Dictionary, bao gồm versioning,
    migration, backup/restore và import/export.
6.  Xây dựng Technical Design cho local-first architecture, Smart Share
    serverless, Offline Share, static website và Theme Engine.
7.  Xây dựng Test Plan/Test Cases bao phủ nghiệp vụ, dữ liệu biên, lỗi
    import/export, tương thích phiên bản, accessibility và nhiều theme, hai ngôn ngữ Việt/Anh, locale/date-time và tính nhất
    quán của dữ liệu demo trên screenshot.
8.  Không bắt đầu triển khai các phần có ambiguity ảnh hưởng dữ liệu
    hoặc kiến trúc trước khi có quyết định được ghi nhận.

### Nguyên tắc bàn giao

-   Mỗi yêu cầu nghiệp vụ phải truy vết được tới một hoặc nhiều yêu cầu
    trong SRS và test case.
-   Các quyết định sản phẩm đã chốt phải được bảo toàn.
-   Không tự thêm backend hoặc dịch vụ tập trung trái với kiến trúc
    Smart Share đã chọn.
-   Không coi Smart Share là backup.
-   Không coi Preview Only là cơ chế bảo mật.
-   Không giới hạn theme theo giới tính hoặc cấp học.
-   Không hardcode kiến trúc chỉ cho một số theme ban đầu.
-   Không coi khung giờ mặc định hay các kiểu ra chơi là quy định của Bộ
    Giáo dục và Đào tạo (BR-24). 12 mẫu khung giờ theo trường cũng chỉ là
    mẫu tham khảo (BR-25).
-   Không gửi tên giáo viên trong chia sẻ nếu người gửi chưa tự bật
    (BR-23).
-   Mọi yêu cầu mới của chủ sản phẩm phải được ghi vào BRD cùng đợt với
    việc sửa code, kèm một dòng trong bảng "Lịch sử thay đổi" (quyết định
    ngày 03/12/2026).

## Phụ lục A. Dữ liệu mẫu chuẩn: thời khóa biểu lớp 10I

Phụ lục này là dữ liệu mẫu chuẩn cho demo, screenshot, test và hồ sơ xem
thử (DEC-13). Hồ sơ vẫn là **Hoàng Thu Hương, lớp 10I, THPT Triệu Quang
Phục**. Thời khóa biểu lấy từ ảnh một thời khóa biểu thật của một lớp 10,
ghi "Áp dụng từ ngày 09/11/2026". Chủ sản phẩm đã đồng ý giữ đúng tên giáo
viên viết tắt như trong ảnh. Phụ lục này thay danh sách môn và tiết mẫu cũ
của các bản BRD trước.

Đây vẫn là dữ liệu minh họa. Không coi là dữ liệu của người dùng thật, và
tên giáo viên viết tắt không dùng để nhận diện ai.

### A.1. Buổi sáng (5 tiết). Ô "—" là không có tiết

| Tiết | Thứ 2 | Thứ 3 | Thứ 4 | Thứ 5 | Thứ 6 |
|---|---|---|---|---|---|
| 1 | Chào cờ - N.Dung | Địa - Đinh | Sinh - T.Hương | Anh - N.Dung | Lý - K.Anh |
| 2 | Lý - K.Anh | Sinh - T.Hương | QPAN - Tuyền | Anh - N.Dung | GDTC - N.Hào |
| 3 | Hóa - Hà | Văn - D.Hiếu | GDĐP - Q.Vân | Địa - Đinh | Hóa - Hà |
| 4 | Toán - P.Anh | Văn - D.Hiếu | Toán - Điền | Toán - P.Anh | Sinh - N.Hiếu |
| 5 | Toán - P.Anh | — | — | — | SHL - N.Dung |

### A.2. Buổi chiều (khung 5 tiết, chỉ dùng tối đa 3)

| Tiết | Thứ 2 | Thứ 3 | Thứ 4 | Thứ 5 | Thứ 6 |
|---|---|---|---|---|---|
| 1 | — | Sinh CĐHT - T.Hương | Hóa CĐHT - Hà | — | — |
| 2 | — | Văn - D.Hiếu | HĐTN - Thi | — | — |
| 3 | — | GDTC - N.Hào | Anh - N.Dung | — | — |
| 4 | — | — | — | — | — |
| 5 | — | — | — | — | — |

### A.3. Điều rút ra cho yêu cầu nghiệp vụ

-   Mỗi ô ghi "Môn - Giáo viên": giáo viên gắn theo tiết (BR-23).
-   Một môn có hai giáo viên trong cùng lớp: Toán (P.Anh, Điền), Sinh
    (T.Hương, N.Hiếu). Một giáo viên dạy nhiều môn hoặc hoạt động: N.Dung
    (Anh, Chào cờ, SHL), T.Hương (Sinh, Sinh CĐHT), Hà (Hóa, Hóa CĐHT).
-   Chào cờ, SHL và HĐTN không phải môn học thường, nhưng nằm trong danh mục
    gợi ý vì có trong thời khóa biểu thật (BR-03). Chuyên đề học tập (Sinh
    CĐHT, Hóa CĐHT) không có trong danh mục gợi ý; người dùng tự thêm.
-   Môn mới trong danh mục gợi ý cho THCS và THPT: Giáo dục địa phương
    (GDĐP), Chào cờ, Sinh hoạt lớp (SHL).
-   Tên môn viết tắt như học sinh vẫn viết: Lý, Văn, Anh, Địa, Sinh, Hóa,
    Toán, GDTC, QPAN, GDĐP, CĐHT.
-   Thứ Ba, thứ Tư, thứ Năm không có tiết 5 buổi sáng: học sinh tan học
    sớm, đó không phải tiết trống cần điền.
-   Buổi chiều chỉ có tiết vào thứ Ba và thứ Tư, tối đa 3 tiết, dù khung
    giờ có 5 tiết. Số tiết của khung giờ và số tiết đã xếp là hai thứ khác
    nhau (BR-02, BR-24).
-   Tiêu đề "Áp dụng từ ngày 09/11/2026" là đợt thời khóa biểu (BR-22).
-   Ảnh không in giờ vào tiết. Giờ học là của trường và do người dùng
    đặt trong "Khung giờ các tiết" hoặc chọn mẫu (BR-24).

### A.4. Cách dữ liệu mẫu dùng bảng này

-   Hồ sơ mẫu có 15 môn (đủ các môn trong bảng): Toán, Ngữ văn (Văn), Tiếng
    Anh (Anh), Vật lí (Lý), Hóa học (Hóa), Sinh học (Sinh), Địa lí (Địa),
    Giáo dục thể chất (GDTC), Giáo dục quốc phòng và an ninh (QPAN), Giáo dục
    địa phương (GDĐP), Hoạt động trải nghiệm (HĐTN), Chào cờ, Sinh hoạt lớp
    (SHL), Chuyên đề học tập Sinh học (Sinh CĐHT), Chuyên đề học tập Hóa học
    (Hóa CĐHT).
-   Tên viết tắt của môn lưu thành tên viết tắt của môn trong hồ sơ.
-   Bảng có 22 tiết buổi sáng và 6 tiết buổi chiều, tổng 28 tiết. Mỗi tiết
    mang giáo viên riêng của tiết đó.
-   Hồ sơ mẫu có một đợt duy nhất (đợt đầu): `lib/data/sample_data.dart` không
    đặt ngày áp dụng cho tiết nào (kiểm lúc viết, 02/12/2026). Ngày 09/11/2026
    chỉ là tiêu đề của bảng gốc, không thành ngày bắt đầu của một đợt.
-   Bài tập, lịch kiểm tra, lịch riêng, đồ dùng của hồ sơ mẫu giữ như các
    bản trước và vẫn là dữ liệu giả lập.

------------------------------------------------------------------------

**Kết thúc BRD -- Version 1.17, Giai đoạn 1**
