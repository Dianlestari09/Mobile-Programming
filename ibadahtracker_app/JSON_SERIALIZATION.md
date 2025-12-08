# JSON Serialization Implementation

Project ini sudah mengimplementasikan **JSON Serialization** menggunakan package:

- `json_annotation: ^4.9.0`
- `json_serializable: ^6.7.1`
- `build_runner: ^2.4.8`

## Struktur Folder

```
lib/
├── models/
│   ├── user_model.dart          # Model dengan @JsonSerializable
│   ├── user_model.g.dart        # Generated code
│   ├── prayer_model.dart        # Model dengan @JsonSerializable
│   ├── prayer_model.g.dart      # Generated code
│   ├── fasting_model.dart       # Model dengan @JsonSerializable
│   └── fasting_model.g.dart     # Generated code
└── utils/
    └── json_example.dart        # Contoh penggunaan
```

## Cara Menggunakan

### 1. Convert Object ke JSON

```dart
import 'package:ibadahtracker_app/models/user_model.dart';

// Object to JSON Map
final user = UserModel(...);
Map<String, dynamic> json = user.toJson();

// Object to JSON String
String jsonString = jsonEncode(user.toJson());
```

### 2. Parse JSON ke Object

```dart
import 'dart:convert';
import 'package:ibadahtracker_app/models/user_model.dart';

// JSON Map to Object
Map<String, dynamic> json = {'id': 1, 'email': 'test@test.com', ...};
UserModel user = UserModel.fromJson(json);

// JSON String to Object
String jsonString = '{"id": 1, "email": "test@test.com", ...}';
UserModel user = UserModel.fromJson(jsonDecode(jsonString));
```

### 3. List Operations

```dart
// List to JSON
List<PrayerRecord> prayers = [...];
List<Map<String, dynamic>> jsonList = prayers.map((p) => p.toJson()).toList();

// JSON to List
List<PrayerRecord> prayers = (jsonList as List)
    .map((json) => PrayerRecord.fromJson(json))
    .toList();
```

## Generate Code

Setiap kali mengubah model class, jalankan:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Atau untuk watch mode (auto-regenerate):

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Fitur yang Sudah Diimplementasikan

✅ **UserModel** - JSON serialization untuk user data

- Field mapping dengan `@JsonKey(name: 'snake_case')`
- Nullable fields handling
- DateTime serialization

✅ **PrayerRecord** - JSON serialization untuk prayer data

- Snake case to camelCase mapping
- Boolean & DateTime handling
- Masih ada method `toMap()` dan `fromMap()` untuk kompatibilitas dengan MySQL

✅ **FastingRecord** - JSON serialization untuk fasting data

- Field mapping dengan `@JsonKey`
- Default values handling
- Masih ada method `toMap()` dan `fromMap()` untuk kompatibilitas dengan MySQL

## Notes

- Method `toMap()` dan `fromMap()` tetap ada untuk kompatibilitas dengan MySQL direct connection
- Method `toJson()` dan `fromJson()` digunakan untuk API REST, SharedPreferences, atau file storage
- Generated files (`.g.dart`) jangan di-edit manual
- Tambahkan `part 'filename.g.dart';` di setiap model file
