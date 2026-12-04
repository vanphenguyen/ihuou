// F-16: hai hồ sơ hoặc hai môn trùng mã (file sao lưu bị sửa tay) chỉ giữ bản đầu.
// F-17: năm học kết thúc trước ngày bắt đầu bị bỏ, giống học kỳ.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/models/date_key.dart';
import 'package:ihuou/models/period_slot.dart';
import 'package:ihuou/services/store.dart';

Map<String, Object?> _profile(String id, String name, {List<Object?>? subjects}) => {
  'id': id,
  'name': name,
  'grade': 10,
  'subjects': subjects ?? <Object?>[],
};

void main() {
  group('F-16: mã trùng', () {
    test('hai hồ sơ trùng mã: giữ hồ sơ đầu, bỏ hồ sơ sau', () {
      final raw = jsonEncode({
        'profiles': [_profile('a', 'An'), _profile('a', 'Bình'), _profile('b', 'Chi')],
      });
      final out = AppStore.decode(raw);
      expect(out.profiles.map((p) => p.id), ['a', 'b']);
      expect(out.profiles.first.displayName, 'An');
    });

    test('hồ sơ khác mã thì giữ nguyên hết, thứ tự không đổi', () {
      final raw = jsonEncode({
        'profiles': [_profile('c', 'C'), _profile('a', 'A'), _profile('b', 'B')],
      });
      expect(AppStore.decode(raw).profiles.map((p) => p.id), ['c', 'a', 'b']);
    });

    test('hai môn trùng mã: giữ môn đầu, tiết vẫn trỏ về môn được giữ', () {
      final raw = jsonEncode({
        'profiles': [
          {
            ..._profile('a', 'An'),
            'subjects': [
              {'id': 's1', 'name': 'Toán', 'color': 0xFF0088FF},
              {'id': 's1', 'name': 'Văn', 'color': 0xFFFF383C},
              {'id': 's2', 'name': 'Anh', 'color': 0xFF00AA00},
            ],
            'lessons': [
              {'id': 'l1', 'subject': 's1', 'weekday': 1, 'part': 'morning', 'period': 1},
            ],
          },
        ],
      });
      final p = AppStore.decode(raw).profiles.single;
      expect(p.subjects.map((s) => s.name), ['Toán', 'Anh']);
      expect(p.subjectById('s1')?.name, 'Toán');
      expect(p.lessons.single.subjectId, 's1');
    });

    test('inspectImport cũng không đếm hồ sơ trùng mã', () {
      final raw = jsonEncode({
        'profiles': [_profile('a', 'An'), _profile('a', 'An lần hai')],
      });
      final preview = inspectImport(raw);
      expect(preview.ok, isTrue);
      expect(preview.profileCount, 1);
    });
  });

  group('F-17: năm học ngược ngày', () {
    Map<String, Object?> year(String start, String end) => {
      'id': 'y1',
      'name': '2026-2027',
      'start': start,
      'end': end,
    };

    test('kết thúc trước bắt đầu thì bỏ năm học', () {
      expect(SchoolYear.fromJson(year('2026-09-05', '2026-08-01')), isNull);
    });

    test('năm học hợp lệ vẫn đọc được, kể cả chỉ một ngày', () {
      final ok = SchoolYear.fromJson(year('2026-09-05', '2027-05-31'));
      expect(ok, isNotNull);
      expect(ok!.start, const DateKey(2026, 9, 5));
      expect(SchoolYear.fromJson(year('2026-09-05', '2026-09-05')), isNotNull);
    });

    test('hồ sơ có năm học ngược thì bỏ năm đó, không bỏ cả hồ sơ', () {
      final raw = jsonEncode({
        'profiles': [
          {
            ..._profile('a', 'An'),
            'years': [
              year('2026-09-05', '2026-08-01'),
              {...year('2026-09-05', '2027-05-31'), 'id': 'y2'},
            ],
          },
        ],
      });
      final p = AppStore.decode(raw).profiles.single;
      expect(p.years.map((y) => y.id), ['y2']);
    });
  });
}
