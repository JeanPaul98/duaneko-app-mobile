import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:duaneko_2/views/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements HttpClientAdapter {
  Map<String, dynamic> user;
  bool online = true;
  final statuses = <String, int>{};
  final sent = <Object?>[];
  _Server(this.user);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method != 'GET') sent.add(options.data ?? options.path);
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'user': user}),
      statuses[options.path] ?? 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  Future<_Server> open(WidgetTester tester, Map<String, dynamic> user) async {
    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: 'jeton'});
    final server = _Server(user);
    ApiClient.dio.httpClientAdapter = server;
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SettingScreen(),
      ),
    );
    await tester.pumpAndSettle();
    return server;
  }

  bool isOn(WidgetTester tester) =>
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value;

  testWidgets('le suivi par e-mail se coupe, et revient si hors ligne', (
    tester,
  ) async {
    final server = await open(tester, {
      'email': 'ama@example.test',
      'notify_email': true,
      'email_verified_at': '2026-12-23T10:00:00Z',
      'locale': 'fr',
    });
    expect(server.sent, isEmpty);

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(server.sent, [
      {'notify_email': false},
    ]);
    expect(isOn(tester), isFalse);

    server.online = false;
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(isOn(tester), isFalse);
  });

  testWidgets('la langue de l’application est transmise au serveur', (
    tester,
  ) async {
    final server = await open(tester, {
      'email': 'ama@example.test',
      'notify_email': true,
      'email_verified_at': '2026-12-23T10:00:00Z',
      'locale': 'en',
    });
    expect(server.sent, [
      {'locale': 'fr'},
    ]);
  });

  testWidgets('option absente avec un ancien serveur ou sans e-mail', (
    tester,
  ) async {
    await open(tester, {'email': 'ama@example.test'});
    expect(find.byType(SwitchListTile), findsNothing);
  });

  testWidgets('adresse corrigée puis confirmée par code', (tester) async {
    final server = await open(tester, {
      'email': 'faute@example.test',
      'notify_email': true,
      'email_verified_at': null,
      'locale': 'fr',
    });
    // Pas de suivi tant que l'adresse n'est pas confirmée.
    expect(find.byType(SwitchListTile), findsNothing);

    await tester.tap(find.text('Confirmer mon e-mail'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'ama@example.test');
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();
    expect(server.sent, [
      {'email': 'ama@example.test'},
      '/auth/me/email/code',
    ]);
    expect(find.textContaining('ama@example.test'), findsOneWidget);

    // Code incomplet : rien n'est envoyé.
    await tester.enterText(find.byType(TextFormField), '12');
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(server.sent, hasLength(2));

    // Code refusé : on reste sur l'écran.
    server.statuses['/auth/me/email/verify'] = 422;
    await tester.enterText(find.byType(TextFormField), '000000');
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(find.textContaining('incorrect ou expiré'), findsOneWidget);
    Navigator.of(tester.element(find.byType(Dialog))).pop();
    await tester.pumpAndSettle();

    server.statuses.clear();
    server.user = {
      ...server.user,
      'email': 'ama@example.test',
      'email_verified_at': '2026-12-23T10:00:00Z',
    };
    await tester.enterText(find.byType(TextFormField), '012345');
    await tester.tap(find.text('Valider'));
    await tester.pumpAndSettle();
    expect(server.sent.last, {'code': '012345'});
    expect(isOn(tester), isTrue);
  });
}
