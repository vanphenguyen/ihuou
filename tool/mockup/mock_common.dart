// Phần dùng chung cho mọi ảnh mẫu: kiểu chữ, icon, thanh trạng thái,
// thanh điều hướng, thẻ và tiêu đề mục.
import 'package:flutter/widgets.dart';

import 'mock_theme.dart';

IconData ic(int c) => IconData(c, fontFamily: 'MaterialIcons');

final icHome = ic(0xf7f5), icCal = ic(0xf06c8), icTask = ic(0xf021a);
final icMore = ic(0xf8d9), icDown = ic(0xf720), icEvent = ic(0xf71c);
final icSignal = ic(0xe5a7), icWifi = ic(0xf02bf), icAdd = ic(0xf537);
final icCheck = ic(0xf636), icPalette = ic(0xf0041), icLang = ic(0xf83f);
final icShare = ic(0xf016a), icQr = ic(0xf00cb), icBackup = ic(0xf5a3);
final icPdf = ic(0xf0096), icBell = ic(0xf002a), icSchool = ic(0xf012e);
final icBook = ic(0xf5cc), icInfo = ic(0xf816), icSwap = ic(0xf01fa);
final icBag = ic(0xf5a1), icBeach = ic(0xf5b3), icPerson = ic(0xf0071);
final icWeek = ic(0xf601), icList = ic(0xf0281), icNext = ic(0xf720);
final icClock = ic(0xf012b), icDownload = ic(0xf6df);

/// Icon môn học: Toán, Văn, Anh, Lý, Hóa, Sinh.
final subjectIcons = [
  ic(0xf5fd),
  ic(0xf8b4),
  ic(0xf0250),
  ic(0xf012f),
  ic(0xf012f),
  ic(0xf7ee),
];

TextStyle ts(double size, FontWeight w, Color c) => TextStyle(
    fontFamily: 'Nunito', fontSize: size, fontWeight: w, color: c, height: 1.25);

/// Khung một màn hình iPhone: thanh trạng thái, nội dung, thanh điều hướng.
class PhoneScaffold extends StatelessWidget {
  const PhoneScaffold(
      {super.key, required this.t, required this.tab, required this.body});

  final MockTheme t;
  final int tab;
  final Widget body;

  @override
  Widget build(BuildContext context) => Container(
        color: t.bg,
        child: Column(children: [
          StatusBar(t: t),
          Expanded(child: body),
          NavBar(t: t, current: tab),
        ]),
      );
}

class StatusBar extends StatelessWidget {
  const StatusBar({super.key, required this.t});

  final MockTheme t;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 54,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(34, 16, 28, 0),
          child: Row(children: [
            Text('9:41', style: ts(17, FontWeight.w700, t.text)),
            const Spacer(),
            Icon(icSignal, size: 19, color: t.text),
            const SizedBox(width: 5),
            Icon(icWifi, size: 19, color: t.text),
            const SizedBox(width: 6),
            Container(
              width: 27,
              height: 13,
              decoration: BoxDecoration(
                border: Border.all(color: t.text, width: 1.5),
                borderRadius: BorderRadius.circular(4),
              ),
              padding: const EdgeInsets.all(2),
              child: Container(color: t.text),
            ),
          ]),
        ),
      );
}

class NavBar extends StatelessWidget {
  const NavBar({super.key, required this.t, required this.current});

  final MockTheme t;
  final int current;

  @override
  Widget build(BuildContext context) {
    final items = [
      (icHome, 'Trang chủ'),
      (icCal, 'Lịch học'),
      (icTask, 'Việc cần làm'),
      (icMore, 'Khác'),
    ];
    return Container(
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.line)),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 30),
      child: Row(children: [
        for (var i = 0; i < items.length; i++)
          Expanded(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(items[i].$1,
                  size: 28, color: i == current ? t.primary : t.text2),
              const SizedBox(height: 2),
              Text(items[i].$2,
                  style: ts(13, FontWeight.w800,
                      i == current ? t.primary : t.text2)),
            ]),
          ),
      ]),
    );
  }
}

/// Thẻ nền đặc có viền mảnh.
class Card2 extends StatelessWidget {
  const Card2(
      {super.key,
      required this.t,
      required this.child,
      this.padding = const EdgeInsets.all(6)});

  final MockTheme t;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: t.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: t.line),
        ),
        padding: padding,
        child: child,
      );
}

Widget sectionTitle(MockTheme t, String title, [String? action]) =>
    Row(children: [
      Text(title, style: ts(20, FontWeight.w800, t.text)),
      const Spacer(),
      if (action != null)
        Text(action, style: ts(15, FontWeight.w700, t.primary)),
    ]);

/// Tiêu đề lớn đầu màn hình, kèm nút tròn ở bên phải (nếu có).
Widget pageTitle(MockTheme t, String title, {IconData? action}) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Row(children: [
        Text(title, style: ts(30, FontWeight.w900, t.text)),
        const Spacer(),
        if (action != null)
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: t.primary, shape: BoxShape.circle),
            child: Icon(action, color: t.onPrimary, size: 26),
          ),
      ]),
    );

/// Nút chuyển 2 hoặc 3 lựa chọn (Ngày/Tuần, Tuần A/B...).
Widget segmented(MockTheme t, List<String> labels, int selected) => Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Row(children: [
        for (var i = 0; i < labels.length; i++)
          Expanded(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: i == selected ? t.primary : null,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(labels[i],
                  style: ts(15, FontWeight.w800,
                      i == selected ? t.onPrimary : t.text2)),
            ),
          ),
      ]),
    );

/// Ô vuông icon môn học, nền là màu môn pha nhạt.
Widget subjectTile(MockTheme t, int i, {double size = 44}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: t.subject[i % t.subject.length].withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(subjectIcons[i % subjectIcons.length],
          color: t.subject[i % t.subject.length], size: size * 0.55),
    );
