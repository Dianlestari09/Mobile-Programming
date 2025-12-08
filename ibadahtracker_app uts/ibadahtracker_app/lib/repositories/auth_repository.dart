import '../services/mysql_service.dart';
import '../models/user_model.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

/// Repository untuk autentikasi (Login & Register)
class AuthRepository {
  final MySQLService _db = MySQLService.instance;

  /// Register user baru
  Future<Map<String, dynamic>> register({
    required String email,
    required String username,
    required String fullName,
    required String password,
  }) async {
    try {
      // Cek apakah email sudah terdaftar
      final existingEmail = await _db.query(
        'SELECT id FROM users WHERE email = ?',
        [email],
      );

      if (existingEmail.isNotEmpty) {
        return {
          'success': false,
          'message': 'Email sudah terdaftar!',
        };
      }

      // Cek apakah username sudah digunakan
      final existingUsername = await _db.query(
        'SELECT id FROM users WHERE username = ?',
        [username],
      );

      if (existingUsername.isNotEmpty) {
        return {
          'success': false,
          'message': 'Username sudah digunakan!',
        };
      }

      // Hash password
      final hashedPassword = _hashPassword(password);

      // Insert user baru
      final result = await _db.execute(
        '''INSERT INTO users 
           (email, username, full_name, password_hash, is_active, created_at, updated_at)
           VALUES (?, ?, ?, ?, 1, NOW(), NOW())''',
        [email, username, fullName, hashedPassword],
      );

      if (result > 0) {
        // Ambil user yang baru dibuat
        final newUser = await _db.query(
          'SELECT * FROM users WHERE email = ?',
          [email],
        );

        if (newUser.isNotEmpty) {
          return {
            'success': true,
            'message': 'Registrasi berhasil!',
            'user': UserModel.fromMap(newUser.first),
          };
        }
      }

      return {
        'success': false,
        'message': 'Gagal mendaftar. Silakan coba lagi.',
      };
    } catch (e) {
      print('❌ Register Error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Login user
  Future<Map<String, dynamic>> login({
    required String emailOrUsername,
    required String password,
  }) async {
    try {
      // Cari user berdasarkan email atau username
      final results = await _db.query(
        'SELECT * FROM users WHERE email = ? OR username = ?',
        [emailOrUsername, emailOrUsername],
      );

      if (results.isEmpty) {
        return {
          'success': false,
          'message': 'Email/Username tidak ditemukan!',
        };
      }

      final userData = results.first;
      final hashedPassword = _hashPassword(password);
      final storedHash = userData['password_hash'] as String;

      // Verifikasi password
      if (hashedPassword != storedHash) {
        return {
          'success': false,
          'message': 'Password salah!',
        };
      }

      // Cek apakah user aktif
      if ((userData['is_active'] as int) != 1) {
        return {
          'success': false,
          'message': 'Akun Anda tidak aktif!',
        };
      }

      // Update last_login_at
      await _db.execute(
        'UPDATE users SET last_login_at = NOW() WHERE id = ?',
        [userData['id']],
      );

      return {
        'success': true,
        'message': 'Login berhasil!',
        'user': UserModel.fromMap(userData),
      };
    } catch (e) {
      print('❌ Login Error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  /// Get user by ID
  Future<UserModel?> getUserById(int userId) async {
    try {
      final results = await _db.query(
        'SELECT * FROM users WHERE id = ?',
        [userId],
      );

      if (results.isNotEmpty) {
        return UserModel.fromMap(results.first);
      }
      return null;
    } catch (e) {
      print('❌ Get User Error: $e');
      return null;
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    required int userId,
    String? fullName,
    String? phoneNumber,
    String? address,
    String? city,
  }) async {
    try {
      final updates = <String>[];
      final params = <dynamic>[];

      if (fullName != null) {
        updates.add('full_name = ?');
        params.add(fullName);
      }
      if (phoneNumber != null) {
        updates.add('phone_number = ?');
        params.add(phoneNumber);
      }
      if (address != null) {
        updates.add('address = ?');
        params.add(address);
      }
      if (city != null) {
        updates.add('city = ?');
        params.add(city);
      }

      if (updates.isEmpty) return false;

      updates.add('updated_at = NOW()');
      params.add(userId);

      final result = await _db.execute(
        'UPDATE users SET ${updates.join(', ')} WHERE id = ?',
        params,
      );

      return result > 0;
    } catch (e) {
      print('❌ Update Profile Error: $e');
      return false;
    }
  }

  /// Change password
  Future<Map<String, dynamic>> changePassword({
    required int userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      // Get current password hash
      final results = await _db.query(
        'SELECT password_hash FROM users WHERE id = ?',
        [userId],
      );

      if (results.isEmpty) {
        return {'success': false, 'message': 'User tidak ditemukan!'};
      }

      final storedHash = results.first['password_hash'] as String;
      final oldHashedPassword = _hashPassword(oldPassword);

      if (oldHashedPassword != storedHash) {
        return {'success': false, 'message': 'Password lama salah!'};
      }

      // Update password
      final newHashedPassword = _hashPassword(newPassword);
      final updated = await _db.execute(
        'UPDATE users SET password_hash = ?, updated_at = NOW() WHERE id = ?',
        [newHashedPassword, userId],
      );

      if (updated > 0) {
        return {'success': true, 'message': 'Password berhasil diubah!'};
      }

      return {'success': false, 'message': 'Gagal mengubah password!'};
    } catch (e) {
      print('❌ Change Password Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Hash password menggunakan SHA-256
  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }
}
