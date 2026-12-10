import 'dart:ui' show Color;

import '../l10n/app_localizations.dart';
import '../l10n/labels.dart';
import '../models/date_key.dart';
import '../models/enums.dart';
import '../models/profile.dart';
import '../style/themes.dart';
import 'day_schedule.dart';

/// Một dòng của bảng xuất: hoặc tiêu đề buổi, hoặc một tiết.
class ExportRow {
  const ExportRow({
    required this.label,
    required this.cells,
    this.part,
    this.isPartHeader = false,
  });

  /// Với dòng tiết: dòng đầu là "Tiết N", dòng sau (nếu có) là giờ của tiết.
  final String label;
  final List<ExportCell> cells;

  /// Buổi mà dòng này thuộc về.
  final DayPart? part;
  final bool isPartHeader;
}

/// Một ô của bảng xuất.
class ExportCell {
  const ExportCell({
    this.subject = '',
    this.marker,
    this.cancelled = false,
    this.time,
    this.teacher,
    this.colorValue,
  });

  final String subject;

  /// Nhãn trạng thái đã dịch: nghỉ, đã đổi, học bù.
  final String? marker;

  final bool cancelled;

  /// Giờ của tiết vào riêng ngày này. Chỉ có khi các ngày trong bảng khác giờ
  /// nhau (khung giờ theo thứ, theo mùa); cùng giờ thì giờ nằm ở cột đầu.
  final String? time;

  /// Tên giáo viên của tiết (theo tiết, nếu không có thì theo môn).
  final String? teacher;

  /// Màu nhận diện môn, dạng ARGB. Chỉ là dấu phụ: ô luôn ghi tên môn.
  final int? colorValue;

  bool get isEmpty => subject.isEmpty;
}

/// Dựng dữ liệu bảng dùng cho bản xem trước, ảnh PNG và PDF.
List<ExportRow> buildExportRows(
  AppLocalizations l10n,
  Fmt fmt,
  StudentProfile profile,
  ScheduleEngine engine,
  List<DateKey> days,
) {
  final resolved = [for (final day in days) engine.resolve(day)];
  final rows = <ExportRow>[];

  for (final part in DayPart.values) {
    // Buổi tối chỉ hiện khi hồ sơ bật, để bảng không có dòng trống vô ích.
    if (part == DayPart.evening && !profile.settings.showEveningPart) continue;

    // Số tiết lấy từ MỌI khung giờ của hồ sơ và mọi tiết thật của các ngày được
    // xuất, không chỉ khung giờ đang dùng: thứ có khung giờ riêng nhiều tiết
    // hơn vẫn đủ tiết trong file (F25-01).
    final indices = <int>{
      ...profile.periodIndicesAnyDay(part),
      for (final d in resolved)
        for (final l in d.lessons)
          if (l.dayPart == part) l.periodIndex,
    }.toList()..sort();

    final partRows = <ExportRow>[];
    for (final index in indices) {
      // Giờ của tiết này vào TỪNG ngày, theo khung giờ có hiệu lực ngày đó.
      final times = <String?>[
        for (final d in resolved)
          () {
            final slot = engine.slotFor(d.date, part, index);
            return slot == null
                ? null
                : _twoLines(fmt.timeRange(slot.start, slot.end));
          }(),
      ];
      final known = {for (final x in times) ?x};
      final hasLesson = resolved.any(
        (d) =>
            d.lessons.any((l) => l.dayPart == part && l.periodIndex == index),
      );
      if (known.isEmpty && !hasLesson) continue;
      // Mọi ngày cùng giờ thì ghi giờ ở cột đầu. Giờ khác nhau giữa các ngày
      // thì ghi giờ trong từng ô, để không ngày nào mang giờ sai.
      final uniform = known.length <= 1;

      final cells = <ExportCell>[];
      for (var i = 0; i < resolved.length; i++) {
        final day = resolved[i];
        final time = uniform ? null : times[i];
        ResolvedLesson? found;
        for (final lesson in day.lessons) {
          if (lesson.dayPart == part && lesson.periodIndex == index) {
            found = lesson;
            break;
          }
        }
        if (found == null) {
          cells.add(ExportCell(time: time));
          continue;
        }
        final marker = switch (found.status) {
          LessonStatus.cancelled => l10n.lessonStatusCancelled,
          LessonStatus.changed => l10n.lessonStatusChanged,
          LessonStatus.makeup => l10n.lessonStatusMakeup,
          LessonStatus.normal => null,
        };
        final subject = found.subject ?? found.originalSubject;
        final teacher = (found.teacher ?? '').trim().isNotEmpty
            ? found.teacher!.trim()
            : (subject?.teacher ?? '').trim();
        cells.add(
          ExportCell(
            subject: subject?.compactLabel ?? '',
            marker: marker,
            cancelled: found.isCancelled,
            time: time,
            teacher: teacher.isEmpty ? null : teacher,
            colorValue: subject?.colorValue,
          ),
        );
      }
      partRows.add(
        ExportRow(
          part: part,
          label: uniform && known.isNotEmpty
              ? '${l10n.periodShort(index)}\n${known.first}'
              : l10n.periodShort(index),
          cells: cells,
        ),
      );
    }
    if (partRows.isEmpty) continue;

    rows.add(
      ExportRow(
        part: part,
        label: l10n.dayPart(part),
        cells: const [],
        isPartHeader: true,
      ),
    );
    rows.addAll(partRows);
  }

  return rows;
}

/// Màu nhấn dùng cho bản in (PDF và tờ ảnh).
class ExportInk {
  const ExportInk({
    required this.accent,
    required this.onAccent,
    this.block = false,
    this.partFill,
    this.onPartFill,
    this.paper,
  });

  /// Màu nhấn trên nền trắng: tiêu đề, chữ "Tiết N", viền bảng.
  final Color accent;

  /// Chữ đặt trên nền [accent]: nhãn buổi.
  final Color onAccent;

  /// Kiểu khối (Pixel Pop): góc vuông, viền đen dày, ô môn màu đặc, bóng
  /// đặc. Mặc định tắt: ba theme cũ ra PDF giống hệt trước.
  final bool block;

  /// Nền nhãn buổi ở kiểu khối (vàng) và chữ trên nó. Null: dùng [accent].
  final Color? partFill;
  final Color? onPartFill;

  /// Nền tờ giấy ở kiểu khối (kem sáng). Null: giấy trắng như cũ.
  final Color? paper;
}

/// Màu bản in của theme [themeId].
///
/// Giấy và ảnh gửi người khác luôn nền sáng, nên luôn lấy bảng màu SÁNG của
/// theme, bất kể máy đang ở chế độ Tối. Màu nhấn bản Tối (ví dụ `#7FD48A`)
/// chỉ đạt 1,8:1 trên nền trắng, quá nhạt để đọc.
ExportInk exportInkFor(String? themeId) {
  final spec = ThemeCatalog.byId(themeId);
  final p = spec.light;
  final shape = spec.shape;
  // Theme cũ: đúng hai màu như trước, các trường mới để mặc định.
  if (shape.radiusScale != 0) {
    return ExportInk(accent: p.primary, onAccent: p.onPrimary);
  }
  return ExportInk(
    accent: p.primary,
    onAccent: p.onPrimary,
    block: true,
    partFill: shape.fill ?? p.accent,
    onPartFill: shape.onFill ?? p.onAccent,
    paper: p.bg,
  );
}

/// Khoảng giờ "10:45 AM – 11:30 AM" tách thành hai dòng (giờ bắt đầu, giờ kết
/// thúc). Một dòng dài làm cột đầu rộng ra và các cột ngày bị hẹp lại, chữ
/// tiếng Anh (giờ 12 giờ) bị bẻ giữa từ.
String _twoLines(String range) => range.replaceFirst(' – ', '\n');

/// Tiêu đề một cột ngày: hai dòng "Thứ" rồi "ngày/tháng"; xuất một ngày thì ghi
/// một dòng đầy đủ. Dùng chung cho ảnh và PDF.
String exportDayHead(
  AppLocalizations l10n,
  Fmt fmt,
  DateKey day, {
  required bool single,
}) => single
    ? fmt.weekdayAndDate(day)
    : '${l10n.weekdayShort(day.weekday)}\n${fmt.dayMonth(day)}';
