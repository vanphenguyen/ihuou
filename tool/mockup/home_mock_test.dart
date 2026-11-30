// Xuất ảnh mẫu Trang chủ cho 4 bản theme.
// Chạy: flutter test tool/mockup/home_mock_test.dart --update-goldens
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mock_home.dart';
import 'mock_theme.dart';

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    nunito.addFont(rootBundle.load('assets/fonts/Nunito-$w.ttf'));
  }
  await nunito.load();
  final icons = FontLoader('MaterialIcons');
  final bytes = File(
          '${Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter'}'
          '/bin/cache/artifacts/material_fonts/materialicons-regular.otf')
      .readAsBytesSync();
  icons.addFont(Future.value(ByteData.view(bytes.buffer)));
  await icons.load();
}

Future<ui.Image> _img(String path) async {
  final codec =
      await ui.instantiateImageCodec(File(path).readAsBytesSync());
  return (await codec.getNextFrame()).image;
}

void main() {
  for (final t in mockThemes) {
    testWidgets('home ${t.file}', (tester) async {
      await tester.runAsync(_loadFonts);
      final imgs = await tester.runAsync(() async => [
            await _img('tool/mockup/deer/${t.mascot}/2.png'),
            await _img('tool/mockup/deer/${t.mascot}/5.png'),
          ]);
      tester.view.physicalSize = const Size(393 * 3, 852 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: HomeMock(t: t, wave: imgs![0], face: imgs[1]),
        ),
      ));
      await tester.pump();
      await expectLater(find.byType(RepaintBoundary).first,
          matchesGoldenFile('out/home_${t.file}.png'));
    });
  }
}
