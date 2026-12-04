> **Danh sách giao việc dịch cũ, không còn dùng.** Các khóa này đã được xử lý hoặc dọn
> khỏi `lib/l10n/*.arb`. Nguồn đúng hiện nay là `app_vi.arb` và `app_en.arb`. Giữ file
> để tra lịch sử, đừng làm theo.

# Khóa l10n còn thiếu — nhóm màn hình Cài đặt

Các khóa dưới đây được dùng trong `settings_screen.dart`, `periods_screen.dart`
và `school_year_screen.dart` nhưng **chưa có** trong `lib/l10n/app_vi.arb` /
`lib/l10n/app_en.arb`. Agent đang giữ hai file `.arb` thêm giúp rồi chạy
`flutter gen-l10n`.

## Cài đặt — phân biệt mức ứng dụng và mức hồ sơ (BR-13)

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `settingsGeneralHelp` | Áp dụng cho cả máy, mọi hồ sơ đều giống nhau. | Applies to the whole device, for every profile. |
| `settingsProfileSectionHelp` | Chỉ áp dụng cho hồ sơ đang mở. Hồ sơ khác giữ lựa chọn riêng. | Applies only to the profile you have open. Other profiles keep their own choices. |

## Khung giờ các tiết

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `periodsAdd` | Thêm tiết vào buổi này | Add a period to this part of the day |
| `periodsDeleteTitle` | Xóa tiết {index}? | Delete period {index}? |
| `periodsDeleteBody` | Khung giờ của tiết này bị xóa. Môn đã xếp vào tiết đó vẫn còn trong thời khóa biểu nhưng không còn giờ học. | The bell time for this period is removed. Lessons placed in it stay in the timetable but no longer have a time. |

`periodsDeleteTitle` có placeholder:

```json
"@periodsDeleteTitle": {
  "placeholders": { "index": { "type": "int" } }
}
```

## Năm học và học kỳ (BR-14, BRD quy tắc 7.3)

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `yearDeleteTitle` | Xóa năm học này? | Delete this school year? |
| `yearDeleteBody` | Chỉ năm học này và các học kỳ của nó bị xóa. Thời khóa biểu, bài tập và lịch kiểm tra bạn đã ghi vẫn còn nguyên. | Only this school year and its terms are removed. The timetable, homework and exams you entered are kept. |
| `yearTermDeleteTitle` | Xóa học kỳ này? | Delete this term? |
| `yearTermDeleteBody` | Học kỳ bị xóa khỏi năm học. Dữ liệu học tập trong khoảng thời gian đó vẫn còn. | The term is removed from the school year. Your study data for those dates is kept. |
| `yearTermEmpty` | Chưa chia học kỳ. | No terms yet. |

## Ghi chú

- `settingsScreen` điều hướng tới `RemindersScreen` trong
  `lib/screens/reminders_screen.dart`. File đó thuộc agent khác; nếu chưa có thì
  `flutter analyze` sẽ báo thiếu import.
