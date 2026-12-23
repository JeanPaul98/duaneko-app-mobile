import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/l10n/l10n.dart';
import 'package:duaneko_2/services/api_client.dart';
import 'package:duaneko_2/services/local_store.dart';
import 'package:duaneko_2/services/mission_service.dart';
import 'package:duaneko_2/services/offline_queue.dart';
import 'package:duaneko_2/views/missions/mission_screen.dart';
import 'package:duaneko_2/views/missions/missions_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Server implements HttpClientAdapter {
  /// null : pas de réseau.
  int? status = 200;
  Map<String, int> statuses = {};
  Object body = {
    'report': {'reference': 'DK-1'},
  };
  final posts = <RequestOptions>[];
  final List<Map<String, dynamic>> missions = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await requestStream?.drain<void>();
    if (options.method == 'POST') posts.add(options);
    final code = statuses[options.path] ?? status;
    if (code == null) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'hors ligne',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(options.method == 'GET' ? {'missions': missions} : body),
      code,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

String _token(String account) =>
    'e30.${base64Url.encode(utf8.encode(jsonEncode({'sub': account})))}.x';

Map<String, dynamic> _mission({String state = 'assigned', int attempt = 1}) => {
  'id': 5,
  'attempt': attempt,
  'state': state,
  'reference': 'DK-2026-00005',
  'label': 'Route dégradée',
  'description': 'Trou devant le marché',
  'latitude': 6.1,
  'longitude': 1.2,
  'priority': 'P1',
  'danger': true,
  'due_at': '2026-12-24T10:00:00+00:00',
  'proof_required': true,
  'checklist': ['Baliser', 'Reboucher'],
  'currency': 'XOF',
  'photos': const [],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory directory;
  late _Server server;
  final queue = OfflineQueue.instance;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('duaneko');
    LocalStore.base = () async => directory;
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: _token('7')});
    server = _Server();
    ApiClient.dio.httpClientAdapter = server;
    ApiClient.refreshDio.httpClientAdapter = _Server()..status = 401;
    queue.restart();
  });

  tearDown(() => directory.deleteSync(recursive: true));

  File photo() => File('${directory.path}/photo.jpg')..writeAsBytesSync([1, 2]);
  QueueItem report({String? owner = '7'}) => QueueItem(
    path: '/auth/reports/7',
    label: 'Route',
    owner: owner,
    fields: {'description': 'Trou', 'category_id': null},
  );
  int stored() => Directory('${directory.path}/offline').listSync().length;

  test('hors ligne, rien ne se perd et rien ne part deux fois', () async {
    server.status = null;
    final item = report();
    final result = await queue.submit(item, [photo()]);
    expect(result.state, QueueState.pending);

    // Redémarrage du téléphone, toujours sans réseau, puis serveur en panne.
    queue.restart();
    await queue.sync();
    server.status = 503;
    await queue.sync();
    expect(queue.items.single.state, QueueState.pending);
    expect(stored(), 1);

    queue.restart();
    server.status = 200;
    await Future.wait([queue.sync(), queue.sync()]);
    expect(queue.items, isEmpty);
    expect(stored(), 0);
    expect(server.posts.length, 4);
    expect(server.posts.map((p) => p.headers['Idempotency-Key']).toSet(), {
      item.id,
    });
    final form = server.posts.last.data as FormData;
    expect(form.fields.map((f) => f.key), ['description']);
    expect(form.files.single.key, 'image');

    queue.restart();
    await queue.sync();
    expect(server.posts.length, 4);
  });

  test('un refus du serveur reste visible, avec son motif', () async {
    server
      ..status = 422
      ..body = {
        'message': 'x',
        'errors': {
          'image': ['Photo illisible'],
        },
      };
    final result = await queue.submit(report(), []);
    expect(
      (result.state, result.error),
      (QueueState.failed, 'Photo illisible'),
    );
    queue.restart();
    await queue.sync();
    expect(queue.items.single.error, 'Photo illisible');
    expect(server.posts.length, 1);

    server.status = 201;
    await queue.retry(queue.items.single.id);
    expect(queue.items, isEmpty);
  });

  test("session expirée ou autre compte : l'envoi attend", () async {
    server.statuses['/auth/reports/7'] = 401;
    await queue.submit(report(), []);
    expect(queue.items.single.state, QueueState.pending);
    expect(queue.needsLogin(queue.items.single), isTrue);

    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: _token('8')});
    server.statuses.clear();
    final before = server.posts.length;
    await queue.sync();
    expect(server.posts.length, before);
    // L'anonyme, lui, part sans attendre et sans jeton.
    final anonymous = await queue.submit(report(owner: null), []);
    expect(anonymous.state, isNull);
    expect(server.posts.last.headers.containsKey('Authorization'), isFalse);

    SharedPreferences.setMockInitialValues({ApiClient.tokenKey: _token('7')});
    await queue.sync();
    expect(queue.items, isEmpty);
  });

  test('photo disparue : erreur claire, pas de blocage', () async {
    server.status = null;
    await queue.submit(report(), [photo()]);
    Directory('${directory.path}/offline').listSync().single.deleteSync();
    server.status = 200;
    await queue.sync();
    expect(queue.items.single.error, OfflineQueue.fileMissing);
  });

  test('missions : ordre respecté et conflit explicite', () async {
    server.missions.add(_mission());
    final service = MissionService.instance;
    await service.load();
    expect(service.isAgent, isTrue);
    server.status = null;
    final mission = service.missions.single;
    await service.act(mission, 'accept');
    await service.act(mission, 'start', photos: [photo()]);
    await service.act(mission, 'complete', fields: {'note': 'Fait'});
    expect(MissionService.stateOf(mission), 'done');

    // Sans réseau, la liste reste lisible après redémarrage.
    queue.restart();
    await service.load();
    await queue.load();
    expect((service.offline, service.missions.length), (true, 1));
    expect(MissionService.stateOf(service.missions.single), 'done');

    // La mission a été réassignée : « démarrer » est refusé, « terminer »
    // ne part pas.
    server
      ..status = 200
      ..body = {'message': 'Mission changée'}
      ..statuses['/agent/missions/5/start'] = 409;
    server.posts.clear();
    await queue.sync();
    expect(server.posts.map((p) => p.path), [
      '/agent/missions/5/accept',
      '/agent/missions/5/start',
    ]);
    expect(queue.items.map((i) => i.state), [
      QueueState.conflict,
      QueueState.pending,
    ]);
    expect(MissionService.stateOf(service.missions.single), 'assigned');

    server.statuses['/agent/missions'] = 403;
    await service.refresh();
    expect((service.isAgent, service.missions.length), (false, 0));
  });

  test('le brouillon survit au redémarrage, photo comprise', () async {
    final source = photo();
    await DraftStore('report').save({'description': 'Trou'}, [source]);
    source.deleteSync();
    final draft = await DraftStore('report').load();
    expect(draft!.fields['description'], 'Trou');
    expect(draft.files.single.readAsBytesSync(), [1, 2]);

    final store = DraftStore('report');
    await store.save({'description': 'Trou 2'}, draft.files);
    expect(stored(), 1);
    await store.clear();
    expect((await store.load(), stored()), (null, 0));
  });

  testWidgets('parcours agent à 360 px', (tester) async {
    tester.view.physicalSize = const Size(360, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
    }

    server.missions.add(_mission());
    await tester.runAsync(MissionService.instance.load);
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MissionsScreen(),
      ),
    );
    await settle();
    expect(find.text('À accepter'), findsOneWidget);
    await tester.tap(find.textContaining('DK-2026-00005'));
    await settle();

    server.missions[0] = _mission(state: 'accepted');
    await tester.tap(find.text('Accepter la mission'));
    await settle();
    server.missions[0] = _mission(state: 'in_progress');
    await tester.tap(find.text("Démarrer l'intervention"));
    await settle();

    // Sans photo, la clôture est refusée avant tout envoi.
    final sent = server.posts.length;
    await tester.tap(find.text('Baliser'));
    await tester.tap(find.text("Terminer l'intervention"));
    await settle();
    expect(find.textContaining('au moins une photo'), findsOneWidget);
    expect(server.posts.length, sent);
    expect(find.byType(MissionScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
