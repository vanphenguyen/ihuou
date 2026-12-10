import 'package:material_ui/material_ui.dart';

import 'app_controller.dart';
import 'l10n/app_localizations.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'style/themes.dart';
import 'widgets/clock_watcher.dart';
import 'widgets/notice_host.dart';

/// Gốc của ứng dụng.
///
/// Theo dõi [AppController] để đổi theme, đổi ngôn ngữ và chuyển giữa màn hình
/// chào mừng với màn hình chính mà không cần truyền trạng thái qua nhiều lớp.
class IHuouApp extends StatelessWidget {
  const IHuouApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    // ClockWatcher đứng ngoài cùng để không bị dựng lại mỗi lần dữ liệu đổi.
    return ClockWatcher(controller: controller, child: _build());
  }

  Widget _build() {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        // Theme lưu theo từng hồ sơ (BR-20.1). Chưa có hồ sơ thì dùng theme
        // mặc định của ứng dụng.
        final themeId = controller.activeProfile?.settings.themeId;
        final spec = ThemeCatalog.byId(themeId);
        final lang = controller.settings.languageCode;

        // MaterialApp chỉ tạo MediaQuery bên trong nó, nên ở đây phải tự bọc
        // một MediaQuery từ khung hình để đọc hai cài đặt Trợ năng của máy:
        // "Tăng độ tương phản" và "Giảm chuyển động". Đổi cài đặt khi app đang
        // mở thì cả hai tự cập nhật.
        return MediaQuery.fromView(
          view: View.of(context),
          child: Builder(
            builder: (context) => _materialApp(context, spec, lang),
          ),
        );
      },
    );
  }

  Widget _materialApp(BuildContext context, ThemeSpec spec, String? lang) {
    final highContrast = MediaQuery.highContrastOf(context);
    // Đọc cả hai cờ. Doc của Flutter ghi rõ: "Giảm chuyển động" của iOS bật cờ
    // `reduceMotion` và KHÔNG bật `disableAnimations` (cờ này là "Remove
    // animations" của Android). Chỉ đọc một cờ thì iPhone không có tác dụng.
    final reduceMotion =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.reduceMotionOf(context);
    return MaterialApp(
      title: 'iHuou',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(
        spec,
        dark: false,
        highContrast: highContrast,
        reduceMotion: reduceMotion,
      ),
      darkTheme: buildAppTheme(
        spec,
        dark: true,
        highContrast: highContrast,
        reduceMotion: reduceMotion,
      ),
      // Giảm chuyển động: đổi theme tức thì, không chuyển mượt.
      themeAnimationDuration: reduceMotion
          ? Duration.zero
          : kThemeAnimationDuration,
      themeMode: ThemeMode.system,
      // KHÔNG dùng `AppLocalizations.localizationsDelegates`.
      //
      // File đó do `flutter gen-l10n` tự sinh và nó lấy
      // `GlobalMaterialLocalizations` từ gói `flutter_localizations`. Còn
      // widget của app này lấy từ `material_ui`, mà gói đó khai báo một
      // kiểu `MaterialLocalizations` RIÊNG. Hai kiểu trùng tên nhưng khác
      // nhau, nên mọi màn hình có `AppBar` sẽ văng với lỗi
      // "No MaterialLocalizations found".
      //
      // `GlobalMaterialLocalizations.delegates` của `material_ui` đã gồm
      // đủ ba bộ đúng kiểu (material, cupertino, widgets).
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Null nghĩa là theo ngôn ngữ của máy (BRD 8.6: có quy tắc dự phòng
      // rõ ràng; máy dùng ngôn ngữ app không hỗ trợ thì về tiếng Anh).
      locale: lang == null ? null : Locale(lang),
      // NoticeHost hiện dải báo khi lưu lỗi hoặc dữ liệu cũ không đọc được.
      // Đặt ở `builder` (bao ngoài Navigator) chứ không đặt trong `home`: màn
      // nào được đẩy lên trên (Môn học, Sao lưu...) cũng không che được dải
      // báo, giống SnackBar cũ vốn hiện được trên mọi màn.
      builder: (context, child) =>
          NoticeHost(controller: controller, child: child!),
      // Tự lắng nghe controller để đổi giữa màn Chào mừng và khung chính:
      // `home` của MaterialApp chỉ đọc lúc tạo route, nên không trông chờ vào
      // việc MaterialApp dựng lại để thay màn.
      home: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => controller.isReady
            ? HomeShell(controller: controller)
            : WelcomeScreen(controller: controller),
      ),
    );
  }
}
