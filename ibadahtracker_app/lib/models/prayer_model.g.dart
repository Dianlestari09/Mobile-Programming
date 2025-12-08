// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'prayer_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrayerRecord _$PrayerRecordFromJson(Map<String, dynamic> json) => PrayerRecord(
  id: (json['id'] as num?)?.toInt(),
  userId: (json['user_id'] as num).toInt(),
  prayerDate: DateTime.parse(json['prayer_date'] as String),
  prayerName: json['prayer_name'] as String,
  isCompleted: json['is_completed'] as bool? ?? false,
  prayerTime: json['prayer_time'] as String?,
  location: json['location'] as String?,
  notes: json['notes'] as String?,
  createdAt: json['created_at'] == null
      ? null
      : DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$PrayerRecordToJson(PrayerRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'prayer_date': instance.prayerDate.toIso8601String(),
      'prayer_name': instance.prayerName,
      'is_completed': instance.isCompleted,
      'prayer_time': instance.prayerTime,
      'location': instance.location,
      'notes': instance.notes,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
