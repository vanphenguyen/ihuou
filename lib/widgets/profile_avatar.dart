import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../models/avatar.dart';
import '../style/mascot.dart';
import '../style/tokens.dart';

/// Vẽ một ảnh đại diện đã cắt trong khung tròn hoặc vuông bo góc kiểu iOS.
///
/// Dùng cho cả ảnh đã lưu lẫn bản xem trước trong biểu mẫu hồ sơ.
class AvatarView extends StatelessWidget {
  const AvatarView({
    super.key,
    required this.bytes,
    required this.shape,
    this.size = 56,
  });

  final Uint8List bytes;
  final AvatarShape shape;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    final side = BorderSide(color: t.separator);
    // Giải mã đúng cỡ hiển thị để đỡ tốn bộ nhớ.
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return Semantics(
      image: true,
      label: AppLocalizations.of(context).avatarTitle,
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          clipBehavior: Clip.antiAlias,
          // Khung tròn giữ tròn ở mọi theme (người dùng tự chọn). Khung vuông:
          // theme cũ bo góc squircle như trước, Pixel Pop góc vuông.
          decoration: ShapeDecoration(
            color: t.highlight,
            shape: shape == AvatarShape.circle
                ? CircleBorder(side: side)
                : t.box(size * 0.28, side: side),
          ),
          child: Image.memory(
            bytes,
            width: size,
            height: size,
            fit: BoxFit.cover,
            cacheWidth: px,
            cacheHeight: px,
            gaplessPlayback: true,
            // Ảnh hỏng thì quay về hình linh vật, không để ô trống.
            errorBuilder: (_, _, _) => MascotAvatar(size: size),
          ),
        ),
      ),
    );
  }
}

/// Ảnh đại diện của một hồ sơ (BR-21).
///
/// Hồ sơ có ảnh tự chọn thì hiện ảnh đó. Không có ảnh (hoặc file ảnh hỏng) thì
/// hiện khuôn mặt linh vật theo theme, nên mọi chỗ dùng widget này không cần tự
/// xử lý trường hợp thiếu ảnh.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.controller,
    required this.profileId,
    this.size = 56,
  });

  final AppController controller;
  final String profileId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bytes = controller.avatarBytes(profileId);
    final shape = controller.avatarShapeOf(profileId);
    if (bytes == null || shape == null) return MascotAvatar(size: size);
    return AvatarView(bytes: bytes, shape: shape, size: size);
  }
}
