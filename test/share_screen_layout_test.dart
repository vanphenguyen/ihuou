// B6: màn Chia sẻ. Nút chính nằm ngay dưới công tắc giáo viên, khối mã thu còn
// 3 dòng, có nút "Xem toàn bộ mã", và đoạn mở đầu không lặp ý riêng tư.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/share_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

Finder _codeText() => find.byWidgetPredicate(
  (w) => w is Text && (w.data ?? '').startsWith('IHUOU1:'),
);

void main() {
  testWidgetsOnSchoolDay('nút "Sao chép mã" nằm dưới công tắc giáo viên', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ShareScreen(controller: c),
      size: const Size(375, 1400),
    );
    final l = l10nOf(tester);
    final switchBottom = tester.getBottomLeft(find.byType(SwitchListTile)).dy;
    final buttonTop = tester.getTopLeft(find.text(l.shareCopyCode)).dy;
    expect(buttonTop, greaterThan(switchBottom));
  });

  testWidgetsOnSchoolDay('hai cách gửi nằm trên công tắc giáo viên', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ShareScreen(controller: c),
      size: const Size(375, 1400),
    );
    final l = l10nOf(tester);
    final chipBottom = tester.getBottomLeft(find.text(l.shareByCode)).dy;
    final switchTop = tester.getTopLeft(find.byType(SwitchListTile)).dy;
    expect(chipBottom, lessThan(switchTop));
  });

  testWidgetsOnSchoolDay('khối mã chỉ 3 dòng, bấm "Xem toàn bộ mã" mới mở hết', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ShareScreen(controller: c),
      size: const Size(375, 1400),
    );
    final l = l10nOf(tester);

    final folded = tester.widget<Text>(_codeText());
    expect(folded.maxLines, 3);
    expect(find.byType(SelectableText), findsNothing);
    final foldedHeight = tester.getSize(_codeText()).height;

    await tester.tap(find.text(l.shareShowFullCode));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    expect(find.text(l.shareHideFullCode), findsOneWidget);
    final fullHeight = tester.getSize(find.byType(SelectableText)).height;
    expect(fullHeight, greaterThan(foldedHeight));

    // Mã mở hết dài hơn màn hình thử: cuộn tới nút "Thu gọn" rồi mới bấm.
    await tester.ensureVisible(find.text(l.shareHideFullCode));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.shareHideFullCode));
    await tester.pumpAndSettle();
    expect(find.byType(SelectableText), findsNothing);
  });

  testWidgetsOnSchoolDay('mở đầu không lặp ý riêng tư của khung ổ khóa', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ShareScreen(controller: c),
      size: const Size(375, 1400),
    );
    final l = l10nOf(tester);
    expect(l.shareIntro.toLowerCase(), isNot(contains('không có tên')));
    expect(l.shareIntro.toLowerCase(), isNot(contains('no name')));
    // Khung ổ khóa vẫn còn, đúng một lần.
    expect(find.text(l.sharePrivacyNote), findsOneWidget);
  });

  testWidgetsOnSchoolDay('đổi công tắc giáo viên thì chuỗi mã đổi, nút vẫn ở chỗ cũ', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ShareScreen(controller: c),
      size: const Size(375, 1400),
    );
    final l = l10nOf(tester);
    final before = tester.widget<Text>(_codeText()).data;
    final topBefore = tester.getTopLeft(find.text(l.shareCopyCode)).dy;

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final after = tester.widget<Text>(_codeText()).data;
    expect(after, isNot(before), reason: 'bật giáo viên thì mã phải dài hơn');
    expect(tester.getTopLeft(find.text(l.shareCopyCode)).dy, topBefore);
  });

  testWidgetsOnSchoolDay('chữ cỡ 2,0: màn Chia sẻ không tràn', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(
      tester,
      (c) => ShareScreen(controller: c),
      size: const Size(320, 568),
    );
    expect(tester.takeException(), isNull);
  });
}
