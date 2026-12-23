import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import 'api_client.dart';

/// Catégories gérées dans Paramètres > Catégories : une nouvelle catégorie
/// apparaît dans l'application sans mise à jour.
class CategoryService {
  CategoryService._();

  static const _cacheKey = 'categories_cache';

  /// Utilisées à la toute première ouverture si le serveur est injoignable.
  static const fallback = <ReportCategory>[
    ReportCategory(
      code: 'wild_dumps',
      type: 'depots sauvages',
      name: 'Dépôt sauvage',
      photoRequired: true,
    ),
    ReportCategory(
      code: 'blocked_drains',
      type: 'cannivaux bouches',
      name: 'Caniveau bouché',
      photoRequired: true,
    ),
  ];

  /// Dernière liste connue, disponible sans réseau.
  static Future<List<ReportCategory>> cached() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw != null) return _parse(jsonDecode(raw) as List);
    } catch (e) {
      debugPrint('Cache des catégories illisible: $e');
    }
    return fallback;
  }

  /// Liste à jour, ou `null` si le serveur est injoignable.
  static Future<List<ReportCategory>?> fetch() async {
    try {
      final res = await ApiClient.dio.get(
        '/categories',
        options: Options(extra: {'auth': false}),
      );
      final raw = res.data['categories'] as List;
      final categories = _parse(raw);
      if (categories.isEmpty) return null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(raw));
      return categories;
    } catch (e) {
      debugPrint('Catégories non chargées: $e');
      return null;
    }
  }

  static List<ReportCategory> _parse(List raw) => [
    for (final json in raw)
      ReportCategory.fromJson(json as Map<String, dynamic>),
  ];
}
