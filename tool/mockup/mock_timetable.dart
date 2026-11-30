// Ảnh mẫu màn hình Lịch học (xem theo ngày). Chỉ dùng để duyệt thiết kế.
import 'package:flutter/widgets.dart';

import 'mock_common.dart';
import 'mock_theme.dart';

class TimetableMock extends StatelessWidget {
  const TimetableMock({super.key, required this.t});

  final MockTheme t;

  @override
  Widget build(BuildContext context) => PhoneScaffold(
        t: t,
        tab: 1,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            pageTitle(t, 'Lịch học', action: icAdd),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(children: [
                Expanded(child: segmented(t, const ['Ngày', 'Tuần'], 0)),
                const SizedBox(width: 10),
                Expanded(child: segmented(t, const ['Tuần A', 'Tuần B'], 0)),
              ]),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _dayHeader(),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(children: [
                  _session('Buổi sáng'),
                  _lesson(1, 0, 'Toán học', '7:15', '8:00', 'P.204',
                      'Cô Lan'),
                  _lesson(2, 1, 'Ngữ văn', '8:10', '8:55', 'P.204', 'Thầy Minh',
                      current: true),
                  _breakRow('Ra chơi 20 phút'),
                  _lesson(3, 2, 'Tiếng Anh', '9:15', '10:00', 'P.301',
                      'Cô Hà'),
                  _lesson(4, 3, 'Vật lý', '10:10', '10:55', 'Lab 1',
                      'Thầy Tuấn',
                      changed: 'Đổi phòng hôm nay'),
                  _freeRow(5),
                ]),
              ),
            ),
          ],
        ),
      );

  Widget _dayHeader() => Row(children: [
        _arrow(true),
        Expanded(
          child: Column(children: [
            Text('Thứ Tư, 18/06', style: ts(20, FontWeight.w800, t.text)),
            Text('Tuần 24 · Tuần A', style: ts(15, FontWeight.w600, t.text2)),
          ]),
        ),
        _arrow(false),
      ]);

  Widget _arrow(bool back) => Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: t.surface,
          shape: BoxShape.circle,
          border: Border.all(color: t.line),
        ),
        child: Transform.rotate(
          angle: back ? 1.5708 : -1.5708,
          child: Icon(icDown, color: t.text, size: 26),
        ),
      );

  Widget _session(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Text(label, style: ts(15, FontWeight.w800, t.text2)),
          const SizedBox(width: 10),
          Expanded(child: Container(height: 1, color: t.line)),
        ]),
      );

  Widget _lesson(int n, int subj, String name, String from, String to,
          String room, String teacher,
          {bool current = false, String? changed}) =>
      Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: current ? t.accent : t.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: current ? t.accent : t.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 6, color: t.subject[subj]),
            SizedBox(
              width: 64,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(from, style: ts(17, FontWeight.w800, t.text)),
                  Text(to, style: ts(15, FontWeight.w600, t.text2)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                        child: Text('Tiết $n · $name',
                            style: ts(17, FontWeight.w800, t.text)),
                      ),
                      if (current) _chip('Đang học', t.primary, t.onPrimary),
                    ]),
                    const SizedBox(height: 2),
                    Text('$room · $teacher',
                        style: ts(15, FontWeight.w600,
                            current ? t.onAccent : t.text2)),
                    if (changed != null) ...[
                      const SizedBox(height: 8),
                      Row(children: [
                        Icon(icSwap, size: 18, color: t.primary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(changed,
                              style: ts(15, FontWeight.w700, t.primary)),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(child: subjectTile(t, subj, size: 40)),
            ),
          ]),
        ),
      );

  Widget _chip(String label, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(label, style: ts(13, FontWeight.w800, fg)),
      );

  Widget _breakRow(String label) => Padding(
        padding: const EdgeInsets.fromLTRB(70, 0, 0, 8),
        child: Text(label, style: ts(15, FontWeight.w600, t.text2)),
      );

  Widget _freeRow(int n) => Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: t.line, width: 1.5),
        ),
        child: Row(children: [
          Text('Tiết $n · Tiết trống',
              style: ts(17, FontWeight.w700, t.text2)),
          const Spacer(),
          Text('Thêm tiết', style: ts(15, FontWeight.w800, t.primary)),
        ]),
      );
}
