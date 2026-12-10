// Mục 1.3: bảng nhập liệu đóng được bằng vuốt xuống, chạm ngoài, nút Hủy và
// phím Back. Chưa sửa thì đóng ngay; đã sửa thì hỏi "Bỏ thay đổi?".
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

class _Host extends StatelessWidget {
  const _Host({required this.controller, this.isDirty});

  final TextEditingController controller;
  final bool Function()? isDirty;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(
        onPressed: () => showFormSheet<void>(
          context,
          title: 'Form thử',
          isDirty: isDirty,
          builder: (_) => AppField(controller: controller, label: 'Tên'),
        ),
        child: const Text('Mở'),
      ),
    ),
  );
}

Future<void> _open(
  WidgetTester tester,
  TextEditingController c, {
  bool Function()? isDirty,
}) async {
  await tester.pumpWidget(wrapApp(_Host(controller: c, isDirty: isDirty)));
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  expect(sheetOpen(), isTrue);
}

Future<void> _swipeDown(WidgetTester tester) async {
  await tester.fling(find.text('Form thử'), const Offset(0, 400), 1500);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('chưa sửa: vuốt xuống, chạm ngoài, Hủy đều đóng ngay', (
    tester,
  ) async {
    final c = TextEditingController(text: 'abc');
    addTearDown(c.dispose);

    await _open(tester, c);
    await _swipeDown(tester);
    expect(sheetOpen(), isFalse, reason: 'vuốt xuống phải đóng');

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(400, 10));
    await tester.pumpAndSettle();
    expect(sheetOpen(), isFalse, reason: 'chạm ra ngoài phải đóng');

    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(sheetOpen(), isFalse, reason: 'nút Hủy phải đóng');
  });

  testWidgets('Hủy nằm bên trái tiêu đề, cao ít nhất 44pt', (tester) async {
    final c = TextEditingController(text: 'abc');
    addTearDown(c.dispose);
    await _open(tester, c);
    final cancel = tester.getRect(find.text('Hủy'));
    final title = tester.getRect(find.text('Form thử'));
    expect(cancel.right, lessThan(title.left));
    expect(
      tester.getSize(find.widgetWithText(TextButton, 'Hủy')).height,
      greaterThanOrEqualTo(44),
    );
  });

  testWidgets(
    'đã sửa: hỏi xác nhận, Tiếp tục sửa giữ nguyên chữ, Bỏ thì đóng',
    (tester) async {
      final c = TextEditingController(text: 'abc');
      addTearDown(c.dispose);
      await _open(tester, c);
      await tester.enterText(find.byType(TextField), 'abcd');

      // Vuốt xuống: hiện hộp hỏi, bảng còn mở.
      await _swipeDown(tester);
      final l = l10nOf(tester);
      expect(find.text(l.formDiscardTitle), findsOneWidget);
      expect(sheetOpen(), isTrue);

      // Tiếp tục sửa: bảng còn nguyên chữ đã gõ.
      await tester.tap(find.text(l.formKeepEditing));
      await tester.pumpAndSettle();
      expect(find.text(l.formDiscardTitle), findsNothing);
      expect(sheetOpen(), isTrue);
      expect(c.text, 'abcd');
      expect(find.text('abcd'), findsOneWidget);

      // Phím Back cũng hỏi, chạm ngoài cũng hỏi.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(l.formDiscardTitle), findsOneWidget);
      await tester.tap(find.text(l.formKeepEditing));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(400, 10));
      await tester.pumpAndSettle();
      expect(find.text(l.formDiscardTitle), findsOneWidget);
      await tester.tap(find.text(l.formKeepEditing));
      await tester.pumpAndSettle();

      // Hủy rồi chọn Bỏ: đóng.
      await tester.tap(find.text(l.actionCancel));
      await tester.pumpAndSettle();
      expect(find.text(l.formDiscardTitle), findsOneWidget);
      await tester.tap(find.text(l.formDiscardConfirm));
      await tester.pumpAndSettle();
      expect(sheetOpen(), isFalse);
    },
  );

  testWidgets('sửa rồi gõ lại như cũ thì coi là chưa sửa', (tester) async {
    final c = TextEditingController(text: 'abc');
    addTearDown(c.dispose);
    await _open(tester, c);
    await tester.enterText(find.byType(TextField), 'abcd');
    await tester.enterText(find.byType(TextField), 'abc');
    await _swipeDown(tester);
    expect(sheetOpen(), isFalse);
  });

  // Cuộn kiểu iOS (nảy) không được nuốt cử chỉ vuốt xuống khi form còn vừa màn.
  testWidgets('trên nền iOS: form chưa sửa vẫn vuốt xuống đóng được', (
    tester,
  ) async {
    final c = TextEditingController(text: 'abc');
    addTearDown(c.dispose);
    await _open(tester, c);
    await _swipeDown(tester);
    expect(sheetOpen(), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('isDirty của form được tính cả khi ô chữ chưa đổi', (
    tester,
  ) async {
    final c = TextEditingController(text: 'abc');
    addTearDown(c.dispose);
    var otherChanged = false; // ví dụ: đã chọn ngày hoặc bật công tắc
    await _open(tester, c, isDirty: () => otherChanged);
    await _swipeDown(tester);
    expect(sheetOpen(), isFalse, reason: 'chưa đổi gì thì đóng ngay');

    otherChanged = true;
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await _swipeDown(tester);
    expect(find.text(l10nOf(tester).formDiscardTitle), findsOneWidget);
    expect(sheetOpen(), isTrue);
  });
}
