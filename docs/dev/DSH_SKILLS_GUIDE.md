# Skill UI/UX và ASO cài vào DSH

Tài liệu này ghi rõ hai bộ skill đã cài vào **DeepSeek Harness (DSH)** của máy này để
phục vụ phát triển và nộp iHuou lên App Store. Đọc trước khi nhờ AI review giao diện
hay tối ưu trang store.

## Trạng thái

- **Đã cài toàn profile** (mọi session DSH đều dùng được, không riêng dự án iHuou).
- Nguồn skill nằm ở `C:\Users\phenv\.dsh\skills\`.
- Không đụng pipeline chụp ảnh hiện tại (`tool/screenshots_test.dart` + `make_store_shots.py`).

## DSH nạp skill từ đâu

DSH đọc skill từ các thư mục sau (thứ tự ưu tiên giảm dần):

| Ưu tiên | Vị trí | Ghi chú |
|---|---|---|
| 1 | `<dự án>/.dsh/skills` | Theo dự án (iHuou chưa có `.git` nên root = cwd) |
| 2 | `<dự án>/.agents/skills` | Theo dự án |
| 3 | `customSkillDirs` | Cấu hình riêng |
| 4 | `~/.dsh/skills` | **Toàn profile — đang dùng** |
| 5 | `~/.agents/skills` | Toàn profile |

Không phải `.claude/skills/`. Nếu nhìn hướng dẫn gốc của repo bảo cài vào `.claude/skills/`,
bỏ qua — DSH không đọc chỗ đó.

Để dùng skill trong DSH phải bật 2 plugin (đã bật):
- `@deepseek-ai/dsh-skill-filesystem` — quét thư mục skill trên đĩa.
- `@deepseek-ai/dsh-tool-skill` — đưa skill vào danh sách skill của agent.

## 2 bộ skill đã cài

### 1. `apple-design` — review UI/UX theo Apple HIG

- Nguồn: `dickwu/apple-design-skill` (MIT).
- Nằm tại `~/.dsh/skills/apple-design/`.
- Làm gì: reviewer giao diện bám **Apple Human Interface Guidelines** (123 trang HIG nhúng sẵn),
  dịch chuẩn Apple sang ngôn ngữ Flutter. Review qua 5 lăng kính: Accessibility, Platform
  conventions, Visual design/craft, Interaction, Content & writing.
- **Khi nào dùng**: trước khi nộp App Store, trên code hoặc ảnh giao diện iHuou.
- Cách dùng trong DSH: nhắn kiểu
  *"Review giao diện màn hình chính của iHuou theo Apple HIG"* — skill tự kích hoạt theo tên.
  Hoặc gọi trực tiếp tên `apple-design`.
- Giá trị với iHuou: kiểm tra vùng chạm 44pt, Dynamic Type, contrast, layout iPad không bị
  kéo giãn, 3 giao diện sáng/tối — khớp rủi ro bị từ chối trong `docs/APP_STORE.md`.

### 2. `aso-*` — tối ưu listing App Store (40 skill con)

- Nguồn: `appeeky/aso-skills` (MIT).
- Nằm tại `~/.dsh/skills/<tên-skill>/` (40 thư mục).
- Làm gì: ASO audit, keyword research, metadata optimization, competitor analysis, và nhiều
  skill phụ (review, icon, localization, rejection-recovery...).
- **Entry point**: dùng `aso-router` trước — nó tự chuyển câu hỏi tới đúng skill con.
- **Khi nào dùng**: chủ yếu **sau khi nộp store** để tối ưu listing, hoặc chuẩn bị listing
  trước khi nộp. Riêng `screenshot-optimization` và `app-rejection-recovery` dùng được ở
  giai đoạn chuẩn bị nộp.
- Cách dùng trong DSH: nhắn kiểu
  *"Chạy ASO audit cho iHuou"* hoặc *"Tối ưu title/subtitle cho iHuou"*.

## Thứ tự dùng khuyến nghị cho iHuou

```
Giai đoạn chuẩn bị nộp:
  1. apple-design        → sửa UI/UX đúng HIG trước
  2. aso-router          → tối ưu metadata/listing trước khi điền App Store Connect
  3. (screenshot giữ pipeline ảnh thật hiện tại)

Sau khi đã lên store:
  4. aso-audit           → kiểm tra sức khỏe listing
  5. keyword-research    → chọn từ khóa
  6. app-rejection-recovery → nếu bị Apple từ chối, dựng trả lời
```

## Lưu ý

- **`aso-*` phụ thuộc API trả phí** cho dữ liệu thật (keyword volume, đối thủ): cần key
  Appeeky, và `asc-metrics` cần gói Indie ~$8/tháng + sync App Store Connect. Chạy
  **không cần API** vẫn được (dùng kiến thức ASO chung). Khuyến nghị dùng miễn phí trước,
  trả phí chỉ khi app đã lên store.
- **`apple-design` dùng miễn phí**, không cần API.
- Cập nhật skill khi repo gốc đổi:
  ```powershell
  git -C "$env:USERPROFILE\.dsh\skills\apple-design" pull
  git -C "$env:USERPROFILE\.dsh\skills" fetch   # aso cần pull từng thư mục
  ```
- Muốn cập nhật HIG trong `apple-design`: `node scripts/pull-hig.mjs` (Node 18+, chạy trong
  thư mục skill). Hiếm khi cần.

## Nếu skill không xuất hiện

- Kiểm tra 2 plugin còn bật: DSH > Cài đặt (Settings) > Plugins, tìm
  `dsh-skill-filesystem` và `dsh-tool-skill`.
- Kiểm tra file `SKILL.md` còn ở `~/.dsh/skills/<tên>/SKILL.md`.
- Skill chỉ load **theo yêu cầu** (khi dùng), không hiện danh sách đầy đủ trong mọi lúc.
