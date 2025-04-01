// lib/db/mysql_connection.dart
import 'package:mysql1/mysql1.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class MySqlConnection {
  static MySqlConnection? _instance;
  late MySqlConnection _connection;

  static Future<MySqlConnection> get instance async {
    _instance ??= await _initConnection();
    return _instance!;
  }

  static Future<MySqlConnection> _initConnection() async {
    final settings = ConnectionSettings(
      host: dotenv.env['DB_HOST']!,
      port: int.parse(dotenv.env['DB_PORT']!),
      user: dotenv.env['DB_USER']!,
      password: dotenv.env['DB_PASSWORD']!,
      db: dotenv.env['DB_NAME']!,
    );

    return await MySqlConnection.connect(settings);
  }

  Future<void> close() async {
    await _connection.close();
  }
}