import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ihuou/data/subject_catalog.dart';
import 'package:ihuou/l10n/app_localizations.dart';
import 'package:ihuou/l10n/labels.dart';
import 'package:ihuou/models/enums.dart';
import 'package:ihuou/style/themes.dart';

/// Đọc một file .arb, bỏ các khóa mô tả (bắt đầu bằng '@').
Map<String, Object?> _readArb(String path) {
  final raw = File(path).readAsStringSync();
  final map = jsonDecode(raw) as Map<String, Object?>;
  return {
    for (final e in map.entries)
      if (!e.key.startsWith('@')) e.key: e.value,
  };
}

/// Đọc phần khai báo chỗ điền: `@khóa` -> danh sách tên placeholder.
Map<String, List<String>> _readArbMeta(String path) {
  final raw = File(path).readAsStringSync();
  final map = jsonDecode(raw) as Map<String, Object?>;
  final out = <String, List<String>>{};
  for (final e in map.entries) {
    if (!e.key.startsWith('@') || e.key.startsWith('@@')) continue;
    final meta = e.value;
    if (meta is! Map) continue;
    final ph = meta['placeholders'];
    if (ph is! Map) continue;
    out[e.key.substring(1)] = ph.keys.cast<String>().toList();
  }
  return out;
}

void main() {
  final vi = _readArb('lib/l10n/app_vi.arb');
  final en = _readArb('lib/l10n/app_en.arb');

  group('hai file dịch phải khớp nhau', () {
    test('không thiếu khóa ở bản tiếng Anh', () {
      final missing = vi.keys.where((k) => !en.containsKey(k)).toList()..sort();
      expect(
        missing,
        isEmpty,
        reason: 'app_en.arb thiếu các khóa: ${missing.join(', ')}',
      );
    });

    test('không thiếu khóa ở bản tiếng Việt', () {
      final missing = en.keys.where((k) => !vi.containsKey(k)).toList()..sort();
      expect(
        missing,
        isEmpty,
        reason: 'app_vi.arb thiếu các khóa: ${missing.join(', ')}',
      );
    });

    test('không có câu nào bị để rỗng', () {
      for (final entry in {...vi, ...en}.entries) {
        expect(
          (entry.value as String?)?.trim().isNotEmpty,
          isTrue,
          reason: 'khóa ${entry.key} bị để rỗng',
        );
      }
    });

    test('mọi chỗ điền đã khai báo đều được dùng ở cả hai bản dịch', () {
      // So theo phần khai báo `@khóa.placeholders` thay vì dò dấu ngoặc trong
      // câu: câu số nhiều có sẵn các nhánh như `=0{Hôm nay}`, dò thô sẽ nhận
      // nhầm "Hôm nay" là chỗ điền.
      final declared = _readArbMeta('lib/l10n/app_vi.arb');
      for (final entry in declared.entries) {
        for (final name in entry.value) {
          for (final lang in {'vi': vi, 'en': en}.entries) {
            final text = lang.value[entry.key] as String?;
            expect(text, isNotNull, reason: 'thiếu khóa ${entry.key}');
            expect(
              text!.contains('{$name}') || text.contains('{$name,'),
              isTrue,
              reason:
                  'bản ${lang.key} của khóa ${entry.key} thiếu chỗ điền {$name}',
            );
          }
        }
      }
    });

    test('bản tiếng Việt không còn sót câu tiếng Anh của bản mẫu', () {
      // Dịch sót thì hai bản giống nhau từng chữ. Một số khóa giống nhau là
      // bình thường (tên app, tên ngôn ngữ, dữ liệu mẫu), nên bỏ qua.
      const sameOnPurpose = {
        'appName',
        'settingsLanguageVi',
        'settingsLanguageEn',
        'sampleStudentName',
        'sampleClassName',
        'sampleSchoolName',
        'subjectEnglish',
        'subjectMath',
        // "File" dùng nguyên trong tiếng Việt, không dịch thành "Tệp".
        'shareByFile',
        // Chỉ gồm chỗ điền, không có chữ nào để dịch.
        'notifHomeworkBody',
        // Nhãn VoiceOver "{tên mục}, {trạng thái}": chỉ có chỗ điền và dấu phẩy.
        'a11yItemState',
        // Tên riêng của theme Pixel Pop, giữ nguyên ở mọi ngôn ngữ như tên app.
        'themePixel',
      };
      final identical = <String>[];
      for (final key in vi.keys) {
        if (sameOnPurpose.contains(key)) continue;
        if (vi[key] == en[key]) identical.add(key);
      }
      expect(
        identical,
        isEmpty,
        reason:
            'các khóa sau chưa dịch sang tiếng Việt: ${identical.join(', ')}',
      );
    });
  });

  group('tiếng Việt viết đúng lối người Việt', () {
    test('không dùng gạch dài, dấu hay gặp ở văn AI dịch máy', () {
      const dashAllowed = {
        // BRD mục 2.3 chốt nguyên văn tagline này, kể cả dấu gạch.
        'appTagline',
      };
      final offenders = <String>[];
      for (final entry in vi.entries) {
        if (dashAllowed.contains(entry.key)) continue;
        final text = entry.value as String;
        if (text.contains('—') || text.contains('–')) {
          // Dấu – chỉ được dùng cho khoảng thời gian, ví dụ "07:00 – 07:45".
          if (!RegExp(r'\{(start|end|from|to)\}').hasMatch(text)) {
            offenders.add(entry.key);
          }
        }
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'các khóa sau dùng gạch dài không cần thiết: '
            '${offenders.join(', ')}',
      );
    });

    test('không có chữ bị lỗi phông hoặc lỗi mã hóa', () {
      final offenders = <String>[];
      for (final entry in {...vi, ...en}.entries) {
        final text = entry.value as String;
        // Ký tự thay thế xuất hiện khi mã hóa sai.
        if (text.contains('\uFFFD') || text.contains('?')) {
          if (text.contains('\uFFFD')) offenders.add(entry.key);
        }
      }
      expect(
        offenders,
        isEmpty,
        reason: 'lỗi mã hóa ở: ${offenders.join(', ')}',
      );
    });

    test('câu tiếng Việt có dấu đầy đủ', () {
      // Vài khóa chắc chắn phải có dấu; nếu không thì ai đó đã gõ không dấu.
      expect(vi['tabTimetable'], 'Thời khóa biểu');
      expect(vi['homeworkTitle'], 'Bài tập');
      expect(vi['examsTitle'], 'Kiểm tra');
      expect(vi['settingsTitle'], 'Cài đặt');
    });

    test('dùng từ nhà trường quen thuộc, không dịch máy', () {
      // "tiết học" chứ không phải "bài học"; "thời khóa biểu" chứ không phải
      // "lịch trình"; "học bù" chứ không phải "lớp bù".
      expect(vi['lessonPeriod'], 'Tiết');
      expect(vi['exceptionKindMakeup'], 'Học bù');
      expect(vi['partMorning'], 'Buổi sáng');
      expect(vi['partAfternoon'], 'Buổi chiều');
      expect(vi['yearTermNameHint'], contains('Học kỳ'));
    });
  });

  group('mọi khóa dùng trong code đều có bản dịch', () {
    testWidgets('tên môn gợi ý dịch đủ cho cả hai ngôn ngữ', (tester) async {
      for (final locale in const [Locale('vi'), Locale('en')]) {
        late AppLocalizations l10n;
        await tester.pumpWidget(
          Localizations(
            locale: locale,
            delegates: AppLocalizations.localizationsDelegates.toList(),
            child: Builder(
              builder: (context) {
                l10n = AppLocalizations.of(context);
                return const SizedBox();
              },
            ),
          ),
        );
        for (final key in SubjectCatalog.allKeys) {
          final name = l10n.suggestedSubject(key);
          expect(
            name,
            isNot(key),
            reason: 'môn "$key" chưa có tên dịch ở ${locale.languageCode}',
          );
          expect(name.trim(), isNotEmpty);
        }
      }
    });

    testWidgets('mọi theme trong danh mục đều có tên dịch', (tester) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('vi'),
          delegates: AppLocalizations.localizationsDelegates.toList(),
          child: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      final names = <String>{};
      for (final spec in ThemeCatalog.all) {
        final name = l10n.themeName(spec.id);
        expect(name.trim(), isNotEmpty);
        names.add(name);
      }
      // Mỗi theme một tên khác nhau, nếu không người dùng không phân biệt được.
      expect(
        names.length,
        ThemeCatalog.all.length,
        reason: 'có theme bị trùng tên hiển thị',
      );
    });

    testWidgets('mọi giá trị enum đều ra chữ, không ra tên biến', (
      tester,
    ) async {
      late AppLocalizations l10n;
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('vi'),
          delegates: AppLocalizations.localizationsDelegates.toList(),
          child: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      for (final v in EducationLevel.values) {
        expect(l10n.level(v).trim(), isNotEmpty);
        expect(l10n.level(v), isNot(v.name));
      }
      for (final v in DayPart.values) {
        expect(l10n.dayPart(v), isNot(v.name));
      }
      for (final v in ExamKind.values) {
        expect(l10n.examKind(v), isNot(v.name));
      }
      for (final v in ScheduleExceptionKind.values) {
        expect(l10n.exceptionKind(v), isNot(v.name));
      }
      for (final v in WeekCycleMode.values) {
        expect(l10n.weekCycleMode(v), isNot(v.name));
      }
      for (final v in WeekPattern.values) {
        expect(l10n.weekPattern(v), isNot(v.name));
      }
      for (final v in RecurrenceMode.values) {
        expect(l10n.recurrence(v), isNot(v.name));
      }
      for (final v in ImportMode.values) {
        expect(l10n.importMode(v), isNot(v.name));
      }
      for (final v in ThemeGroup.values) {
        expect(l10n.themeGroup(v), isNot(v.name));
      }
      for (var d = 1; d <= 7; d++) {
        expect(l10n.weekday(d).trim(), isNotEmpty);
        expect(l10n.weekdayShort(d).trim(), isNotEmpty);
      }
    });

    testWidgets('số nhiều hiển thị đúng ở cả hai ngôn ngữ', (tester) async {
      for (final locale in const [Locale('vi'), Locale('en')]) {
        late AppLocalizations l10n;
        await tester.pumpWidget(
          Localizations(
            locale: locale,
            delegates: AppLocalizations.localizationsDelegates.toList(),
            child: Builder(
              builder: (context) {
                l10n = AppLocalizations.of(context);
                return const SizedBox();
              },
            ),
          ),
        );
        for (final n in [0, 1, 2, 5, 21]) {
          expect(l10n.todayLessonsCount(n).trim(), isNotEmpty);
          expect(l10n.profileCount(n).trim(), isNotEmpty);
          expect(l10n.homeworkDueInDays(n).trim(), isNotEmpty);
          expect(l10n.examsInDays(n).trim(), isNotEmpty);
          expect(l10n.remindersDaysBefore(n).trim(), isNotEmpty);
          // Không được lộ dấu ngoặc của mẫu câu ra giao diện.
          expect(l10n.todayLessonsCount(n), isNot(contains('{')));
          expect(l10n.homeworkDueInDays(n), isNot(contains('{')));
        }
      }
    });
  });

  group('app hỗ trợ đúng hai ngôn ngữ', () {
    test('chỉ khai báo tiếng Việt và tiếng Anh', () {
      final codes = AppLocalizations.supportedLocales
          .map((l) => l.languageCode)
          .toSet();
      expect(codes, {'vi', 'en'});
    });
  });
}
