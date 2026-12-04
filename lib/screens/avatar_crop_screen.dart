import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../logic/avatar_crop.dart';
import '../logic/avatar_render.dart';
import '../models/avatar.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/avatar_crop_painter.dart';
import '../widgets/layout.dart';
import '../widgets/ui_kit.dart';

/// Ảnh đại diện đã cắt xong: ảnh PNG và khung đã chọn.
class AvatarResult {
  const AvatarResult(this.png, this.shape);

  final Uint8List png;
  final AvatarShape shape;
}

/// Màn hình cắt ảnh đại diện (BR-21).
///
/// Người dùng kéo để dời ảnh, chụm hai ngón hoặc kéo thanh trượt để phóng to,
/// chọn khung tròn hay vuông. Toàn bộ khung là phần sẽ được lưu. Ảnh chỉ được
/// xử lý trong bộ nhớ, không gửi đi đâu.
class AvatarCropScreen extends StatefulWidget {
  const AvatarCropScreen({
    super.key,
    required this.source,
    this.initialShape = AvatarShape.circle,
    this.initialCrop,
  });

  /// Ảnh người dùng chọn (JPEG, PNG, HEIC...).
  final Uint8List source;
  final AvatarShape initialShape;

  /// Vùng cắt ban đầu. Để null thì căn giữa, lệch lên trên với ảnh đứng.
  final AvatarCrop? initialCrop;

  /// Mở màn hình và trả về kết quả, hoặc null nếu người dùng thoát.
  static Future<AvatarResult?> open(
    BuildContext context,
    Uint8List source, {
    AvatarShape initialShape = AvatarShape.circle,
  }) => Navigator.of(context).push<AvatarResult>(
    MaterialPageRoute(
      builder: (_) =>
          AvatarCropScreen(source: source, initialShape: initialShape),
    ),
  );

  @override
  State<AvatarCropScreen> createState() => _AvatarCropScreenState();
}

class _AvatarCropScreenState extends State<AvatarCropScreen> {
  ui.Image? _image;
  bool _failed = false;
  bool _saving = false;
  late AvatarShape _shape = widget.initialShape;
  AvatarCrop _crop = const AvatarCrop(center: Offset.zero);
  double _startZoom = 1;
  Offset _lastFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  Size _sizeOf(ui.Image image) =>
      Size(image.width.toDouble(), image.height.toDouble());

  Future<void> _load() async {
    try {
      final image = await decodeAvatarSource(widget.source);
      if (!mounted) {
        image.dispose();
        return;
      }
      setState(() {
        _image = image;
        _crop = (widget.initialCrop ?? AvatarCrop.initial(_sizeOf(image)))
            .clamped(_sizeOf(image));
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save() async {
    final image = _image;
    if (image == null || _saving) return;
    setState(() => _saving = true);
    try {
      final png = await renderAvatarPng(image, _crop, _shape);
      if (!mounted) return;
      Navigator.of(context).pop(AvatarResult(png, _shape));
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).avatarSaveFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: ContentAppBar(title: Text(l10n.avatarCropTitle)),
      body: GlassBackdrop(child: SafeArea(child: _body(context, l10n))),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    final t = context.glass;
    if (_failed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Insets.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.avatarPickFailed,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: Insets.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.actionCancel),
              ),
            ],
          ),
        ),
      );
    }
    final image = _image;
    if (image == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final imageSize = _sizeOf(image);

    return LayoutBuilder(
      builder: (context, box) {
        final side = (box.maxWidth - 2 * Insets.screen)
            .clamp(160.0, 360.0)
            .toDouble();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Insets.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.avatarCropHint,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: t.secondaryLabel,
                    ),
                  ),
                  const SizedBox(height: Insets.md),
                  Center(child: _viewport(l10n, t, side, image, imageSize)),
                  const SizedBox(height: Insets.lg),
                  PillSegments<AvatarShape>(
                    options: [
                      (AvatarShape.circle, l10n.avatarShapeCircle),
                      (AvatarShape.square, l10n.avatarShapeSquare),
                    ],
                    selected: _shape,
                    onChanged: (v) => setState(() => _shape = v),
                  ),
                  const SizedBox(height: Insets.md),
                  _zoomSlider(l10n, t, imageSize),
                  const SizedBox(height: Insets.lg),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.actionSave),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _viewport(
    AppLocalizations l10n,
    GlassTokens t,
    double side,
    ui.Image image,
    Size imageSize,
  ) {
    return Semantics(
      label: l10n.avatarCropHint,
      image: true,
      child: GestureDetector(
        onScaleStart: (d) {
          _startZoom = _crop.zoom;
          _lastFocal = d.localFocalPoint;
        },
        onScaleUpdate: (d) {
          setState(() {
            var next = _crop.panned(
              d.localFocalPoint - _lastFocal,
              side,
              imageSize,
            );
            _lastFocal = d.localFocalPoint;
            if (d.scale != 1.0) {
              final focal = Offset(
                (d.localFocalPoint.dx / side).clamp(0.0, 1.0).toDouble(),
                (d.localFocalPoint.dy / side).clamp(0.0, 1.0).toDouble(),
              );
              next = next.zoomedAt(_startZoom * d.scale, focal, imageSize);
            }
            _crop = next;
          });
        },
        child: SizedBox(
          width: side,
          height: side,
          child: CustomPaint(
            painter: AvatarCropPainter(
              image: image,
              crop: _crop,
              shape: _shape,
              scrim: const Color(0x8C000000),
              outline: t.accent,
            ),
          ),
        ),
      ),
    );
  }

  Widget _zoomSlider(AppLocalizations l10n, GlassTokens t, Size imageSize) {
    return Row(
      children: [
        Icon(Icons.zoom_out, color: t.secondaryLabel),
        Expanded(
          child: Semantics(
            label: l10n.avatarZoom,
            child: Slider(
              min: 1,
              max: AvatarCrop.maxZoom,
              value: _crop.zoom.clamp(1.0, AvatarCrop.maxZoom).toDouble(),
              onChanged: (v) => setState(
                () => _crop = _crop.zoomedAt(
                  v,
                  const Offset(0.5, 0.5),
                  imageSize,
                ),
              ),
            ),
          ),
        ),
        Icon(Icons.zoom_in, color: t.secondaryLabel),
      ],
    );
  }
}
