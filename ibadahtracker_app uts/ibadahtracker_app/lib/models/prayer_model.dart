class PrayerRecord {
  final int? id;
  final int userId;
  final DateTime prayerDate;
  final String prayerName;
  final bool isCompleted;
  final String? prayerTime;
  final String? location;
  final String? notes;
  final DateTime createdAt;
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
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'prayer_date': prayerDate.toIso8601String().split('T')[0],
      'prayer_name': prayerName,
      'is_completed': isCompleted,
      'prayer_time': prayerTime,
      'location': location,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory PrayerRecord.fromJson(Map<String, dynamic> json) {
    return PrayerRecord(
      id: json['id'] as int?,
      userId: json['user_id'] as int,
      prayerDate: DateTime.parse(json['prayer_date'] as String),
      prayerName: json['prayer_name'] as String,
      isCompleted: json['is_completed'] as bool,
      prayerTime: json['prayer_time'] as String?,
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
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
