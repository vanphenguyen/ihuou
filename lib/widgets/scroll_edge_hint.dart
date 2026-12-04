import 'package:material_ui/material_ui.dart';

/// Bọc một vùng cuộn NGANG và báo cho người dùng biết còn nội dung ở bên kia.
///
/// Trên iPhone, bảng tuần rộng hơn màn hình nên các cột cuối bị cắt. Không có
/// dấu hiệu nào thì người dùng tưởng tuần chỉ có đến thứ Năm. Widget này vẽ một
/// mép mờ và một mũi tên ở cạnh còn nội dung. Mép biến mất khi đã cuộn tới cuối,
/// và không hiện gì khi nội dung vừa màn hình (ví dụ iPad).
///
/// Mép chỉ là hình trang trí: không chặn cử chỉ, nhưng cạnh phải có nhãn
/// VoiceOver để người dùng biết còn cột để vuốt.
class HorizontalScrollHint extends StatefulWidget {
  const HorizontalScrollHint({
    super.key,
    required this.fadeColor,
    required this.iconColor,
    required this.semanticsLabel,
    required this.builder,
  });

  /// Màu nền của màn hình, để mép mờ hòa vào nền.
  final Color fadeColor;

  /// Màu mũi tên.
  final Color iconColor;

  /// Nhãn VoiceOver của cạnh phải, ví dụ "Vuốt ngang để xem thêm ngày".
  final String semanticsLabel;

  /// Dựng vùng cuộn ngang. Phải truyền [controller] cho vùng cuộn đó.
  final Widget Function(BuildContext context, ScrollController controller)
  builder;

  /// Bề ngang của mép mờ.
  static const double edgeWidth = 36;

  /// Còn lại ít hơn số này (điểm) thì coi như đã tới mép.
  static const double slack = 4;

  @override
  State<HorizontalScrollHint> createState() => _HorizontalScrollHintState();
}

class _HorizontalScrollHintState extends State<HorizontalScrollHint> {
  final ScrollController _controller = ScrollController();
  bool _moreLeft = false;
  bool _moreRight = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Cập nhật hai mép theo vị trí cuộn hiện tại. Chỉ nhận vùng cuộn ngang.
  void _onMetrics(ScrollMetrics m) {
    if (m.axis != Axis.horizontal) return;
    final left = m.pixels > HorizontalScrollHint.slack;
    final right = m.maxScrollExtent - m.pixels > HorizontalScrollHint.slack;
    if (left == _moreLeft && right == _moreRight) return;
    if (!mounted) return;
    setState(() {
      _moreLeft = left;
      _moreRight = right;
    });
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (n) {
        _onMetrics(n.metrics);
        return false;
      },
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          _onMetrics(n.metrics);
          return false;
        },
        child: Stack(
          children: [
            widget.builder(context, _controller),
            if (_moreLeft) _edge(left: true),
            if (_moreRight) _edge(left: false),
          ],
        ),
      ),
    );
  }

  Widget _edge({required bool left}) {
    final clear = widget.fadeColor.withAlpha(0);
    final edge = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: left ? Alignment.centerLeft : Alignment.centerRight,
          end: left ? Alignment.centerRight : Alignment.centerLeft,
          colors: [widget.fadeColor, clear],
        ),
      ),
      // Mũi tên nằm giữa chiều cao của mép, không ở đầu: ở đầu nó đè lên chữ
      // tiêu đề của cột bị cắt ("T5") trong bảng tuần.
      child: Align(
        alignment: left ? Alignment.centerLeft : Alignment.centerRight,
        child: Icon(
          left ? Icons.chevron_left : Icons.chevron_right,
          size: 22,
          color: widget.iconColor,
        ),
      ),
    );
    return Positioned(
      top: 0,
      bottom: 0,
      left: left ? 0 : null,
      right: left ? null : 0,
      width: HorizontalScrollHint.edgeWidth,
      child: IgnorePointer(
        child: left
            ? ExcludeSemantics(child: edge)
            : Semantics(label: widget.semanticsLabel, child: edge),
      ),
    );
  }
}
