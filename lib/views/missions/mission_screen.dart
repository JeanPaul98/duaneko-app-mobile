import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../constants/endpoints.dart';
import '../../l10n/l10n.dart';
import '../../models/mission.dart';
import '../../services/local_store.dart';
import '../../services/mission_service.dart';
import '../../services/offline_queue.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../queue_screen.dart';
import 'missions_screen.dart';

/// Fiche d'une mission : accepter, démarrer, terminer avec ses preuves.
class MissionScreen extends StatefulWidget {
  const MissionScreen({super.key, required this.id});

  final int id;

  @override
  State<MissionScreen> createState() => _MissionScreenState();
}

class _MissionScreenState extends State<MissionScreen> {
  static const _maxPhotos = 5;

  final _formKey = GlobalKey<FormState>();
  final _note = TextEditingController();
  final _minutes = TextEditingController();
  final _materials = TextEditingController();
  final _cost = TextEditingController();
  final _checked = <String>{};
  List<File> _photos = [];
  bool _busy = false;
  Timer? _saveTimer;
  late final DraftStore _draft = DraftStore('mission_${widget.id}');

  /// Passage et étape du brouillon : on ne mélange pas les photos « avant » et
  /// « après », ni deux passages.
  String? _stage;

  Map<String, TextEditingController> get _fields => {
    'note': _note,
    'minutes_spent': _minutes,
    'materials': _materials,
    'cost': _cost,
  };

  Mission? get _mission => MissionService.instance.missions
      .where((m) => m.id == widget.id)
      .firstOrNull;

  String _stageOf(Mission mission) =>
      '${mission.attempt}_${MissionService.stateOf(mission) == 'in_progress'}';

  @override
  void initState() {
    super.initState();
    _restore();
  }

  @override
  void dispose() {
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      _save();
    }
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _restore() async {
    final mission = _mission;
    if (mission == null) return;
    _stage = _stageOf(mission);
    final draft = await _draft.load();
    if (draft == null || !mounted || draft.fields['stage'] != _stage) return;
    setState(() {
      _fields.forEach((key, controller) {
        controller.text = '${draft.fields[key] ?? ''}';
      });
      _checked.addAll(List<String>.from(draft.fields['checklist'] as List));
      _photos = draft.files;
    });
  }

  void _changed([VoidCallback? change]) {
    if (change != null) setState(change);
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), _save);
  }

  void _save() {
    _draft.save({
      'stage': _stage,
      for (final MapEntry(:key, :value) in _fields.entries) key: value.text,
      'checklist': _checked.toList(),
    }, _photos);
  }

  Future<void> _addPhoto() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked == null || !mounted) return;
      _changed(() => _photos = [..._photos, File(picked.path)]);
    } catch (e) {
      debugPrint('Erreur photo: $e');
      if (mounted) _error(context.l10n.photoAccessError);
    }
  }

  void _error(String message) =>
      showAppDialog(context, title: context.l10n.error, message: message);

  /// Lieu de la clôture, facultatif : son absence ne bloque pas l'agent.
  Future<Position?> _position() async {
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _act(
    Mission mission,
    String action, {
    Map<String, dynamic> fields = const {},
    bool withPhotos = false,
  }) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await MissionService.instance.act(
        mission,
        action,
        fields: fields,
        photos: withPhotos ? _photos : const [],
      );
      if (result.state == QueueState.failed) {
        // La saisie est toujours à l'écran : on la corrige ici.
        await _dropLast(mission, action);
        if (mounted) {
          _error(
            result.error == OfflineQueue.fileMissing
                ? context.l10n.queueFileMissing
                : result.error ?? context.l10n.genericError,
          );
        }
        return;
      }

      if (result.state != QueueState.conflict) {
        _saveTimer?.cancel();
        await _draft.clear();
        for (final controller in _fields.values) {
          controller.clear();
        }
        _checked.clear();
        _photos = [];
      }
      if (!mounted) return;
      final after = _mission;
      if (after != null) _stage = _stageOf(after);

      if (result.state == QueueState.conflict) {
        _error('${context.l10n.queueConflict}\n${result.error ?? ''}');
      } else if (result.state == QueueState.pending) {
        showAppSnack(context, context.l10n.savedOfflineMessage);
      }
      if (result.state != QueueState.conflict &&
          (action == 'decline' || action == 'complete')) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Action non enregistrée: $e');
      if (mounted) _error(context.l10n.genericError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _dropLast(Mission mission, String action) async {
    final item = MissionService.waiting(mission)
        .where((i) => i.action == action && i.state == QueueState.failed)
        .lastOrNull;
    if (item != null) await OfflineQueue.instance.remove(item.id);
  }

  Future<void> _decline(Mission mission) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _ReasonDialog(),
    );
    if (reason == null || !mounted) return;
    await _act(mission, 'decline', fields: {'reason': reason});
  }

  Future<void> _complete(Mission mission) async {
    if (!_formKey.currentState!.validate()) return;
    if (mission.proofRequired &&
        (_photos.isEmpty || _note.text.trim().isEmpty)) {
      _error(context.l10n.missionProofMissing);
      return;
    }
    setState(() => _busy = true);
    final position = await _position();
    if (!mounted) return;
    setState(() => _busy = false);
    await _act(
      mission,
      'complete',
      withPhotos: true,
      fields: {
        for (final MapEntry(:key, :value) in _fields.entries)
          if (value.text.trim().isNotEmpty)
            key: key == 'cost'
                ? value.text.trim().replaceAll(',', '.')
                : value.text.trim(),
        if (_checked.isNotEmpty) 'checklist': _checked.toList(),
        'latitude': ?position?.latitude,
        'longitude': ?position?.longitude,
      },
    );
  }

  String? _number(String? value, {bool whole = false}) {
    final text = (value ?? '').trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    final number = whole ? int.tryParse(text) : double.tryParse(text);
    return number == null || number < 0
        ? context.l10n.missionInvalidNumber
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        MissionService.instance,
        OfflineQueue.instance,
      ]),
      builder: (context, _) {
        final mission = _mission;
        return Scaffold(
          appBar: AppBar(title: Text(mission?.reference ?? '')),
          body: mission == null
              ? Center(child: Text(context.l10n.queueConflict))
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.page),
                    children: _content(mission),
                  ),
                ),
        );
      },
    );
  }

  List<Widget> _content(Mission mission) {
    final state = MissionService.stateOf(mission);
    final scheme = Theme.of(context).colorScheme;
    final image = mission.image;
    return [
      const QueueBanner(),
      Text(mission.label, style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: StatusBadge(missionStateLabel(context, state)),
      ),
      if (mission.danger)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            context.l10n.dangerTitle,
            style: TextStyle(color: scheme.error, fontWeight: FontWeight.w800),
          ),
        ),
      if (mission.dueAt case final due? when state != 'done')
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(context.l10n.missionDue(missionDate(context, due))),
        ),
      const SizedBox(height: AppSpacing.md),
      Text(mission.description),
      if (image != null && image.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: CachedNetworkImage(
              imageUrl: '${Endpoints.baseUrl}/image/$image',
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, _, _) => const Icon(Icons.image_not_supported),
            ),
          ),
        ),
      const SizedBox(height: AppSpacing.md),
      AppButton(
        label: context.l10n.missionDirections,
        icon: Icons.directions_rounded,
        outlined: true,
        onPressed: () => launchUrl(
          Uri.https('www.google.com', '/maps/dir/', {
            'api': '1',
            'destination': '${mission.latitude},${mission.longitude}',
          }),
          mode: LaunchMode.externalApplication,
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
      ...switch (state) {
        'assigned' || 'accepted' => _beforeWork(mission, state),
        'in_progress' => _work(mission),
        _ => [if (mission.note case final note?) Text(note)],
      },
    ];
  }

  List<Widget> _beforeWork(Mission mission, String state) => [
    if (state == 'assigned') ...[
      AppButton(
        label: context.l10n.missionAccept,
        loading: _busy,
        onPressed: () => _act(mission, 'accept'),
      ),
    ] else ...[
      _photoField(context.l10n.missionPhotosBefore),
      const SizedBox(height: AppSpacing.md),
      AppButton(
        label: context.l10n.missionStart,
        loading: _busy,
        onPressed: () => _act(mission, 'start', withPhotos: true),
      ),
    ],
    const SizedBox(height: 12),
    TextButton(
      onPressed: _busy ? null : () => _decline(mission),
      child: Text(context.l10n.missionDecline),
    ),
  ];

  List<Widget> _work(Mission mission) => [
    if (mission.checklist.isNotEmpty) ...[
      FieldLabel(context.l10n.missionChecklist),
      for (final step in mission.checklist)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(step),
          value: _checked.contains(step),
          onChanged: (value) => _changed(
            () => value == true ? _checked.add(step) : _checked.remove(step),
          ),
        ),
      const SizedBox(height: AppSpacing.md),
    ],
    _photoField(context.l10n.missionPhotosAfter),
    const SizedBox(height: AppSpacing.md),
    AppTextField(
      key: const ValueKey('mission-note'),
      label: context.l10n.missionNote,
      controller: _note,
      maxLines: 3,
      maxLength: 2000,
      onChanged: (_) => _changed(),
    ),
    const SizedBox(height: AppSpacing.md),
    AppTextField(
      label: context.l10n.missionMinutes,
      controller: _minutes,
      keyboardType: TextInputType.number,
      validator: (value) => _number(value, whole: true),
      onChanged: (_) => _changed(),
    ),
    const SizedBox(height: AppSpacing.md),
    AppTextField(
      label: context.l10n.missionMaterials,
      controller: _materials,
      maxLength: 1000,
      onChanged: (_) => _changed(),
    ),
    const SizedBox(height: AppSpacing.md),
    AppTextField(
      label: context.l10n.missionCost(mission.currency),
      controller: _cost,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: _number,
      onChanged: (_) => _changed(),
    ),
    const SizedBox(height: AppSpacing.lg),
    AppButton(
      label: context.l10n.missionComplete,
      loading: _busy,
      onPressed: () => _complete(mission),
    ),
  ];

  Widget _photoField(String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      FieldLabel(label),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final photo in _photos)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  child: Image.file(
                    photo,
                    width: 88,
                    height: 88,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: IconButton.filledTonal(
                    tooltip: context.l10n.removePhoto,
                    iconSize: 16,
                    onPressed: _busy
                        ? null
                        : () => _changed(
                            () => _photos = [
                              for (final p in _photos)
                                if (p != photo) p,
                            ],
                          ),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ],
            ),
          if (_photos.length < _maxPhotos)
            OutlinedButton.icon(
              onPressed: _busy ? null : _addPhoto,
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(context.l10n.takePhoto),
            ),
        ],
      ),
    ],
  );
}

class _ReasonDialog extends StatefulWidget {
  const _ReasonDialog();

  @override
  State<_ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<_ReasonDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.missionDeclineReason),
    content: TextField(
      controller: _reason,
      autofocus: true,
      maxLength: 500,
      onChanged: (_) => setState(() {}),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      TextButton(
        onPressed: _reason.text.trim().isEmpty
            ? null
            : () => Navigator.pop(context, _reason.text.trim()),
        child: Text(context.l10n.missionDecline),
      ),
    ],
  );
}
