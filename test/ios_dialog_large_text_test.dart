// Đợt 2, mục 2.2b: hộp xác nhận kiểu iOS ở chữ hệ thống lớn trên màn hẹp (iPhone
// SE, 320x568). Hộp không được tràn, hai nút phải bấm được và cao ít nhất 44pt.
// ignore_for_file: depend_on_referenced_packages
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoAlertDialog, CupertinoDialogAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  for (final scale in [1.0, 2.0, 3.12]) {
    testWidgets('iOS, chữ x$scale, màn 320x568: hộp không tràn, nút bấm được', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568) * 2;
      tester.view.devicePixelRatio = 2;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final result = <bool>[];
      await tester.pumpWidget(
        wrapApp(
          Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () async => result.add(
                    await confirmAction(
                      context,
                      title: 'Xóa đợt thời khóa biểu?',
                      message:
                          'Đợt này có 12 tiết và sẽ bị xóa. Các ngày thuộc '
                          'đợt này sẽ dùng đợt đứng trước nó.',
                      confirmLabel: 'Xóa',
                      cancelLabel: 'Hủy',
                    ),
                  ),
                  child: const Text('Mở'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Mở'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: 'hộp bị tràn');
      expect(find.byType(CupertinoAlertDialog), findsOneWidget);
      for (final label in ['Hủy', 'Xóa']) {
        expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
      }
      for (final action in tester.widgetList(
        find.byType(CupertinoDialogAction),
      )) {
        final size = tester.getSize(find.byWidget(action));
        expect(size.height, greaterThanOrEqualTo(44), reason: 'nút thấp quá');
      }

      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(result, [false]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
  }
}
