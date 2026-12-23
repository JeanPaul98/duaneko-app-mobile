import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:duaneko_2/views/authentification/ResetPasswoord/send_mail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements HttpClientAdapter {
  int status = 200;
  final sent = <(String, Object?)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    sent.add((options.path, options.data));
    return ResponseBody.fromString(
      '{}',
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('mot de passe oublié : l’adresse accompagne toujours le code', (
    tester,
  ) async {
    // Le bouton tourne derrière la fenêtre « code envoyé » : attente fixe.
    Future<void> settle() async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    SharedPreferences.setMockInitialValues({});
    final server = _Server();
    ApiClient.dio.httpClientAdapter = server;
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SendMail(),
      ),
    );
    await settle();

    Future<void> press(String label) async {
      final button = find.text(label).last;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await settle();
    }

    Future<void> closeDialog() async {
      Navigator.of(tester.element(find.byType(Dialog))).pop();
      await settle();
    }

    await tester.enterText(find.byType(TextFormField), 'ama');
    await press('Envoyer le code');
    expect(server.sent, isEmpty);

    // Trop de demandes : expliqué, sans passer à la suite.
    server.status = 429;
    await tester.enterText(find.byType(TextFormField), 'ama@example.test');
    await press('Envoyer le code');
    expect(find.textContaining('Trop de demandes'), findsOneWidget);
    await closeDialog();

    server.status = 200;
    await press('Envoyer le code');
    expect(find.textContaining('Si un compte utilise'), findsOneWidget);
    await closeDialog();

    server.status = 422;
    await tester.enterText(find.byType(TextFormField), '000000');
    await press('Valider');
    expect(find.textContaining('incorrect ou expiré'), findsOneWidget);
    await closeDialog();

    server.status = 200;
    await tester.enterText(find.byType(TextFormField), '012345');
    await press('Valider');
    expect(server.sent.last.$1, '/password/code/check');
    expect(server.sent.last.$2, {
      'email': 'ama@example.test',
      'code': '012345',
    });

    await tester.enterText(find.byType(TextFormField).first, 'nouveau1');
    await tester.enterText(find.byType(TextFormField).last, 'nouveau1');
    await press('Changer le mot de passe');
    final reset = server.sent.last.$2 as Map;
    expect(server.sent.last.$1, '/password/reset');
    expect(
      [reset['email'], reset['code'], reset['password']],
      ['ama@example.test', '012345', 'nouveau1'],
    );
    expect(find.text('Mot de passe modifié'), findsOneWidget);
  });
}
