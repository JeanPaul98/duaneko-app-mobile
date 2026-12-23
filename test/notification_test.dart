import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:duaneko_2/views/profile/notification_screen.dart';
import 'package:duaneko_2/views/setting_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements HttpClientAdapter {
  final Map<String, Object> answers;
  int status = 200;
  final sent = <Object?>[];
  _Server(this.answers);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.method != 'GET') sent.add(options.data);
    return ResponseBody.fromString(
      jsonEncode(answers[options.path] ?? {}),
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
  Future<_Server> open(
    WidgetTester tester,
    Widget screen,
    Map<String, Object> answers, {
    int status = 200,
  }) async {
    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: 'jeton'});
    final server = _Server(answers)..status = status;
    ApiClient.dio.httpClientAdapter = server;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
    return server;
  }

  Map<String, Object?> item(int id, bool read) => {
    'id': id,
    'reference': 'DNK-$id',
    'status': 'rejected',
    'message': 'Message $id',
    'reason': read ? null : 'Doublon',
    'created_at': '2026-12-23T10:00:00Z',
    'read': read,
  };

  testWidgets('liste les avancées et les marque comme lues', (tester) async {
    final server = await open(tester, const NotificationScreen(), {
      '/auth/notifications': {
        'unread': 1,
        'notifications': [item(9, false), item(4, true)],
      },
    });
    expect(find.text('Message 9'), findsOneWidget);
    expect(find.text('Doublon'), findsOneWidget);
    expect(find.byIcon(Icons.circle), findsOneWidget);
    expect(server.sent, [
      {'id': 9},
    ]);
  });

  testWidgets('état vide et panne sont distingués', (tester) async {
    await open(tester, const NotificationScreen(), {
      '/auth/notifications': {'unread': 0, 'notifications': []},
    });
    expect(find.text('Aucune notification'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    final server = await open(tester, const NotificationScreen(), {
      '/auth/notifications': {'unread': 0, 'notifications': []},
    }, status: 500);
    expect(find.text('Aucune notification'), findsNothing);
    server.status = 200;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Aucune notification'), findsOneWidget);
  });

  testWidgets('réglages limités aux canaux allumés sur le serveur', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final server = await open(tester, const SettingScreen(), {
      '/auth/me': {
        'user': {'notify_push': true, 'notify_sms': false, 'locale': 'fr'},
        'channels': {'email': true, 'push': true, 'sms': false},
      },
      '/auth/notifications': {'unread': 3, 'notifications': []},
    });
    expect(find.text('3'), findsOneWidget);
    expect(find.byType(SwitchListTile), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();
    expect(server.sent, [
      {'notify_push': false},
    ]);
  });
}
