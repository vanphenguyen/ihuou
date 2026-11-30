// Ảnh mẫu màn hình Trang chủ iHuou. Chỉ dùng để duyệt thiết kế, chưa nằm trong app.
// Cỡ chữ: chữ thường 17pt, chữ phụ ≥ 13pt. Nền đặc, không kính mờ.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'mock_common.dart';
import 'mock_theme.dart';

IconData _ic(int c) => IconData(c, fontFamily: 'MaterialIcons');
final _down = _ic(0xf720), _event = _ic(0xf71c);
final _subjIcons = [
  _ic(0xf5fd), // Toán
  _ic(0xf8b4), // Văn
  _ic(0xf0250), // Anh
  _ic(0xf012f), // Lý
];

class HomeMock extends StatelessWidget {
  const HomeMock(
      {super.key, required this.t, required this.wave, required this.face});

  final MockTheme t;
  final ui.Image wave;
  final ui.Image face;

  TextStyle _s(double size, FontWeight w, Color c) => TextStyle(
      fontFamily: 'Nunito', fontSize: size, fontWeight: w, color: c, height: 1.25);

  @override
  Widget build(BuildContext context) => PhoneScaffold(
        t: t,
        tab: 0,
        body: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(),
              const SizedBox(height: 12),
              _todayBanner(),
              const SizedBox(height: 12),
              _dayStrip(),
              const SizedBox(height: 14),
              _sectionTitle('Lịch hôm nay', 'Xem tuần'),
              const SizedBox(height: 8),
              _lessons(),
              const SizedBox(height: 14),
              _sectionTitle('Sắp đến hạn', 'Tất cả'),
              const SizedBox(height: 8),
              _tasks(),
            ],
          ),
        ),
      );

  Widget _header() => Row(children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: t.accent, shape: BoxShape.circle),
          clipBehavior: Clip.antiAlias,
          padding: const EdgeInsets.all(4),
          child: RawImage(image: face, fit: BoxFit.contain),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Xin chào!', style: _s(15, FontWeight.w600, t.text2)),
              Row(children: [
                Flexible(
                  child: Text('Hoàng Thu Hương',
                      overflow: TextOverflow.ellipsis,
                      style: _s(22, FontWeight.w800, t.text)),
                ),
                Icon(_down, size: 26, color: t.text2),
              ]),
              Text('Lớp 10I · THPT Triệu Quang Phục',
                  style: _s(15, FontWeight.w600, t.text2)),
            ],
          ),
        ),
      ]);

  Widget _todayBanner() => Container(
        height: 136,
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(
            right: -30,
            bottom: -44,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(color: t.deco, shape: BoxShape.circle),
            ),
          ),
          Positioned(
            right: 8,
            top: 6,
            bottom: 0,
            child: RawImage(image: wave, fit: BoxFit.contain, width: 112),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 130, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Thứ Tư, 18/06', style: _s(15, FontWeight.w700, t.text2)),
                const SizedBox(height: 2),
                Text('Hôm nay có 5 tiết', style: _s(22, FontWeight.w800, t.text)),
                const SizedBox(height: 6),
                Text('Tiếp theo: Ngữ văn lúc 8:10',
                    style: _s(15, FontWeight.w700, t.primary)),
              ],
            ),
          ),
        ]),
      );

  Widget _dayStrip() {
    const labels = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++)
          Container(
            width: 46,
            height: 64,
            decoration: BoxDecoration(
              color: i == 2 ? t.primary : t.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: i == 2 ? t.primary : t.line),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(labels[i],
                    style: _s(13, FontWeight.w700,
                        i == 2 ? t.onPrimary : t.text2)),
                Text('${16 + i}',
                    style: _s(19, FontWeight.w800,
                        i == 2 ? t.onPrimary : t.text)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _sectionTitle(String title, String action) => Row(children: [
        Text(title, style: _s(20, FontWeight.w800, t.text)),
        const Spacer(),
        Text(action, style: _s(15, FontWeight.w700, t.primary)),
      ]);

  Widget _lessons() {
    const rows = [
      ('Toán học', '7:15 – 8:00', 'P.204'),
      ('Ngữ văn', '8:10 – 8:55', 'P.204'),
      ('Tiếng Anh', '9:15 – 10:00', 'P.301'),
      ('Vật lý', '10:10 – 10:55', 'Lab 1'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(children: [
        for (var i = 0; i < rows.length; i++)
          _lessonRow(i, rows[i].$1, rows[i].$2, rows[i].$3, current: i == 1),
      ]),
    );
  }

  Widget _lessonRow(int i, String name, String time, String room,
          {bool current = false}) =>
      Container(
        margin: const EdgeInsets.symmetric(vertical: 1),
        padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
        decoration: BoxDecoration(
          color: current ? t.accent : null,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(children: [
          SizedBox(
            width: 22,
            child: Text('${i + 1}', style: _s(17, FontWeight.w800, t.text2)),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: t.subject[i].withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_subjIcons[i], color: t.subject[i], size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: _s(17, FontWeight.w800, t.text)),
                Text('$time · $room',
                    style: _s(15, FontWeight.w600,
                        current ? t.onAccent : t.text2)),
              ],
            ),
          ),
          if (current)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: t.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text('Đang học',
                  style: _s(13, FontWeight.w800, t.onPrimary)),
            ),
        ]),
      );

  Widget _tasks() => Container(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: t.line),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(children: [
          _taskRow('Bài tập Tiếng Anh Unit 3', 'Hạn: ngày mai', false),
          Container(height: 1, color: t.line),
          _taskRow('Kiểm tra 15 phút Vật lý', 'Thứ Sáu, 20/06', true),
        ]),
      );

  Widget _taskRow(String title, String due, bool exam) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(children: [
          exam
              ? Icon(_event, size: 28, color: t.onAccent)
              : Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: t.text2, width: 2),
                  ),
                ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: _s(17, FontWeight.w700, t.text)),
                Text(due, style: _s(15, FontWeight.w600, t.text2)),
              ],
            ),
          ),
        ]),
      );

}
