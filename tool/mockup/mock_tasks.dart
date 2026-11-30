// Ảnh mẫu màn hình Việc cần làm (bài tập, kiểm tra, sự kiện). Chỉ để duyệt thiết kế.
import 'package:flutter/widgets.dart';

import 'mock_common.dart';
import 'mock_theme.dart';

class TasksMock extends StatelessWidget {
  const TasksMock({super.key, required this.t});

  final MockTheme t;

  @override
  Widget build(BuildContext context) => PhoneScaffold(
        t: t,
        tab: 2,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            pageTitle(t, 'Việc cần làm', action: icAdd),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: segmented(t, const ['Tất cả', 'Bài tập', 'Kiểm tra'], 0),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _group('Quá hạn', warn: true),
                    _task(1, 'Soạn bài "Tràng giang"', 'Hạn: hôm qua',
                        overdue: true),
                    _group('Hôm nay và ngày mai'),
                    _task(2, 'Bài tập Tiếng Anh Unit 3', 'Hạn: ngày mai, 7:00'),
                    _task(0, 'Làm bài 4, 5 trang 68', 'Hạn: ngày mai'),
                    _group('Tuần này'),
                    _exam(3, 'Kiểm tra 15 phút Vật lý', 'Thứ Sáu, 20/06 · Tiết 4',
                        'Ôn: Chuyển động thẳng đều'),
                    _task(4, 'Báo cáo thí nghiệm Hóa', 'Hạn: Thứ Bảy, 21/06'),
                    _group('Đã xong'),
                    _task(1, 'Học thuộc bài thơ "Sóng"', 'Xong hôm qua',
                        done: true),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _group(String label, {bool warn = false}) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 0, 8),
        child: Text(label,
            style: ts(17, FontWeight.w800, warn ? t.primary : t.text2)),
      );

  Widget _box(bool done) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? t.primary : null,
          border: Border.all(color: done ? t.primary : t.text2, width: 2),
        ),
        child: done ? Icon(icCheck, size: 18, color: t.onPrimary) : null,
      );

  Widget _task(int subj, String title, String due,
          {bool done = false, bool overdue = false}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: overdue ? t.primary : t.line, width: overdue ? 1.5 : 1),
        ),
        child: Row(children: [
          _box(done),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: ts(17, FontWeight.w700, done ? t.text2 : t.text)
                        .copyWith(
                            decoration:
                                done ? TextDecoration.lineThrough : null)),
                const SizedBox(height: 2),
                Text(due,
                    style: ts(15, FontWeight.w700,
                        overdue ? t.primary : t.text2)),
              ],
            ),
          ),
          subjectTile(t, subj, size: 36),
        ]),
      );

  Widget _exam(int subj, String title, String when, String note) => Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: t.accent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(children: [
          Icon(icEvent, size: 28, color: t.onAccent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('KIỂM TRA', style: ts(13, FontWeight.w900, t.onAccent)),
                Text(title, style: ts(17, FontWeight.w800, t.text)),
                Text(when, style: ts(15, FontWeight.w700, t.onAccent)),
                Text(note, style: ts(15, FontWeight.w600, t.text2)),
              ],
            ),
          ),
          subjectTile(t, subj, size: 36),
        ]),
      );
}
