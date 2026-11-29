import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/day_schedule.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/lesson.dart';
import '../models/profile.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import 'subjects_screen.dart';

/// Hai cách xem thời khóa biểu (BR-02).
enum _ViewMode { week, day }

/// Màn hình thời khóa biểu: xem theo tuần hoặc theo ngày, thêm và sửa tiết.
///
/// Mọi tiết hiển thị đều do [ScheduleEngine] tính, nên ngày nghỉ, đổi tiết và
/// học bù luôn đúng thứ tự ưu tiên mà không cần màn hình tự xử lý.
class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  _ViewMode _mode = _ViewMode.week;

  /// Một ngày bất kỳ trong tuần đang xem; engine tự lùi về đầu tuần của hồ sơ.
  DateKey _anchor = DateKey.today();

  /// Thứ đang chọn ở chế độ xem ngày.
  int _weekday = DateKey.today().weekday;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => _buildScreen(context),
    );
  }

  Widget _buildScreen(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = widget.controller.activeProfile;
    final engine = widget.controller.engine;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabTimetable),
        actions: profile == null
            ? null
            : [
                IconButton(
                  tooltip: l10n.timetableCopyDay,
                  onPressed: _openCopyDayForm,
                  icon: const Icon(Icons.copy_all_outlined),
                ),
                IconButton(
                  tooltip: l10n.timetableAddLesson,
                  onPressed: () => _openLessonForm(),
                  icon: const Icon(Icons.add),
                ),
              ],
      ),
      body: GlassBackdrop(
        child: SafeArea(
          top: false,
          // Chưa có hồ sơ thì vẫn phải vẽ được, không được làm app văng.
          child: profile == null || engine == null
              ? EmptyState(
                  title: l10n.emptyNoData,
                  hint: l10n.timetableEmptyHint,
                  icon: Icons.calendar_month_outlined,
                )
              : _content(context, profile, engine),
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    StudentProfile profile,
    ScheduleEngine engine,
  ) {
    final week = engine.resolveWeek(_anchor);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(Insets.screen),
          child: _constrain(
            GlassSurface(
              radius: Radii.panel,
              padding: const EdgeInsets.all(Insets.md),
              child: _header(context, profile, week),
            ),
          ),
        ),
        Expanded(
          child: _mode == _ViewMode.week
              ? _weekGrid(context, profile, week)
              : _dayList(context, week),
        ),
      ],
    );
  }

  // --- Phần đầu: chọn cách xem và chuyển tuần ---

  Widget _header(
    BuildContext context,
    StudentProfile profile,
    List<ResolvedDay> week,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final cycleOn = profile.settings.weekCycle.mode != WeekCycleMode.none;
    final pattern = week.isEmpty ? WeekPattern.every : week.first.weekPattern;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<_ViewMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<_ViewMode>(
              value: _ViewMode.week,
              label: Text(l10n.timetableWeekView),
            ),
            ButtonSegment<_ViewMode>(
              value: _ViewMode.day,
              label: Text(l10n.timetableDayView),
            ),
          ],
          selected: {_mode},
          onSelectionChanged: (value) =>
              setState(() => _mode = value.first),
        ),
        Padding(
          padding: const EdgeInsets.only(top: Insets.md),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.timetablePrevWeek,
                onPressed: () => setState(() => _anchor = _anchor.addDays(-7)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      week.isEmpty
                          ? l10n.timetableThisWeek
                          : l10n.timetableWeekOf(
                              fmt.dayMonth(week.first.date),
                              fmt.dayMonth(week.last.date),
                            ),
                      textAlign: TextAlign.center,
                      style: text.titleLarge,
                    ),
                    // Chu kỳ tuần đang bật thì phải nói rõ tuần nào, nếu không
                    // người dùng không biết lưới đang vẽ mẫu lịch nào (BR-15).
                    if (cycleOn && pattern != WeekPattern.every)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          pattern == WeekPattern.weekA
                              ? l10n.weekCycleNowA
                              : l10n.weekCycleNowB,
                          textAlign: TextAlign.center,
                          style: text.bodySmall?.copyWith(
                            color: t.secondaryLabel,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.timetableNextWeek,
                onPressed: () => setState(() => _anchor = _anchor.addDays(7)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _anchor = DateKey.today();
              _weekday = DateKey.today().weekday;
            }),
            child: Text(l10n.timetableThisWeek),
          ),
        ),
      ],
    );
  }

  // --- Lưới tuần ---

  Widget _weekGrid(
    BuildContext context,
    StudentProfile profile,
    List<ResolvedDay> week,
  ) {
    final l10n = AppLocalizations.of(context);

    if (week.every((d) => d.lessons.isEmpty)) {
      return _emptyWeek(context);
    }

    // Chủ nhật chỉ chiếm cột khi thật sự có tiết, để lưới không rộng vô ích.
    final days = [
      for (final d in week)
        if (d.date.weekday != DateTime.sunday || d.lessons.isNotEmpty) d,
    ];

    final width = MediaQuery.of(context).size.width;
    const timeWidth = 68.0;
    final free = width - Insets.screen * 2 - timeWidth;
    final even = days.isEmpty ? free : free / days.length;
    // iPad: lưới tuần được dùng cả bề ngang màn hình (BRD mục iPad).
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

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: Insets.xl),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Insets.screen),
        child: SizedBox(
          width: timeWidth + cellWidth * days.length,
          child: Column(children: rows),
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
                    l10n.weekdayShort(d.date.weekday),
                    textAlign: TextAlign.center,
                    style: text.titleSmall?.copyWith(
                      color: d.date == today ? t.accent : t.label,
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
            label,
            style: text.labelMedium?.copyWith(color: t.secondaryLabel),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: Insets.sm),
              child: Divider(height: 0.5, thickness: 0.5, color: t.separator),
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
    final slot = profile.periodFor(part, index);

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
                  if (slot != null)
                    Text(
                      fmt.time(slot.start),
                      style: text.labelSmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                ],
              ),
            ),
          ),
          for (final d in days)
            SizedBox(
              width: cellWidth,
              child: _cell(context, d, part, index),
            ),
        ],
      ),
    );
  }

  Widget _cell(
    BuildContext context,
    ResolvedDay day,
    DayPart part,
    int index,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    ResolvedLesson? found;
    for (final l in day.lessons) {
      if (l.dayPart == part && l.periodIndex == index) {
        found = l;
        break;
      }
    }

    final subject = found?.subject ?? found?.originalSubject;
    final color = subject == null ? t.tertiaryLabel : Color(subject.colorValue);
    final fill = found == null
        ? t.card
        : Color.alphaBlend(color.withValues(alpha: 0.16), t.card);

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: fill,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.chip),
        ),
        clipBehavior: Clip.antiAlias,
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
                    ? [
                        Text(
                          l10n.timetableFreePeriod,
                          style: text.labelSmall?.copyWith(
                            color: t.tertiaryLabel,
                          ),
                        ),
                      ]
                    : [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                style: text.labelMedium?.copyWith(
                                  color: t.label,
                                ),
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
                        if (found.room != null && found.room!.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              found.room!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.labelSmall?.copyWith(
                                color: t.secondaryLabel,
                              ),
                            ),
                          ),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }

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

  // --- Danh sách theo ngày ---

  Widget _dayList(BuildContext context, List<ResolvedDay> week) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    if (week.isEmpty) return _emptyWeek(context);
    var day = week.first;
    for (final d in week) {
      if (d.date.weekday == _weekday) {
        day = d;
        break;
      }
    }

    final items = <Widget>[
      _dayPicker(context, week, day),
      if (day.dayOff)
        Padding(
          padding: const EdgeInsets.only(bottom: Insets.md),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _statusPill(context, LessonStatus.cancelled),
                Padding(
                  padding: const EdgeInsets.only(top: Insets.sm),
                  child: Text(l10n.timetableDayOff, style: text.titleLarge),
                ),
                if (day.dayOffNote != null && day.dayOffNote!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.xs),
                    child: Text(
                      day.dayOffNote!,
                      style: text.bodyMedium?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
    ];

    if (day.lessons.isEmpty) {
      items.add(
        Padding(
          padding: const EdgeInsets.only(top: Insets.xl),
          child: EmptyState(
            title: l10n.timetableEmpty,
            hint: l10n.timetableEmptyHint,
            icon: Icons.event_available_outlined,
            action: FilledButton(
              onPressed: () => _openLessonForm(weekday: day.date.weekday),
              child: Text(l10n.timetableAddLesson),
            ),
          ),
        ),
      );
    } else {
      for (final part in DayPart.values) {
        final ofPart = day.lessons.where((l) => l.dayPart == part).toList();
        if (ofPart.isEmpty) continue;
        items.add(SectionHeader(l10n.dayPart(part)));
        for (final lesson in ofPart) {
          items.add(
            Padding(
              padding: const EdgeInsets.only(bottom: Insets.sm),
              child: _dayRow(context, day, lesson),
            ),
          );
        }
        items.add(const SizedBox(height: Insets.sm));
      }
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Insets.screen,
        0,
        Insets.screen,
        Insets.xl,
      ),
      children: [
        Center(
          child: Text(
            fmt.weekdayAndDate(day.date),
            style: text.headlineSmall,
          ),
        ),
        const SizedBox(height: Insets.md),
        ...items.map(_constrain),
      ],
    );
  }

  Widget _dayPicker(
    BuildContext context,
    List<ResolvedDay> week,
    ResolvedDay selected,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final d in week)
              Padding(
                padding: const EdgeInsets.only(right: Insets.sm),
                child: Material(
                  color: d.date == selected.date ? t.accent : t.card,
                  shape: RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.circular(Radii.chip),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () =>
                        setState(() => _weekday = d.date.weekday),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minWidth: Insets.minTouch,
                        minHeight: Insets.minTouch,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Insets.md,
                          vertical: Insets.sm,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              l10n.weekdayShort(d.date.weekday),
                              style: text.titleSmall?.copyWith(
                                color: d.date == selected.date
                                    ? t.onAccent
                                    : t.label,
                              ),
                            ),
                            Text(
                              d.date.day.toString(),
                              style: text.labelMedium?.copyWith(
                                color: d.date == selected.date
                                    ? t.onAccent
                                    : t.secondaryLabel,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _dayRow(
    BuildContext context,
    ResolvedDay day,
    ResolvedLesson lesson,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    final subject = lesson.subject ?? lesson.originalSubject;
    final color = subject == null ? t.tertiaryLabel : Color(subject.colorValue);
    final slot = lesson.slot;
    final details = <String>[
      if (lesson.teacher != null && lesson.teacher!.isNotEmpty) lesson.teacher!,
      if (lesson.room != null && lesson.room!.isNotEmpty) lesson.room!,
    ];

    return AppCard(
      onTap: () => _tapCell(day, lesson.dayPart, lesson.periodIndex, lesson),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 6, right: Insets.md),
            child: ColorDot(color, size: 12),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  slot == null
                      ? l10n.periodLabel(lesson.periodIndex)
                      : '${l10n.periodLabel(lesson.periodIndex)} · '
                            '${fmt.timeRange(slot.start, slot.end)}',
                  style: text.labelMedium?.copyWith(color: t.secondaryLabel),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    // Tên môn là chữ người dùng nhập: không bao giờ dịch.
                    subject?.name ?? l10n.timetableFreePeriod,
                    style: text.bodyLarge,
                  ),
                ),
                if (details.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      details.join(' · '),
                      style: text.bodySmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                  ),
                if (lesson.status != LessonStatus.normal)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.sm),
                    child: Wrap(
                      spacing: Insets.sm,
                      runSpacing: Insets.xs,
                      children: [
                        _statusPill(context, lesson.status),
                        if (lesson.status == LessonStatus.changed &&
                            lesson.originalSubject != null)
                          Text(
                            l10n.lessonChangedFrom(
                              lesson.originalSubject!.name,
                            ),
                            style: text.bodySmall?.copyWith(
                              color: t.secondaryLabel,
                            ),
                          ),
                      ],
                    ),
                  ),
                if (lesson.note != null && lesson.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.xs),
                    child: Text(
                      lesson.note!,
                      style: text.bodySmall?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                  ),
              ],
            ),
          ),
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
    await showFormSheet<void>(
      context,
      title: lesson == null
          ? l10n.timetableAddLesson
          : l10n.timetableEditLesson,
      builder: (_) => _LessonForm(
        controller: widget.controller,
        lesson: lesson,
        weekday: weekday ?? _weekday,
        part: part ?? DayPart.morning,
        period: period ?? 1,
      ),
    );
  }

  Future<void> _openCopyDayForm() async {
    final l10n = AppLocalizations.of(context);
    await showFormSheet<void>(
      context,
      title: l10n.timetableCopyDay,
      builder: (_) => _CopyDayForm(controller: widget.controller),
    );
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
  List<DayPart> _visibleParts(
    StudentProfile profile,
    List<ResolvedDay> week,
  ) {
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
      for (final slot in profile.periodsOf(part)) slot.index,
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
      color: t.isDark ? AppleColors.redDark : AppleColors.redLight,
      icon: Icons.block,
    ),
    LessonStatus.changed => StatusPill(
      l10n.lessonStatusChanged,
      color: t.isDark ? AppleColors.orangeDark : AppleColors.orangeLight,
      icon: Icons.swap_horiz,
    ),
    LessonStatus.makeup => StatusPill(
      l10n.lessonStatusMakeup,
      color: t.isDark ? AppleColors.indigoDark : AppleColors.indigoLight,
      icon: Icons.add_circle_outline,
    ),
    LessonStatus.normal => const SizedBox.shrink(),
  };
}

/// Biểu mẫu thêm hoặc sửa một tiết trong mẫu lịch tuần.
class _LessonForm extends StatefulWidget {
  const _LessonForm({
    required this.controller,
    required this.weekday,
    required this.part,
    required this.period,
    this.lesson,
  });

  final AppController controller;
  final Lesson? lesson;
  final int weekday;
  final DayPart part;
  final int period;

  @override
  State<_LessonForm> createState() => _LessonFormState();
}

class _LessonFormState extends State<_LessonForm> {
  late String? _subjectId;
  late int _weekday;
  late DayPart _part;
  late int _period;
  late WeekPattern _pattern;
  late final TextEditingController _teacher;
  late final TextEditingController _room;
  late final TextEditingController _note;

  @override
  void initState() {
    super.initState();
    final lesson = widget.lesson;
    final subjects = widget.controller.activeProfile?.subjects ?? const [];
    _subjectId =
        lesson?.subjectId ?? (subjects.isEmpty ? null : subjects.first.id);
    _weekday = lesson?.weekday ?? widget.weekday;
    _part = lesson?.dayPart ?? widget.part;
    _period = lesson?.periodIndex ?? widget.period;
    _pattern = lesson?.weekPattern ?? WeekPattern.every;
    _teacher = TextEditingController(text: lesson?.teacher ?? '');
    _room = TextEditingController(text: lesson?.room ?? '');
    _note = TextEditingController(text: lesson?.note ?? '');
  }

  @override
  void dispose() {
    _teacher.dispose();
    _room.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final profile = widget.controller.activeProfile;
    if (profile == null) return const SizedBox.shrink();

    final cycleOn = profile.settings.weekCycle.mode != WeekCycleMode.none;
    final slots = profile.periodsOf(_part);
    // Buổi chưa khai báo khung giờ thì vẫn cho chọn vài tiết đầu, nếu không
    // biểu mẫu sẽ bế tắc.
    final indices = slots.isEmpty
        ? const [1, 2, 3, 4, 5]
        : [for (final s in slots) s.index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.lessonPickSubject, style: text.titleSmall),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, bottom: Insets.md),
          child: profile.subjects.isEmpty
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.lessonNoSubjectYet,
                      style: text.bodyMedium?.copyWith(
                        color: t.secondaryLabel,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.sm),
                      child: FilledButton(
                        onPressed: _goToSubjects,
                        child: Text(l10n.subjectsAdd),
                      ),
                    ),
                  ],
                )
              : Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    for (final s in profile.subjects)
                      ChoiceChip(
                        selected: s.id == _subjectId,
                        onSelected: (_) => setState(() => _subjectId = s.id),
                        avatar: ColorDot(Color(s.colorValue)),
                        label: Text(s.name),
                      ),
                  ],
                ),
        ),
        _label(context, l10n.lessonWeekday),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (var d = DateTime.monday; d <= DateTime.sunday; d++)
              ChoiceChip(
                selected: d == _weekday,
                onSelected: (_) => setState(() => _weekday = d),
                label: Text(l10n.weekdayShort(d)),
              ),
          ],
        ),
        const SizedBox(height: Insets.md),
        _label(context, l10n.lessonPart),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (final p in DayPart.values)
              if (p != DayPart.evening ||
                  profile.settings.showEveningPart ||
                  _part == DayPart.evening)
                ChoiceChip(
                  selected: p == _part,
                  onSelected: (_) => setState(() => _part = p),
                  label: Text(l10n.dayPart(p)),
                ),
          ],
        ),
        const SizedBox(height: Insets.md),
        _label(context, l10n.lessonPeriod),
        Wrap(
          spacing: Insets.sm,
          runSpacing: Insets.sm,
          children: [
            for (final i in indices)
              ChoiceChip(
                selected: i == _period,
                onSelected: (_) => setState(() => _period = i),
                label: Text(l10n.periodLabel(i)),
              ),
          ],
        ),
        const SizedBox(height: Insets.md),
        // Chỉ hỏi mẫu tuần khi hồ sơ thật sự dùng chu kỳ tuần (BR-15).
        if (cycleOn) ...[
          _label(context, l10n.lessonWeekPattern),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (final p in WeekPattern.values)
                ChoiceChip(
                  selected: p == _pattern,
                  onSelected: (_) => setState(() => _pattern = p),
                  label: Text(l10n.weekPattern(p)),
                ),
            ],
          ),
          const SizedBox(height: Insets.md),
        ],
        AppField(controller: _teacher, label: l10n.lessonTeacher),
        AppField(controller: _room, label: l10n.lessonRoom),
        AppField(controller: _note, label: l10n.lessonNote, maxLines: 3),
        const SizedBox(height: Insets.sm),
        FilledButton(onPressed: _save, child: Text(l10n.actionSave)),
        if (widget.lesson != null)
          Padding(
            padding: const EdgeInsets.only(top: Insets.sm),
            child: TextButton(
              onPressed: _delete,
              style: TextButton.styleFrom(
                foregroundColor: t.isDark
                    ? AppleColors.redDark
                    : AppleColors.redLight,
              ),
              child: Text(l10n.actionDelete),
            ),
          ),
      ],
    );
  }

  Widget _label(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(bottom: Insets.sm, left: 2),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall),
  );

  void _goToSubjects() {
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SubjectsScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final subjectId = _subjectId;
    if (subjectId == null || subjectId.isEmpty) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.validationPickSubject)),
      );
      return;
    }

    // Không xếp hai môn vào cùng một tiết: hỏi lõi trước khi lưu.
    final clash = widget.controller.lessonAt(
      weekday: _weekday,
      part: _part,
      period: _period,
      pattern: _pattern,
      ignoreId: widget.lesson?.id,
    );
    if (clash != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.timetableSlotTaken)),
      );
      return;
    }

    final teacher = _teacher.text.trim();
    final room = _room.text.trim();
    final note = _note.text.trim();
    final old = widget.lesson;

    if (old == null) {
      await widget.controller.addLesson(
        Lesson.create(
          subjectId: subjectId,
          weekday: _weekday,
          dayPart: _part,
          periodIndex: _period,
          weekPattern: _pattern,
          teacher: teacher.isEmpty ? null : teacher,
          room: room.isEmpty ? null : room,
          note: note.isEmpty ? null : note,
        ),
      );
    } else {
      await widget.controller.updateLesson(
        old.copyWith(
          subjectId: subjectId,
          weekday: _weekday,
          dayPart: _part,
          periodIndex: _period,
          weekPattern: _pattern,
          teacher: teacher.isEmpty ? null : teacher,
          room: room.isEmpty ? null : room,
          note: note.isEmpty ? null : note,
          clearTeacher: teacher.isEmpty,
          clearRoom: room.isEmpty,
          clearNote: note.isEmpty,
        ),
      );
    }
    if (!mounted) return;
    navigator.pop();
  }

  Future<void> _delete() async {
    final old = widget.lesson;
    if (old == null) return;
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final ok = await confirmAction(
      context,
      title: l10n.timetableDeleteLessonTitle,
      message: l10n.timetableDeleteLessonBody,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.deleteLesson(old.id);
    if (!mounted) return;
    navigator.pop();
  }
}

/// Biểu mẫu chép lịch của một thứ sang thứ khác.
class _CopyDayForm extends StatefulWidget {
  const _CopyDayForm({required this.controller});

  final AppController controller;

  @override
  State<_CopyDayForm> createState() => _CopyDayFormState();
}

class _CopyDayFormState extends State<_CopyDayForm> {
  int _from = DateTime.monday;
  int _to = DateTime.tuesday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.timetableCopyFrom, style: text.titleSmall),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, bottom: Insets.md),
          child: Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                ChoiceChip(
                  selected: d == _from,
                  onSelected: (_) => setState(() {
                    _from = d;
                    // Không cho chép vào chính ngày nguồn.
                    if (_to == _from) {
                      _to = _from == DateTime.sunday
                          ? DateTime.monday
                          : _from + 1;
                    }
                  }),
                  label: Text(l10n.weekdayShort(d)),
                ),
            ],
          ),
        ),
        Text(l10n.timetableCopyTo, style: text.titleSmall),
        Padding(
          padding: const EdgeInsets.only(top: Insets.sm, bottom: Insets.md),
          child: Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            children: [
              for (var d = DateTime.monday; d <= DateTime.sunday; d++)
                if (d != _from)
                  ChoiceChip(
                    selected: d == _to,
                    onSelected: (_) => setState(() => _to = d),
                    label: Text(l10n.weekdayShort(d)),
                  ),
            ],
          ),
        ),
        FilledButton(onPressed: _copy, child: Text(l10n.actionCopy)),
      ],
    );
  }

  Future<void> _copy() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    // Chép là thay sạch lịch ngày đích, nên phải hỏi trước (BRD 7.11).
    final ok = await confirmAction(
      context,
      title: l10n.timetableCopyConfirmTitle(l10n.weekday(_to)),
      message: l10n.timetableCopyConfirmBody,
      confirmLabel: l10n.actionConfirm,
      cancelLabel: l10n.actionCancel,
    );
    if (!ok) return;
    await widget.controller.copyDay(fromWeekday: _from, toWeekday: _to);
    if (!mounted) return;
    navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.timetableCopiedDay(l10n.weekday(_from)))),
    );
  }
}
