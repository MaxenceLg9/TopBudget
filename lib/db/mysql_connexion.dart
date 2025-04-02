import 'package:mysql1/mysql1.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';



class DatabaseConnection {
  static MySqlConnection? _instance;

  static Future<MySqlConnection> get instance async {
    _instance ??= await _initConnection();
    return _instance!;
  }

  static Future<MySqlConnection> _initConnection() async {
    await dotenv.load(fileName: ".env");
    final settings = ConnectionSettings(
      host: "mysql-maxencelg.alwaysdata.net",
      port: int.parse(dotenv.env['DB_PORT']!),
      user: dotenv.env['DB_USER']!,
      password: dotenv.env['DB_PASSWORD']!,
      db: dotenv.env['DB_NAME']!,
    );

    return await MySqlConnection.connect(settings);
  }

  static Future<void> close() async {
    await _instance?.close();
  }
}