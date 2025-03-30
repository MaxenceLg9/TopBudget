import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'appTitle': 'Budget Manager',
      'balance': 'Balance',
      'expenses': 'Expenses',
      'addExpense': 'Add Expense',
      'settings': 'Settings',
      'logout': 'Logout',
      // Ajouter d'autres traductions
    },
    'fr': {
      'appTitle': 'Gestionnaire de Budget',
      'balance': 'Solde',
      'expenses': 'Dépenses',
      'addExpense': 'Ajouter une dépense',
      'settings': 'Paramètres',
      'logout': 'Déconnexion',
      // Ajouter d'autres traductions
    },
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }
}