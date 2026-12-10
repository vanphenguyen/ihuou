import 'package:clock/clock.dart';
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
import '../style/mascot.dart';
import '../style/tokens.dart';
import '../widgets/common.dart';
import '../widgets/layout.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/task_labels.dart';
import '../widgets/ui_kit.dart';
import 'profiles_screen.dart';

/// Trang chủ: lời chào, thẻ "hôm nay", dải 7 ngày, lịch của ngày đang xem và
/// những việc sắp đến hạn (bản mẫu tool/mockup/mock_home.dart).
///
/// Có trạng thái vì người dùng chọn được ngày khác trong tuần để xem trước.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key, required this.controller, this.onOpenTab});

  final AppController controller;

  /// Chuyển sang thẻ khác của HomeShell (1 = Lịch học, 2 = Việc cần làm).
  final ValueChanged<int>? onOpenTab;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  /// Ngày đang xem. Mặc định là hôm nay.
  DateKey _selected = DateKey.today();

  /// "Hôm nay" lần trước màn hình này thấy. Đổi nghĩa là đã qua ngày (app mở
  /// xuyên đêm hoặc vừa mở lại từ nền), khi đó nhảy về hôm nay.
  late DateKey _seenToday = widget.controller.today;

  @override
  Widget build(BuildContext context) {
    final today = widget.controller.today;
    if (today != _seenToday) {
      _seenToday = today;
      _selected = today;
    }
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
      return GlassBackdrop(child: EmptyState(title: l10n.emptyNoData));
    }

    final day = engine.resolve(_selected);
    final week = engine.resolveWeek(_selected);
    final parts = <DayPart>[
      DayPart.morning,
      DayPart.afternoon,
      if (profile.settings.showEveningPart ||
          day.lessons.any((l) => l.dayPart == DayPart.evening))
        DayPart.evening,
    ];
    final visible = day.lessons
        .where((l) => parts.contains(l.dayPart))
        .toList();

    final main = <Widget>[
      _header(context, profile),
      const SizedBox(height: 12),
      _banner(context, day, visible),
      const SizedBox(height: 12),
      _dayStrip(context, week),
      ..._lessonsSection(context, day, visible),
    ];
    final side = <Widget>[
      ..._eventsSection(context, day),
      ..._dueSection(context, profile),
      ..._suppliesSection(context, day),
    ];
    final children = [...main, ...side];

    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= wideLayoutMin
          ? TwoColumnScroll(left: main, right: side)
          : _singleColumn(children),
    );
  }

  Widget _singleColumn(List<Widget> children) {
    // iPad: chữ trải hết bề ngang rất khó đọc, nên giữ cột giữa 700pt.
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, Insets.xl),
          children: children,
        ),
      ),
    );
  }

  // --- Lời chào và đổi hồ sơ ---

  Widget _header(BuildContext context, StudentProfile profile) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final who = [
      profile.classLabel,
      if (profile.schoolName != null) profile.schoolName!,
    ].where((s) => s.trim().isNotEmpty).join(' · ');

    return Semantics(
      button: true,
      label: l10n.profileSwitch,
      child: InkWell(
        onTap: _switchProfile,
        borderRadius: BorderRadius.circular(Radii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              ProfileAvatar(
                controller: widget.controller,
                profileId: profile.id,
                size: 56,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.homeHello,
                      style: uiText(15, FontWeight.w600, t.secondaryLabel),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            profile.displayName,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                            style: uiText(22, FontWeight.w800, t.label),
                          ),
                        ),
                        Icon(
                          Icons.keyboard_arrow_down,
                          size: 26,
                          color: t.secondaryLabel,
                        ),
                      ],
                    ),
                    if (who.isNotEmpty)
                      Text(
                        who,
                        style: uiText(15, FontWeight.w600, t.secondaryLabel),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Bảng chọn hồ sơ khác, kèm lối vào màn hình quản lý hồ sơ.
  Future<void> _switchProfile() async {
    final l10n = AppLocalizations.of(context);
    final c = widget.controller;
    final activeId = c.activeProfile?.id;
    final picked = await showFormSheet<String>(
      context,
      title: l10n.profileSwitch,
      builder: (sheet) => RowGroup(
        children: [
          for (final p in c.profiles)
            AppRow(
              title: p.displayName,
              subtitle: p.classLabel.trim().isEmpty ? null : p.classLabel,
              leading: ProfileAvatar(controller: c, profileId: p.id, size: 40),
              trailing: p.id == activeId
                  ? Icon(Icons.check, color: sheet.glass.accent)
                  : null,
              onTap: () => Navigator.of(sheet).pop(p.id),
            ),
          AppRow(
            title: l10n.profileManage,
            leading: const Icon(Icons.people_outline),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(sheet).pop(''),
          ),
        ],
      ),
    );
    if (!mounted || picked == null) return;
    if (picked.isEmpty) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ProfilesScreen(controller: c)),
      );
      return;
    }
    if (picked != activeId) await c.switchProfile(picked);
  }

  // --- Thẻ "hôm nay" có linh vật vẫy tay ---

  Widget _banner(
    BuildContext context,
    ResolvedDay day,
    List<ResolvedLesson> visible,
  ) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final isToday = _selected == DateKey.today();
    final count = visible.where((l) => !l.isCancelled).length;
    final next = isToday ? _nextLesson(visible) : null;
    final big = MediaQuery.textScalerOf(context).scale(10) >= 15;

    final String? line;
    if (day.dayOff) {
      line = l10n.todayDayOff;
    } else if (next != null && next.slot != null) {
      final name =
          (next.subject ?? next.originalSubject)?.name ??
          l10n.timetableFreePeriod;
      // Tiết đang diễn ra thì ghi "Đang học ... đến giờ kết thúc". Ghi "Tiếp
      // theo ... lúc 9:45" khi tiết đó đã bắt đầu từ 9:45 là sai (B1). Chỉ khi
      // đang ra chơi hoặc chưa vào học mới là "Tiếp theo".
      line = _isNow(next)
          ? l10n.homeNowUntil(name, fmt.time(next.slot!.end))
          : l10n.homeNextAt(name, fmt.time(next.slot!.start));
    } else if (isToday && count > 0) {
      line = l10n.homeDoneForToday;
    } else {
      line = null;
    }

    if (t.square) {
      return _pixelBanner(context, isToday: isToday, count: count, line: line);
    }
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.card,
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(Radii.banner),
          side: BorderSide(color: t.separator),
        ),
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(Radii.banner),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 128),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                bottom: -44,
                child: Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: t.deco,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              // Linh vật nhỏ, chỉ chiếm góc phải của thẻ.
              // Chữ lớn (>= 1,5): hươu nhỏ lại để chữ có chỗ (L-15).
              Positioned(
                right: big ? 4 : 10,
                bottom: 0,
                child: Mascot(MascotPose.wave, size: big ? 72 : 108),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(20, 16, big ? 80 : 124, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fmt.weekdayAndDate(_selected),
                      style: uiText(15, FontWeight.w700, t.secondaryLabel),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isToday
                          ? l10n.homeLessonsToday(count)
                          : l10n.homeLessonsOnDay(count),
                      style: uiText(22, FontWeight.w800, t.label),
                    ),
                    if (line != null) ...[
                      const SizedBox(height: 6),
                      // Dòng trạng thái KHÔNG bấm được nên không dùng màu nhấn:
                      // màu nhấn chỉ dành cho thứ bấm được (tab đang chọn, nút
                      // "Hôm nay"). Apple HIG, Color: không dùng một màu cho hai
                      // nghĩa khác nhau.
                      Text(line, style: uiText(15, FontWeight.w700, t.label)),
                    ],
                    if (!isToday)
                      TextButton(
                        onPressed: () =>
                            setState(() => _selected = DateKey.today()),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          alignment: Alignment.centerLeft,
                        ),
                        child: Text(l10n.actionToday),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Thẻ đầu Trang chủ của Pixel Pop (ảnh mẫu bản 2): khối vàng, viền dày,
  /// bóng đặc; linh vật trong khung trắng viền dày ở bên phải. Không đặt chiều
  /// cao cố định cho chữ: chỉ khung linh vật (ảnh, không chữ) có cỡ cố định.
  Widget _pixelBanner(
    BuildContext context, {
    required bool isToday,
    required int count,
    required String? line,
  }) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final big = MediaQuery.textScalerOf(context).scale(10) >= 15;
    final ink = t.onBlockFill;
    final date = fmt.weekdayAndDate(_selected);
    final mascotBox = big ? 64.0 : 96.0;

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: t.blockFill,
        shape: t.box(0, raised: true),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.caps(date),
                    semanticsLabel: t.capsSemantics(date),
                    style: t.pixelLabel(uiText(15, FontWeight.w700, ink)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isToday
                        ? l10n.homeLessonsToday(count)
                        : l10n.homeLessonsOnDay(count),
                    style: uiText(22, FontWeight.w800, ink),
                  ),
                  if (line != null) ...[
                    const SizedBox(height: 8),
                    // Khối xanh lá mạ viền mảnh (ảnh mẫu: "ĐANG HỌC: HÓA").
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: t.shape.fillNow ?? t.highlight,
                        shape: t.box(0, side: t.thin(const Color(0xFF111111))),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: Text(
                          t.caps(line),
                          semanticsLabel: t.capsSemantics(line),
                          style: t.pixelLabel(
                            uiText(15, FontWeight.w700, ink),
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (!isToday)
                    TextButton(
                      onPressed: () =>
                          setState(() => _selected = DateKey.today()),
                      style: TextButton.styleFrom(
                        foregroundColor: ink,
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                      ),
                      child: Text(l10n.actionToday),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Khung linh vật: nền trắng, viền dày màu mực (luôn #111111 vì
            // nằm trên khối vàng ở cả hai chế độ).
            Container(
              width: mascotBox,
              height: mascotBox,
              padding: const EdgeInsets.all(6),
              decoration: ShapeDecoration(
                color: const Color(0xFFFFFFFF),
                shape: t.box(
                  0,
                  side: BorderSide(
                    color: const Color(0xFF111111),
                    width: t.shape.strongBorderWidth ?? 2.5,
                  ),
                ),
              ),
              child: Mascot(MascotPose.wave, size: mascotBox - 12),
            ),
          ],
        ),
      ),
    );
  }

  /// Tiết sắp học hoặc đang học của hôm nay.
  ResolvedLesson? _nextLesson(List<ResolvedLesson> visible) {
    final now = clock.now();
    final m = now.hour * 60 + now.minute;
    for (final l in visible) {
      final slot = l.slot;
      if (l.isCancelled || slot == null) continue;
      if (slot.end.minutes > m) return l;
    }
    return null;
  }

  // --- Dải 7 ngày ---

  Widget _dayStrip(BuildContext context, List<ResolvedDay> week) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final today = DateKey.today();
    return Row(
      children: [
        for (final d in week)
          Expanded(
            // Lề 1pt để mỗi ô rộng >= 44pt ở iPhone SE 375pt (L-09).
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Semantics(
                selected: d.date == _selected,
                button: true,
                // Ô ngày đọc đủ "Thứ Hai, 23/11" thay vì "T2" rồi "23" rời rạc
                // (F-38). excludeSemantics bỏ chữ con, nên phải nêu onTap ở đây.
                label: Fmt.of(context).weekdayAndDate(d.date),
                excludeSemantics: true,
                onTap: () => setState(() => _selected = d.date),
                // Pixel Pop: ngày đang chọn là khối hồng viền dày có bóng đặc,
                // ngày khác viền mảnh. Theme cũ: đúng như trước.
                child: Material(
                  color: d.date == _selected
                      ? (t.square ? t.selectFill : t.accent)
                      : t.card,
                  shape: t.square
                      ? t.box(
                          0,
                          side: t.thin(t.label),
                          raised: d.date == _selected,
                        )
                      : RoundedSuperellipseBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: d.date == _selected
                                ? t.accent
                                : (d.date == today ? t.accent : t.separator),
                            width: d.date == today && d.date != _selected
                                ? 2
                                : 1,
                          ),
                        ),
                  clipBehavior: t.clip,
                  child: InkWell(
                    onTap: () => setState(() => _selected = d.date),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 60),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          // Chữ lớn: thu nhỏ cho vừa ô, không bị cắt (L-05).
                          children: [
                            for (final w in [
                              Text(
                                t.caps(l10n.weekdayShort(d.date.weekday)),
                                maxLines: 1,
                                style: t.pixelLabel(
                                  uiText(
                                    13,
                                    FontWeight.w700,
                                    d.date == _selected
                                        ? (t.square
                                              ? t.onSelectFill
                                              : t.onAccent)
                                        : (t.square
                                              ? t.label
                                              : t.secondaryLabel),
                                  ),
                                ),
                              ),
                              Text(
                                '${d.date.day}',
                                maxLines: 1,
                                style: uiText(
                                  19,
                                  FontWeight.w800,
                                  d.date == _selected
                                      ? (t.square ? t.onSelectFill : t.onAccent)
                                      : t.label,
                                ),
                              ),
                            ])
                              FittedBox(fit: BoxFit.scaleDown, child: w),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // --- Lịch của ngày ---

  List<Widget> _lessonsSection(
    BuildContext context,
    ResolvedDay day,
    List<ResolvedLesson> visible,
  ) {
    final l10n = AppLocalizations.of(context);
    final isToday = _selected == DateKey.today();
    final now = isToday ? _nextLesson(visible) : null;
    final out = <Widget>[
      SectionTitle(
        _selected == DateKey.today()
            ? l10n.todayGreeting
            : Fmt.of(context).weekdayAndDate(_selected),
        action: l10n.homeSeeWeek,
        onAction: widget.onOpenTab == null ? null : () => widget.onOpenTab!(1),
      ),
    ];
    if (visible.isEmpty) {
      out.add(
        AppCard(
          child: Row(
            children: [
              const Mascot(MascotPose.face, size: 48),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Text(
                  day.dayOff ? l10n.todayDayOff : l10n.todayNoSchool,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      );
      return out;
    }
    final t = context.glass;
    // Pixel Pop (ảnh mẫu bản 2): mỗi tiết một thẻ viền mảnh; tiết đang học là
    // khối vàng viền dày có bóng đặc. Theme cũ: một thẻ chung như trước.
    if (t.square) {
      for (final l in visible) {
        final current = _isNow(l) && identical(l, now);
        out.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AppCard(
              padding: const EdgeInsets.all(4),
              radius: 0,
              color: current ? t.highlight : null,
              border: t.thin(t.label),
              raised: current,
              child: _lessonRow(context, l, current: current),
            ),
          ),
        );
      }
      return out;
    }
    out.add(
      AppCard(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            for (final l in visible)
              _lessonRow(context, l, current: _isNow(l) && identical(l, now)),
          ],
        ),
      ),
    );
    return out;
  }

  bool _isNow(ResolvedLesson l) {
    final slot = l.slot;
    if (slot == null || l.isCancelled) return false;
    final n = clock.now();
    final m = n.hour * 60 + n.minute;
    return m >= slot.start.minutes && m < slot.end.minutes;
  }

  Widget _lessonRow(
    BuildContext context,
    ResolvedLesson l, {
    required bool current,
  }) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final subject = l.subject ?? l.originalSubject;
    final slot = l.slot;
    // Giờ, phòng, giáo viên. Thứ tự phòng rồi giáo viên giống thẻ ở Lịch học >
    // Ngày. Giáo viên là chữ người dùng nhập nên không dịch (BR-23).
    final info = [
      if (slot != null) fmt.timeRange(slot.start, slot.end),
      if (l.room != null && l.room!.trim().isNotEmpty) l.room!,
      if (l.teacher != null && l.teacher!.trim().isNotEmpty) l.teacher!,
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 1),
      padding: const EdgeInsets.fromLTRB(10, 7, 12, 7),
      // Pixel Pop: màu "đang học" do thẻ bên ngoài vẽ, ở đây không tô nữa.
      decoration: t.square
          ? null
          : ShapeDecoration(
              color: current ? t.highlight : null,
              shape: RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
      child: Row(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 24),
            child: Text(
              '${l.periodIndex}',
              style: uiText(17, FontWeight.w800, t.secondaryLabel),
            ),
          ),
          SubjectTile(colorValue: subject?.colorValue, name: subject?.name),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject?.name ?? l10n.timetableFreePeriod,
                  style: uiText(17, FontWeight.w800, t.label).copyWith(
                    decoration: l.isCancelled
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (info.isNotEmpty)
                  Text(
                    info,
                    style: uiText(
                      15,
                      FontWeight.w600,
                      current ? t.onHighlight : t.secondaryLabel,
                    ),
                  ),
                if (l.status != LessonStatus.normal)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: _statusPill(context, l.status),
                  ),
              ],
            ),
          ),
          if (current)
            TagChip(
              l10n.lessonNow,
              bg: t.square ? t.selectFill : t.accent,
              fg: t.square ? t.onSelectFill : t.onAccent,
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

  // --- Lịch riêng (BR-17) ---

  List<Widget> _eventsSection(BuildContext context, ResolvedDay day) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final events = widget.controller.eventsOn(day.date);
    if (events.isEmpty) return const [];
    return [
      SectionTitle(l10n.eventsTitle),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < events.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: t.separator),
              _infoRow(
                context,
                leading: Icon(
                  Icons.event,
                  size: 28,
                  color: t.subjectInk(events[i].colorValue),
                ),
                title: events[i].title,
                subtitle: [
                  fmt.timeRange(events[i].start, events[i].end),
                  if (events[i].place != null &&
                      events[i].place!.trim().isNotEmpty)
                    events[i].place!,
                ].join(' · '),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  // --- Sắp đến hạn: bài tập và kiểm tra gộp chung ---

  List<Widget> _dueSection(BuildContext context, StudentProfile profile) {
    final l10n = AppLocalizations.of(context);
    final fmt = Fmt.of(context);
    final t = context.glass;
    final today = DateKey.today();
    final hw = widget.controller.pendingHomework(limit: 4);
    final exams = widget.controller.upcomingExams(limit: 3);

    final rows = <(DateKey, Widget)>[
      for (final h in hw) (h.due, _homeworkRow(context, h, today)),
      for (final e in exams)
        (
          e.date,
          _infoRow(
            context,
            // Icon kiểm tra cùng tông với thẻ kiểm tra ở Việc cần làm (B8).
            leading: Icon(Icons.event, size: 28, color: t.onExam),
            title: [
              l10n.examKind(e.kind),
              if (profile.subjectById(e.subjectId) != null)
                profile.subjectById(e.subjectId)!.name,
            ].join(' · '),
            subtitle: [
              fmt.weekdayAndDate(e.date),
              if (e.start != null) fmt.time(e.start!),
            ].join(' · '),
          ),
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    final out = <Widget>[
      SectionTitle(
        l10n.todayDueSoon,
        action: l10n.homeSeeAll,
        onAction: widget.onOpenTab == null ? null : () => widget.onOpenTab!(2),
      ),
    ];
    if (rows.isEmpty) {
      out.add(
        AppCard(
          child: Row(
            children: [
              const Mascot(MascotPose.cheer, size: 48),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Text(
                  l10n.todayAllDone,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
      );
      return out;
    }
    final shown = rows.take(5).toList();
    out.add(
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          children: [
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: t.separator),
              shown[i].$2,
            ],
          ],
        ),
      ),
    );
    return out;
  }

  Widget _homeworkRow(BuildContext context, Homework h, DateKey today) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final overdue = h.isOverdue(today);
    return _infoRow(
      context,
      leading: Semantics(
        button: true,
        checked: h.isDone,
        label: h.isDone ? l10n.homeworkDone : l10n.homeworkTodo,
        child: InkResponse(
          onTap: () => widget.controller.toggleHomework(h.id),
          radius: 24,
          child: SizedBox(
            width: Insets.minTouch,
            height: Insets.minTouch,
            child: Icon(
              h.isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 28,
              color: h.isDone ? t.accent : t.secondaryLabel,
            ),
          ),
        ),
      ),
      title: h.title,
      subtitle: dueText(l10n, Fmt.of(context), h.due, today),
      subtitleColor: overdue ? t.warning : null,
    );
  }

  /// Một dòng trong thẻ danh sách: biểu tượng, tiêu đề 17pt, dòng phụ 15pt.
  Widget _infoRow(
    BuildContext context, {
    required Widget leading,
    required String title,
    String? subtitle,
    Color? subtitleColor,
  }) {
    final t = context.glass;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: Insets.minTouch,
            child: Center(child: leading),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: uiText(17, FontWeight.w700, t.label)),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: uiText(
                      15,
                      FontWeight.w600,
                      subtitleColor ?? t.secondaryLabel,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Đồ cần mang ---

  List<Widget> _suppliesSection(BuildContext context, ResolvedDay day) {
    final l10n = AppLocalizations.of(context);
    final t = context.glass;
    final items = widget.controller.suppliesFor(day.date);
    if (items.isEmpty) return const [];
    final done = items.where((s) => s.isPackedOn(day.date)).length;
    return [
      SectionTitle(l10n.todayBringToday),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                l10n.suppliesPackedCount(done, items.length),
                style: uiText(15, FontWeight.w700, t.secondaryLabel),
              ),
            ),
            for (final s in items)
              _infoRow(
                context,
                leading: Semantics(
                  button: true,
                  checked: s.isPackedOn(day.date),
                  label: s.name,
                  child: InkResponse(
                    onTap: () =>
                        widget.controller.toggleSupplyPacked(s.id, day.date),
                    radius: 24,
                    child: SizedBox(
                      width: Insets.minTouch,
                      height: Insets.minTouch,
                      child: Icon(
                        s.isPackedOn(day.date)
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 28,
                        color: s.isPackedOn(day.date)
                            ? t.accent
                            : t.secondaryLabel,
                      ),
                    ),
                  ),
                ),
                title: s.name,
                subtitle: s.quantity,
              ),
          ],
        ),
      ),
    ];
  }
}
