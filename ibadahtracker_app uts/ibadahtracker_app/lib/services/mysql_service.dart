import 'package:mysql1/mysql1.dart';
import '../config/mysql_config.dart';

/// Service untuk koneksi langsung ke MySQL Database
/// ⚠️ WARNING: Hanya untuk development/testing!
/// Untuk production, gunakan REST API
class MySQLService {
  static MySQLService? _instance;
  MySqlConnection? _connection;
  bool _isConnected = false;

  MySQLService._();

  static MySQLService get instance {
    _instance ??= MySQLService._();
    return _instance!;
  }

  /// Check apakah sudah terkoneksi
  bool get isConnected => _isConnected;

  /// Buka koneksi ke database
  Future<MySqlConnection?> connect() async {
    if (_isConnected && _connection != null) {
      return _connection;
    }

    try {
      print('🔄 Connecting to MySQL...');

      final settings = ConnectionSettings(
        host: MySQLConfig.host,
        port: MySQLConfig.port,
        user: MySQLConfig.username,
        password: MySQLConfig.password,
        db: MySQLConfig.database,
        timeout: Duration(seconds: MySQLConfig.timeout),
      );

      _connection = await MySqlConnection.connect(settings);
      _isConnected = true;

      print('✅ Connected to MySQL successfully!');
      return _connection;
    } catch (e) {
      print('❌ MySQL Connection Error: $e');
      _isConnected = false;
      return null;
    }
  }

  /// Tutup koneksi
  Future<void> disconnect() async {
    if (_connection != null) {
      await _connection!.close();
      _connection = null;
      _isConnected = false;
      print('🔌 MySQL connection closed');
    }
  }

  /// Execute query (SELECT)
  Future<List<Map<String, dynamic>>> query(String sql,
      [List<dynamic>? params]) async {
    try {
      final conn = await connect();
      if (conn == null) {
        throw Exception('Failed to connect to database');
      }

      Results results;
      if (params != null && params.isNotEmpty) {
        results = await conn.query(sql, params);
      } else {
        results = await conn.query(sql);
      }

      List<Map<String, dynamic>> rows = [];
      for (var row in results) {
        rows.add(row.fields);
      }

      return rows;
    } catch (e) {
      print('❌ Query Error: $e');
      rethrow;
    }
  }

  /// Execute query (INSERT, UPDATE, DELETE)
  Future<int> execute(String sql, [List<dynamic>? params]) async {
    try {
      final conn = await connect();
      if (conn == null) {
        throw Exception('Failed to connect to database');
      }

      Results results;
      if (params != null && params.isNotEmpty) {
        results = await conn.query(sql, params);
      } else {
        results = await conn.query(sql);
      }

      return results.affectedRows ?? 0;
    } catch (e) {
      print('❌ Execute Error: $e');
      rethrow;
    }
  }

  /// Get last inserted ID
  Future<int?> getLastInsertId() async {
    try {
      final results = await query('SELECT LAST_INSERT_ID() as id');
      if (results.isNotEmpty) {
        return results.first['id'] as int?;
      }
      return null;
    } catch (e) {
      print('❌ Get Last Insert ID Error: $e');
      return null;
    }
  }

  /// Test connection
  Future<bool> testConnection() async {
    try {
      final conn = await connect();
      if (conn == null) return false;

      final results = await query("SELECT 'Connection OK!' as status");
      return results.isNotEmpty;
    } catch (e) {
      print('❌ Test Connection Error: $e');
      return false;
    }
  }

  /// Get database info
  Future<Map<String, dynamic>> getDatabaseInfo() async {
    try {
      final tables = await query('SHOW TABLES');
      final version = await query('SELECT VERSION() as version');

      return {
        'database': MySQLConfig.database,
        'total_tables': tables.length,
        'version': version.isNotEmpty ? version.first['version'] : 'Unknown',
        'connected': _isConnected,
      };
    } catch (e) {
      print('❌ Get Database Info Error: $e');
      return {
        'error': e.toString(),
      };
    }
  }

  /// Transaction - Begin
  Future<void> beginTransaction() async {
    try {
      await execute('START TRANSACTION');
    } catch (e) {
      print('❌ Begin Transaction Error: $e');
      rethrow;
    }
  }

  /// Transaction - Commit
  Future<void> commit() async {
    try {
      await execute('COMMIT');
    } catch (e) {
      print('❌ Commit Error: $e');
      rethrow;
    }
  }

  /// Transaction - Rollback
  Future<void> rollback() async {
    try {
      await execute('ROLLBACK');
    } catch (e) {
      print('❌ Rollback Error: $e');
      rethrow;
    }
  }
}
