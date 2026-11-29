import 'package:flutter/foundation.dart';

import 'ids.dart';

/// Một môn học (BR-03).
///
/// Môn học thuộc về một hồ sơ. Tiết học và bài tập trỏ tới môn qua [id], nên
/// đổi tên môn không làm mất liên kết.
@immutable
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.colorValue,
    this.shortName,
    this.teacher,
    this.room,
    this.note,
  });

  /// Môn mới do người dùng tạo.
  factory Subject.create({
    required String name,
    required int colorValue,
    String? shortName,
    String? teacher,
    String? room,
    String? note,
  }) => Subject(
    id: IdGen.next(),
    name: name,
    colorValue: colorValue,
    shortName: shortName,
    teacher: teacher,
    room: room,
    note: note,
  );

  final String id;
  final String name;

  /// Màu nhận diện môn, dạng ARGB. Màu chỉ là dấu hiệu phụ: giao diện luôn
  /// hiện kèm tên môn, vì BRD 8.7 không cho dùng màu làm tín hiệu duy nhất.
  final int colorValue;

  /// Tên viết tắt hiện trong ô lịch hẹp, ví dụ "Toán" -> "T".
  final String? shortName;

  final String? teacher;
  final String? room;
  final String? note;

  /// Nhãn ngắn để vẽ trong ô lịch tuần.
  String get compactLabel {
    final short = shortName;
    if (short != null && short.isNotEmpty) return short;
    return name;
  }

  Subject copyWith({
    String? name,
    int? colorValue,
    String? shortName,
    String? teacher,
    String? room,
    String? note,
    bool clearShortName = false,
    bool clearTeacher = false,
    bool clearRoom = false,
    bool clearNote = false,
  }) => Subject(
    id: id,
    name: name ?? this.name,
    colorValue: colorValue ?? this.colorValue,
    shortName: clearShortName ? null : (shortName ?? this.shortName),
    teacher: clearTeacher ? null : (teacher ?? this.teacher),
    room: clearRoom ? null : (room ?? this.room),
    note: clearNote ? null : (note ?? this.note),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'color': colorValue,
    if (shortName != null) 'short': shortName,
    if (teacher != null) 'teacher': teacher,
    if (room != null) 'room': room,
    if (note != null) 'note': note,
  };

  /// Đọc từ JSON. Trả về null nếu bản ghi không có tên, vì môn không tên thì
  /// không dùng được (BRD 8.3: bỏ qua bản ghi hỏng, không làm app văng).
  static Subject? fromJson(Map<String, Object?> json) {
    final name = asString(json['name']).trim();
    if (name.isEmpty) return null;
    final id = asString(json['id']);
    return Subject(
      id: id.isEmpty ? IdGen.next() : id,
      name: name,
      colorValue: asInt(json['color'], fallback: 0xFF1C6B5A),
      shortName: asStringOrNull(json['short']),
      teacher: asStringOrNull(json['teacher']),
      room: asStringOrNull(json['room']),
      note: asStringOrNull(json['note']),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Subject &&
      other.id == id &&
      other.name == name &&
      other.colorValue == colorValue &&
      other.shortName == shortName &&
      other.teacher == teacher &&
      other.room == room &&
      other.note == note;

  @override
  int get hashCode =>
      Object.hash(id, name, colorValue, shortName, teacher, room, note);
}
