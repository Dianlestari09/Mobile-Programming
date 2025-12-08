class MySQLConfig {
  static const String host = '10.10.43.142';
  static const int port = 3306;
  static const String database = 'ibadah_tracker';
  static const String username = 'root';
  static const String? password = null;
  static const int timeout = 30;
  static const int maxRetries = 3;

  static String get connectionString {
    return 'mysql://$username:$password@$host:$port/$database';
  }

  static bool get isLocalConnection {
    return host == 'localhost' || host == '127.0.0.1';
  }
}
