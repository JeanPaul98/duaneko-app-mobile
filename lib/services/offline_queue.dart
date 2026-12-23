import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jwt_decode/jwt_decode.dart';

import 'api_client.dart';
import 'local_store.dart';

enum QueueState { pending, failed, conflict }

/// Un envoi préparé sur le téléphone. [id] est aussi la clé anti-doublon du
/// serveur : renvoyer le même élément ne crée jamais deux dossiers.
class QueueItem {
  QueueItem({
    String? id,
    required this.path,
    required this.label,
    required this.fields,
    this.owner,
    this.missionId,
    this.action,
    this.fileField = 'image',
    this.files = const [],
    DateTime? createdAt,
    this.state = QueueState.pending,
    this.error,
  }) : id = id ?? newId(),
       createdAt = createdAt ?? DateTime.now();

  final String id;
  final String path;
  final String label;
  final Map<String, dynamic> fields;

  /// Compte qui a préparé l'envoi ; `null` pour un signalement anonyme.
  final String? owner;
  final int? missionId;
  final String? action;
  final String fileField;
  final List<String> files;
  final DateTime createdAt;
  QueueState state;
  String? error;

  static String newId() {
    final random = Random.secure();
    return List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'path': path,
    'label': label,
    'fields': fields,
    'owner': owner,
    'missionId': missionId,
    'action': action,
    'fileField': fileField,
    'files': files,
    'createdAt': createdAt.toIso8601String(),
    'state': state.name,
    'error': error,
  };

  factory QueueItem.fromJson(Map<String, dynamic> json) => QueueItem(
    id: json['id'] as String,
    path: json['path'] as String,
    label: json['label'] as String,
    fields: Map<String, dynamic>.from(json['fields'] as Map),
    owner: json['owner'] as String?,
    missionId: json['missionId'] as int?,
    action: json['action'] as String?,
    fileField: json['fileField'] as String,
    files: List<String>.from(json['files'] as List),
    createdAt: DateTime.parse(json['createdAt'] as String),
    state: QueueState.values.byName(json['state'] as String),
    error: json['error'] as String?,
  );
}

/// Résultat d'un envoi demandé par l'utilisateur.
/// `state` est null quand le serveur a tout accepté.
typedef SendResult = ({QueueState? state, dynamic data, String? error});

/// File d'attente : chaque envoi est d'abord enregistré sur le téléphone, puis
/// transmis. Il n'en sort que si le serveur l'a accepté ou si l'utilisateur le
/// supprime.
class OfflineQueue extends ChangeNotifier {
  OfflineQueue._();

  static final OfflineQueue instance = OfflineQueue._();
  static const _key = 'offline_queue';

  /// Photo disparue du téléphone : l'écran traduit cette valeur.
  static const fileMissing = 'file_missing';

  List<QueueItem> _items = [];
  Future<void>? _loading;
  Future<void>? _syncing;
  Future<void> _saving = Future.value();
  final _responses = <String, dynamic>{};
  String? _account;

  List<QueueItem> get items => List.unmodifiable(_items);

  /// L'envoi attend-il la connexion d'un autre compte ?
  bool needsLogin(QueueItem item) =>
      item.owner != null && item.owner != _account;

  /// Repart de ce qui est écrit sur le téléphone, comme après un redémarrage.
  @visibleForTesting
  void restart() {
    _items = [];
    _loading = null;
    _account = null;
  }

  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    _account = await currentAccount();
    final raw = await LocalStore.read(_key);
    _items = [
      for (final item in raw as List? ?? const [])
        QueueItem.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
    notifyListeners();
  }

  static Future<String?> currentAccount() async {
    final token = await ApiClient.getToken();
    if (token == null || token.isEmpty) return null;
    try {
      return Jwt.parseJwt(token)['sub']?.toString();
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() {
    notifyListeners();
    final data = [for (final item in _items) item.toJson()];
    final result = _saving.then(
      (_) => LocalStore.write(_key, data.isEmpty ? null : data),
    );
    _saving = result.catchError((Object _) {});
    return result;
  }

  /// Enregistre l'envoi et ses photos, puis essaie de le transmettre.
  Future<SendResult> submit(QueueItem item, List<File> files) async {
    await load();
    final names = <String>[];
    try {
      for (final (i, file) in files.indexed) {
        names.add(await LocalStore.keep(file.path, 'queue_${item.id}_$i'));
      }
      final json = item.toJson()..['files'] = names;
      _items.add(QueueItem.fromJson(json));
      await _save();
    } catch (_) {
      _items.removeWhere((i) => i.id == item.id);
      await LocalStore.deleteFiles(names);
      rethrow;
    }

    // Un envoi déjà en cours a pu s'arrêter avant de voir cet élément.
    await _syncing;
    await sync();

    final left = _items.where((i) => i.id == item.id).firstOrNull;
    return (
      state: left?.state,
      data: _responses.remove(item.id),
      error: left?.error,
    );
  }

  Future<void> remove(String id) async {
    final item = _items.where((i) => i.id == id).firstOrNull;
    if (item == null) return;
    _items.remove(item);
    await _save();
    await LocalStore.deleteFiles(item.files);
  }

  Future<void> retry(String id) async {
    for (final item in _items.where((i) => i.id == id)) {
      item
        ..state = QueueState.pending
        ..error = null;
    }
    await _save();
    await sync();
  }

  Future<void> sync() =>
      _syncing ??= _run().whenComplete(() => _syncing = null);

  Future<void> _run() async {
    await load();
    _account = await currentAccount();
    final tried = <String>{};

    while (true) {
      final item = _items
          .where((i) => !tried.contains(i.id) && _isReady(i))
          .firstOrNull;
      if (item == null) break;
      tried.add(item.id);
      if (!await _send(item)) break;
    }
  }

  bool _isReady(QueueItem item) {
    if (item.state != QueueState.pending || needsLogin(item)) return false;
    // « Terminer » attend que « Démarrer » soit passé.
    return item.missionId == null ||
        !_items
            .takeWhile((i) => i != item)
            .any((i) => i.missionId == item.missionId);
  }

  /// Renvoie false s'il est inutile d'essayer les suivants (pas de réseau).
  Future<bool> _send(QueueItem item) async {
    final form = FormData();
    item.fields.forEach((key, value) {
      if (value is List) {
        form.fields.addAll(value.map((v) => MapEntry('$key[]', '$v')));
      } else if (value != null) {
        form.fields.add(MapEntry(key, '$value'));
      }
    });

    try {
      for (final name in item.files) {
        final file = await LocalStore.file(name);
        if (!await file.exists()) {
          return _reject(item, QueueState.failed, fileMissing);
        }
        form.files.add(
          MapEntry(
            item.fileField,
            await MultipartFile.fromFile(file.path, filename: name),
          ),
        );
      }

      final response = await ApiClient.dio.post(
        item.path,
        data: form,
        options: Options(
          headers: {'Idempotency-Key': item.id},
          extra: {'auth': item.owner != null},
          sendTimeout: const Duration(minutes: 2),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );
      _responses[item.id] = response.data;
      await remove(item.id);
      return true;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      debugPrint('Envoi ${item.path}: ${e.type.name} $status');

      if (status == 401) {
        // Session finie : l'envoi attend une reconnexion.
        _account = await currentAccount();
        notifyListeners();
        return true;
      }
      if (status == null || status >= 500 || status == 429 || status == 408) {
        return false;
      }
      final changed =
          item.missionId != null && (status == 404 || status == 409);
      return _reject(
        item,
        changed ? QueueState.conflict : QueueState.failed,
        _message(e.response?.data) ?? 'HTTP $status',
      );
    }
  }

  Future<bool> _reject(QueueItem item, QueueState state, String error) async {
    item
      ..state = state
      ..error = error;
    await _save();
    return true;
  }

  static String? _message(dynamic data) {
    if (data is! Map) return null;
    if (data['errors'] case final Map errors) {
      return errors.values.expand((v) => v is List ? v : [v]).join('\n');
    }
    final message = '${data['message'] ?? ''}';
    return message.isEmpty ? null : message;
  }
}
