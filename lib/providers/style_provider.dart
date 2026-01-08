import 'package:flutter/material.dart';

class StyleProvider with ChangeNotifier {

  ThemeData _themeData;

  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  void setLocale(Locale locale) {
    _locale = locale;
    notifyListeners();
  }

  StyleProvider(this._themeData) {
    // Initialize with default colors
  }

  ThemeData get themeData => _themeData;

  void setTheme(ThemeData theme) {
    _themeData = theme;
    notifyListeners();
  }

  void changeLocale() {
    if(locale == Locale('en')) {
      setLocale(Locale('fr'));
      notifyListeners();
    } else {
      setLocale(Locale('en'));
      notifyListeners();
    }
  }



}