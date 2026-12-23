import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/mission.dart';
import 'api_client.dart';
import 'local_store.dart';
import 'offline_queue.dart';

/// Missions de l'agent connecté, lisibles sans réseau.
class MissionService extends ChangeNotifier {
  MissionService._();

  static final MissionService instance = MissionService._();
  static const _key = 'missions_cache';

  List<Mission> missions = const [];

  /// Le compte connecté est celui d'un agent.
  bool isAgent = false;
  bool offline = false;

  Future<void> load() async {
    final account = await OfflineQueue.currentAccount();
    isAgent = false;
    missions = const [];
    if (account != null) {
      try {
        final data = await LocalStore.read(_key);
        if (data is Map && data['account'] == account) {
          isAgent = true;
          missions = _parse(data['missions'] as List);
        }
      } catch (e) {
        debugPrint('Missions illisibles: $e');
      }
    }
    notifyListeners();
    if (account != null) await refresh();
  }

  Future<void> refresh() async {
    final account = await OfflineQueue.currentAccount();
    if (account == null) return;
    try {
      final response = await ApiClient.dio.get('/agent/missions');
      final raw = response.data['missions'] as List;
      isAgent = true;
      offline = false;
      missions = _parse(raw);
      notifyListeners();
      await LocalStore.write(_key, {'account': account, 'missions': raw});
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status == 403) {
        // Ce compte n'est pas, ou plus, celui d'un agent.
        isAgent = false;
        missions = const [];
        await LocalStore.write(_key, null);
      } else {
        offline = status == null;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Missions non chargées: $e');
    }
  }

  static List<Mission> _parse(List raw) => [
    for (final mission in raw)
      Mission(Map<String, dynamic>.from(mission as Map)),
  ];

  /// Actions de cette mission encore sur le téléphone.
  static List<QueueItem> waiting(Mission mission) => OfflineQueue.instance.items
      .where((i) => i.missionId == mission.id)
      .toList();

  /// État montré à l'agent : celui du serveur, plus ses actions en attente.
  static String stateOf(Mission mission) {
    var state = mission.state;
    for (final item in waiting(mission)) {
      if (item.state != QueueState.pending) break;
      state = switch (item.action) {
        'accept' => 'accepted',
        'start' => 'in_progress',
        'complete' => 'done',
        'decline' => 'declined',
        _ => state,
      };
    }
    return state;
  }

  Future<SendResult> act(
    Mission mission,
    String action, {
    Map<String, dynamic> fields = const {},
    List<File> photos = const [],
  }) async {
    final result = await OfflineQueue.instance.submit(
      QueueItem(
        path: '/agent/missions/${mission.id}/$action',
        label: '${mission.reference} · ${mission.label}',
        owner: await OfflineQueue.currentAccount(),
        missionId: mission.id,
        action: action,
        fileField: 'photos[]',
        fields: {
          ...fields,
          'attempt': mission.attempt,
          'performed_at': DateTime.now().toUtc().toIso8601String(),
        },
      ),
      photos,
    );
    if (result.state != QueueState.pending) await refresh();
    return result;
  }
}
