// lib/providers/transaction_provider.dart
import 'package:budgetapp/db/mysql_connexion.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../db/database_helper.dart';

class LoginProvider with ChangeNotifier {

  String _email = "";
  String _password = "";
  String get email => _email;
  String get password => _password;

  set email(String value) {
    _email = value;
    notifyListeners();
  }

  set password(String value) {
    _password = value;
    notifyListeners();
  }

  Future<bool> login() async {
    var db = await DatabaseConnection.instance;
    final results = await db.query(
      'SELECT * FROM Users WHERE email = ? AND password = ?',
      [email, password],
    );
    notifyListeners();
    if (results.isNotEmpty) {
      // Assuming the first result is the user we want
      final user = results.first;
      print('User found: ${user['email']}');
      // You can store user data in a provider or shared preferences if needed
    } else {
      print('No user found with that email and password');
    }
    return results.isNotEmpty;

  }

}