import 'package:material_ui/material_ui.dart';

import '../app_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../logic/day_schedule.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../models/tasks.dart';
import '../style/glass.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';

/// Màn hình chính: lịch của một ngày và những việc cần làm quanh ngày đó.
///
/// Có trạng thái vì người dùng chọn được ngày khác trong tuần để xem trước.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// Ngày đang xem. Mặc định là hôm nay.
  DateKey _selected = DateKey.today();

  @override
  Widget build(BuildContext context) {
    // Tự lắng nghe controller để bấm xong (đánh dấu bài tập, đồ dùng) là màn
    // hình cập nhật ngay, không phụ thuộc màn hình cha.
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final profile = widget.controller.activeProfile;
    final engine = widget.controller.engine;

    // Chưa có hồ sơ thì không được văng: hiện trạng thái rỗng.
    if (profile == null || engine == null) {
      return GlassBackdrop(
        child: EmptyState(title: l10n.emptyNoData, icon: Icons.school),
      );
    }

    final day = engine.resolve(_selected);
    final week = engine.resolveWeek(_selected);
    // iPad: chữ trải hết bề ngang rất khó đọc.
    final wide = MediaQuery.of(context).size.width > 700;

    // HomeShell đã bọc sẵn Scaffold + GlassBackdrop + SafeArea cho mỗi thẻ,
    // nên ở đây không bọc lại: thêm một nền đặc nữa sẽ che mất nền chuyển màu.
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: wide ? 700 : double.infinity,
        ),
        // Phần đầu nằm NGOÀI danh sách cuộn: lớp kính trong từng dòng của
        // ListView sẽ tốn một lần sao chép nền mỗi dòng và gây giật.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                Insets.md,
                Insets.screen,
                0,
              ),
              child: _header(context, profile, day),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                Insets.md,
                Insets.screen,
                0,
              ),
              child: _weekStrip(context, week),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Insets.screen,
                  0,
                  Insets.screen,
                  Insets.xl,
                ),
                children: _dayContent(context, profile, day),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Phần đầu màn hình ---

  Widget _header(
    BuildContext context,
    StudentProfile profile,
    ResolvedDay day,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final isToday = _selected == DateKey.today();
    final cycleLabel = _weekCycleLabel(l10n, profile, day);
    final who = [
      profile.displayName,
      profile.classLabel,
    ].where((s) => s.trim().isNotEmpty).join(' · ');

    // Mặt kính duy nhất của màn hình, và nó nằm ngoài danh sách cuộn nên chỉ
    // tốn một lần sao chép nền.
    return GlassSurface(
      radius: Radii.panel,
      padding: const EdgeInsets.all(Insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(l10n.todayGreeting, style: text.headlineMedium),
              ),
              if (!isToday)
                TextButton(
                  onPressed: () =>
                      setState(() => _selected = DateKey.today()),
                  child: Text(l10n.actionToday),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              fmt.weekdayAndDate(_selected),
              style: text.titleMedium?.copyWith(color: t.secondaryLabel),
            ),
          ),
          if (who.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: Insets.xs, top: 2),
                    child: Icon(
                      Icons.person,
                      size: 16,
                      color: t.secondaryLabel,
                    ),
                  ),
                  Expanded(child: Text(who, style: text.bodySmall)),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: Insets.md),
            child: Wrap(
              spacing: Insets.sm,
              runSpacing: Insets.sm,
              children: [
                StatusPill(
                  l10n.todayLessonsCount(day.teachingLessons.length),
                  color: t.accent,
                  icon: Icons.schedule,
                ),
                if (cycleLabel != null)
                  StatusPill(
                    cycleLabel,
                    color: t.accent,
                    icon: Icons.swap_horiz,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Nhãn "tuần này là tuần A/B". Null khi hồ sơ không dùng chu kỳ tuần.
  String? _weekCycleLabel(
    AppLocalizations l10n,
    StudentProfile profile,
    ResolvedDay day,
  ) {
    if (profile.settings.weekCycle.mode == WeekCycleMode.none) return null;
    return switch (day.weekPattern) {
      WeekPattern.weekA => l10n.weekCycleNowA,
      WeekPattern.weekB => l10n.weekCycleNowB,
      WeekPattern.every => null,
    };
  }

  /// Dải 7 ngày của tuần đang xem.
  Widget _weekStrip(BuildContext context, List<ResolvedDay> week) {
    final today = DateKey.today();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final d in week)
            _dayChip(
              context,
              d,
              selected: d.date == _selected,
              isToday: d.date == today,
            ),
        ],
      ),
    );
  }

  Widget _dayChip(
    BuildContext context,
    ResolvedDay day, {
    required bool selected,
    required bool isToday,
  }) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final fg = selected ? t.onAccent : t.label;

    return Padding(
      padding: const EdgeInsets.only(right: Insets.sm),
      child: Material(
        color: selected ? t.accent : t.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.control),
          // Hôm nay luôn có viền, để nhận ra kể cả khi đang xem ngày khác.
          side: isToday && !selected
              ? BorderSide(color: t.accent, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: () => setState(() => _selected = day.date),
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
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    l10n.weekdayShort(day.date.weekday),
                    style: text.labelMedium?.copyWith(
                      color: selected ? t.onAccent : t.secondaryLabel,
                    ),
                  ),
                  Text(
                    '${day.date.day}',
                    style: text.titleLarge?.copyWith(color: fg),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    // Dấu nhỏ cho ngày có tiết. Ngày trống để chỗ trống cùng
                    // cỡ, để các ô không cao thấp khác nhau.
                    child: day.isEmpty
                        ? const SizedBox(width: 6, height: 6)
                        : ColorDot(
                            selected ? t.onAccent : t.accent,
                            size: 6,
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

  // --- Nội dung của ngày ---

  List<Widget> _dayContent(
    BuildContext context,
    StudentProfile profile,
    ResolvedDay day,
  ) {
    final l10n = AppLocalizations.of(context);
    final out = <Widget>[];

    if (day.dayOff) {
      out.add(_gap);
      out.add(_dayOffCard(context, day));
    } else if (day.isEmpty) {
      out.add(_gap);
      out.add(
        EmptyState(
          title: l10n.todayNoSchool,
          icon: Icons.event_available,
        ),
      );
    }

    // Buổi tối chỉ hiện khi hồ sơ bật, vì phần lớn trường không học buổi tối.
    final parts = <DayPart>[
      DayPart.morning,
      DayPart.afternoon,
      if (profile.settings.showEveningPart) DayPart.evening,
    ];
    final visible = day.lessons
        .where((l) => parts.contains(l.dayPart))
        .toList();

    out.addAll(_highlightSection(context, visible));
    out.addAll(_lessonsSection(context, parts, visible));
    out.addAll(_eventsSection(context, day));
    out.addAll(_homeworkSection(context, profile));
    out.addAll(_examsSection(context, profile));
    out.addAll(_suppliesSection(context, day));
    return out;
  }

  static const Widget _gap = SizedBox(height: Insets.lg);

  Widget _dayOffCard(BuildContext context, ResolvedDay day) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final note = day.dayOffNote;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.md),
            child: Icon(Icons.beach_access, color: t.accent),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.todayDayOff, style: text.titleLarge),
                if (note != null && note.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.xs),
                    child: Text(note, style: text.bodySmall),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Thẻ nổi bật: tiết tiếp theo nếu đang trong ngày hôm nay, nếu không thì
  /// tiết đầu của ngày đang xem.
  List<Widget> _highlightSection(
    BuildContext context,
    List<ResolvedLesson> visible,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    final teaching = visible.where((l) => !l.isCancelled).toList();
    if (teaching.isEmpty) return const [];

    ResolvedLesson? pick;
    var isNext = false;
    if (_selected == DateKey.today()) {
      final now = DateTime.now();
      final nowMinutes = now.hour * 60 + now.minute;
      for (final l in teaching) {
        final start = l.start;
        if (start != null && start.minutes >= nowMinutes) {
          pick = l;
          isNext = true;
          break;
        }
      }
    }
    final lesson = pick ?? teaching.first;
    final slot = lesson.slot;
    final subject = lesson.subject ?? lesson.originalSubject;
    final room = lesson.room;
    final teacher = lesson.teacher;

    return [
      _gap,
      AppCard(
        color: Color.alphaBlend(t.accent.withValues(alpha: 0.12), t.card),
        border: BorderSide(color: t.accent.withValues(alpha: 0.35)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: Insets.xs),
                  child: Icon(Icons.schedule, size: 16, color: t.accent),
                ),
                Expanded(
                  child: Text(
                    isNext ? l10n.todayNextLesson : l10n.todayFirstLesson,
                    style: text.labelLarge?.copyWith(color: t.accent),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: Insets.xs),
              child: Text(
                subject?.name ?? l10n.timetableFreePeriod,
                style: text.headlineSmall,
              ),
            ),
            if (slot != null)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  fmt.timeRange(slot.start, slot.end),
                  style: text.titleMedium?.copyWith(color: t.secondaryLabel),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: Insets.sm),
              child: Wrap(
                spacing: Insets.md,
                runSpacing: Insets.xs,
                children: [
                  _iconText(
                    context,
                    Icons.tag,
                    l10n.periodLabel(lesson.periodIndex),
                  ),
                  if (room != null && room.trim().isNotEmpty)
                    _iconText(context, Icons.room, room),
                  if (teacher != null && teacher.trim().isNotEmpty)
                    _iconText(context, Icons.person, teacher),
                ],
              ),
            ),
          ],
        ),
      ),
    ];
  }

  /// Danh sách tiết của ngày, chia theo buổi.
  List<Widget> _lessonsSection(
    BuildContext context,
    List<DayPart> parts,
    List<ResolvedLesson> visible,
  ) {
    final l10n = AppLocalizations.of(context);
    final out = <Widget>[];
    for (final part in parts) {
      final rows = visible.where((l) => l.dayPart == part).toList();
      if (rows.isEmpty) continue;
      out.add(_gap);
      out.add(SectionHeader(l10n.dayPart(part)));
      for (var i = 0; i < rows.length; i++) {
        if (i > 0) out.add(const SizedBox(height: Insets.sm));
        out.add(_lessonCard(context, rows[i]));
      }
    }
    return out;
  }

  Widget _lessonCard(BuildContext context, ResolvedLesson lesson) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;

    final subject = lesson.subject ?? lesson.originalSubject;
    final original = lesson.originalSubject;
    final slot = lesson.slot;
    final room = lesson.room;
    final teacher = lesson.teacher;
    final note = lesson.note;
    final cancelled = lesson.isCancelled;
    final dotColor = subject == null
        ? t.tertiaryLabel
        : Color(subject.colorValue);

    // Tiết nghỉ: chữ mờ và gạch ngang, kèm nhãn chữ để không chỉ dựa vào màu.
    final nameStyle = cancelled
        ? text.titleLarge?.copyWith(
            color: t.tertiaryLabel,
            decoration: TextDecoration.lineThrough,
          )
        : text.titleLarge;

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Ô số tiết. Trình đọc màn hình đọc "Tiết 3" chứ không đọc "T3".
          Semantics(
            label: l10n.periodLabel(lesson.periodIndex),
            excludeSemantics: true,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: dotColor.withValues(alpha: 0.14),
                  shape: const RoundedSuperellipseBorder(
                    borderRadius: BorderRadius.all(
                      Radius.circular(Radii.chip),
                    ),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Insets.sm),
                  child: Center(
                    child: Text(
                      l10n.periodShort(lesson.periodIndex),
                      style: text.labelLarge?.copyWith(
                        color: cancelled ? t.tertiaryLabel : t.label,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: Insets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          right: Insets.sm,
                          top: 6,
                        ),
                        child: ColorDot(dotColor),
                      ),
                      Expanded(
                        child: Text(
                          subject?.name ?? l10n.timetableFreePeriod,
                          style: nameStyle,
                        ),
                      ),
                    ],
                  ),
                  if (slot != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        fmt.timeRange(slot.start, slot.end),
                        style: text.bodySmall,
                      ),
                    ),
                  if ((room != null && room.trim().isNotEmpty) ||
                      (teacher != null && teacher.trim().isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.xs),
                      child: Wrap(
                        spacing: Insets.md,
                        runSpacing: Insets.xs,
                        children: [
                          if (room != null && room.trim().isNotEmpty)
                            _iconText(context, Icons.room, room),
                          if (teacher != null && teacher.trim().isNotEmpty)
                            _iconText(context, Icons.person, teacher),
                        ],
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
                              original != null)
                            Text(
                              l10n.lessonChangedFrom(original.name),
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  if (note != null && note.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.xs),
                      child: Text(note, style: text.bodySmall),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusPill(BuildContext context, LessonStatus status) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    return switch (status) {
      LessonStatus.cancelled => StatusPill(
        l10n.lessonStatusCancelled,
        color: t.isDark ? AppleColors.redDark : AppleColors.redLight,
        icon: Icons.do_not_disturb_on,
      ),
      LessonStatus.changed => StatusPill(
        l10n.lessonStatusChanged,
        color: t.isDark ? AppleColors.orangeDark : AppleColors.orangeLight,
        icon: Icons.swap_horiz,
      ),
      LessonStatus.makeup => StatusPill(
        l10n.lessonStatusMakeup,
        color: t.isDark ? AppleColors.indigoDark : AppleColors.indigoLight,
        icon: Icons.more_time,
      ),
      LessonStatus.normal => const SizedBox.shrink(),
    };
  }

  /// Hoạt động riêng (BR-17): phải nhìn ra ngay là không phải tiết học, nên
  /// dùng thẻ màu riêng và biểu tượng khác.
  List<Widget> _eventsSection(BuildContext context, ResolvedDay day) {
    final l10n = AppLocalizations.of(context);
    final events = widget.controller.eventsOn(day.date);
    if (events.isEmpty) return const [];

    final out = <Widget>[_gap, SectionHeader(l10n.eventsTitle)];
    for (var i = 0; i < events.length; i++) {
      if (i > 0) out.add(const SizedBox(height: Insets.sm));
      out.add(_eventCard(context, events[i]));
    }
    return out;
  }

  Widget _eventCard(BuildContext context, PersonalEvent event) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final color = Color(event.colorValue);
    final place = event.place;

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      color: Color.alphaBlend(color.withValues(alpha: 0.10), t.card),
      border: BorderSide(color: color.withValues(alpha: 0.30)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                color: color.withValues(alpha: 0.18),
                shape: const RoundedSuperellipseBorder(
                  borderRadius: BorderRadius.all(Radius.circular(Radii.chip)),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(Insets.sm),
                child: Center(child: Icon(Icons.event, size: 20, color: color)),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: Insets.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(event.title, style: text.titleLarge),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      fmt.timeRange(event.start, event.end),
                      style: text.bodySmall,
                    ),
                  ),
                  if (place != null && place.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: Insets.xs),
                      child: _iconText(context, Icons.place, place),
                    ),
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.sm),
                    child: StatusPill(
                      l10n.recurrence(event.mode),
                      color: color,
                      icon: Icons.event_repeat,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Bài tập, kiểm tra, sách vở ---

  List<Widget> _homeworkSection(
    BuildContext context,
    StudentProfile profile,
  ) {
    final l10n = AppLocalizations.of(context);
    final items = widget.controller.pendingHomework(limit: 4);
    if (items.isEmpty) return const [];

    final out = <Widget>[_gap, SectionHeader(l10n.todayDueSoon)];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) out.add(const SizedBox(height: Insets.sm));
      out.add(_homeworkCard(context, profile, items[i]));
    }
    return out;
  }

  Widget _homeworkCard(
    BuildContext context,
    StudentProfile profile,
    Homework hw,
  ) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final today = DateKey.today();
    final days = hw.due.daysSince(today);
    final overdue = days < 0;
    final dueLabel = switch (days) {
      0 => l10n.homeworkDueToday,
      1 => l10n.homeworkDueTomorrow,
      _ => overdue
          ? l10n.homeworkOverdueByDays(-days)
          : l10n.homeworkDueInDays(days),
    };
    final Color pillColor;
    if (overdue) {
      pillColor = t.isDark ? AppleColors.redDark : AppleColors.redLight;
    } else if (days == 0) {
      pillColor = t.isDark ? AppleColors.orangeDark : AppleColors.orangeLight;
    } else {
      pillColor = t.accent;
    }
    final subject = profile.subjectById(hw.subjectId);

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      onTap: () async {
        await widget.controller.toggleHomework(hw.id);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.md),
            child: Icon(
              hw.isDone ? Icons.check_circle : Icons.circle_outlined,
              color: hw.isDone ? t.accent : t.tertiaryLabel,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hw.title, style: text.titleLarge),
                if (subject != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(
                            right: Insets.sm,
                            top: 4,
                          ),
                          child: ColorDot(Color(subject.colorValue)),
                        ),
                        Expanded(
                          child: Text(subject.name, style: text.bodySmall),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: Insets.sm),
                  child: StatusPill(
                    dueLabel,
                    color: pillColor,
                    icon: overdue ? Icons.history_toggle_off : Icons.schedule,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _examsSection(BuildContext context, StudentProfile profile) {
    final l10n = AppLocalizations.of(context);
    final items = widget.controller.upcomingExams(limit: 3);
    if (items.isEmpty) return const [];

    final out = <Widget>[_gap, SectionHeader(l10n.todayExamSoon)];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) out.add(const SizedBox(height: Insets.sm));
      out.add(_examCard(context, profile, items[i]));
    }
    return out;
  }

  Widget _examCard(
    BuildContext context,
    StudentProfile profile,
    Exam exam,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final subject = profile.subjectById(exam.subjectId);
    final days = exam.date.daysSince(DateKey.today());
    final start = exam.start;
    final room = exam.room;
    final scope = exam.scope;

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.md),
            child: Icon(Icons.fact_check, color: t.accent),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject?.name ?? l10n.examKind(exam.kind),
                  style: text.titleLarge,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    [
                      l10n.examKind(exam.kind),
                      fmt.dayMonth(exam.date),
                      if (start != null) fmt.time(start),
                    ].join(' · '),
                    style: text.bodySmall,
                  ),
                ),
                if (room != null && room.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.xs),
                    child: _iconText(context, Icons.room, room),
                  ),
                if (scope != null && scope.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: Insets.xs),
                    child: Text(scope, style: text.bodySmall),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: Insets.sm),
                  child: StatusPill(
                    l10n.examsInDays(days),
                    color: days <= 1
                        ? (t.isDark
                              ? AppleColors.orangeDark
                              : AppleColors.orangeLight)
                        : t.accent,
                    icon: Icons.event,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _suppliesSection(BuildContext context, ResolvedDay day) {
    final l10n = AppLocalizations.of(context);
    final items = widget.controller.suppliesFor(day.date);
    if (items.isEmpty) return const [];

    final done = items.where((s) => s.isPackedOn(day.date)).length;
    final out = <Widget>[
      _gap,
      SectionHeader(
        l10n.todayBringToday,
        subtitle: l10n.suppliesPackedCount(done, items.length),
      ),
    ];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) out.add(const SizedBox(height: Insets.sm));
      out.add(_supplyCard(context, items[i], day.date));
    }
    return out;
  }

  Widget _supplyCard(BuildContext context, SupplyItem item, DateKey day) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final text = Theme.of(context).textTheme;
    final packed = item.isPackedOn(day);
    final quantity = item.quantity;

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      onTap: () async {
        await widget.controller.toggleSupplyPacked(item.id, day);
      },
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: Insets.md),
            child: Icon(
              packed ? Icons.check_circle : Icons.circle_outlined,
              color: packed ? t.accent : t.tertiaryLabel,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: packed
                      ? text.bodyLarge?.copyWith(color: t.secondaryLabel)
                      : text.bodyLarge,
                ),
                if (quantity != null && quantity.trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(quantity, style: text.bodySmall),
                  ),
              ],
            ),
          ),
          if (packed)
            Padding(
              padding: const EdgeInsets.only(left: Insets.sm),
              child: StatusPill(
                l10n.suppliesPacked,
                color: t.accent,
                icon: Icons.check_circle,
              ),
            ),
        ],
      ),
    );
  }

  /// Một mẩu thông tin nhỏ: biểu tượng kèm chữ.
  Widget _iconText(BuildContext context, IconData icon, String label) {
    final t = context.glass;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: Insets.xs, top: 2),
          child: Icon(icon, size: 14, color: t.secondaryLabel),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
