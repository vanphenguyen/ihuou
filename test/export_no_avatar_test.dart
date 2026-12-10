// BR-21: ảnh đại diện KHÔNG BAO GIỜ vào PDF hay ảnh thời khóa biểu xuất ra.
// Test này đỏ nếu ai đó thêm lại công tắc "In kèm ảnh đại diện" hoặc vẽ ảnh
// đại diện vào tờ xuất. Trang chính sách web/privacy.html và ghi chú cho người
// duyệt Apple đang khai đúng điều này.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/screens/export_screen.dart';
import 'package:ihuou/widgets/export_sheet.dart';
import 'package:ihuou/widgets/profile_avatar.dart';
import 'package:material_ui/material_ui.dart';

import 'avatar_test.dart' show fakePng;
import 'support/harness.dart';

void main() {
  testWidgets('hồ sơ có ảnh đại diện: màn Xuất và in không có công tắc ảnh, '
      'tờ xuất không có ảnh', (tester) async {
    final c = await pumpScreen(
      tester,
      (c) => ExportScreen(controller: c),
      size: const Size(430, 2400),
    );

    // Đặt ảnh đại diện cho hồ sơ đang mở, đúng đường của app.
    var finished = false;
    final done = c
        .setAvatar(c.activeProfile!.id, fakePng(), AvatarShape.circle)
        .whenComplete(() => finished = true);
    for (var i = 0; i < 200 && !finished; i++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(await done, isTrue);
    expect(c.avatarBytes(c.activeProfile!.id), isNotNull);
    await tester.pumpAndSettle();

    // Không có công tắc nào về ảnh đại diện, ở cả hai ngôn ngữ.
    expect(find.textContaining('In kèm ảnh'), findsNothing);
    expect(find.textContaining('Print profile photo'), findsNothing);
    expect(find.textContaining('ảnh đại diện'), findsNothing);

    // Màn Xuất và in không có công tắc nào (QR đang tạm tắt).
    expect(find.byType(Switch), findsNothing);

    // Tờ xuất có mặt, nhưng không chứa ảnh đại diện.
    expect(find.byType(ExportSheet), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ExportSheet),
        matching: find.byType(AvatarView),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(ExportSheet),
        matching: find.byType(ProfileAvatar),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(ExportSheet),
        matching: find.byType(Image),
      ),
      findsWidgets, // chỉ là linh vật của theme
    );
  });
}
