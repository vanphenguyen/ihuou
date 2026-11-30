// Vẽ thử các tư thế hươu con để kiểm tra.
// Chạy: flutter test tool/mockup/deer_test.dart --update-goldens
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'deer.dart';

Widget _cell(DeerPainter p, {bool square = false}) => Container(
      width: 420,
      height: square ? 380 : 500,
      margin: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5E1),
        borderRadius: BorderRadius.circular(28),
      ),
      child: CustomPaint(painter: p, size: Size.infinite),
    );

void main() {
  testWidgets('deer poses', (tester) async {
    tester.view.physicalSize = const Size(1880, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          child: Container(
            color: const Color(0xFFFFFFFF),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(children: [
                  _cell(DeerPainter(pose: DeerPose.reading)),
                  _cell(DeerPainter(pose: DeerPose.wave, wink: true)),
                  _cell(DeerPainter(
                      pose: DeerPose.cheer, accessory: DeerAccessory.leaf)),
                  _cell(DeerPainter(
                      pose: DeerPose.reading,
                      accessory: DeerAccessory.scarf,
                      book: const Color(0xFFE8833A))),
                ]),
                Row(children: [
                  _cell(DeerPainter(headOnly: true), square: true),
                  _cell(
                      DeerPainter(
                          headOnly: true,
                          wink: true,
                          accessory: DeerAccessory.flower),
                      square: true),
                  _cell(
                      DeerPainter(
                          pose: DeerPose.wave,
                          accessory: DeerAccessory.flower,
                          book: const Color(0xFFD86FA8)),
                      square: true),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(RepaintBoundary).first,
      matchesGoldenFile('out/deer_poses_v3.png'),
    );
  });
}
