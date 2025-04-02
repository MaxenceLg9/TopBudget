// lib/providers/transaction_provider.dart
import 'package:budgetapp/db/mysql_connexion.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../db/database_helper.dart';

class LoginProvider with ChangeNotifier {

  void login(String email, String password) {
    DatabaseConnection.instance.then((conn) async {
      final results = await conn.query(
        'SELECT * FROM Users WHERE email = ? AND password = ?',
        [email, password],
      );

      if (results.isNotEmpty) {
        print('Login successful');
      } else {
        print('Login failed');
      }
    });
    notifyListeners();
  }

}