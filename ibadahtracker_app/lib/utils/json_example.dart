import 'dart:convert';
import '../models/user_model.dart';
import '../models/prayer_model.dart';
import '../models/fasting_model.dart';

/// Example penggunaan JSON Serialization dengan json_annotation
class JsonSerializationExample {
  /// Convert object to JSON string
  static String userToJsonString(UserModel user) {
    final json = user.toJson();
    return jsonEncode(json);
  }

  /// Parse JSON string to object
  static UserModel userFromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return UserModel.fromJson(json);
  }

  /// Convert PrayerRecord to JSON
  static Map<String, dynamic> prayerToJson(PrayerRecord prayer) {
    return prayer.toJson();
  }

  /// Parse PrayerRecord from JSON
  static PrayerRecord prayerFromJson(Map<String, dynamic> json) {
    return PrayerRecord.fromJson(json);
  }

  /// Convert FastingRecord to JSON
  static Map<String, dynamic> fastingToJson(FastingRecord fasting) {
    return fasting.toJson();
  }

  /// Parse FastingRecord from JSON
  static FastingRecord fastingFromJson(Map<String, dynamic> json) {
    return FastingRecord.fromJson(json);
  }

  /// Convert list to JSON array
  static List<Map<String, dynamic>> prayerListToJson(
    List<PrayerRecord> prayers,
  ) {
    return prayers.map((p) => p.toJson()).toList();
  }

  /// Parse JSON array to list
  static List<PrayerRecord> prayerListFromJson(List<dynamic> jsonList) {
    return jsonList
        .map((json) => PrayerRecord.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Example: Save to SharedPreferences or API
  static Future<void> saveUserAsJson(UserModel user) async {
    final jsonString = userToJsonString(user);
    // Save jsonString to SharedPreferences, API, atau File
    print('User JSON: $jsonString');
  }

  /// Example: Load from SharedPreferences or API
  static Future<UserModel> loadUserFromJson(String jsonString) async {
    return userFromJsonString(jsonString);
  }
}
