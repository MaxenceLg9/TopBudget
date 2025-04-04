import 'package:flutter/material.dart';

class StyleProvider with ChangeNotifier {

  ThemeData _themeData;

  StyleProvider(this._themeData) {
    // Initialize with default colors
  }

  ThemeData get themeData => _themeData;

  void setTheme(ThemeData theme) {
    _themeData = theme;
    notifyListeners();
  }

}