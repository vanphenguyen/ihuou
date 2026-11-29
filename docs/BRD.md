# BUSINESS REQUIREMENTS DOCUMENT (BRD)

## Ứng dụng quản lý thời khóa biểu và học tập cho học sinh phổ thông

  -----------------------------------------------------------------------
  Thuộc tính                          Giá trị
  ----------------------------------- -----------------------------------
  Tên tài liệu                        Business Requirements Document --
                                      BRD

  Sản phẩm                            Ứng dụng quản lý thời khóa biểu và
                                      học tập

  Phiên bản                           1.1 -- Giai đoạn 1

  Trạng thái                          Baseline cập nhật: thương hiệu, song ngữ
                                      và dữ liệu demo UI/UX

  Ngày lập                            29/11/2026

  Đối tượng bàn giao                  BA, Product Designer, AI Developer,
                                      QA

  Nền tảng định hướng                 iOS-first; kiến trúc cần tránh khóa
                                      chặt vào một nền tảng
  -----------------------------------------------------------------------

------------------------------------------------------------------------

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
| App Name đề xuất | iHuou - Thời khóa biểu | iHuou - School Planner |
| Subtitle đề xuất | Lịch học, bài tập & kiểm tra | Timetable, Homework & Exams |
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

Giai đoạn 1 gồm 20 nhóm chức năng nghiệp vụ dưới đây. Đây là các nhóm
chức năng trong phạm vi BRD, chưa khẳng định mỗi nhóm phải là một module
code độc lập.

### BR-01. Quản lý hồ sơ học sinh

-   Tạo, xem, sửa và xóa hồ sơ học sinh.
-   Khai báo cấp học, khối/lớp, trường và năm học.
-   Hỗ trợ nhiều hồ sơ học sinh trên một thiết bị.
-   Chuyển đổi hồ sơ đang sử dụng.
-   Dữ liệu và cấu hình nghiệp vụ của từng hồ sơ phải được phân tách.
-   Có thể quản lý hồ sơ cho con dưới góc nhìn phụ huynh.
-   Không bắt buộc nhập tên thật; các trường dữ liệu cá nhân cần được
    cân nhắc theo nguyên tắc tối thiểu hóa dữ liệu.

### BR-02. Quản lý thời khóa biểu

-   Tạo và quản lý thời khóa biểu theo hồ sơ học sinh.
-   Xem theo ngày và theo tuần.
-   Hiển thị buổi học, tiết học, giờ bắt đầu/kết thúc.
-   Hiển thị môn học và các thông tin bổ trợ như giáo viên, phòng học
    nếu có.
-   Hỗ trợ cấu hình số tiết, thời lượng tiết, giờ nghỉ và buổi học.
-   Cho phép thêm, sửa, xóa hoặc di chuyển tiết học.
-   Hỗ trợ sao chép lịch giữa các ngày/tuần khi phù hợp.
-   Thể hiện rõ tiết trống, tiết nghỉ và lịch đã thay đổi.
-   Không giả định mọi trường đều có cùng số tiết hoặc cùng khung giờ.

### BR-03. Quản lý môn học

-   Có danh sách môn học gợi ý theo cấp học.
-   Cho phép thêm môn học tùy chỉnh.
-   Sửa tên, màu nhận diện và thông tin môn học.
-   Có thể khai báo giáo viên và phòng học.
-   Một môn học có thể được sử dụng ở nhiều tiết học.
-   Không khóa cứng danh mục môn học theo một chương trình duy nhất.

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
-   Có thể tạo nhắc nhở trước thời điểm kiểm tra.

### BR-07. Nhắc nhở và thông báo

-   Nhắc tiết học sắp diễn ra.
-   Nhắc lịch học ngày hôm sau.
-   Nhắc bài tập sắp đến hạn.
-   Nhắc lịch kiểm tra/thi.
-   Nhắc lịch học bù hoặc thay đổi lịch.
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
-   Loại bỏ các trường dữ liệu riêng tư không được phép chia sẻ.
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
-   Nếu nội dung vượt khả năng QR, ứng dụng phải đề xuất file hoặc
    phương thức khác; không giả định mọi thời khóa biểu đều vừa trong
    một QR.

### BR-12. Xuất và in thời khóa biểu

-   Xuất PNG/JPG.
-   Xuất PDF.
-   Chọn phạm vi xuất theo ngày/tuần hoặc phạm vi được hỗ trợ.
-   Bố cục phù hợp màn hình và in giấy.
-   Hiển thị rõ môn học, tiết học và giờ học.
-   Có tùy chọn đưa QR chia sẻ vào ảnh/PDF.
-   Nội dung xuất phải phản ánh đúng lịch đã điều chỉnh và hồ sơ đang
    chọn.

### BR-13. Cài đặt và tùy chỉnh chung

-   Cấu hình ngày đầu tuần.
-   Cấu hình buổi học và tiết học.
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

### BR-19. Sao lưu, khôi phục và chuyển thiết bị

-   Cho phép xuất bản sao dữ liệu ứng dụng/hồ sơ theo định dạng được hỗ
    trợ.
-   Cho phép nhập/khôi phục từ bản sao lưu.
-   Hỗ trợ chuyển dữ liệu sang thiết bị khác thông qua file hoặc cơ chế
    chia sẻ dữ liệu phù hợp.
-   Phạm vi dữ liệu cần xem xét gồm hồ sơ, môn học, thời khóa biểu, lịch
    ngoại lệ, bài tập, lịch kiểm tra, lịch cá nhân, danh sách đồ dùng,
    cấu hình và theme preference.
-   Có bước xem trước nội dung và xác nhận trước khi khôi phục/nhập.
-   Có phương án xử lý trùng lặp và xung đột dữ liệu.
-   Không tự ghi đè toàn bộ dữ liệu hiện có khi chưa được người dùng xác
    nhận.
-   Phân biệt rõ backup/restore toàn bộ dữ liệu với Smart Share chỉ chia
    sẻ thời khóa biểu.
-   Vì không có backend đồng bộ, người dùng chịu trách nhiệm lưu giữ
    file backup ở nơi an toàn.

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

1.  Dữ liệu phải được phân tách theo hồ sơ học sinh.
2.  Xóa một hồ sơ phải có xác nhận và cảnh báo về dữ liệu liên quan.
3.  Dữ liệu của năm học cũ không bị xóa chỉ vì tạo năm học mới.
4.  Lịch ngoại lệ phải có phạm vi áp dụng; không làm thay đổi mẫu lịch
    gốc ngoài ý muốn.
5.  Tuần A/B và tuần chẵn/lẻ phải có mốc xác định rõ ràng.
6.  Import phải có bước kiểm tra và preview trước khi ghi dữ liệu.
7.  Các chức năng chia sẻ chỉ xuất đúng trường dữ liệu được cho phép.
8.  Smart Share không đưa thông tin nhận diện cá nhân của học sinh vào
    payload.
9.  Preview Only không đồng nghĩa với mã hóa hoặc bảo mật dữ liệu.
10. Theme chỉ ảnh hưởng cách trình bày, không ảnh hưởng nghiệp vụ hoặc
    dữ liệu.
11. Các thao tác xóa, thay thế hoặc khôi phục dữ liệu diện rộng phải có
    xác nhận.
12. Ứng dụng phải xử lý được dữ liệu không hợp lệ, file hỏng và phiên
    bản dữ liệu không được hỗ trợ bằng thông báo rõ ràng.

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

### 8.4. Privacy và security

-   Thu thập và lưu trữ dữ liệu ở mức tối thiểu cần thiết.
-   Không yêu cầu tài khoản cho các chức năng cốt lõi.
-   Không đưa dữ liệu cá nhân không cần thiết vào payload chia sẻ.
-   Kiểm tra dữ liệu nhập, giới hạn kích thước và bảo vệ trước
    file/payload lỗi.
-   Không tự động mở URL hoặc thực thi nội dung nhúng từ dữ liệu import.
-   Backup có thể chứa dữ liệu đầy đủ hơn Smart Share; cần cảnh báo
    người dùng và xác định phương án bảo vệ file trong SRS.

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

------------------------------------------------------------------------

**Kết thúc BRD -- Version 1.1, Giai đoạn 1**
