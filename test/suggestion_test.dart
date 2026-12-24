import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:duaneko_2/views/suggestions/suggestions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements HttpClientAdapter {
  final calls = <String>[];
  Object? body;
  (int, Map<String, Object?>)? refusal;

  Map<String, Object?> _answer(String key) => switch (key) {
    'GET /communes' => {
      'communes': [
        {'id': 1, 'name': 'Golfe 1'},
        {'id': 2, 'name': 'Une commune au nom vraiment très long à afficher'},
      ],
    },
    'GET /suggestions' => {
      'rules': ['Règle A'],
      'themes': {'roads': 'Voirie', 'green': 'Espaces verts'},
      'consultations': [
        {'id': 4, 'title': 'Budget 2027', 'description': 'Vos priorités ?'},
      ],
      'suggestions': [
        {
          'id': 7,
          'theme': 'roads',
          'title': 'Un passage piéton',
          'body': 'Devant l’école',
          'zone': 'Nord',
          'votes': 2,
          'voted': false,
          'response': 'Étude en cours',
        },
      ],
      'next_page': null,
    },
    'GET /suggestions/mine' => {
      'suggestions': [
        {'id': 9, 'title': 'Des bancs', 'status': 'rejected', 'reason': 'Déjà prévu'},
      ],
    },
    'POST /suggestions/7/vote' => {'votes': 3, 'voted': true},
    'DELETE /suggestions/7/vote' => {'votes': 2, 'voted': false},
    'POST /suggestions' => {'message': 'Merci !', 'id': 10},
    _ => {},
  };

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final key = '${options.method} ${options.path}';
    calls.add(key);
    body = options.data;
    final refused = options.method == 'GET' ? null : refusal;
    return ResponseBody.fromString(
      jsonEncode(refused?.$2 ?? _answer(key)),
      refused?.$1 ?? 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  Future<_Server> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(720, 2400);
    tester.view.devicePixelRatio = 2; // 360 px de large
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: 'jeton'});
    final server = _Server();
    ApiClient.dio.httpClientAdapter = server;
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SuggestionsScreen(),
      ),
    );
    await tester.pumpAndSettle();
    return server;
  }

  testWidgets('lire, soutenir et retirer son soutien à 360 px', (tester) async {
    final server = await open(tester);
    expect(find.text('Étude en cours'), findsOneWidget);
    expect(find.text('Budget 2027'), findsOneWidget);
    expect(find.text('Refusée : Déjà prévu'), findsOneWidget);

    await tester.tap(find.text('Soutenir (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Soutenue (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Soutenir (2)'), findsOneWidget);

    server.refusal = (409, {'message': 'Cette consultation est terminée.'});
    await tester.tap(find.text('Soutenir (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Cette consultation est terminée.'), findsOneWidget);
    expect(find.text('Soutenir (2)'), findsOneWidget);
  });

  testWidgets('proposer : le texte est gardé si le serveur refuse', (
    tester,
  ) async {
    final server = await open(tester);
    await tester.tap(find.text('Proposer une idée'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Écrivez quelques mots de plus.'), findsNWidgets(2));
    expect(server.calls, isNot(contains('POST /suggestions')));

    await tester.enterText(find.byType(TextFormField).first, 'Plus d’arbres');
    await tester.enterText(find.byType(TextFormField).last, 'Le long du marché');
    server.refusal = (429, {'message': 'Cinq suggestions par jour au plus.'});
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Cinq suggestions par jour au plus.'), findsOneWidget);
    expect(find.text('Plus d’arbres'), findsOneWidget);

    server.refusal = null;
    await tester.tap(find.text('Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Merci !'), findsOneWidget);
    expect(find.text('Proposer une idée'), findsOneWidget);
  });
}
