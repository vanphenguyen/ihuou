import 'dart:typed_data';
import 'dart:ui' as ui;

import '../models/avatar.dart';
import 'avatar_crop.dart';

/// Ảnh quá nhỏ (cạnh ngắn dưới mức này) bị từ chối: cắt ra sẽ chỉ còn một mảng
/// nhòe, không dùng làm ảnh đại diện được.
const int avatarMinSide = 32;

/// Giải mã ảnh người dùng chọn (JPEG, PNG, HEIC...) để cắt.
///
/// Cạnh dài được thu về tối đa [maxSide] điểm ảnh ngay lúc giải mã, nên ảnh
/// 12000 điểm ảnh cũng không làm đầy bộ nhớ. Ném [FormatException] nếu không
/// phải ảnh hoặc ảnh quá nhỏ.
Future<ui.Image> decodeAvatarSource(
  Uint8List bytes, {
  int maxSide = 2048,
}) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
  try {
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    try {
      final w = descriptor.width;
      final h = descriptor.height;
      if (w < avatarMinSide || h < avatarMinSide) {
        throw const FormatException('image too small');
      }
      final codec = await descriptor.instantiateCodec(
        targetWidth: w >= h && w > maxSide ? maxSide : null,
        targetHeight: h > w && h > maxSide ? maxSide : null,
      );
      try {
        final frame = await codec.getNextFrame();
        return frame.image;
      } finally {
        codec.dispose();
      }
    } finally {
      descriptor.dispose();
    }
  } finally {
    buffer.dispose();
  }
}

/// Cắt [source] theo [crop] và mã hóa thành PNG vuông [pixels] x [pixels].
///
/// Khung tròn: bốn góc để trong suốt. Khung vuông: ảnh kín, lúc hiển thị mới
/// bo góc. Dùng đúng công thức vùng cắt của màn hình cắt ảnh, nên ảnh lưu giống
/// hệt cái người dùng thấy trong khung.
Future<Uint8List> renderAvatarPng(
  ui.Image source,
  AvatarCrop crop,
  AvatarShape shape, {
  int pixels = avatarPixels,
}) async {
  final sourceSize = ui.Size(
    source.width.toDouble(),
    source.height.toDouble(),
  );
  final src = crop.sourceRect(sourceSize);
  final dst = ui.Rect.fromLTWH(0, 0, pixels.toDouble(), pixels.toDouble());

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder, dst);
  if (shape == AvatarShape.circle) {
    canvas.clipPath(ui.Path()..addOval(dst), doAntiAlias: true);
  }
  // Thu nhỏ nhiều lần thì dùng lọc có mipmap để ảnh không bị răng cưa.
  final paint = ui.Paint()
    ..isAntiAlias = true
    ..filterQuality = src.width > pixels * 2
        ? ui.FilterQuality.medium
        : ui.FilterQuality.high;
  canvas.drawImageRect(source, src, dst, paint);

  final picture = recorder.endRecording();
  final image = await picture.toImage(pixels, pixels);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw const FormatException('encode failed');
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  } finally {
    image.dispose();
    picture.dispose();
  }
}
