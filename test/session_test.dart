import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/main.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  final ResponseBody Function(RequestOptions) reply;
  _FakeAdapter(this.reply);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => reply(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(int status, [String body = '{}']) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: 'ancien'});
    // Le serveur n'accepte que le nouveau jeton.
    ApiClient.dio.httpClientAdapter = _FakeAdapter(
      (o) => _json(o.headers['Authorization'] == 'Bearer nouveau' ? 200 : 401),
    );
  });

  void refreshReplies(ResponseBody Function(RequestOptions) reply) =>
      ApiClient.refreshDio.httpClientAdapter = _FakeAdapter(reply);

  test('ouverture : accueil si connecté, présentation sinon', () {
    expect(initialRouteFor('jeton'), '/home');
    expect(initialRouteFor(null), '/home1');
    expect(initialRouteFor(''), '/home1');
  });

  test('jeton expiré : renouvelé et enregistré', () async {
    refreshReplies((_) => _json(200, '{"access_token":"nouveau"}'));

    final response = await ApiClient.dio.get('/auth/me');

    expect(response.statusCode, 200);
    expect(await ApiClient.getToken(), 'nouveau');
  });

  test('coupure réseau ou erreur serveur : la session est conservée', () async {
    for (final reply in <ResponseBody Function(RequestOptions)>[
      (o) => throw DioException.connectionError(
        requestOptions: o,
        reason: 'hors ligne',
      ),
      (_) => _json(500),
      (_) => _json(429),
    ]) {
      refreshReplies(reply);
      await expectLater(
        ApiClient.dio.get('/auth/me'),
        throwsA(isA<DioException>()),
      );
      expect(await ApiClient.getToken(), 'ancien');
    }
  });

  test('refus du serveur : la session est terminée', () async {
    for (final status in [401, 403]) {
      await ApiClient.saveToken('ancien');
      refreshReplies((_) => _json(status));
      await expectLater(
        ApiClient.dio.get('/auth/me'),
        throwsA(isA<DioException>()),
      );
      expect(await ApiClient.getToken(), isNull);
    }
  });
}
