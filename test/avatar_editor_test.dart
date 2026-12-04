// BR-21: luồng chọn, đổi, xóa ảnh đại diện qua giao diện, với bộ chọn ảnh giả.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/models/avatar.dart';
import 'package:ihuou/services/photo_picker.dart';
import 'package:ihuou/widgets/avatar_editor.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

/// PNG 1x1 hợp lệ, để Image.memory giải mã được trong test.
final Uint8List tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// Bộ chọn ảnh giả: trả ảnh đặt sẵn, báo hủy (null) hoặc ném lỗi.
class FakePicker implements PhotoPicker {
  FakePicker({this.result, this.error});

  Uint8List? result;
  Object? error;
  int calls = 0;

  @override
  Future<Uint8List?> pickImage() async {
    calls++;
    if (error != null) throw error!;
    return result;
  }
}

Widget editor(AppController c) => Scaffold(
  body: SingleChildScrollView(
    child: AvatarEditor(controller: c, profileId: c.activeProfile!.id),
  ),
);

void main() {
  testWidgets('chưa có ảnh: chỉ có nút Chọn ảnh, không có nút Xóa ảnh', (
    tester,
  ) async {
    await pumpScreen(tester, editor, photoPicker: FakePicker());
    final l = l10nOf(tester);
    expect(find.text(l.avatarChoose), findsOneWidget);
    expect(find.text(l.avatarChange), findsNothing);
    expect(find.text(l.avatarRemove), findsNothing);
    // Dòng giải thích nói rõ không xin quyền Thư viện ảnh.
    expect(find.text(l.avatarHelp), findsOneWidget);
  });

  testWidgets('bấm Hủy ở bộ chọn ảnh thì không có gì thay đổi, không báo lỗi', (
    tester,
  ) async {
    final picker = FakePicker(); // result null = người dùng hủy
    final c = await pumpScreen(tester, editor, photoPicker: picker);
    final l = l10nOf(tester);

    await tester.tap(find.text(l.avatarChoose));
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    expect(c.avatarBytes(c.activeProfile!.id), isNull);
    expect(find.text(l.avatarPickFailed), findsNothing);
    expect(find.text(l.avatarCropTitle), findsNothing);
  });

  testWidgets('bộ chọn ảnh lỗi thì báo lỗi dưới nút, ảnh cũ giữ nguyên', (
    tester,
  ) async {
    final picker = FakePicker(error: StateError('không đọc được'));
    final c = await pumpScreen(tester, editor, photoPicker: picker);
    final l = l10nOf(tester);

    await tester.tap(find.text(l.avatarChoose));
    await tester.pumpAndSettle();

    expect(find.text(l.avatarPickFailed), findsOneWidget);
    expect(c.avatarBytes(c.activeProfile!.id), isNull);
    // Nút vẫn bấm lại được.
    await tester.tap(find.text(l.avatarChoose));
    await tester.pumpAndSettle();
    expect(picker.calls, 2);
  });

  testWidgets('chọn ảnh hợp lệ thì mở màn hình cắt ảnh', (tester) async {
    final picker = FakePicker(result: tinyPng);
    await pumpScreen(tester, editor, photoPicker: picker);
    final l = l10nOf(tester);

    await tester.tap(find.text(l.avatarChoose));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text(l.avatarCropTitle), findsOneWidget);
  });

  testWidgets('có ảnh: hiện Đổi ảnh và Xóa ảnh; xóa phải hỏi xác nhận', (
    tester,
  ) async {
    final c = await pumpScreen(tester, editor, photoPicker: FakePicker());
    final l = l10nOf(tester);
    final id = c.activeProfile!.id;

    await c.setAvatar(id, tinyPng, AvatarShape.circle);
    await tester.pumpAndSettle();
    expect(find.text(l.avatarChange), findsOneWidget);
    expect(find.text(l.avatarRemove), findsOneWidget);
    expect(find.text(l.avatarChoose), findsNothing);

    // Hủy trong hộp xác nhận: ảnh còn nguyên.
    await tester.tap(find.text(l.avatarRemove));
    await tester.pumpAndSettle();
    expect(find.text(l.avatarRemoveTitle), findsOneWidget);
    await tester.tap(find.text(l.actionCancel));
    await tester.pumpAndSettle();
    expect(c.avatarBytes(id), isNotNull);

    // Xác nhận: về hình mặc định và nút trở lại "Chọn ảnh".
    await tester.tap(find.text(l.avatarRemove));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.actionDelete));
    await tester.pumpAndSettle();
    expect(c.avatarBytes(id), isNull);
    expect(c.activeProfile!.avatarShape, isNull);
    expect(find.text(l.avatarChoose), findsOneWidget);
    expect(find.text(l.avatarRemove), findsNothing);
  });

  testWidgets('chữ lớn gấp đôi không làm khu vực ảnh đại diện bị tràn', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final c = await pumpScreen(tester, editor, photoPicker: FakePicker());
    await c.setAvatar(c.activeProfile!.id, tinyPng, AvatarShape.square);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
