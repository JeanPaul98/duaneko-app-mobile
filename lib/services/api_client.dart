import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/endpoints.dart';

/// Client HTTP partagé pour les appels authentifiés à l'API.
///
/// - Ajoute automatiquement `Authorization: Bearer <token>` à chaque requête
///   (sauf si `extra: {'auth': false}` est passé dans les Options).
/// - Sur une réponse 401, tente une seule fois `POST /auth/refresh`, enregistre
///   le nouveau jeton puis rejoue la requête. Si le rafraîchissement échoue,
///   le jeton local est supprimé.
class ApiClient {
  ApiClient._();

  static const String tokenKey = 'access_token';

  static final Dio dio = _build();

  static Future<String?>? _refreshing;

  /// Client séparé pour le rafraîchissement : il ne doit pas repasser par les
  /// intercepteurs de [dio].
  @visibleForTesting
  static final Dio refreshDio = Dio(
    BaseOptions(
      baseUrl: Endpoints.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {'Accept': 'application/json'},
    ),
  );

  static Dio _build() {
    final dio = Dio(
      BaseOptions(
        baseUrl: Endpoints.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 30),
        // Sans cet en-tête, Laravel redirige (302) au lieu de renvoyer du JSON.
        headers: {'Accept': 'application/json'},
      ),
    );

    // InterceptorsWrapper (et non Queued) : la requête rejouée repasse par
    // onError, ce qui bloquerait une file d'attente. Les refresh concurrents
    // sont mutualisés par _refreshToken().
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['auth'] != false &&
              !options.headers.containsKey('Authorization')) {
            final token = await getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final request = error.requestOptions;
          final canRetry =
              error.response?.statusCode == 401 &&
              request.extra['auth'] != false &&
              request.extra['retried'] != true &&
              request.path != '/auth/refresh';

          if (!canRetry) {
            return handler.next(error);
          }

          final newToken = await _refreshToken();
          if (newToken == null) {
            return handler.next(error);
          }

          request.headers['Authorization'] = 'Bearer $newToken';
          request.extra['retried'] = true;
          // Un formulaire déjà envoyé ne peut pas repartir tel quel.
          if (request.data case final FormData form) {
            request.data = form.clone();
          }
          try {
            handler.resolve(await dio.fetch(request));
          } on DioException catch (e) {
            handler.next(e);
          }
        },
      ),
    );

    return dio;
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  /// Un seul rafraîchissement à la fois : avec la blacklist JWT activée côté
  /// serveur, l'ancien jeton est invalidé dès le premier refresh réussi.
  static Future<String?> _refreshToken() {
    return _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);
  }

  static Future<String?> _doRefresh() async {
    final oldToken = await getToken();
    if (oldToken == null || oldToken.isEmpty) return null;

    try {
      final response = await refreshDio.post(
        '/auth/refresh',
        options: Options(headers: {'Authorization': 'Bearer $oldToken'}),
      );

      final newToken = response.data['access_token'] as String?;
      if (newToken == null) {
        await clearToken();
        return null;
      }
      await saveToken(newToken);
      return newToken;
    } on DioException catch (e) {
      // Seul un refus du serveur met fin à la session. Une coupure réseau ou
      // une erreur 5xx ne doit pas déconnecter l'utilisateur.
      final status = e.response?.statusCode;
      if (status == 401 || status == 403) await clearToken();
      return null;
    }
  }

  /// Déconnexion : invalide le jeton côté serveur puis le supprime localement.
  static Future<void> logout() async {
    try {
      await dio.post('/auth/logout');
    } on DioException {
      // Le jeton est supprimé localement même si le serveur est injoignable.
    } finally {
      await clearToken();
    }
  }
}
