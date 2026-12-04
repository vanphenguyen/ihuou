// B7: màn Chọn giao diện. Hai ô "Sáng"/"Tối" chỉ là ảnh xem trước nên phải có
// ghi chú nói app sáng hay tối theo iPhone; Khu rừng nhỏ có nhãn "Mặc định".
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/screens/theme_picker_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgetsOnSchoolDay('có ghi chú "sáng hay tối theo cài đặt của iPhone"', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ThemePickerScreen(controller: c),
      size: const Size(375, 2400),
    );
    final l = l10nOf(tester);
    expect(find.text(l.themeFollowsSystem), findsOneWidget);
    expect(l.themeFollowsSystem, contains('iPhone'));
  });

  testWidgetsOnSchoolDay('đúng một theme mang nhãn "Mặc định"', (tester) async {
    await pumpScreen(
      tester,
      (c) => ThemePickerScreen(controller: c),
      size: const Size(375, 2400),
    );
    final l = l10nOf(tester);
    expect(find.text(l.themeDefaultTag), findsOneWidget);
  });

  testWidgetsOnSchoolDay('nhãn "Mặc định" nằm cùng thẻ với Khu rừng nhỏ', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      (c) => ThemePickerScreen(controller: c),
      size: const Size(375, 2400),
    );
    final l = l10nOf(tester);
    final tagTop = tester.getTopLeft(find.text(l.themeDefaultTag)).dy;
    final forestTop = tester.getTopLeft(find.text(l.themeName('default'))).dy;
    final bloomTop = tester.getTopLeft(find.text(l.themeName('bloom'))).dy;
    // Khu rừng nhỏ đang được chọn nên thẻ có 3 mục (tên, "Mặc định", "Đang
    // dùng"): ở bề ngang 375 nhãn có thể xuống dòng thứ hai của chính thẻ đó.
    // Vì vậy so theo thẻ (cách tên dưới 60pt), không so cùng một dòng.
    expect((tagTop - forestTop).abs(), lessThan(60));
    expect((tagTop - bloomTop).abs(), greaterThan(100));
  });

  testWidgetsOnSchoolDay('chọn theme khác thì nhãn "Mặc định" vẫn ở Khu rừng nhỏ', (
    tester,
  ) async {
    final c = await pumpScreen(
      tester,
      (c) => ThemePickerScreen(controller: c),
      size: const Size(375, 2400),
    );
    final l = l10nOf(tester);
    final done = c.setTheme('bloom');
    await tester.pumpAndSettle();
    await done;
    expect(find.text(l.themeDefaultTag), findsOneWidget);
    expect(find.text(l.themeInUse), findsOneWidget);
    final tagTop = tester.getTopLeft(find.text(l.themeDefaultTag)).dy;
    final inUseTop = tester.getTopLeft(find.text(l.themeInUse)).dy;
    expect((tagTop - inUseTop).abs(), greaterThan(100),
        reason: 'hai nhãn nằm ở hai thẻ khác nhau');
  });

  testWidgetsOnSchoolDay('chữ cỡ 2,0 ở iPhone SE: không tràn', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(
      tester,
      (c) => ThemePickerScreen(controller: c),
      size: const Size(320, 568),
    );
    expect(tester.takeException(), isNull);
  });
}
