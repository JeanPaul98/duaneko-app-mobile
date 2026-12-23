import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';

/// Données gardées sur le téléphone : textes chiffrés, photos dans le dossier
/// privé de l'application.
class LocalStore {
  LocalStore._();

  static const _storage = FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  /// Remplacé dans les tests.
  @visibleForTesting
  static Future<Directory> Function() base = getApplicationSupportDirectory;

  static Future<Directory> directory() async =>
      Directory('${(await base()).path}/offline').create(recursive: true);

  static Future<dynamic> read(String key) async {
    final raw = await _storage.read(key: key);
    return raw == null ? null : jsonDecode(raw);
  }

  static Future<void> write(String key, Object? value) => value == null
      ? _storage.delete(key: key)
      : _storage.write(key: key, value: jsonEncode(value));

  static String fileName(String path) => path.split(RegExp(r'[\\/]')).last;

  /// Copie [source] sous un nom choisi ; renvoie ce nom. On ne garde pas le
  /// chemin complet : iOS le change à chaque mise à jour.
  static Future<String> keep(String source, String prefix) async {
    final name = fileName(source);
    final dot = name.lastIndexOf('.');
    final target = '$prefix${dot < 0 ? '.jpg' : name.substring(dot)}';
    await File(source).copy('${(await directory()).path}/$target');
    return target;
  }

  static Future<File> file(String name) async =>
      File('${(await directory()).path}/$name');

  static Future<void> deleteFiles(Iterable<String> names) async {
    for (final name in names) {
      try {
        await (await file(name)).delete();
      } on FileSystemException {
        // Déjà supprimé.
      }
    }
  }
}

/// Formulaire en cours de saisie, retrouvé après une fermeture de l'application.
class DraftStore {
  DraftStore(this.name);

  final String name;
  Future<void> _last = Future.value();

  String get _key => 'draft_$name';

  Future<({Map<String, dynamic> fields, List<File> files})?> load() async {
    try {
      final data = await LocalStore.read(_key);
      if (data is! Map) return null;
      final files = <File>[];
      for (final name in data['files'] as List) {
        final file = await LocalStore.file(name as String);
        if (await file.exists()) files.add(file);
      }
      return (
        fields: Map<String, dynamic>.from(data['fields'] as Map),
        files: files,
      );
    } catch (e) {
      debugPrint('Brouillon illisible: $e');
      return null;
    }
  }

  /// Les enregistrements se suivent : le dernier état gagne toujours.
  Future<void> save(Map<String, dynamic> fields, List<File> files) =>
      _queue(() => _save(fields, files));

  Future<void> clear() => _queue(() async {
    await LocalStore.write(_key, null);
    await _clean(const []);
  });

  Future<void> _queue(Future<void> Function() action) =>
      _last = _last.then((_) => action()).catchError((Object e) {
        debugPrint('Brouillon non enregistré: $e');
      });

  Future<void> _save(Map<String, dynamic> fields, List<File> files) async {
    final directory = (await LocalStore.directory()).path;
    final names = <String>[];
    for (final (i, file) in files.indexed) {
      final name = LocalStore.fileName(file.path);
      names.add(
        file.path == '$directory/$name'
            ? name
            : await LocalStore.keep(
                file.path,
                '${_key}_${DateTime.now().microsecondsSinceEpoch}_$i',
              ),
      );
    }
    await LocalStore.write(_key, {'fields': fields, 'files': names});
    await _clean(names);
  }

  Future<void> _clean(List<String> kept) async {
    final directory = await LocalStore.directory();
    await for (final entry in directory.list()) {
      final name = LocalStore.fileName(entry.path);
      if (name.startsWith('${_key}_') && !kept.contains(name)) {
        await LocalStore.deleteFiles([name]);
      }
    }
  }
}
