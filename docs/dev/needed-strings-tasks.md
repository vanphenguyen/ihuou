> **Danh sách giao việc dịch cũ, không còn dùng.** Các khóa này đã được xử lý hoặc dọn
> khỏi `lib/l10n/*.arb`. Nguồn đúng hiện nay là `app_vi.arb` và `app_en.arb`. Giữ file
> để tra lịch sử, đừng làm theo.

# Khóa l10n còn thiếu — 4 màn hình Bài tập / Kiểm tra / Lịch riêng / Sách vở

Agent viết `homework_screen.dart`, `exams_screen.dart`, `events_screen.dart`,
`supplies_screen.dart` đã dùng các getter dưới đây **như thể đã có**. Người gộp
l10n thêm vào `lib/l10n/app_vi.arb` và `lib/l10n/app_en.arb` rồi chạy
`flutter gen-l10n`.

Không sửa .arb trực tiếp từ các agent màn hình vì nhiều agent sửa song song.

## Dùng chung cho cả bốn màn hình

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `profileNeedOneHint` | Bạn cần tạo một hồ sơ học sinh trước đã. | Create a student profile first. |
| `subjectNone` | Chưa chọn môn | No subject |
| `valueNotSet` | Chưa chọn | Not set |

## Bài tập (BR-05)

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `homeworkDeleteTitle` | Xóa bài tập này? | Delete this homework? |
| `homeworkDeleteBody` | Bài tập này sẽ bị xóa khỏi danh sách. Việc này không lấy lại được. | This homework will be removed from your list. You can't undo this. |
| `homeworkNoneInFilter` | Chưa có bài nào đã xong. | Nothing finished yet. |

## Kiểm tra (BR-06)

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `examsDeleteTitle` | Xóa lịch kiểm tra này? | Delete this test? |
| `examsDeleteBody` | Lịch kiểm tra này và nội dung ôn bạn đã ghi sẽ bị xóa. Việc này không lấy lại được. | This test and the revision notes you wrote will be deleted. You can't undo this. |
| `remindersUseDefault` | Theo cài đặt chung | Use default setting |

## Lịch riêng (BR-17)

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `eventsDate` | Ngày diễn ra | Date |
| `eventsDeleteTitle` | Xóa hoạt động này? | Delete this activity? |
| `eventsDeleteBody` | Hoạt động này sẽ bị xóa. Thời khóa biểu của bạn không bị ảnh hưởng. | This activity will be deleted. Your timetable is not affected. |
| `validationPickWeekday` | Bạn chưa chọn thứ. | Pick a day of the week. |

## Sách vở cần mang (BR-18)

| Khóa | Tiếng Việt | English |
| --- | --- | --- |
| `actionPreviousDay` | Ngày trước | Previous day |
| `actionNextDay` | Ngày sau | Next day |
| `suppliesAllItems` | Tất cả đồ dùng | All items |
| `suppliesBindingHint` | Mỗi đồ dùng gắn với một môn, một thứ, hoặc mang hằng ngày. | Each item is tied to a subject, to one weekday, or carried every day. |
| `suppliesPackedResetsDaily` | Dấu đã chuẩn bị chỉ tính cho ngày này. Sang ngày mới dấu tự bỏ. | Packing is tracked per day. Tomorrow the ticks start fresh. |
| `suppliesEveryDayHint` | Không chọn thứ nào thì ngày nào cũng cần mang. | Leave the weekday blank and the item is needed every day. |
| `suppliesDeleteTitle` | Xóa đồ dùng này? | Delete this item? |
| `suppliesDeleteBody` | Đồ dùng này sẽ bị xóa khỏi danh sách cần mang. Việc này không lấy lại được. | This item will be removed from your packing list. You can't undo this. |
| `suppliesBoundSubject` | Môn {name} | For {name} |
| `suppliesBoundDay` | Cần vào {day} | Needed on {day} |

`suppliesBoundSubject` và `suppliesBoundDay` cần `placeholders`:

```json
"suppliesBoundSubject": "Môn {name}",
"@suppliesBoundSubject": {
  "placeholders": { "name": { "type": "String" } }
},
"suppliesBoundDay": "Cần vào {day}",
"@suppliesBoundDay": {
  "placeholders": { "day": { "type": "String" } }
}
```

Hai khóa này tồn tại để không ghép chuỗi trong code: tiếng Anh cần trật tự từ
khác tiếng Việt nên `'${l10n.suppliesForSubject}: $name'` sẽ sai ngữ pháp.
