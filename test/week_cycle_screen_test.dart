// A-22: chu kỳ tuần chỉ có một nút Lưu, hỏi trước khi bỏ thay đổi,
// báo lỗi ngay tại dòng "Mốc tuần A".
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/settings.dart';
import 'package:ihuou/screens/week_cycle_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Future<dynamic> openFromList(WidgetTester tester) async {
  final c = await pumpScreen(
    tester,
    (c) => Scaffold(
      body: Builder(
        builder: (ctx) => TextButton(
          onPressed: () => Navigator.of(ctx).push(
            MaterialPageRoute<void>(
              builder: (_) => WeekCycleScreen(controller: c),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.runAsync(
    () => c.setWeekCycle(const WeekCycle(mode: WeekCycleMode.none)),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
  return c;
}

/// Bấm quay lại như cử chỉ hệ thống: đi qua PopScope.
Future<void> goBack(WidgetTester tester) async {
  await tester.state<NavigatorState>(find.byType(Navigator)).maybePop();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('chỉ có một nút Lưu', (tester) async {
    await openFromList(tester);
    expect(find.text(l10nOf(tester).actionSave), findsOneWidget);
  });

  testWidgets('chọn tuần A/B chưa có mốc: lỗi hiện tại chỗ, không SnackBar', (
    tester,
  ) async {
    await openFromList(tester);
    final l = l10nOf(tester);
    await tester.tap(find.text(l.weekCycleMode(WeekCycleMode.abWeeks)));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.actionSave));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    // Một lần ở dòng phụ của mốc, một lần ở chữ đỏ ngay dưới.
    expect(find.text(l.weekCycleNeedsAnchor), findsNWidgets(2));
    expect(find.byType(WeekCycleScreen), findsOneWidget);
  });

  testWidgets('đổi lựa chọn rồi bấm quay lại thì hỏi trước', (tester) async {
    final c = await openFromList(tester);
    final l = l10nOf(tester);
    await tester.tap(find.text(l.weekCycleMode(WeekCycleMode.abWeeks)));
    await tester.pumpAndSettle();
    await goBack(tester);
    expect(find.text(l.unsavedTitle), findsOneWidget);

    // Ở lại: màn hình vẫn mở.
    await tester.tap(find.text(l.unsavedKeepEditing));
    await tester.pumpAndSettle();
    expect(find.byType(WeekCycleScreen), findsOneWidget);

    // Bỏ thay đổi: đóng, dữ liệu không đổi.
    await goBack(tester);
    await tester.tap(find.text(l.actionDiscard));
    await tester.pumpAndSettle();
    expect(find.byType(WeekCycleScreen), findsNothing);
    expect(c.activeProfile!.settings.weekCycle.mode, WeekCycleMode.none);
  });

  testWidgets('không đổi gì thì quay lại không hỏi', (tester) async {
    await openFromList(tester);
    await goBack(tester);
    expect(find.byType(WeekCycleScreen), findsNothing);
  });
}
