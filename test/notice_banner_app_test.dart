// Mục 1.1 trong app thật: dải báo nằm ở `builder` của MaterialApp, nên màn nào
// được đẩy lên trên khung chính (Môn học, Sao lưu...) cũng không che được nó.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/screens/subjects_screen.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// Kho dữ liệu giả lập ổ đĩa đầy.
class _Flaky extends AppStore {
  _Flaky() : super(prefs: SharedPreferencesAsync());

  bool failSave = false;

  @override
  Future<void> save(AppData data) async {
    if (failSave) throw StateError('disk full');
    return super.save(data);
  }
}

void main() {
  testWidgets(
    'IHuouApp: dải báo còn khi có màn khác đẩy lên, chỉ mất khi bấm',
    (tester) async {
      tester.view.physicalSize = const Size(375, 667) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final store = _Flaky();
      final c = AppController(
        store: store,
        notifications: NotificationService(enabled: false),
        widgets: const WidgetBridge(enabled: false),
        avatarStorage: MemoryAvatarStorage(),
      );
      await c.restore(
        SampleData.appData(today: DateKey.today()),
        askPermission: false,
      );
      await c.setLanguage('vi');

      await tester.pumpWidget(IHuouApp(controller: c));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      );
      expect(find.text(l.noticeAcknowledge), findsNothing);

      // Lưu lỗi: dải báo hiện ở đầu khung chính.
      store.failSave = true;
      await expectLater(c.setTheme('bloom'), throwsA(isA<StateError>()));
      await tester.pump();
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsOneWidget);

      // Đẩy một màn khác lên trên: dải báo vẫn thấy được và bấm được.
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => SubjectsScreen(controller: c),
            ),
          );
      await tester.pumpAndSettle();
      expect(find.byType(SubjectsScreen), findsOneWidget);
      expect(find.text(l.noticeSaveFailed), findsOneWidget);
      final button = find.text(l.noticeAcknowledge);
      expect(
        button.hitTestable(),
        findsOneWidget,
        reason: 'nút bị màn khác che',
      );

      // 20 giây sau vẫn còn, bấm "Đã hiểu" mới mất.
      await tester.pump(const Duration(seconds: 20));
      expect(find.text(l.noticeSaveFailed), findsOneWidget);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(l.noticeSaveFailed), findsNothing);
      expect(find.byType(SubjectsScreen), findsOneWidget);
    },
  );
}
