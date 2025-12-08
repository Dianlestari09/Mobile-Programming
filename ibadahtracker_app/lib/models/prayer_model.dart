import 'package:json_annotation/json_annotation.dart';

part 'prayer_model.g.dart';

@JsonSerializable()
class PrayerRecord {
  final int? id;
  @JsonKey(name: 'user_id')
  final int userId;
  @JsonKey(name: 'prayer_date')
  final DateTime prayerDate;
  @JsonKey(name: 'prayer_name')
  final String prayerName;
  @JsonKey(name: 'is_completed')
  final bool isCompleted;
  @JsonKey(name: 'prayer_time')
  final String? prayerTime;
  final String? location;
  final String? notes;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  PrayerRecord({
    this.id,
    required this.userId,
    required this.prayerDate,
    required this.prayerName,
    this.isCompleted = false,
    this.prayerTime,
    this.location,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory PrayerRecord.fromJson(Map<String, dynamic> json) =>
      _$PrayerRecordFromJson(json);
  Map<String, dynamic> toJson() => _$PrayerRecordToJson(this);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'prayer_date': prayerDate.toIso8601String().split('T')[0],
      'prayer_name': prayerName,
      'is_completed': isCompleted ? 1 : 0,
      'prayer_time': prayerTime,
      'location': location,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PrayerRecord.fromMap(Map<String, dynamic> map) {
    DateTime parseDateTime(dynamic value) {
      if (value is DateTime) return value;
      if (value is String) return DateTime.parse(value);
      throw ArgumentError('Cannot parse DateTime from $value');
    }

    String? toStringOrNull(dynamic value) {
      if (value == null) return null;
      if (value is String) return value;
      if (value is Duration) return value.toString();
      return value.toString();
    }

    return PrayerRecord(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      prayerDate: parseDateTime(map['prayer_date']),
      prayerName: map['prayer_name'] as String,
      isCompleted: (map['is_completed'] as int) == 1,
      prayerTime: toStringOrNull(map['prayer_time']),
      location: toStringOrNull(map['location']),
      notes: toStringOrNull(map['notes']),
      createdAt: parseDateTime(map['created_at']),
      updatedAt: parseDateTime(map['updated_at']),
    );
  }

  PrayerRecord copyWith({
    int? id,
    int? userId,
    DateTime? prayerDate,
    String? prayerName,
    bool? isCompleted,
    String? prayerTime,
    String? location,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PrayerRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      prayerDate: prayerDate ?? this.prayerDate,
      prayerName: prayerName ?? this.prayerName,
      isCompleted: isCompleted ?? this.isCompleted,
      prayerTime: prayerTime ?? this.prayerTime,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'PrayerRecord(id: $id, prayerName: $prayerName, date: $prayerDate, completed: $isCompleted)';
  }
}
