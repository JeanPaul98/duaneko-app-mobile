import 'package:dio/dio.dart';

import '../constants/countries.dart';
import '../models/country.dart';
import 'api_client.dart';

class CountryService {
  CountryService._();

  static const Country defaultCountry = Country(
    name: 'Togo',
    isoCode: 'TG',
    phoneCode: '+228',
  );

  static List<Country>? _suggested;

  /// Tous les pays, triés par nom (accents ignorés : « Égypte » avec les E).
  static final List<Country> allCountries = [...kAllCountries]
    ..sort((a, b) => _sortKey(a.name).compareTo(_sortKey(b.name)));

  static String _sortKey(String name) => name
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[ïî]'), 'i')
      .replaceAll('ô', 'o');

  /// Pays configurés côté back-office (Paramètres > Pays, GET /countries),
  /// affichés en tête du sélecteur. Liste vide si l'API est injoignable.
  static Future<List<Country>> fetchSuggested() async {
    if (_suggested != null) return _suggested!;

    try {
      final res = await ApiClient.dio.get(
        '/countries',
        options: Options(extra: {'auth': false}),
      );
      return _suggested = (res.data['countries'] as List)
          .map((json) => Country.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException {
      // Pas de mise en cache : on retentera à la prochaine ouverture du formulaire.
      return const [];
    }
  }
}
