import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:duaneko_2/services/category_service.dart';
import 'package:duaneko_2/views/report_public.dart';
import 'package:duaneko_2/widgets/status_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAdapter implements HttpClientAdapter {
  final Object? Function(RequestOptions) reply;
  _FakeAdapter(this.reply);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = reply(options);
    if (body == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _payload = {
  'categories': [
    {
      'id': 1,
      'code': 'wild_dumps',
      'type': 'depots sauvages',
      'name': 'Dépôt sauvage',
      'photo_required': true,
      'children': [],
    },
    {
      'id': 3,
      'code': 'traffic_light',
      'type': 'traffic_light',
      'name': 'Feu de circulation',
      'photo_required': false,
      'children': [
        {'id': 8, 'name': 'Éteint'},
        {'id': 9, 'name': 'Bloqué'},
      ],
    },
  ],
};

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('fr'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  void serverReplies(Object? Function(RequestOptions) reply) =>
      ApiClient.dio.httpClientAdapter = _FakeAdapter(reply);

  test('liste du serveur, puis cache quand le réseau manque', () async {
    serverReplies((_) => null);
    expect(await CategoryService.fetch(), isNull);
    expect(await CategoryService.cached(), CategoryService.fallback);

    serverReplies((_) => _payload);
    expect((await CategoryService.fetch())!.last.children.first.name, 'Éteint');

    serverReplies((_) => null);
    expect(await CategoryService.fetch(), isNull);
    expect((await CategoryService.cached()).last.name, 'Feu de circulation');
  });

  // L'indicateur de localisation tourne sans fin : pas de pumpAndSettle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('une catégorie du serveur est proposée avec ses précisions', (
    tester,
  ) async {
    // Écran étroit : aucun débordement accepté à 360 px.
    tester.view.physicalSize = const Size(360, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    serverReplies((_) => _payload);

    await tester.pumpWidget(_app(const ReportPublic()));
    await settle(tester);

    expect(find.text('Ajouter une photo'), findsOneWidget);
    expect(find.text('Éteint'), findsNothing);

    await tester.tap(find.text('Feu de circulation'));
    await settle(tester);

    expect(find.text('Ajouter une photo (facultatif)'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Carrefour nord');
    await tester.tap(find.text('Envoyer le signalement'));
    await settle(tester);
    expect(find.text('Choisissez une option.'), findsOneWidget);
    expect(find.text('Une photo est obligatoire.'), findsNothing);

    await tester.tap(find.text('Éteint'));
    await settle(tester);
    expect(find.text('Choisissez une option.'), findsNothing);

    // Danger immédiat : le rappel des secours apparaît.
    expect(find.textContaining('services d’urgence'), findsNothing);
    await tester.tap(find.text('Danger immédiat'));
    await settle(tester);
    expect(find.textContaining('services d’urgence'), findsOneWidget);
  });

  testWidgets('le suivi affiche les étapes et le motif', (tester) async {
    serverReplies(
      (_) => {
        'history': [
          {'status': 'received', 'at': '2026-12-23T10:00:00+00:00'},
          {'status': 'rejected', 'at': null, 'reason': 'Photo illisible'},
        ],
      },
    );

    await tester.pumpWidget(
      _app(const Scaffold(body: StatusTimeline(reportId: 1))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reçu'), findsOneWidget);
    expect(find.text('Rejeté'), findsOneWidget);
    expect(find.text('Photo illisible'), findsOneWidget);
  });
}
