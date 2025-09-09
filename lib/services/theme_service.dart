import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode {
  system,
  light,
  dark,
}

class ThemeService extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  
  AppThemeMode _currentTheme = AppThemeMode.system;
  AppThemeMode get currentTheme => _currentTheme;
  
  // Singleton
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;
  ThemeService._internal();
  
  static ThemeService get instance => _instance;
  
  // Initialiser le service
  Future<void> initialize() async {
    await _loadTheme();
  }
  
  // Charger le thème depuis les préférences
  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeIndex = prefs.getInt(_themeKey) ?? 0;
      _currentTheme = AppThemeMode.values[themeIndex];
      notifyListeners();
    } catch (e) {
      print('Erreur lors du chargement du thème: $e');
      _currentTheme = AppThemeMode.system;
    }
  }
  
  // Sauvegarder le thème
  Future<void> _saveTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_themeKey, _currentTheme.index);
    } catch (e) {
      print('Erreur lors de la sauvegarde du thème: $e');
    }
  }
  
  // Changer le thème
  Future<void> setTheme(AppThemeMode theme) async {
    if (_currentTheme != theme) {
      _currentTheme = theme;
      await _saveTheme();
      notifyListeners();
    }
  }
  
  // Obtenir le mode de thème Flutter
  ThemeMode get flutterThemeMode {
    switch (_currentTheme) {
      case AppThemeMode.light:
        return ThemeMode.light;
      case AppThemeMode.dark:
        return ThemeMode.dark;
      case AppThemeMode.system:
        return ThemeMode.system;
    }
  }
  
  // Obtenir le nom du thème pour l'affichage
  String get themeName {
    switch (_currentTheme) {
      case AppThemeMode.system:
        return 'Système';
      case AppThemeMode.light:
        return 'Clair';
      case AppThemeMode.dark:
        return 'Sombre';
    }
  }
  
  // Obtenir la description du thème
  String get themeDescription {
    switch (_currentTheme) {
      case AppThemeMode.system:
        return 'Suit automatiquement le thème du système';
      case AppThemeMode.light:
        return 'Thème clair en permanence';
      case AppThemeMode.dark:
        return 'Thème sombre en permanence';
    }
  }
  
  // Obtenir l'icône du thème
  IconData get themeIcon {
    switch (_currentTheme) {
      case AppThemeMode.system:
        return Icons.brightness_auto;
      case AppThemeMode.light:
        return Icons.brightness_high;
      case AppThemeMode.dark:
        return Icons.brightness_2;
    }
  }
}
