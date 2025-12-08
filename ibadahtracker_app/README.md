**Nama : Dian Lestari Kurniawati**
**NIM : 230605110016**

# 📱 IbadahTracker App

IbadahTracker App adalah aplikasi mobile yang dikembangkan menggunakan **Flutter** untuk membantu pengguna Muslim dalam memantau dan mencatat aktivitas ibadah harian mereka. Aplikasi ini dirancang dengan antarmuka yang bersih dan intuitif agar mudah digunakan.

---

## 📖 Penjelasan Aplikasi

### Tema dan Tujuan

Di tengah kesibukan sehari-hari, seringkali sulit untuk konsisten dalam memantau pelaksanaan ibadah wajib dan sunnah. Tujuan utama dari aplikasi ini adalah untuk menyediakan alat bantu digital yang praktis bagi pengguna untuk:

- ✅ Melacak pelaksanaan sholat lima waktu
- 🌙 Mencatat puasa yang dijalankan
- 📖 Menandai progres bacaan Al-Quran
- 📊 Memberikan rekapitulasi aktivitas ibadah untuk evaluasi diri
- 🧭 Menentukan arah kiblat menggunakan GPS
- 📍 Menampilkan jadwal sholat sesuai lokasi pengguna

### Daftar Halaman dan Fungsinya

Aplikasi ini terdiri dari beberapa halaman utama:

| No | Halaman | File | Deskripsi |
|---|---|---|---|
| 1 | **Login** | `login_page.dart` | Halaman awal untuk masuk ke aplikasi menggunakan email/username dan password |
| 2 | **Register** | `register_page.dart` | Halaman pendaftaran akun baru dengan validasi email dan username |
| 3 | **Dashboard Utama** | `main_menu.dart` | Dasbor utama menampilkan jadwal sholat, ayat harian, dan navigasi fitur utama |
| 4 | **Sholat** | `history_page.dart` | Halaman pelacakan riwayat sholat dengan statistik mingguan/bulanan |
| 5 | **Al-Quran** | `quran_page.dart` | Menampilkan 114 surah Al-Quran dengan fitur pencarian dan detail ayat |
| 6 | **Puasa** | `puasa_page.dart` | Kalender interaktif untuk mencatat hari puasa sunnah dan wajib |
| 7 | **Qiblah** | `qiblah_page.dart` | Kompas digital untuk menentukan arah kiblat berbasis GPS |
| 8 | **Statistik** | `statistics_page.dart` | Rekapitulasi data ibadah dalam bentuk grafik dan statistik |
| 9 | **Profil** | `profile_page.dart` | Menampilkan data pengguna, edit profil, dan logout |

---

## 🔌 Daftar Endpoint API yang Digunakan

### 1️⃣ External REST APIs

#### A. Aladhan Prayer Times API
**Base URL:** `https://api.aladhan.com/v1`

| Endpoint | Method | Parameter | Deskripsi |
|---|---|---|---|
| `/timings` | GET | `latitude`, `longitude`, `method=2` | Mengambil jadwal waktu sholat berdasarkan koordinat GPS user |

**Contoh URL:**
```
https://api.aladhan.com/v1/timings?latitude=-6.2088&longitude=106.8456&method=2
```

**Response Format:**
```json
{
  "data": {
    "timings": {
      "Fajr": "04:30",
      "Dhuhr": "12:00",
      "Asr": "15:30",
      "Maghrib": "18:00",
      "Isha": "19:20"
    }
  }
}
```

**Fallback Data:** Jika API gagal, menggunakan data default (tidak ada internet)

---

#### B. Quran API (Gading)
**Base URL:** `https://api.quran.gading.dev`

| Endpoint | Method | Parameter | Deskripsi |
|---|---|---|---|
| `/surah` | GET | - | Mengambil daftar 114 surah Al-Quran |
| `/surah/{number}` | GET | `number` (1-114) | Mengambil detail surah termasuk teks Arab dan terjemahan |

**Contoh URL:**
```
https://api.quran.gading.dev/surah          # Daftar semua surah
https://api.quran.gading.dev/surah/1        # Detail Surah Al-Fatihah
```

**Response Format:**
```json
{
  "data": {
    "number": 1,
    "name": "Al-Fatihah",
    "verses": [
      {
        "text": "بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ",
        "translation": "Dengan nama Allah Yang Maha Pengasih, Maha Penyayang.",
        "number": 1
      }
    ]
  }
}
```

**Data Dummy:** Surah 1 menggunakan data lokal untuk performa lebih baik

---

### 2️⃣ Database MySQL (Local Connection)

**Konfigurasi:**
```
Host: 10.190.9.215
Port: 3306
Database: ibadah_tracker
Username: root
Timeout: 30 detik
```

#### A. User Management
| Operasi | Query | Deskripsi |
|---|---|---|
| **Register** | `INSERT INTO users` | Membuat akun baru dengan email/username unik |
| **Login** | `SELECT * FROM users` | Validasi email/username dan password |
| **Get Profile** | `SELECT * FROM users WHERE id` | Mengambil data profil pengguna |
| **Update Profile** | `UPDATE users` | Mengubah username dan nama lengkap |

#### B. Prayer Tracking
| Operasi | Query | Deskripsi |
|---|---|---|
| **Save Prayer** | `INSERT/UPDATE prayer_tracking` | Menyimpan atau memperbarui data sholat |
| **Get by Date** | `SELECT * WHERE prayer_date` | Mengambil data sholat pada tanggal tertentu |
| **Get Range** | `SELECT * WHERE prayer_date BETWEEN` | Mengambil data sholat dalam rentang tanggal |
| **Statistics** | `COUNT(*) GROUP BY prayer_name` | Menghitung statistik sholat per jenis |
| **Monthly View** | `SELECT * WHERE YEAR/MONTH` | Menampilkan data sholat sebulan |

#### C. Fasting Tracking
| Operasi | Query | Deskripsi |
|---|---|---|
| **Mark Day** | `INSERT INTO fasting_calendar` | Menandai hari puasa |
| **Unmark Day** | `DELETE FROM fasting_calendar` | Menghapus penanda hari puasa |
| **Check Day** | `SELECT id FROM fasting_calendar` | Mengecek apakah hari sudah ditandai puasa |
| **Get by Date** | `SELECT * WHERE fasting_date` | Mengambil data puasa pada tanggal tertentu |
| **Monthly Stats** | `SELECT * WHERE YEAR/MONTH` | Menampilkan statistik puasa sebulan |

---

### 3️⃣ Local Services (No External API)

#### A. Geolocator Service
- **Fungsi:** Mendapatkan koordinat GPS real-time pengguna
- **Permission:** `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`
- **Output:** Latitude, Longitude, Accuracy

#### B. Qiblah Service
- **Fungsi:** Menghitung arah kiblat dan jarak ke Ka'bah
- **Ka'bah Koordinat:** Lat: 21.4225, Long: 39.8262
- **Algoritma:** Haversine formula
- **Output:** Bearing (0-360°), Distance (km)

---

## 📦 Daftar Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.2.1                      # API calls
  mysql1: ^0.20.0                   # MySQL database
  crypto: ^3.0.2                    # Password hashing (SHA-256)
  geolocator: ^11.1.0               # GPS location
  flutter_compass: ^0.8.0           # Compass sensor
  geocoding: ^2.1.1                 # Reverse geocoding
  image_picker: ^1.1.2              # Camera/Gallery
  intl: ^0.19.0                     # Date formatting
  shared_preferences: ^2.2.2        # Local storage
  json_annotation: ^4.8.1           # JSON serialization
  sqflite: ^2.3.0                   # Local SQLite DB
```

---

## 🛠️ Cara Instalasi dan Menjalankan Aplikasi

### Prerequisites
- **Flutter SDK** version 3.0 atau lebih tinggi
- **Dart SDK** (included dengan Flutter)
- **Android SDK** atau **Xcode** (untuk iOS)
- **MySQL Server** (untuk database lokal)

### Step 1: Setup Flutter Environment
```powershell
# Verifikasi instalasi Flutter
flutter doctor

# Jika ada masalah, ikuti rekomendasi yang diberikan
```

### Step 2: Clone Repository
```powershell
# Clone dari GitHub
git clone [URL_REPOSITORY]

# Masuk ke folder project
cd ibadahtracker_app
```

### Step 3: Install Dependencies
```powershell
# Download dan install semua package
flutter pub get

# Upgrade pubspec.lock jika diperlukan
flutter pub upgrade
```

### Step 4: Setup Database MySQL

#### Windows:
```powershell
# 1. Install MySQL Server dari https://dev.mysql.com/downloads/mysql/
# 2. Jalankan MySQL command line:

# Login ke MySQL
mysql -u root

# Buat database
CREATE DATABASE ibadah_tracker;

# Gunakan database
USE ibadah_tracker;

# Buat tabel users
CREATE TABLE users (
  id INT PRIMARY KEY AUTO_INCREMENT,
  email VARCHAR(100) UNIQUE NOT NULL,
  username VARCHAR(50) UNIQUE NOT NULL,
  full_name VARCHAR(100),
  password_hash VARCHAR(255) NOT NULL,
  is_active BOOLEAN DEFAULT 1,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

# Buat tabel prayer_tracking
CREATE TABLE prayer_tracking (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  prayer_date DATE NOT NULL,
  prayer_name VARCHAR(20),
  is_completed BOOLEAN DEFAULT 0,
  prayer_time TIME,
  location VARCHAR(100),
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  UNIQUE KEY unique_prayer (user_id, prayer_date, prayer_name)
);

# Buat tabel fasting_calendar
CREATE TABLE fasting_calendar (
  id INT PRIMARY KEY AUTO_INCREMENT,
  user_id INT NOT NULL,
  fasting_date DATE NOT NULL,
  fasting_type VARCHAR(50) DEFAULT 'Sunnah',
  notes TEXT,
  reminder_set BOOLEAN DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(id),
  UNIQUE KEY unique_fasting (user_id, fasting_date)
);
```

### Step 5: Configure MySQL Connection
Buka file `lib/config/mysql_config.dart` dan sesuaikan konfigurasi:

```dart
class MySQLConfig {
  static const String host = '10.190.9.215';  // Sesuaikan dengan IP MySQL Anda
  static const int port = 3306;
  static const String database = 'ibadah_tracker';
  static const String username = 'root';
  static const String? password = null;  // Tambahkan password jika ada
}
```

### Step 6: Siapkan Device/Emulator
```powershell
# Untuk Android Emulator
flutter emulators

# Jalankan emulator
flutter emulators --launch [emulator_id]

# Atau untuk perangkat fisik, pastikan sudah terhubung via USB
adb devices
```

### Step 7: Jalankan Aplikasi
```powershell
# Run aplikasi
flutter run

# Atau untuk device tertentu
flutter run -d [device_id]

# Run dengan mode release
flutter run --release
```

### Step 8: Build APK (Android)
```powershell
# Build APK debug
flutter build apk --debug

# Build APK release
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## 🧪 Testing Akun

Setelah aplikasi berjalan, Anda bisa membuat akun baru atau menggunakan:

- **Email/Username:** `test@example.com`
- **Password:** `password123`

---

## ⚠️ Catatan Penting

1. **Database:** Pastikan MySQL server aktif sebelum menjalankan aplikasi
2. **Permission:** App memerlukan permission GPS dan akses kamera
3. **Network:** Beberapa fitur memerlukan koneksi internet (Quran API, Prayer Times)
4. **Location:** Untuk akurasi sholat, pastikan GPS aktif dan akurat
5. **Development:** MySQL service hanya untuk development. Untuk production, gunakan REST API backend

---

## 📝 Struktur Folder

```
ibadahtracker_app/
├── lib/
│   ├── main.dart                 # Entry point
│   ├── main_menu.dart           # Dashboard utama
│   ├── models/                  # Data models
│   ├── pages/                   # UI pages
│   ├── repositories/            # Data access layer
│   ├── services/                # Business logic
│   ├── config/                  # Configuration files
│   └── utils/                   # Utility functions
├── android/                     # Android native code
├── test/                        # Unit & widget tests
├── pubspec.yaml                 # Dependencies
└── README.md                    # Documentation
```

---

## 📧 Kontak & Support

Jika ada pertanyaan atau kendala, silakan hubungi:
- **Email:** 230605110016@student.uin-malang.ac.id
- **NIM:** 230605110016

---

## 📄 Lisensi

Project ini dikembangkan sebagai tugas akhir semester 5 dengan mata kuliah pemrograman mobile.