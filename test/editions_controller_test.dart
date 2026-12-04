// BR-22: thao tác đợt thời khóa biểu qua AppController.
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/app_controller.dart';
import 'package:ihuou/logic/timetable_editions.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/models/lesson.dart';
import 'package:ihuou/models/profile.dart';
import 'package:ihuou/services/store.dart';

import 'support/harness.dart';

const _nov9 = DateKey(2026, 11, 9);
const _jan18 = DateKey(2027, 1, 18);

Future<AppController> _controller() => makeController(today: const DateKey(2026, 11, 23));

StudentProfile _active(AppController c) => c.activeProfile!;

int _count(AppController c, DateKey? edition) =>
    TimetableEditions.lessonsOf(_active(c), edition).length;

void main() {
  test('dữ liệu mẫu bắt đầu với một đợt duy nhất (đợt đầu)', () async {
    final c = await _controller();
    expect(TimetableEditions.starts(_active(c)), isEmpty);
    expect(_count(c, null), _active(c).lessons.length);
  });

  test('thêm đợt chép từ đợt đang dùng: tiết mới có mã mới, đợt cũ giữ nguyên', () async {
    final c = await _controller();
    final before = _active(c).lessons.length;
    final ok = await c.addEdition(_nov9);
    expect(ok, isTrue);
    expect(_count(c, null), before, reason: 'đợt đầu không đổi');
    expect(_count(c, _nov9), before, reason: 'đợt mới là bản chép');
    final ids = _active(c).lessons.map((l) => l.id).toSet();
    expect(ids.length, _active(c).lessons.length, reason: 'mã tiết không trùng');
    expect(_active(c).editions, [_nov9]);
  });

  test('thêm đợt bắt đầu với bảng trống', () async {
    final c = await _controller();
    await c.addEdition(_nov9, copyCurrent: false);
    expect(_count(c, _nov9), 0);
    expect(TimetableEditions.starts(_active(c)), [_nov9]);
    expect(TimetableEditions.activeOn(_active(c), _nov9), _nov9);
  });

  test('không thêm được hai đợt cùng ngày bắt đầu', () async {
    final c = await _controller();
    expect(await c.addEdition(_nov9), isTrue);
    final before = _active(c).lessons.length;
    expect(await c.addEdition(_nov9), isFalse);
    expect(_active(c).lessons.length, before, reason: 'không đổi gì');
  });

  test('đợt thứ ba chép từ đợt đang có hiệu lực vào ngày của nó', () async {
    final c = await _controller();
    await c.addEdition(_nov9, copyCurrent: false);
    final mon = _active(c).lessons.first;
    await c.addLesson(
      Lesson.create(
        subjectId: mon.subjectId,
        weekday: 1,
        dayPart: DayPart.morning,
        periodIndex: 1,
        effectiveFrom: _nov9,
      ),
    );
    await c.addEdition(_jan18);
    // Đợt 18/1 chép từ đợt 9/11 (1 tiết), không phải từ đợt đầu.
    expect(_count(c, _jan18), 1);
  });

  test('đổi ngày bắt đầu: tiết đi theo đợt, trùng ngày thì từ chối', () async {
    final c = await _controller();
    await c.addEdition(_nov9);
    await c.addEdition(_jan18);
    final n = _count(c, _nov9);

    expect(await c.moveEdition(_nov9, _jan18), isFalse, reason: 'trùng đợt khác');
    expect(_count(c, _nov9), n);

    const moved = DateKey(2026, 11, 16);
    expect(await c.moveEdition(_nov9, moved), isTrue);
    expect(_count(c, _nov9), 0);
    expect(_count(c, moved), n);
    expect(TimetableEditions.starts(_active(c)), [moved, _jan18]);
  });

  test('không đổi ngày được đợt không tồn tại hay đợt đầu', () async {
    final c = await _controller();
    expect(await c.moveEdition(_nov9, _jan18), isFalse);
    expect(TimetableEditions.starts(_active(c)), isEmpty);
  });

  test('xóa đợt: xóa luôn tiết của đợt, các ngày dùng đợt đứng trước', () async {
    final c = await _controller();
    final first = _count(c, null);
    await c.addEdition(_nov9);
    await c.addEdition(_jan18);
    await c.deleteEdition(_nov9);
    expect(_count(c, _nov9), 0);
    expect(_active(c).editions, [_jan18]);
    expect(TimetableEditions.activeOn(_active(c), const DateKey(2026, 12, 1)), isNull);
    expect(_count(c, null), first, reason: 'đợt đầu nguyên vẹn');
  });

  test('đợt đầu không xóa được: gọi xóa với ngày không có đợt thì không đổi gì', () async {
    final c = await _controller();
    final before = _active(c).lessons.length;
    await c.deleteEdition(_nov9);
    expect(_active(c).lessons.length, before);
  });

  test('hai đợt được phép có tiết cùng chỗ, một đợt thì không', () async {
    final c = await _controller();
    await c.addEdition(_nov9);
    final mon1 = _active(c).lessons.firstWhere(
      (l) => l.weekday == 1 && l.dayPart == DayPart.morning && l.periodIndex == 1,
    );
    // Cùng chỗ nhưng đợt khác: lessonAt trả đúng tiết của từng đợt.
    final inFirst = c.lessonAt(
      weekday: 1,
      part: DayPart.morning,
      period: 1,
      edition: null,
    );
    final inNew = c.lessonAt(
      weekday: 1,
      part: DayPart.morning,
      period: 1,
      edition: _nov9,
    );
    expect(inFirst, isNotNull);
    expect(inNew, isNotNull);
    expect(inFirst!.id, isNot(inNew!.id));
    expect(inFirst.effectiveFrom, isNull);
    expect(inNew.effectiveFrom, _nov9);
    expect(mon1.subjectId, inFirst.subjectId);
  });

  test('chép ngày chỉ đụng tới đúng một đợt', () async {
    final c = await _controller();
    await c.addEdition(_nov9);
    final firstBefore = _count(c, null);
    await c.copyDay(fromWeekday: 1, toWeekday: 5, edition: _nov9);
    expect(_count(c, null), firstBefore, reason: 'đợt đầu không bị đụng');
    final friday = TimetableEditions.lessonsOf(_active(c), _nov9)
        .where((l) => l.weekday == 5)
        .map((l) => '${l.dayPart.index}#${l.periodIndex}#${l.subjectId}')
        .toSet();
    final monday = TimetableEditions.lessonsOf(_active(c), _nov9)
        .where((l) => l.weekday == 1)
        .map((l) => '${l.dayPart.index}#${l.periodIndex}#${l.subjectId}')
        .toSet();
    expect(friday, monday);
  });

  test('sao lưu rồi nạp lại giữ nguyên mọi đợt', () async {
    final a = await _controller();
    await a.addEdition(_nov9);
    await a.addEdition(_jan18, copyCurrent: false);
    final json = a.exportJson();

    final b = await _controller();
    final preview = inspectImport(json);
    expect(preview.ok, isTrue);
    await b.restore(preview.data!);
    expect(TimetableEditions.starts(_active(b)), [_nov9, _jan18]);
    expect(_count(b, _nov9), _count(a, _nov9));
    expect(_count(b, _jan18), 0);
  });
}
