// Mục 1.3, form DÀI (nội dung cao hơn màn hình, phải cuộn): vuốt ở vạch kéo thì
// đóng bảng, cuộn trong form thì không đóng nhầm.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

class _LongHost extends StatelessWidget {
  const _LongHost({required this.controllers});

  final List<TextEditingController> controllers;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(
        onPressed: () => showFormSheet<void>(
          context,
          title: 'Form dài',
          builder: (_) => Column(
            children: [
              for (var i = 0; i < controllers.length; i++)
                AppField(controller: controllers[i], label: 'Ô $i'),
            ],
          ),
        ),
        child: const Text('Mở'),
      ),
    ),
  );
}

Future<List<TextEditingController>> _open(WidgetTester tester) async {
  tester.view.physicalSize = const Size(375, 667) * 3;
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final cs = [for (var i = 0; i < 14; i++) TextEditingController(text: 'a$i')];
  addTearDown(() {
    for (final c in cs) {
      c.dispose();
    }
  });
  await tester.pumpWidget(wrapApp(_LongHost(controllers: cs)));
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  expect(sheetOpen(), isTrue);
  return cs;
}

/// Điểm nằm trong dải vạch kéo (rộng hết bảng, cao 16pt, cách mép trên 16pt).
Offset _handle(WidgetTester tester) =>
    Offset(187, tester.getTopLeft(find.byType(BottomSheet)).dy + 24);

void main() {
  testWidgets('form dài: vuốt xuống ở vạch kéo thì đóng', (tester) async {
    await _open(tester);
    await tester.flingFrom(_handle(tester), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(sheetOpen(), isFalse);
  });

  testWidgets('form dài: cuộn lên xuống trong form không đóng nhầm', (
    tester,
  ) async {
    await _open(tester);
    final field = find.byType(TextField).at(2);
    // Cuộn xuống cuối form rồi kéo ngược lên: bảng phải còn mở.
    await tester.fling(field, const Offset(0, -500), 1500);
    await tester.pumpAndSettle();
    expect(sheetOpen(), isTrue);
    await tester.fling(
      find.byType(TextField).at(10),
      const Offset(0, 500),
      1500,
    );
    await tester.pumpAndSettle();
    expect(
      sheetOpen(),
      isTrue,
      reason: 'cuộn ngược về đầu không được đóng bảng',
    );
  });

  testWidgets('form dài đã sửa: vuốt ở vạch kéo thì hỏi xác nhận', (
    tester,
  ) async {
    await _open(tester);
    await tester.enterText(find.byType(TextField).first, 'đã sửa');
    await tester.pumpAndSettle();
    await tester.flingFrom(_handle(tester), const Offset(0, 300), 1500);
    await tester.pumpAndSettle();
    expect(find.text(l10nOf(tester).formDiscardTitle), findsOneWidget);
    expect(sheetOpen(), isTrue);
  });
}
