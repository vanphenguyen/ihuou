// Hàm dùng chung cho các test QA biểu mẫu (thư mục test/forms_regression_test.dart).
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

/// Tìm [text] chỉ bên trong bảng nhập đang mở.
Finder inSheet(String text) => find.descendant(
  of: find.byType(BottomSheet),
  matching: find.text(text),
);

/// Cuộn bảng nhập cho tới khi [f] nằm trọn trong màn hình.
Future<void> showInSheet(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  final screenH = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final sc = find.descendant(
    of: find.byType(BottomSheet),
    matching: find.byType(Scrollable),
  );
  if (sc.evaluate().isEmpty) return;
  final pos = tester.state<ScrollableState>(sc.first).position;
  for (var i = 0; i < 10; i++) {
    final r = tester.getRect(f);
    if (r.top >= 0 && r.bottom <= screenH) break;
    final delta = r.bottom > screenH ? r.bottom - screenH + 40 : r.top - 40;
    final target = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
    if (target == pos.pixels) break;
    pos.jumpTo(target);
    await tester.pumpAndSettle();
  }
}

/// Bấm một chữ trong bảng (cuộn tới trước nếu cần).
Future<void> tapInSheet(WidgetTester tester, String text) async {
  final f = inSheet(text);
  await showInSheet(tester, f.last);
  await tester.tap(f.last);
  await tester.pumpAndSettle();
}

/// Bấm chữ [text] thứ [n] (đếm từ 0) trong bảng.
Future<void> tapNth(WidgetTester tester, String text, int n) async {
  final f = inSheet(text).at(n);
  await showInSheet(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Cuộn danh sách tới khi thấy [text] rồi bấm.
Future<void> scrollTap(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).first);
  await tester.pumpAndSettle();
}

/// Bấm nút Lưu trong bảng nhập.
Future<void> tapSheetSave(WidgetTester tester) =>
    tapInSheet(tester, l10nOf(tester).actionSave);

/// Nút Hủy trên cùng của bảng phải thấy được ngay khi mở (375x667).
void expectCancelOnTop(WidgetTester tester) {
  final cancel = inSheet(l10nOf(tester).actionCancel).first;
  expect(cancel, findsOneWidget);
  final r = tester.getRect(cancel);
  expect(r.top, greaterThanOrEqualTo(0), reason: 'nút Hủy bị đẩy lên khỏi màn');
  expect(r.bottom, lessThanOrEqualTo(667), reason: 'nút Hủy nằm dưới màn hình');
  expect(cancel.hitTestable(), findsOneWidget, reason: 'nút Hủy bị che');
}

/// Chạm ra vùng tối phía trên bảng: bảng phải còn mở.
Future<void> expectNotDismissedByOutsideTap(WidgetTester tester) async {
  await tester.tapAt(const Offset(187, 8));
  await tester.pumpAndSettle();
  expect(sheetOpen(), isTrue, reason: 'chạm ra ngoài làm đóng bảng');
}

/// Có câu lỗi [message] trong bảng.
void expectSheetError(String message) =>
    expect(inSheet(message), findsWidgets, reason: 'thiếu lỗi "$message"');

/// Chọn ngày trong lịch hệ thống: lùi/tiến [months] tháng rồi bấm [day], OK.
Future<void> pickDateInDialog(
  WidgetTester tester, {
  int months = 0,
  int? day,
}) async {
  final dialog = find.byType(DatePickerDialog);
  expect(dialog, findsOneWidget, reason: 'lịch chọn ngày chưa mở');
  for (var i = 0; i < months; i++) {
    await tester.tap(
      find.descendant(of: dialog, matching: find.byIcon(Icons.chevron_right)),
    );
    await tester.pumpAndSettle();
  }
  if (day != null) {
    await tester.tap(
      find.descendant(of: dialog, matching: find.text('$day')).last,
    );
    await tester.pumpAndSettle();
  }
  final ok = MaterialLocalizations.of(tester.element(dialog)).okButtonLabel;
  await tester.tap(find.descendant(of: dialog, matching: find.text(ok)));
  await tester.pumpAndSettle();
}

/// Gõ giờ vào bộ chọn giờ của hệ thống rồi bấm OK.
Future<void> enterTime(WidgetTester tester, int h, int m) async {
  final dialog = find.byType(TimePickerDialog);
  expect(dialog, findsOneWidget, reason: 'bộ chọn giờ chưa mở');
  await tester.tap(find.descendant(
    of: dialog,
    matching: find.byIcon(Icons.keyboard_outlined),
  ));
  await tester.pumpAndSettle();
  final fields = find.descendant(of: dialog, matching: find.byType(TextField));
  await tester.enterText(fields.at(0), '$h');
  await tester.enterText(fields.at(1), m.toString().padLeft(2, '0'));
  await tester.pumpAndSettle();
  final ok = MaterialLocalizations.of(tester.element(dialog)).okButtonLabel;
  await tester.tap(find.descendant(of: dialog, matching: find.text(ok)));
  await tester.pumpAndSettle();
}

/// Câu [text] có nằm trong màn hình (không phải cuộn) hay không.
bool onScreen(WidgetTester tester, Finder f) {
  if (f.evaluate().isEmpty) return false;
  final h = tester.view.physicalSize.height / tester.view.devicePixelRatio;
  final r = tester.getRect(f.first);
  return r.top >= 0 && r.bottom <= h;
}

/// Chạy một việc của controller (có ghi xuống bộ nhớ giả) rồi vẽ lại.
Future<void> run(WidgetTester tester, Future<void> Function() job) async {
  await tester.runAsync(job);
  await tester.pumpAndSettle();
}
