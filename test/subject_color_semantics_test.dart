// Ô chọn màu môn học phải có nhãn VoiceOver và báo ô nào đang chọn (mục 1.2).
import 'dart:ui' show Tristate;

import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/subjects_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  testWidgets('mỗi ô màu có nhãn, chỉ ô đang chọn có selected', (tester) async {
    final handle = tester.ensureSemantics();
    final c = await pumpScreen(tester, (c) => SubjectsScreen(controller: c));
    final l = l10nOf(tester);
    await tester.tap(find.byTooltip(l.subjectsAdd).first);
    await tester.pumpAndSettle();

    // Đúng thứ tự bảng màu của màn hình.
    final names = [
      l.subjectColorBlue,
      l.subjectColorIndigo,
      l.subjectColorTeal,
      l.subjectColorMint,
      l.subjectColorGreen,
      l.subjectColorYellow,
      l.subjectColorOrange,
      l.subjectColorRed,
      l.subjectColorPink,
      l.subjectColorPurple,
      l.subjectColorBrown,
    ];
    expect(names.toSet().length, 11, reason: '11 tên màu không trùng nhau');

    Finder swatch(String name) => find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == name,
    );

    SemanticsData dataOf(String name) =>
        tester.getSemantics(swatch(name)).getSemanticsData();

    bool selected(String name) =>
        dataOf(name).flagsCollection.isSelected == Tristate.isTrue;

    for (final name in names) {
      expect(swatch(name), findsOneWidget, reason: 'thiếu ô "$name"');
      final d = dataOf(name);
      expect(d.label, name);
      expect(d.flagsCollection.isButton, isTrue, reason: '"$name" là nút');
    }

    // Môn mới dùng màu mặc định (xanh lơ): chỉ ô đó được chọn.
    expect(
      names.where(selected).toList(),
      [l.subjectColorTeal],
      reason: 'môn mới mặc định chọn xanh lơ',
    );

    // Chạm ô Đỏ: Đỏ được chọn, xanh lơ không còn.
    await tester.ensureVisible(swatch(l.subjectColorRed));
    await tester.tap(swatch(l.subjectColorRed));
    await tester.pumpAndSettle();
    expect(names.where(selected).toList(), [l.subjectColorRed]);

    expect(c.activeProfile, isNotNull);
    handle.dispose();
  });
}
