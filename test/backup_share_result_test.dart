// A-24: chỉ báo "Đã tạo file sao lưu" khi bảng chia sẻ trả về thành công.
// ignore_for_file: depend_on_referenced_packages
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/screens/backup_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:share_plus_platform_interface/share_plus_platform_interface.dart';

import 'support/harness.dart';

class _FakeShare extends SharePlatform with MockPlatformInterfaceMixin {
  _FakeShare(this.status);
  final ShareResultStatus status;

  @override
  Future<ShareResult> shareXFiles(
    List<XFile> files, {
    String? subject,
    String? text,
    Rect? sharePositionOrigin,
    List<String>? fileNameOverrides,
  }) async => ShareResult('', status);
}

class _FakePaths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> getTemporaryPath() async => Directory.systemTemp.path;
}

Future<void> runExport(WidgetTester tester, ShareResultStatus status) async {
  SharePlatform.instance = _FakeShare(status);
  PathProviderPlatform.instance = _FakePaths();
  await pumpScreen(tester, (c) => BackupScreen(controller: c),
      size: const Size(375, 1600));
  final button = find.ancestor(
    of: find.byIcon(Icons.ios_share_outlined),
    matching: find.bySubtype<ButtonStyleButton>(),
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
  // Ghi file thật cần thời gian thật: chờ vài lượt cho tới khi xong việc.
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('bấm hủy bảng chia sẻ thì không báo đã tạo file', (tester) async {
    await runExport(tester, ShareResultStatus.dismissed);
    expect(find.text(l10nOf(tester).backupExportDone), findsNothing);
  });

  testWidgets('chia sẻ xong thì báo đã tạo file', (tester) async {
    await runExport(tester, ShareResultStatus.success);
    expect(find.text(l10nOf(tester).backupExportDone), findsOneWidget);
  });
}
