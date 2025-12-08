// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fasting_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FastingRecord _$FastingRecordFromJson(Map<String, dynamic> json) =>
    FastingRecord(
      id: (json['id'] as num?)?.toInt(),
      userId: (json['user_id'] as num).toInt(),
      fastingDate: DateTime.parse(json['fasting_date'] as String),
      fastingType: json['fasting_type'] as String? ?? 'Sunnah',
      notes: json['notes'] as String?,
      reminderSet: json['reminder_set'] as bool? ?? false,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] == null
          ? null
          : DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$FastingRecordToJson(FastingRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'fasting_date': instance.fastingDate.toIso8601String(),
      'fasting_type': instance.fastingType,
      'notes': instance.notes,
      'reminder_set': instance.reminderSet,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };
