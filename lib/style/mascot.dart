import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Các tư thế của linh vật. Số thứ tự trùng tên file ảnh (1.png ... 7.png).
enum MascotPose {
  /// 1: đứng ôm sách.
  standBook,

  /// 2: vẫy tay chào.
  wave,

  /// 3: nhảy lên, cổ vũ.
  cheer,

  /// 4: ngồi đọc sách.
  sitReading,

  /// 5: chỉ có khuôn mặt (dùng làm ảnh đại diện).
  face,

  /// 6: nháy mắt.
  wink,

  /// 7: đeo cặp đi học.
  backpack,
}

/// Ảnh linh vật đóng gói sẵn trong app (assets/mascot/).
///
/// Không chọn ảnh từ máy, không chụp ảnh, nên app không xin quyền gì.
abstract final class MascotArt {
  /// Theme nào dùng bộ ảnh nào.
  ///
  /// Little Forest (`default`) chưa có bộ ảnh riêng nên tạm dùng bộ của
  /// Brave Explorer (L-10). Khi chủ dự án có ảnh riêng:
  /// 1. chép 7 ảnh `1.png` ... `7.png` vào `assets/mascot/forest/`
  ///    (thứ tự tư thế theo [MascotPose]);
  /// 2. thêm dòng `- assets/mascot/forest/` vào mục `assets:` của pubspec.yaml;
  /// 3. đổi [forestArtReady] thành `true`.
  /// Không phải sửa màn hình nào khác.
  static const bool forestArtReady = false;

  /// Thư mục ảnh riêng của Little Forest (dùng khi [forestArtReady]).
  static const String forestSet = 'forest';

  static const Map<String, String> setByTheme = {
    'default': forestArtReady ? forestSet : 'explorer',
    'bloom': 'bloom',
    'explorer': 'explorer',
    // Pixel Pop TẠM dùng bộ Brave Explorer: bộ ảnh pixel riêng chưa làm
    // (xem báo cáo đợt Pixel Pop). Khi có 7 ảnh ở assets/mascot/pixel/:
    // thêm dòng `- assets/mascot/pixel/` vào pubspec.yaml rồi đổi giá trị
    // dưới đây thành 'pixel'. Không phải sửa màn hình nào khác.
    'pixel': 'explorer',
  };

  static const String fallbackSet = 'explorer';

  static String setFor(String themeId) => setByTheme[themeId] ?? fallbackSet;

  /// Đường dẫn ảnh của một tư thế trong một bộ.
  static String path(String set, MascotPose pose) =>
      'assets/mascot/$set/${pose.index + 1}.png';
}

/// Ảnh linh vật theo theme đang dùng.
///
/// Ảnh chỉ để trang trí, nên trình đọc màn hình bỏ qua. Nếu thiếu file ảnh
/// thì vẽ ô trống thay vì báo lỗi.
class Mascot extends StatelessWidget {
  const Mascot(this.pose, {super.key, required this.size, this.set});

  final MascotPose pose;

  /// Chiều cao tối đa của ảnh. Ảnh không chứa chữ nên đặt cỡ cố định được.
  final double size;

  /// Bộ ảnh riêng; để null thì lấy theo theme đang dùng.
  final String? set;

  @override
  Widget build(BuildContext context) {
    final folder = set ?? context.glass.mascotSet;
    return ExcludeSemantics(
      child: SizedBox(
        height: size,
        width: size,
        child: Image.asset(
          MascotArt.path(folder, pose),
          fit: BoxFit.contain,
          // Ảnh gốc khoảng 400px; giải mã đúng cỡ hiển thị để đỡ tốn bộ nhớ.
          cacheHeight: (size * MediaQuery.devicePixelRatioOf(context)).round(),
          errorBuilder: (_, _, _) => const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Ảnh đại diện tròn: khuôn mặt linh vật trên nền nhấn.
class MascotAvatar extends StatelessWidget {
  const MascotAvatar({super.key, this.size = 56, this.set});

  final double size;
  final String? set;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    // Pixel Pop: khung vuông nền trang trí, viền màu chữ chính (ảnh mẫu bản 2).
    if (t.square) {
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.08),
        decoration: ShapeDecoration(
          color: t.deco,
          shape: t.box(0, side: t.strong),
        ),
        child: Mascot(MascotPose.face, size: size, set: set),
      );
    }
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.07),
      decoration: BoxDecoration(color: t.highlight, shape: BoxShape.circle),
      clipBehavior: Clip.antiAlias,
      child: Mascot(MascotPose.face, size: size, set: set),
    );
  }
}
