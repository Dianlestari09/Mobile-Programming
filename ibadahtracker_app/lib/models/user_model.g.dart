// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: (json['id'] as num).toInt(),
  email: json['email'] as String,
  username: json['username'] as String,
  fullName: json['full_name'] as String,
  phoneNumber: json['phone_number'] as String?,
  profilePicture: json['profile_picture'] as String?,
  dateOfBirth: json['date_of_birth'] == null
      ? null
      : DateTime.parse(json['date_of_birth'] as String),
  gender: json['gender'] as String?,
  address: json['address'] as String?,
  city: json['city'] as String?,
  province: json['province'] as String?,
  country: json['country'] as String?,
  isActive: json['is_active'] as bool? ?? true,
  emailVerifiedAt: json['email_verified_at'] == null
      ? null
      : DateTime.parse(json['email_verified_at'] as String),
  lastLoginAt: json['last_login_at'] == null
      ? null
      : DateTime.parse(json['last_login_at'] as String),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'email': instance.email,
  'username': instance.username,
  'full_name': instance.fullName,
  'phone_number': instance.phoneNumber,
  'profile_picture': instance.profilePicture,
  'date_of_birth': instance.dateOfBirth?.toIso8601String(),
  'gender': instance.gender,
  'address': instance.address,
  'city': instance.city,
  'province': instance.province,
  'country': instance.country,
  'is_active': instance.isActive,
  'email_verified_at': instance.emailVerifiedAt?.toIso8601String(),
  'last_login_at': instance.lastLoginAt?.toIso8601String(),
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};
