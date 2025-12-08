import 'package:json_annotation/json_annotation.dart';

part 'fasting_model.g.dart';

@JsonSerializable()
class FastingRecord {
  final int? id;
  @JsonKey(name: 'user_id')
  final int userId;
  @JsonKey(name: 'fasting_date')
  final DateTime fastingDate;
  @JsonKey(name: 'fasting_type')
  final String fastingType;
  final String? notes;
  @JsonKey(name: 'reminder_set')
  final bool reminderSet;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  FastingRecord({
    this.id,
    required this.userId,
    required this.fastingDate,
    this.fastingType = 'Sunnah',
    this.notes,
    this.reminderSet = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory FastingRecord.fromJson(Map<String, dynamic> json) =>
      _$FastingRecordFromJson(json);
  Map<String, dynamic> toJson() => _$FastingRecordToJson(this);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'fasting_date': fastingDate.toIso8601String().split('T')[0],
      'fasting_type': fastingType,
      'notes': notes,
      'reminder_set': reminderSet ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory FastingRecord.fromMap(Map<String, dynamic> map) {
    DateTime parseDateTime(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) return DateTime.parse(value);
      throw ArgumentError('Cannot parse DateTime from $value');
    }

    String? toStringOrNull(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      return value.toString();
    }

    return FastingRecord(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      fastingDate: parseDateTime(map['fasting_date']),
      fastingType: toStringOrNull(map['fasting_type']) ?? 'Sunnah',
      notes: toStringOrNull(map['notes']),
      reminderSet: (map['reminder_set'] as int?) == 1,
      createdAt: parseDateTime(map['created_at']),
      updatedAt: parseDateTime(map['updated_at']),
    );
  }

  FastingRecord copyWith({
    int? id,
    int? userId,
    DateTime? fastingDate,
    String? fastingType,
    String? notes,
    bool? reminderSet,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FastingRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      fastingDate: fastingDate ?? this.fastingDate,
      fastingType: fastingType ?? this.fastingType,
      notes: notes ?? this.notes,
      reminderSet: reminderSet ?? this.reminderSet,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'FastingRecord(id: $id, date: $fastingDate, type: $fastingType)';
  }
}
