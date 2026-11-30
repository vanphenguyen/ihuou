// Xuất ảnh mẫu Lịch học, Việc cần làm, Khác cho 4 bản theme.
// Chạy: flutter test tool/mockup/screens_mock_test.dart --update-goldens
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mock_more.dart';
import 'mock_tasks.dart';
import 'mock_theme.dart';
import 'mock_timetable.dart';

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    nunito.addFont(rootBundle.load('assets/fonts/Nunito-$w.ttf'));
  }
  await nunito.load();
  final icons = FontLoader('MaterialIcons');
  final root = Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final bytes = File(
          '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf')
      .readAsBytesSync();
  icons.addFont(Future.value(ByteData.view(bytes.buffer)));
  await icons.load();
}

Future<ui.Image> _img(String path) async {
  final codec = await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

Future<void> _shot(WidgetTester tester, Widget w, String name) async {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(Directionality(
    textDirection: TextDirection.ltr,
    child: RepaintBoundary(child: w),
  ));
  await tester.pump();
  await expectLater(
      find.byType(RepaintBoundary).first, matchesGoldenFile('out/$name.png'));
}

void main() {
  for (final t in mockThemes) {
    testWidgets('timetable ${t.file}', (tester) async {
      await tester.runAsync(_loadFonts);
      await _shot(tester, TimetableMock(t: t), 'timetable_${t.file}');
    });
    testWidgets('tasks ${t.file}', (tester) async {
      await tester.runAsync(_loadFonts);
      await _shot(tester, TasksMock(t: t), 'tasks_${t.file}');
    });
    testWidgets('more ${t.file}', (tester) async {
      await tester.runAsync(_loadFonts);
      final face =
          await tester.runAsync(() => _img('tool/mockup/deer/${t.mascot}/5.png'));
      await _shot(tester, MoreMock(t: t, face: face!), 'more_${t.file}');
    });
  }
}
