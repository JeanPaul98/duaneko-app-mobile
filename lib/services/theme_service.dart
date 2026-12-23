import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Choix du thème (clair, sombre ou automatique), mémorisé sur l'appareil.
class ThemeService {
  ThemeService._();

  static const _key = 'theme_mode';

  /// Mode actuellement choisi par l'utilisateur.
  static ThemeMode current = ThemeMode.system;

  /// Mode à utiliser au démarrage.
  static ThemeMode initial(SharedPreferences prefs) {
    final saved = prefs.getString(_key);
    current = ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
    return current;
  }

  /// Applique le thème immédiatement et le mémorise.
  static Future<void> change(ThemeMode mode) async {
    current = mode;
    Get.changeThemeMode(mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}
