// BR-21: tính vùng cắt ảnh đại diện. Chỉ là phép tính, không cần dựng giao diện.
import 'dart:ui' show Offset, Rect, Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/logic/avatar_crop.dart';

void main() {
  const landscape = Size(400, 200);
  const portrait = Size(200, 400);
  const square = Size(1000, 1000);

  group('vùng cắt mặc định', () {
    test('ảnh ngang lấy chính giữa', () {
      final r = AvatarCrop.initial(landscape).sourceRect(landscape);
      expect(r, const Rect.fromLTWH(100, 0, 200, 200));
    });

    test('ảnh đứng lấy lệch lên trên (mặt người ở nửa trên)', () {
      final r = AvatarCrop.initial(portrait).sourceRect(portrait);
      expect(r.width, 200);
      expect(r.height, 200);
      expect(r.top, 50, reason: 'lệch lên trên so với giữa ảnh (100)');
      expect(r.top, lessThan(100));
    });

    test('ảnh vuông lấy cả ảnh', () {
      expect(
        AvatarCrop.initial(square).sourceRect(square),
        const Rect.fromLTWH(0, 0, 1000, 1000),
      );
    });
  });

  group('vùng cắt luôn nằm trọn trong ảnh', () {
    test('tâm lệch ra ngoài thì kéo vào', () {
      const crop = AvatarCrop(center: Offset(-500, 9999), zoom: 2);
      final r = crop.sourceRect(square);
      expect(r.left, greaterThanOrEqualTo(0));
      expect(r.top, greaterThanOrEqualTo(0));
      expect(r.right, lessThanOrEqualTo(1000));
      expect(r.bottom, lessThanOrEqualTo(1000));
      expect(r.width, 500);
      expect(r.height, 500);
    });

    test('thu phóng quá giới hạn thì kẹp lại', () {
      const crop = AvatarCrop(center: Offset(500, 500), zoom: 99);
      expect(crop.clamped(square).zoom, AvatarCrop.maxZoom);
      const low = AvatarCrop(center: Offset(500, 500), zoom: 0.1);
      expect(low.clamped(square).zoom, 1);
    });

    test('giá trị không phải số không làm văng', () {
      final crop = AvatarCrop(center: const Offset(double.nan, 5), zoom: double.nan);
      final r = crop.sourceRect(landscape);
      expect(r.width, 200);
      expect(r.left.isNaN, isFalse);
      expect(r.top.isNaN, isFalse);
    });

    test('vùng luôn là hình vuông, ở mọi cỡ ảnh và mọi mức phóng', () {
      for (final image in [landscape, portrait, square, const Size(3000, 40)]) {
        for (final zoom in [1.0, 1.5, 3.0, AvatarCrop.maxZoom]) {
          final r = AvatarCrop(center: const Offset(10, 10), zoom: zoom)
              .sourceRect(image);
          expect(r.width, closeTo(r.height, 1e-9));
          expect(r.left, greaterThanOrEqualTo(-1e-9));
          expect(r.right, lessThanOrEqualTo(image.width + 1e-9));
          expect(r.bottom, lessThanOrEqualTo(image.height + 1e-9));
        }
      }
    });
  });

  group('kéo ảnh', () {
    test('ngón tay kéo sang phải thì vùng cắt dịch sang trái', () {
      const start = AvatarCrop(center: Offset(500, 500), zoom: 2);
      // Khung 250pt hiện vùng 500 điểm ảnh: mỗi pt màn hình = 2 điểm ảnh gốc.
      final moved = start.panned(const Offset(50, 0), 250, square);
      expect(moved.center.dx, 400);
      expect(moved.center.dy, 500);
    });

    test('kéo quá mép thì dừng ở mép', () {
      const start = AvatarCrop(center: Offset(500, 500), zoom: 2);
      final moved = start.panned(const Offset(10000, 10000), 250, square);
      expect(moved.sourceRect(square).left, 0);
      expect(moved.sourceRect(square).top, 0);
    });
  });

  group('phóng to quanh một điểm', () {
    test('điểm dưới ngón tay đứng yên', () {
      const start = AvatarCrop(center: Offset(500, 500));
      final zoomed = start.zoomedAt(2, const Offset(0.25, 0.25), square);
      // Trước: khung phủ 0..1000, điểm (25%,25%) là (250,250).
      // Sau: khung rộng 500, điểm (25%,25%) phải vẫn là (250,250).
      final r = zoomed.sourceRect(square);
      expect(r.left + 0.25 * r.width, closeTo(250, 1e-6));
      expect(r.top + 0.25 * r.height, closeTo(250, 1e-6));
      expect(zoomed.zoom, 2);
    });

    test('phóng ở góc không làm vùng tràn ra ngoài ảnh', () {
      const start = AvatarCrop(center: Offset(500, 500));
      final zoomed = start.zoomedAt(6, const Offset(1, 1), square);
      final r = zoomed.sourceRect(square);
      expect(r.right, lessThanOrEqualTo(1000 + 1e-9));
      expect(r.bottom, lessThanOrEqualTo(1000 + 1e-9));
    });

    test('thu nhỏ về 1 thì lại phủ hết cạnh ngắn của ảnh', () {
      const start = AvatarCrop(center: Offset(300, 300), zoom: 4);
      final back = start.zoomedAt(1, const Offset(0.5, 0.5), landscape);
      expect(back.sourceRect(landscape).width, 200);
    });
  });
}
