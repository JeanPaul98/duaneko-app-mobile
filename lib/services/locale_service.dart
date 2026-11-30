import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';

/// Choix de la langue : mémorisé sur l'appareil, sinon langue du téléphone si
/// elle est gérée, sinon français.
class LocaleService {
  LocaleService._();

  static const _key = 'language_code';
  static const fallback = Locale('fr');

  /// Nom de chaque langue, écrit dans sa propre langue.
  static const nativeNames = {'fr': 'Français', 'en': 'English'};

  static bool _isSupported(String code) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == code);

  /// Langue à utiliser au démarrage.
  static Locale initial(SharedPreferences prefs) {
    final saved = prefs.getString(_key);
    if (saved != null && _isSupported(saved)) return Locale(saved);

    final device = ui.PlatformDispatcher.instance.locale.languageCode;
    return _isSupported(device) ? Locale(device) : fallback;
  }

  /// Change la langue immédiatement et la mémorise.
  static Future<void> change(Locale locale) async {
    if (!_isSupported(locale.languageCode)) return;
    Get.updateLocale(locale);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}
