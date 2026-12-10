import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/day_schedule.dart';
import '../logic/timetable_editions.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/lesson.dart';
import '../models/period_slot.dart';
import '../models/profile.dart';
import '../models/settings.dart' show isoWeekNumber;
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/scroll_edge_hint.dart';
import '../widgets/ui_kit.dart';
import 'subjects_screen.dart';

part 'timetable_forms.dart';

/// Hai cách xem thời khóa biểu (BR-02).
enum _ViewMode { week, day }

/// Màn hình thời khóa biểu: xem theo tuần hoặc theo ngày, thêm và sửa tiết.
///
/// Mọi tiết hiển thị đều do [ScheduleEngine] tính, nên ngày nghỉ, đổi tiết và
/// học bù luôn đúng thứ tự ưu tiên mà không cần màn hình tự xử lý.
class TimetableScreen extends StatefulWidget {
  const TimetableScreen({
    super.key,
    required this.controller,
    this.preferDayView = false,
  });

  final AppController controller;

  /// Mở bằng chế độ xem theo ngày (iPhone). iPad mở bằng lưới tuần đầy đủ.
  final bool preferDayView;

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  late _ViewMode _mode = widget.preferDayView ? _ViewMode.day : _ViewMode.week;

  /// Một ngày bất kỳ trong tuần đang xem; engine tự lùi về đầu tuần của hồ sơ.
  DateKey _anchor = DateKey.today();

  /// Thứ đang chọn ở chế độ xem ngày.
  int _weekday = DateKey.today().weekday;

  /// "Hôm nay" lần trước màn hình này thấy. Đổi nghĩa là đã qua ngày: nhảy về
  /// tuần và thứ của hôm nay thay vì giữ tuần hôm qua.
  late DateKey _seenToday = widget.controller.today;

  @override
  Widget build(BuildContext context) {
    final today = widget.controller.today;
    if (today != _seenToday) {
      _seenToday = today;
      _anchor = today;
      _weekday = today.weekday;
    }
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = widget.controller.activeProfile;
    final engine = widget.controller.engine;

    // Thẻ này nằm trong HomeShell (đã có nền và SafeArea), nhưng test và màn
    // hình cũ có thể mở riêng, nên vẫn bọc Scaffold trong suốt.
    return Scaffold(
      backgroundColor: context.glass.background,
      body: SafeArea(
        bottom: false,
        child: profile == null || engine == null
            ? EmptyState(title: l10n.emptyNoData, hint: l10n.timetableEmptyHint)
            : _content(context, profile, engine),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    StudentProfile profile,
    ScheduleEngine engine,
  ) {
    final l10n = AppLocalizations.of(context);
    final week = engine.resolveWeek(_anchor);
    final cycleOn = profile.settings.weekCycle.mode != WeekCycleMode.none;
    final pattern = week.isEmpty ? WeekPattern.every : week.first.weekPattern;

    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PageHeader(
          l10n.navSchedule,
          actionIcon: Icons.add,
          actionTooltip: l10n.timetableAddLesson,
          onAction: () => _openLessonForm(),
          trailing: Padding(
            padding: const EdgeInsets.only(right: Insets.sm),
            child: RoundButton(
              icon: Icons.copy_all_outlined,
              tooltip: l10n.timetableCopyDay,
              // Chữ ngắn cạnh icon: hai tờ giấy một mình khó đoán (B5).
              label: l10n.timetableCopyDayShort,
              onPressed: _openCopyDayForm,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Expanded(
                child: PillSegments<_ViewMode>(
                  options: [
                    (_ViewMode.day, l10n.timetableDayView),
                    (_ViewMode.week, l10n.timetableWeekView),
                  ],
                  selected: _mode,
                  onChanged: (v) => setState(() => _mode = v),
                ),
              ),
              // Tuần A/B chỉ hiện khi hồ sơ bật chu kỳ hai tuần.
              if (cycleOn && pattern != WeekPattern.every) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: PillSegments<WeekPattern>(
                    options: [
                      (WeekPattern.weekA, l10n.weekPatternA),
                      (WeekPattern.weekB, l10n.weekPatternB),
                    ],
                    selected: pattern,
                    onChanged: (v) {
                      // Nhảy sang tuần kế tiếp nếu tuần đang xem khác loại.
                      if (v != pattern) {
                        setState(() => _anchor = _anchor.addDays(7));
                      }
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _constrain(header),
        Expanded(
          child: _mode == _ViewMode.week
              ? Column(
                  children: [
                    _constrain(_weekNav(context, week)),
                    Expanded(child: _weekGrid(context, profile, week)),
                  ],
                )
              : _dayList(context, profile, week),
        ),
      ],
    );
  }

  /// Dòng chuyển tuần: mũi tên hai bên, giữa là khoảng ngày và số tuần.
  Widget _weekNav(BuildContext context, List<ResolvedDay> week) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final title = week.isEmpty
        ? l10n.timetableThisWeek
        : l10n.timetableWeekOf(
            fmt.dayMonth(week.first.date),
            fmt.dayMonth(week.last.date),
          );
    return _navRow(
      context,
      title: title,
      subtitle: week.isEmpty ? null : _weekSubtitle(l10n, week.first),
      prevTooltip: l10n.timetablePrevWeek,
      nextTooltip: l10n.timetableNextWeek,
      onPrev: () => setState(() => _anchor = _anchor.addDays(-7)),
      onNext: () => setState(() => _anchor = _anchor.addDays(7)),
    );
  }

  /// "Tuần 12 · Tuần A". Số tuần đếm từ ngày khai giảng của năm học đang dùng;
  /// chưa có năm học (hoặc ngày nằm ngoài năm học) thì dùng số tuần ISO.
  /// Phần A/B chỉ có khi bật chu kỳ tuần.
  String _weekSubtitle(AppLocalizations l10n, ResolvedDay day) {
    final profile = widget.controller.activeProfile;
    int? schoolWeek;
    if (profile != null) {
      schoolWeek = profile.activeYear?.weekNumberOn(
        day.date,
        firstWeekday: profile.settings.firstWeekday,
      );
    }
    final number = l10n.timetableWeekNumber(
      schoolWeek ?? isoWeekNumber(day.date),
    );
    return switch (day.weekPattern) {
      WeekPattern.every => number,
      final p => '$number · ${l10n.weekPattern(p)}',
    };
  }

  Widget _navRow(
    BuildContext context, {
    required String title,
    String? subtitle,
    required String prevTooltip,
    required String nextTooltip,
    required VoidCallback onPrev,
    required VoidCallback onNext,
  }) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: [
          RoundButton(
            icon: Icons.chevron_left,
            tooltip: prevTooltip,
            onPressed: onPrev,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: uiText(20, FontWeight.w800, t.label),
                ),
                if (subtitle != null)
                  Text(
                    t.caps(subtitle),
                    semanticsLabel: t.capsSemantics(subtitle),
                    textAlign: TextAlign.center,
                    style: t.pixelLabel(
                      uiText(15, FontWeight.w600, t.secondaryLabel),
                      size: 14,
                    ),
                  ),
              ],
            ),
          ),
          RoundButton(
            icon: Icons.chevron_right,
            tooltip: nextTooltip,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }

  // --- Lưới tuần ---

  Widget _weekGrid(
    BuildContext context,
    StudentProfile profile,
    List<ResolvedDay> week,
  ) {
    if (week.every((d) => d.lessons.isEmpty)) {
      return _emptyWeek(context);
    }

    // Chủ nhật chỉ chiếm cột khi thật sự có tiết, để lưới không rộng vô ích.
    final days = [
      for (final d in week)
        if (d.date.weekday != DateTime.sunday || d.lessons.isNotEmpty) d,
    ];

    // Đo chỗ trống thật (LayoutBuilder), không đo cả màn hình: trên iPad
    // thanh bên đã chiếm một phần bề ngang (L-04).
    return LayoutBuilder(
      builder: (context, constraints) =>
          _weekGridSized(context, profile, week, days, constraints.maxWidth),
    );
  }

  Widget _weekGridSized(
    BuildContext context,
    StudentProfile profile,
    List<ResolvedDay> week,
    List<ResolvedDay> days,
    double width,
  ) {
    final l10n = AppLocalizations.of(context);
    const timeWidth = 68.0;
    final free = width - Insets.screen * 2 - timeWidth;
    final even = days.isEmpty ? free : free / days.length;
    // iPad: lưới tuần được dùng cả bề ngang còn trống (BRD mục iPad).
    final cellWidth = width > 700 ? (even < 104 ? 104.0 : even) : 96.0;

    final rows = <Widget>[_headerRow(context, days, timeWidth, cellWidth)];
    for (final part in _visibleParts(profile, week)) {
      final indices = _periodIndices(profile, part, days);
      if (indices.isEmpty) continue;
      rows.add(_partDivider(context, l10n.dayPart(part)));
      for (final index in indices) {
        rows.add(
          _periodRow(context, profile, days, part, index, timeWidth, cellWidth),
        );
      }
    }

    final t = context.glass;
    // Bảng rộng hơn màn hình thì các cột cuối bị cắt (iPhone: sau thứ Năm).
    // Mép mờ và mũi tên cho người dùng biết còn ngày để vuốt (B3).
    return HorizontalScrollHint(
      fadeColor: t.background,
      iconColor: t.secondaryLabel,
      semanticsLabel: l10n.timetableWeekScrollHint,
      builder: (context, controller) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: Insets.xl),
        child: SingleChildScrollView(
          controller: controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
          child: SizedBox(
            width: timeWidth + cellWidth * days.length,
            child: Column(children: rows),
          ),
        ),
      ),
    );
  }

  Widget _emptyWeek(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return EmptyState(
      title: l10n.timetableEmpty,
      hint: l10n.timetableEmptyHint,
      icon: Icons.event_note_outlined,
      action: FilledButton(
        onPressed: () => _openLessonForm(),
        child: Text(l10n.timetableAddLesson),
      ),
    );
  }

  Widget _headerRow(
    BuildContext context,
    List<ResolvedDay> days,
    double timeWidth,
    double cellWidth,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final today = DateKey.today();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(width: timeWidth),
        for (final d in days)
          SizedBox(
            width: cellWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 2,
                vertical: Insets.sm,
              ),
              child: Column(
                children: [
                  Text(
                    t.caps(l10n.weekdayShort(d.date.weekday)),
                    textAlign: TextAlign.center,
                    style: t.pixelLabel(
                      text.titleSmall!.copyWith(
                        color: d.date == today ? t.accent : t.label,
                      ),
                      size: 15,
                    ),
                  ),
                  Text(
                    fmt.dayMonth(d.date),
                    textAlign: TextAlign.center,
                    style: text.labelMedium?.copyWith(
                      color: d.date == today ? t.accent : t.secondaryLabel,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _partDivider(BuildContext context, String label) {
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: Insets.md, bottom: Insets.xs),
      child: Row(
        children: [
          Text(
            t.caps(label),
            semanticsLabel: t.capsSemantics(label),
            style: t.pixelLabel(
              text.labelMedium!.copyWith(
                color: t.square ? t.label : t.secondaryLabel,
              ),
              size: 14,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: Insets.sm),
              child: Divider(
                height: 0.5,
                thickness: t.square ? t.shape.borderWidth : 0.5,
                color: t.separator,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodRow(
    BuildContext context,
    StudentProfile profile,
    List<ResolvedDay> days,
    DayPart part,
    int index,
    double timeWidth,
    double cellWidth,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    // Giờ của tiết này theo TỪNG ngày (BR-25: khung giờ theo thứ, theo mùa).
    // Mọi ngày cùng giờ thì ghi ở cột trái như trước; khác nhau thì cột trái
    // chỉ ghi số tiết và mỗi ô tự ghi giờ của ngày đó (F25-03).
    final engine = widget.controller.engine;
    final times = <String?>[
      for (final d in days)
        () {
          final s = engine?.slotFor(d.date, part, index);
          return s == null ? null : fmt.time(s.start);
        }(),
    ];
    final known = {for (final x in times) ?x};
    final uniform = known.length <= 1;
    final slotText = uniform && known.isNotEmpty ? known.first : null;

    return IntrinsicHeight(
      child: Row(
        // Cho mọi ô cùng chiều cao theo ô cao nhất, không đặt số cố định: ở cỡ
        // chữ lớn nhất của iOS chữ cao hơn gấp ba nên số cố định sẽ cắt chữ.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: timeWidth,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Insets.xs,
                vertical: Insets.sm,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.periodLabel(index),
                    style: text.labelMedium?.copyWith(color: t.label),
                  ),
                  if (slotText != null)
                    // "10:35 AM" (tiếng Anh) dài hơn cột; thu nhỏ vừa cột
                    // thay vì xuống dòng thành "10:35 A / M".
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        slotText,
                        maxLines: 1,
                        softWrap: false,
                        style: text.labelSmall?.copyWith(
                          color: t.secondaryLabel,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (var i = 0; i < days.length; i++)
            SizedBox(
              width: cellWidth,
              child: _cell(
                context,
                days[i],
                part,
                index,
                roomy: cellWidth >= roomyCellWidth,
                time: uniform ? null : times[i],
              ),
            ),
        ],
      ),
    );
  }

  /// Cột từ bề ngang này (điểm) trở lên được coi là "rộng rãi" (iPad): chữ trong
  /// ô to hơn một cấp để tận dụng chỗ trống (B9). iPhone luôn dưới ngưỡng này.
  static const double roomyCellWidth = 128;

  Widget _cell(
    BuildContext context,
    ResolvedDay day,
    DayPart part,
    int index, {
    bool roomy = false,
    String? time,
  }) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    // Ô rộng (iPad): tên môn và dòng phụ to hơn một cấp. Ô hẹp giữ cỡ cũ để
    // không tràn ở iPhone SE với chữ cỡ x2,0.
    final subjectStyle = roomy ? text.bodyMedium : text.labelMedium;
    final detailStyle = roomy ? text.labelMedium : text.labelSmall;

    ResolvedLesson? found;
    for (final l in day.lessons) {
      if (l.dayPart == part && l.periodIndex == index) {
        found = l;
        break;
      }
    }

    final subject = found?.subject ?? found?.originalSubject;
    final color = subject == null ? t.tertiaryLabel : Color(subject.colorValue);
    // Ô không có tiết: nền trong, chỉ một viền nhạt, KHÔNG có chữ. Chữ "Tiết
    // trống" lặp ở mọi ô làm bảng rối mắt và che mất các tiết thật (B9). Ô vẫn
    // bấm được để thêm tiết, và VoiceOver vẫn đọc "Tiết trống" (xem bên dưới).
    // Pixel Pop: ô môn là khối màu ĐẶC có viền mảnh (màu người dùng chọn,
    // không đổi); chữ trong ô đen hoặc trắng tự chọn cho đủ 4,5:1.
    final solid = t.shape.solidSubjects && found != null && subject != null;
    final fill = found == null
        ? Colors.transparent
        : solid
        ? Color(subject.colorValue).withAlpha(255)
        : Color.alphaBlend(color.withValues(alpha: 0.16), t.card);
    final ink = solid ? inkOnColor(fill) : t.label;
    final ink2 = solid ? inkOnColor(fill) : t.secondaryLabel;

    final cell = Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: fill,
        shape: t.box(
          Radii.chip,
          side: found == null || t.square
              ? BorderSide(color: t.separator)
              : BorderSide.none,
        ),
        clipBehavior: t.clip,
        child: InkWell(
          onTap: () => _tapCell(day, part, index, found),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Insets.sm,
              vertical: Insets.sm,
            ),
            child: ConstrainedBox(
              // Chỉ đặt chiều cao *tối thiểu* cho đủ vùng bấm 44pt; ô vẫn cao
              // thêm được khi chữ to.
              constraints: const BoxConstraints(
                minHeight: Insets.minTouch - Insets.sm * 2,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: found == null
                    ? const <Widget>[]
                    : [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Ô đặc màu môn đã mang màu, không cần chấm màu.
                            if (!solid)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 4,
                                  right: Insets.xs,
                                ),
                                child: ColorDot(color, size: 8),
                              ),
                            Expanded(
                              child: Text(
                                subject?.compactLabel ??
                                    l10n.timetableFreePeriod,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: subjectStyle?.copyWith(color: ink),
                              ),
                            ),
                          ],
                        ),
                        // Tiết nghỉ, đổi, học bù phải đọc ra được bằng chữ, màu
                        // chỉ là dấu hiệu phụ (BRD 8.7).
                        if (found.status != LessonStatus.normal)
                          Padding(
                            padding: const EdgeInsets.only(top: Insets.xs),
                            child: _statusPill(context, found.status),
                          ),
                        // Giờ riêng của ngày này, khi các ngày khác giờ nhau.
                        if (time != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              time,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: detailStyle?.copyWith(color: ink2),
                            ),
                          ),
                        // Giáo viên (viết tắt như trên bảng của trường) và phòng
                        // dưới tên môn, chung một dòng để ô không bị cao thêm.
                        if (_cellDetail(found).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              _cellDetail(found),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: detailStyle?.copyWith(color: ink2),
                            ),
                          ),
                      ],
              ),
            ),
          ),
        ),
      ),
    );

    // Ô trống không còn chữ nhìn thấy được, nên VoiceOver phải tự đọc "Tiết
    // trống" để người dùng biết đó là ô nào (BRD 8.7: không dựa vào màu hay
    // hình mà bỏ chữ).
    if (found != null) return cell;
    return Semantics(
      button: true,
      label: l10n.timetableFreePeriod,
      excludeSemantics: true,
      onTap: () => _tapCell(day, part, index, null),
      child: cell,
    );
  }

  /// Dòng phụ của một ô lưới tuần: giáo viên rồi phòng, cách nhau bằng dấu chấm
  /// giữa. Trống nếu tiết không ghi cả hai.
  String _cellDetail(ResolvedLesson l) => [
    if (l.teacher != null && l.teacher!.isNotEmpty) l.teacher!,
    if (l.room != null && l.room!.isNotEmpty) l.room!,
  ].join(' · ');

  void _tapCell(
    ResolvedDay day,
    DayPart part,
    int index,
    ResolvedLesson? found,
  ) {
    final profile = widget.controller.activeProfile;
    if (profile == null) return;
    final id = found?.lessonId;
    Lesson? lesson;
    if (id != null) {
      for (final l in profile.lessons) {
        if (l.id == id) {
          lesson = l;
          break;
        }
      }
    }
    _openLessonForm(
      lesson: lesson,
      weekday: day.date.weekday,
      part: part,
      period: index,
    );
  }

  // --- Xem theo ngày (mặc định trên iPhone) ---

  /// Ngày đang xem ở chế độ ngày.
  DateKey _selectedDay(List<ResolvedDay> week) {
    for (final d in week) {
      if (d.date.weekday == _weekday) return d.date;
    }
    return _anchor;
  }

  void _goDay(DateKey day) => setState(() {
    _anchor = day;
    _weekday = day.weekday;
  });

  Widget _dayList(
    BuildContext context,
    StudentProfile profile,
    List<ResolvedDay> week,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final engine = widget.controller.engine!;
    final date = _selectedDay(week);
    final day = engine.resolve(date);

    final items = <Widget>[
      _navRow(
        context,
        title: fmt.weekdayAndDate(date),
        subtitle: _weekSubtitle(l10n, day),
        prevTooltip: l10n.timetablePrevDay,
        nextTooltip: l10n.timetableNextDay,
        onPrev: () => _goDay(date.addDays(-1)),
        onNext: () => _goDay(date.addDays(1)),
      ),
    ];

    if (day.dayOff) {
      items.add(
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.md),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statusPill(context, LessonStatus.cancelled),
                const SizedBox(height: Insets.sm),
                Text(
                  l10n.timetableDayOff,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (day.dayOffNote != null && day.dayOffNote!.isNotEmpty)
                  Text(
                    day.dayOffNote!,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
        ),
      );
    }

    if (day.lessons.isEmpty) {
      items.add(
        EmptyState(
          title: l10n.timetableEmpty,
          hint: l10n.timetableEmptyHint,
          action: FilledButton(
            onPressed: () => _openLessonForm(weekday: date.weekday),
            child: Text(l10n.timetableAddLesson),
          ),
        ),
      );
    } else {
      for (final part in _visibleParts(profile, [day])) {
        final ofPart = day.lessons.where((l) => l.dayPart == part).toList();
        if (ofPart.isEmpty) continue;
        items.add(GroupLabel(l10n.dayPart(part), line: true));
        ResolvedLesson? prev;
        for (final index in _periodIndices(profile, part, [day])) {
          ResolvedLesson? found;
          for (final l in ofPart) {
            if (l.periodIndex == index) found = l;
          }
          // Giờ theo khung giờ có hiệu lực vào đúng ngày đang xem (BR-25): có thể
          // khác nhau theo mùa hoặc theo thứ.
          final slot = found?.slot ?? engine.slotFor(date, part, index);
          // Số tiết lấy từ mọi khung giờ của hồ sơ (F25-04). Ngày này không có
          // tiết đó (không có giờ, không có tiết học) thì không vẽ dòng trống.
          if (found == null && slot == null) continue;
          // Ra chơi: khoảng nghỉ từ 10 phút giữa hai tiết liền nhau.
          final prevEnd = prev?.slot?.end;
          if (prevEnd != null && slot != null) {
            final gap = slot.start.minutes - prevEnd.minutes;
            if (gap >= 10) items.add(_breakRow(context, gap));
          }
          if (found == null) {
            items.add(_freeRow(context, date, part, index));
          } else {
            items.add(_dayCard(context, day, found));
          }
          prev = found ?? (slot == null ? null : _slotOnly(part, index, slot));
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: Insets.xl),
      children: [
        for (final w in items)
          _constrain(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: w,
            ),
          ),
      ],
    );
  }

  ResolvedLesson _slotOnly(DayPart part, int index, PeriodSlot slot) =>
      ResolvedLesson(
        periodIndex: index,
        dayPart: part,
        status: LessonStatus.normal,
        slot: slot,
      );

  Widget _breakRow(BuildContext context, int minutes) {
    final t = context.glass;
    final label = AppLocalizations.of(context).timetableBreak(minutes);
    // Pixel Pop: "RA CHƠI 15 PHÚT" chữ pixel, căn giữa (ảnh mẫu bản 2).
    return Padding(
      padding: t.square
          ? const EdgeInsets.only(bottom: 8)
          : const EdgeInsets.fromLTRB(70, 0, 0, 8),
      child: Text(
        t.caps(label),
        semanticsLabel: t.capsSemantics(label),
        textAlign: t.square ? TextAlign.center : null,
        style: t.pixelLabel(
          uiText(15, FontWeight.w600, t.secondaryLabel),
          size: 14,
        ),
      ),
    );
  }

  Widget _freeRow(BuildContext context, DateKey date, DayPart part, int index) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        shape: t.box(20, side: BorderSide(color: t.separator, width: 1.5)),
        clipBehavior: t.clip,
        child: InkWell(
          onTap: () =>
              _openLessonForm(weekday: date.weekday, part: part, period: index),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: Insets.md,
              runSpacing: Insets.xs,
              children: [
                Text(
                  '${l10n.periodLabel(index)} · ${l10n.timetableFreePeriod}',
                  style: uiText(17, FontWeight.w700, t.secondaryLabel),
                ),
                Text(
                  l10n.timetableAddLesson,
                  style: uiText(15, FontWeight.w800, t.accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Tiết đang diễn ra (chỉ khi đang xem hôm nay).
  bool _isNow(DateKey date, ResolvedLesson l) {
    final slot = l.slot;
    if (slot == null || l.isCancelled || date != DateKey.today()) return false;
    final now = clock.now();
    final m = now.hour * 60 + now.minute;
    return m >= slot.start.minutes && m < slot.end.minutes;
  }

  Widget _dayCard(
    BuildContext context,
    ResolvedDay day,
    ResolvedLesson lesson,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final subject = lesson.subject ?? lesson.originalSubject;
    final slot = lesson.slot;
    final now = _isNow(day.date, lesson);
    final cancelled = lesson.isCancelled;
    final bar = subject == null
        ? t.separator
        : t.subjectInk(subject.colorValue);
    final details = [
      if (lesson.room != null && lesson.room!.isNotEmpty) lesson.room!,
      if (lesson.teacher != null && lesson.teacher!.isNotEmpty) lesson.teacher!,
    ].join(' · ');
    final textColor = now ? t.onHighlight : t.secondaryLabel;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        padding: EdgeInsets.zero,
        color: now ? t.highlight : null,
        // Pixel Pop: viền mảnh màu chữ chính; tiết đang học viền dày có bóng.
        border: t.square
            ? t.thin(t.label)
            : BorderSide(color: now ? t.highlight : t.separator),
        raised: now,
        onTap: () => _tapCell(day, lesson.dayPart, lesson.periodIndex, lesson),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (t.square)
                _pixelTimeBlock(context, subject?.colorValue, slot)
              else ...[
                Container(width: 6, color: bar),
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (slot != null) ...[
                          Text(
                            fmt.time(slot.start),
                            style: uiText(17, FontWeight.w800, t.label),
                          ),
                          Text(
                            fmt.time(slot.end),
                            style: uiText(
                              15,
                              FontWeight.w600,
                              t.secondaryLabel,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 8, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: Insets.sm,
                        runSpacing: Insets.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            // Tên môn là chữ người dùng nhập: không dịch.
                            '${l10n.periodLabel(lesson.periodIndex)} · '
                            '${subject?.name ?? l10n.timetableFreePeriod}',
                            style: uiText(17, FontWeight.w800, t.label)
                                .copyWith(
                                  decoration: cancelled
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                          ),
                          if (now)
                            TagChip(
                              l10n.lessonNow,
                              bg: t.accent,
                              fg: t.onAccent,
                            ),
                        ],
                      ),
                      if (details.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            details,
                            style: uiText(15, FontWeight.w600, textColor),
                          ),
                        ),
                      if (lesson.status != LessonStatus.normal)
                        Padding(
                          padding: const EdgeInsets.only(top: Insets.sm),
                          child: Wrap(
                            spacing: Insets.sm,
                            runSpacing: Insets.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _statusPill(context, lesson.status),
                              if (lesson.status == LessonStatus.changed &&
                                  lesson.originalSubject != null &&
                                  lesson.originalSubject != lesson.subject)
                                Text(
                                  l10n.lessonChangedFrom(
                                    lesson.originalSubject!.name,
                                  ),
                                  style: uiText(15, FontWeight.w600, textColor),
                                ),
                            ],
                          ),
                        ),
                      if (lesson.note != null && lesson.note!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: Insets.xs),
                          child: Text(
                            lesson.note!,
                            style: uiText(15, FontWeight.w600, textColor),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: SubjectTile(
                    colorValue: subject?.colorValue,
                    name: subject?.name,
                    size: 40,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Khối giờ bên trái thẻ tiết của Pixel Pop (ảnh mẫu bản 2): nền màu môn
  /// ĐẶC (màu người dùng chọn, không đổi), viền phải màu chữ chính, chữ giờ
  /// đen hoặc trắng tự chọn cho đủ 4,5:1 ([inkOnColor]). Không đặt chiều cao
  /// cố định: khối cao theo thẻ (IntrinsicHeight) và theo cỡ chữ.
  Widget _pixelTimeBlock(
    BuildContext context,
    int? colorValue,
    PeriodSlot? slot,
  ) {
    final fmt = Fmt.of(context);
    final t = context.glass;
    final fill = colorValue == null
        ? t.background
        : Color(colorValue).withAlpha(255);
    final ink = colorValue == null ? t.label : inkOnColor(fill);
    return Container(
      constraints: const BoxConstraints(minWidth: 64),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      decoration: BoxDecoration(
        color: fill,
        border: Border(right: t.thin(t.label)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (slot != null) ...[
            Text(fmt.time(slot.start), style: uiText(17, FontWeight.w800, ink)),
            Text(fmt.time(slot.end), style: uiText(15, FontWeight.w700, ink)),
          ],
        ],
      ),
    );
  }

  // --- Biểu mẫu ---

  Future<void> _openLessonForm({
    Lesson? lesson,
    int? weekday,
    DayPart? part,
    int? period,
  }) async {
    final l10n = AppLocalizations.of(context);
    final wd = weekday ?? _weekday;
    await showFormSheet<void>(
      context,
      title: lesson == null
          ? l10n.timetableAddLesson
          : l10n.timetableEditLesson,
      builder: (_) => _LessonForm(
        controller: widget.controller,
        lesson: lesson,
        weekday: wd,
        part: part ?? DayPart.morning,
        period: period ?? 1,
        edition: _editionForWeekday(wd),
      ),
    );
  }

  Future<void> _openCopyDayForm() async {
    final l10n = AppLocalizations.of(context);
    await showFormSheet<void>(
      context,
      title: l10n.timetableCopyDay,
      builder: (_) => _CopyDayForm(
        controller: widget.controller,
        edition: _editionForWeekday(_weekday),
      ),
    );
  }

  /// Đợt thời khóa biểu có hiệu lực vào ngày có thứ [weekday] trong tuần đang
  /// xem (BR-22). Sửa tiết ở tuần nào thì sửa đúng đợt của tuần đó.
  DateKey? _editionForWeekday(int weekday) {
    final profile = widget.controller.activeProfile;
    if (profile == null) return null;
    final first = profile.settings.firstWeekday;
    final start = _anchor.startOfWeek(firstWeekday: first);
    final date = start.addDays((weekday - first + 7) % 7);
    return TimetableEditions.activeOn(profile, date);
  }

  // --- Phụ trợ ---

  /// iPad: nội dung dạng danh sách giới hạn bề ngang cho dễ đọc.
  Widget _constrain(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 700),
      child: child,
    ),
  );

  /// Các buổi cần vẽ: buổi tối chỉ hiện khi hồ sơ bật, hoặc khi tuần này thật
  /// sự có tiết buổi tối (ví dụ tiết học bù).
  List<DayPart> _visibleParts(StudentProfile profile, List<ResolvedDay> week) {
    final hasEvening = week.any(
      (d) => d.lessons.any((l) => l.dayPart == DayPart.evening),
    );
    return [
      DayPart.morning,
      DayPart.afternoon,
      if (profile.settings.showEveningPart || hasEvening) DayPart.evening,
    ];
  }

  /// Số tiết cần vẽ cho một buổi: khung giờ của hồ sơ cộng thêm tiết lạ do
  /// ngoại lệ sinh ra, để không có tiết nào bị ẩn.
  List<int> _periodIndices(
    StudentProfile profile,
    DayPart part,
    List<ResolvedDay> days,
  ) {
    final set = <int>{
      // Mọi khung giờ của hồ sơ, không chỉ khung đang dùng (F25-03, F25-04).
      ...profile.periodIndicesAnyDay(part),
      for (final d in days)
        for (final l in d.lessons)
          if (l.dayPart == part) l.periodIndex,
    };
    final list = set.toList()..sort();
    return list;
  }
}

/// Nhãn trạng thái của một tiết, luôn có chữ kèm biểu tượng.
Widget _statusPill(BuildContext context, LessonStatus status) {
  final l10n = AppLocalizations.of(context);
  final t = context.glass;
  return switch (status) {
    LessonStatus.cancelled => StatusPill(
      l10n.lessonStatusCancelled,
      color: t.danger,
      icon: Icons.block,
    ),
    LessonStatus.changed => StatusPill(
      l10n.lessonStatusChanged,
      color: t.accent,
      icon: Icons.swap_horiz,
    ),
    LessonStatus.makeup => StatusPill(
      l10n.lessonStatusMakeup,
      color: t.onHighlight,
      icon: Icons.add_circle_outline,
    ),
    LessonStatus.normal => const SizedBox.shrink(),
  };
}
