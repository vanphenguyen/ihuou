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
    return ClockWatcher(
      controller: controller,
      child: _build(),
    );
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

        return MaterialApp(
          title: 'iHuou',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(spec, dark: false),
          darkTheme: buildAppTheme(spec, dark: true),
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
          // NoticeHost hiện dòng báo khi lưu lỗi hoặc dữ liệu cũ không đọc được.
          home: NoticeHost(
            controller: controller,
            child: controller.isReady
                ? HomeShell(controller: controller)
                : WelcomeScreen(controller: controller),
          ),
        );
      },
    );
  }
}
