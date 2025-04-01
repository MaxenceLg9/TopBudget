// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import '../db/mysql_connection.dart';
import '../models/user.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Créer l'utilisateur Firebase
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Hash du mot de passe
        final passwordHash = sha256.convert(utf8.encode(password)).toString();

        // Insérer dans MySQL
        final conn = await MySqlConnection.instance;
        await conn.query(
          'INSERT INTO users (email, password_hash, name) VALUES (?, ?, ?)',
          [email, passwordHash, name],
        );

        // Créer les paramètres par défaut
        final userId = await conn.query(
          'SELECT id FROM users WHERE email = ?',
          [email],
        );

        await conn.query(
          'INSERT INTO user_settings (user_id) VALUES (?)',
          [userId.first[0]],
        );

        return User(
          email: email,
          name: name,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }

  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        final conn = await MySqlConnection.instance;
        final results = await conn.query(
          'SELECT * FROM users WHERE email = ?',
          [email],
        );

        if (results.isNotEmpty) {
          return User.fromMap(results.first.fields);
        }
      }
    } catch (e) {
      rethrow;
    }
    return null;
  }
}