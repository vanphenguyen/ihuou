// Ảnh mẫu màn hình Khác. Chỉ liệt kê chức năng đã có màn hình trong lib/screens/.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'mock_common.dart';
import 'mock_theme.dart';

class MoreMock extends StatelessWidget {
  const MoreMock({super.key, required this.t, required this.face});

  final MockTheme t;
  final ui.Image face;

  @override
  Widget build(BuildContext context) => PhoneScaffold(
        t: t,
        tab: 3,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            pageTitle(t, 'Khác'),
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _profileCard(),
                    const SizedBox(height: 16),
                    _group('Học tập', [
                      (icBook, 'Môn học', null),
                      (icSchool, 'Năm học', '2025–2026 · HK II'),
                      (icWeek, 'Tuần A/B', 'Đang là tuần A'),
                      (icBeach, 'Ngày nghỉ, học bù', null),
                      (icBag, 'Đồ dùng cần mang', null),
                    ]),
                    const SizedBox(height: 16),
                    _group('Chia sẻ và dữ liệu', [
                      (icQr, 'Chia sẻ thời khóa biểu', null),
                      (icDownload, 'Nhận thời khóa biểu', null),
                      (icPdf, 'Xuất ảnh, PDF', null),
                      (icBackup, 'Sao lưu và khôi phục', null),
                    ]),
                    const SizedBox(height: 16),
                    _group('Cài đặt', [
                      (icPalette, 'Giao diện', t.label.split(' · ').first),
                      (icLang, 'Ngôn ngữ', 'Tiếng Việt'),
                      (icBell, 'Nhắc nhở', 'Đang bật'),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

  Widget _profileCard() => Card2(
        t: t,
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 60,
            height: 60,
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
                Text('Hoàng Thu Hương', style: ts(19, FontWeight.w800, t.text)),
                Text('Lớp 10I · THPT Triệu Quang Phục',
                    style: ts(15, FontWeight.w600, t.text2)),
                const SizedBox(height: 6),
                Text('Đổi hồ sơ · Thêm hồ sơ',
                    style: ts(15, FontWeight.w800, t.primary)),
              ],
            ),
          ),
        ]),
      );

  Widget _group(String title, List<(IconData, String, String?)> rows) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 8),
            child: Text(title, style: ts(15, FontWeight.w800, t.text2)),
          ),
          Card2(
            t: t,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  Container(
                      height: 1,
                      margin: const EdgeInsets.only(left: 50),
                      color: t.line),
                _row(rows[i].$1, rows[i].$2, rows[i].$3),
              ],
            ]),
          ),
        ],
      );

  Widget _row(IconData icon, String label, String? value) => SizedBox(
        height: 52,
        child: Row(children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: t.accent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: t.onAccent),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(label, style: ts(17, FontWeight.w700, t.text))),
          if (value != null)
            Text(value, style: ts(15, FontWeight.w600, t.text2)),
          const SizedBox(width: 4),
          Transform.rotate(
            angle: -1.5708,
            child: Icon(icDown, size: 22, color: t.text2),
          ),
        ]),
      );
}
