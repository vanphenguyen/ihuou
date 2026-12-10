// F-02: lời nhắc không được cạn khi app mở xuyên đêm hoặc quay lại từ nền.
// Và: lưu lỗi hay dữ liệu cũ hỏng thì người dùng phải được báo.
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/data/sample_data.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/services/avatar_store.dart';
import 'package:ihuou/services/notifications.dart';
import 'package:ihuou/services/store.dart';
import 'package:ihuou/services/widget_bridge.dart';
import 'package:ihuou/widgets/clock_watcher.dart';
import 'package:ihuou/widgets/notice_host.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/harness.dart';

/// Đếm số lần đặt lại lời nhắc.
class _Counting extends NotificationService {
  _Counting() : super(enabled: false);

  int reschedules = 0;

  @override
  Future<void> reschedule(
    List<StudentProfile> profiles, {
    String? languageCode,
    DateTime? now,
  }) async => reschedules++;

  /// Số lần app đọc lại quyền thông báo (không hỏi).
  int checks = 0;

  @override
  Future<bool?> checkPermission() async {
    checks++;
    return null;
  }
}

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

AppController _make(AppStore store, NotificationService n) => AppController(
  store: store,
  notifications: n,
  widgets: const WidgetBridge(enabled: false),
  avatarStorage: MemoryAvatarStorage(),
);

void _freshPrefs() => SharedPreferencesAsyncPlatform.instance =
    InMemorySharedPreferencesAsync.empty();

void main() {
  group('ClockWatcher', () {
    testWidgets('qua nửa đêm khi app đang mở thì đặt lại lời nhắc', (tester) async {
      _freshPrefs();
      var now = DateTime(2026, 11, 23, 22);
      await withClock(Clock(() => now), () async {
        final fake = _Counting();
        final c = _make(AppStore(prefs: SharedPreferencesAsync()), fake);
        await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
        await c.load();
        final before = fake.reschedules;
        expect(c.today, const DateKey(2026, 11, 23));

        await tester.pumpWidget(
          ClockWatcher(controller: c, child: const SizedBox.shrink()),
        );
        // Đồng hồ sang ngày mới rồi để hẹn giờ nửa đêm nổ.
        now = DateTime(2026, 11, 24, 0, 5);
        await tester.pump(const Duration(hours: 3));

        expect(fake.reschedules, greaterThan(before));
        expect(c.today, const DateKey(2026, 11, 24));
        // Gỡ widget để hẹn giờ bị hủy, không còn Timer treo khi test kết thúc.
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });

    testWidgets('quay lại từ nền sau nhiều giờ thì đặt lại lời nhắc', (tester) async {
      _freshPrefs();
      var now = DateTime(2026, 11, 23, 9);
      await withClock(Clock(() => now), () async {
        final fake = _Counting();
        final c = _make(AppStore(prefs: SharedPreferencesAsync()), fake);
        await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
        await c.load();
        await tester.pumpWidget(
          ClockWatcher(controller: c, child: const SizedBox.shrink()),
        );
        final before = fake.reschedules;

        // Mở lại sau 5 phút: không làm gì (tránh tốn công khi mở liên tục).
        now = DateTime(2026, 11, 23, 9, 5);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
        expect(fake.reschedules, before);

        // Mở lại sau hơn một giờ, cùng ngày: đặt lại.
        now = DateTime(2026, 11, 23, 14);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
        expect(fake.reschedules, greaterThan(before));
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });
  });

  group('đổi ngôn ngữ của máy', () {
    testWidgets('xếp lại lời nhắc để thông báo đổi theo ngôn ngữ mới', (tester) async {
      _freshPrefs();
      final now = DateTime(2026, 11, 23, 9);
      await withClock(Clock(() => now), () async {
        final fake = _Counting();
        final c = _make(AppStore(prefs: SharedPreferencesAsync()), fake);
        await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
        await c.load();
        await tester.pumpWidget(
          ClockWatcher(controller: c, child: const SizedBox.shrink()),
        );
        final before = fake.reschedules;

        // Cùng ngày, mới 0 phút: chỉ riêng việc đổi ngôn ngữ cũng phải xếp lại.
        tester.binding.handleLocaleChanged();
        await tester.pump();
        expect(fake.reschedules, greaterThan(before));
        await tester.pumpWidget(const SizedBox.shrink());
      });
    });
  });

  group('NoticeHost: báo người dùng khi lưu lỗi hoặc dữ liệu hỏng', () {
    testWidgets('lưu lỗi hiện dòng báo, lần sau không báo lại', (tester) async {
      _freshPrefs();
      final store = _Flaky();
      final c = _make(store, NotificationService(enabled: false));
      await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
      await tester.pumpWidget(
        wrapApp(
          NoticeHost(controller: c, child: const Scaffold(body: SizedBox())),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));
      expect(find.text(l.noticeSaveFailed), findsNothing);

      store.failSave = true;
      await expectLater(c.setTheme('bloom'), throwsA(isA<StateError>()));
      await tester.pump();
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsOneWidget);
      expect(c.notice, isNull, reason: 'đã hiện thì phải xóa khỏi controller');
    });

    testWidgets('dữ liệu cũ hỏng: báo ngay khi mở app', (tester) async {
      _freshPrefs();
      await SharedPreferencesAsync().setString(AppStore.dataKey, 'hong {{{');
      final c = _make(
        AppStore(prefs: SharedPreferencesAsync()),
        NotificationService(enabled: false),
      );
      await c.load();
      await tester.pumpWidget(
        wrapApp(
          NoticeHost(controller: c, child: const Scaffold(body: SizedBox())),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));
      expect(find.text(l.noticeDataRecovered), findsOneWidget);
    });

    testWidgets('thông báo không tự tắt: còn sau 20 giây, chỉ mất khi bấm Đã hiểu', (
      tester,
    ) async {
      _freshPrefs();
      final store = _Flaky();
      final c = _make(store, NotificationService(enabled: false));
      await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
      await tester.pumpWidget(
        wrapApp(
          NoticeHost(controller: c, child: const Scaffold(body: SizedBox())),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));

      store.failSave = true;
      await expectLater(c.setTheme('bloom'), throwsA(isA<StateError>()));
      await tester.pump();
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsOneWidget);

      // Giả lập 20 giây (lâu hơn mọi SnackBar cũ): dải báo phải còn nguyên.
      await tester.pump(const Duration(seconds: 20));
      await tester.pump(const Duration(seconds: 20));
      expect(find.text(l.noticeSaveFailed), findsOneWidget);
      expect(find.text(l.noticeAcknowledge), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);

      // Nút đủ 44pt và dải báo là vùng đọc tự động của VoiceOver.
      expect(
        tester.getSize(find.byType(OutlinedButton)).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.liveRegion == true,
        ),
        findsWidgets,
      );

      await tester.tap(find.text(l.noticeAcknowledge));
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsNothing);
      expect(find.text(l.noticeAcknowledge), findsNothing);
    });

    testWidgets('nhiều thông báo cùng lúc: xếp hàng, hiện lần lượt, không mất cái nào', (
      tester,
    ) async {
      _freshPrefs();
      final store = _Flaky();
      final c = _make(store, NotificationService(enabled: false));
      await c.restore(SampleData.appData(today: const DateKey(2026, 11, 23)));
      await tester.pumpWidget(
        wrapApp(
          NoticeHost(controller: c, child: const Scaffold(body: SizedBox())),
        ),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(tester.element(find.byType(Scaffold)));

      // Thông báo thứ nhất: lưu lỗi.
      store.failSave = true;
      await expectLater(c.setTheme('bloom'), throwsA(isA<StateError>()));
      await tester.pump();
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsOneWidget);

      // Thông báo thứ hai đến khi thứ nhất còn đang hiện: dữ liệu cũ hỏng.
      await SharedPreferencesAsync().setString(AppStore.dataKey, 'hong {{{');
      await c.load();
      await tester.pump();
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsOneWidget);
      expect(find.text(l.noticeDataRecovered), findsNothing);

      // Bấm Đã hiểu: thông báo thứ nhất mất, thứ hai hiện ra.
      await tester.tap(find.text(l.noticeAcknowledge));
      await tester.pump();
      expect(find.text(l.noticeSaveFailed), findsNothing);
      expect(find.text(l.noticeDataRecovered), findsOneWidget);

      // Bấm lần nữa: hết thông báo.
      await tester.tap(find.text(l.noticeAcknowledge));
      await tester.pump();
      expect(find.text(l.noticeDataRecovered), findsNothing);
      expect(find.text(l.noticeAcknowledge), findsNothing);
    });
  });
}
