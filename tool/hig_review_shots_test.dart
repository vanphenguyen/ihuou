// Ảnh trước/sau cho đợt 1 sửa giao diện theo review Apple HIG (07/12/2026).
//
// Không có bản git để dựng lại mã cũ, nên "trước" là bản vẽ lại đúng mã cũ
// (SnackBar, bảng nhập cũ, tiêu đề FittedBox) và "sau" là widget thật của app.
//
// Không nằm trong test/ nên không chạy cùng `flutter test`. Chạy riêng:
//
//   flutter test tool/hig_review_shots_test.dart --update-goldens
//
// Ảnh ra ở tool/redesign_out/hig_*.png (thư mục này đã bị .gitignore).
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/screens/home_shell.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/style/themes.dart';
import 'package:ihuou/style/tokens.dart';
import 'package:ihuou/widgets/common.dart';
import 'package:ihuou/widgets/notice_host.dart';
import 'package:ihuou/widgets/ui_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<void> _loadFonts() async {
  final nunito = FontLoader('Nunito');
  for (final w in const ['400', '600', '700', '800', '900']) {
    final bytes = File('assets/fonts/Nunito-$w.ttf').readAsBytesSync();
    nunito.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await nunito.load();
  final root =
      Platform.environment['FLUTTER_ROOT'] ?? 'D:/WORK/AI/tools/flutter';
  final icons = File(
    '$root/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
  );
  if (icons.existsSync()) {
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.view(icons.readAsBytesSync().buffer)));
    await loader.load();
  }
}

/// Kho dữ liệu giả lập ổ đĩa đầy, để bật dải báo "Chưa lưu được".
class _FailStore extends AppStore {
  _FailStore() : super(prefs: SharedPreferencesAsync());

  bool fail = false;

  @override
  Future<void> save(AppData data) async {
    if (fail) throw StateError('disk full');
    return super.save(data);
  }
}

AppController _newController([AppStore? store]) {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();
  return AppController(
    store: store ?? AppStore(prefs: SharedPreferencesAsync()),
    notifications: NotificationService(enabled: false),
    widgets: const WidgetBridge(enabled: false),
    avatarStorage: MemoryAvatarStorage(),
  );
}

Widget _app(
  Widget home, {
  bool dark = false,
  bool highContrast = false,
  double scale = 1,
}) {
  final spec = ThemeCatalog.byId(null);
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(spec, dark: dark, highContrast: highContrast),
    locale: const Locale('vi'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: child!,
    ),
    home: home,
  );
}

Future<void> _precacheImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await tester.pump(const Duration(milliseconds: 300));
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(393 * 3, 852 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  tester.view.viewPadding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  addTearDown(tester.view.reset);
}

Future<void> _shot(WidgetTester tester, String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('redesign_out/hig_$name.png'),
);

// ---------------------------------------------------------------------------
// Mã CŨ vẽ lại, chỉ để chụp "trước".

/// Tiêu đề trang cũ: ép một dòng bằng FittedBox.
class _OldPageHeader extends StatelessWidget {
  const _OldPageHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                title,
                maxLines: 1,
                softWrap: false,
                style: uiText(30, FontWeight.w900, t.label),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(right: Insets.sm),
            child: RoundButton(icon: Icons.event_outlined, tooltip: 'Lịch thi'),
          ),
          const RoundButton(icon: Icons.add, tooltip: 'Thêm', filled: true),
        ],
      ),
    );
  }
}

/// Bảng nhập cũ: vạch kéo giả, Hủy bên phải, không đóng bằng vuốt.
Future<void> _showOldSheet(
  BuildContext context,
  String title,
  Widget Function(BuildContext) builder,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    builder: (context) {
      final t = context.glass;
      return SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(Insets.screen),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: Insets.md),
                  decoration: ShapeDecoration(
                    color: t.tertiaryLabel,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.screen),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(AppLocalizations.of(context).actionCancel),
                    ),
                  ],
                ),
              ),
              builder(context),
            ],
          ),
        ),
      );
    },
  );
}

// ---------------------------------------------------------------------------

class _SheetHost extends StatelessWidget {
  const _SheetHost({
    required this.name,
    required this.shortName,
    required this.useNew,
  });

  final TextEditingController name;
  final TextEditingController shortName;
  final bool useNew;

  Widget _body(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppField(controller: name, label: l.subjectsName),
        AppField(controller: shortName, label: l.subjectsShortName),
        FilledButton(onPressed: () {}, child: Text(l.actionSave)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: Center(
        child: FilledButton(
          onPressed: () => useNew
              ? showFormSheet<void>(
                  context,
                  title: l.subjectsAdd,
                  builder: _body,
                )
              : _showOldSheet(context, l.subjectsAdd, _body),
          child: const Text('Mở'),
        ),
      ),
    );
  }
}

void main() {
  setUpAll(_loadFonts);

  // 1.4: tiêu đề trang ở cỡ chữ hệ thống x3.
  for (final useNew in [false, true]) {
    final tag = useNew ? 'sau' : 'truoc';
    testWidgets('tiêu đề x3 $tag', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  if (useNew)
                    const PageHeader(
                      'Việc cần làm',
                      actionIcon: Icons.add,
                      actionTooltip: 'Thêm',
                      trailing: Padding(
                        padding: EdgeInsets.only(right: Insets.sm),
                        child: RoundButton(
                          icon: Icons.event_outlined,
                          tooltip: 'Lịch thi',
                        ),
                      ),
                    )
                  else
                    const _OldPageHeader('Việc cần làm'),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Chữ thân bài',
                      style: uiText(17, FontWeight.w400, Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
          ),
          scale: 3,
        ),
      );
      await tester.pumpAndSettle();
      await _shot(tester, 'tieude_x3_$tag');
    });
  }

  // 1.1: thông báo "chưa lưu được". Trước: SnackBar tự tắt. Sau: dải báo.
  testWidgets('thông báo trước (SnackBar)', (tester) async {
    _phone(tester);
    final c = _newController();
    await c.loadSample();
    await tester.pumpWidget(_app(HomeShell(controller: c)));
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    final ctx = tester.element(find.byType(HomeShell));
    ScaffoldMessenger.of(ctx).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(ctx).noticeSaveFailed),
        duration: const Duration(seconds: 6),
      ),
    );
    // Một lần pump để SnackBar bắt đầu hiệu ứng, lần hai để nó hiện đủ.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    await _shot(tester, 'thongbao_truoc');
    // Đợi hết 6 giây: SnackBar tự biến mất, người đọc chậm không xem lại được.
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
  });

  testWidgets('thông báo sau (dải báo)', (tester) async {
    _phone(tester);
    final store = _FailStore();
    final c = _newController(store);
    await c.loadSample();
    await tester.pumpWidget(
      _app(
        NoticeHost(
          controller: c,
          child: HomeShell(controller: c),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _precacheImages(tester);
    store.fail = true;
    try {
      await c.setTheme('bloom');
    } catch (_) {}
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));
    await _shot(tester, 'thongbao_sau_30s');
  });

  // 1.3: bảng nhập liệu. Trước: vạch kéo nhưng không kéo được, Hủy bên phải.
  // Sau: Hủy bên trái, vuốt xuống được, đã sửa thì hỏi "Bỏ thay đổi?".
  for (final useNew in [false, true]) {
    final tag = useNew ? 'sau' : 'truoc';
    testWidgets('bảng nhập $tag', (tester) async {
      _phone(tester);
      final name = TextEditingController(text: 'Toán');
      final shortName = TextEditingController();
      addTearDown(name.dispose);
      addTearDown(shortName.dispose);
      await tester.pumpWidget(
        _app(_SheetHost(name: name, shortName: shortName, useNew: useNew)),
      );
      await tester.tap(find.text('Mở'));
      await tester.pumpAndSettle();
      await _shot(tester, 'bangnhap_$tag');

      if (useNew) {
        // Gõ thêm chữ rồi vuốt xuống: phải hiện hộp hỏi xác nhận.
        await tester.enterText(find.byType(TextField).first, 'Toán nâng cao');
        await tester.pumpAndSettle();
        await tester.fling(
          find.byType(TextField).first,
          const Offset(0, 500),
          1500,
        );
        await tester.pumpAndSettle();
        await _shot(tester, 'bangnhap_sau_hoixacnhan');
      }
    });
  }
}
