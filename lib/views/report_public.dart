import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../l10n/l10n.dart';

import '../models/category.dart';
import '../services/api_client.dart';
import '../services/category_service.dart';
import '../services/local_store.dart';
import '../services/offline_queue.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'queue_screen.dart';

class ReportPublic extends StatefulWidget {
  const ReportPublic({super.key});

  @override
  State<ReportPublic> createState() => _ReportPublicState();
}

enum _LocState { loading, ready, serviceOff, denied, deniedForever, error }

const _categoryAssets = {
  'wild_dumps': 'assets/images/ds.png',
  'blocked_drains': 'assets/images/cannivaux.png',
};

const _categoryIcons = {
  'traffic_light': Icons.traffic_rounded,
  'road': Icons.edit_road_rounded,
  'street_light': Icons.lightbulb_outline_rounded,
  'water': Icons.water_drop_outlined,
  'public_space': Icons.park_outlined,
};

class _ReportPublicState extends State<ReportPublic> {
  static const _positionMaxAge = Duration(minutes: 2);

  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  File? _image;
  bool _photoMissing = false;

  List<ReportCategory> _categories = CategoryService.fallback;
  ReportCategory _category = CategoryService.fallback.first;
  ReportSubcategory? _subcategory;
  bool _subcategoryMissing = false;
  bool _danger = false;

  Position? _position;
  DateTime? _positionAt;
  String _address = '';
  _LocState _locState = _LocState.loading;

  bool _anonymous = true;
  bool _loggedIn = false;
  bool _submitting = false;

  final _draft = DraftStore('report');
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(_saveDraft);
    _loadSession();
    _start();
    _locate();
  }

  // --------------------------------------------------------------- Brouillon

  Future<void> _start() async {
    _setCategories(await CategoryService.cached());
    _restoreDraft();
    await _loadCategories();
  }

  /// Saisie retrouvée après une fermeture de l'application.
  Future<void> _restoreDraft() async {
    final draft = await _draft.load();
    // L'utilisateur a pu commencer à écrire pendant la lecture.
    if (draft == null || !mounted || _hasContent) return;
    final fields = draft.fields;
    setState(() {
      _category = _categories.firstWhere(
        (c) => c.code == fields['category'],
        orElse: () => _category,
      );
      _subcategory = _category.children
          .where((s) => s.id == fields['subcategory'])
          .firstOrNull;
      _danger = fields['danger'] == true;
      _image = draft.files.firstOrNull;
      _descriptionController.text = '${fields['description'] ?? ''}';
    });
    if (_hasContent) showAppSnack(context, context.l10n.draftRestored);
  }

  bool get _hasContent =>
      _image != null || _descriptionController.text.trim().isNotEmpty;

  void _saveDraft() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), _writeDraft);
  }

  void _writeDraft() {
    if (!_hasContent) {
      _draft.clear();
      return;
    }
    _draft.save(
      {
        'category': _category.code,
        'subcategory': _subcategory?.id,
        'danger': _danger,
        'description': _descriptionController.text,
      },
      [?_image],
    );
  }

  // -------------------------------------------------------------- Catégories

  Future<void> _loadCategories() async {
    final fresh = await CategoryService.fetch();
    if (fresh != null) _setCategories(fresh);
  }

  /// Remplace la liste en gardant le choix de l'utilisateur s'il existe encore.
  void _setCategories(List<ReportCategory> categories) {
    if (!mounted) return;
    setState(() {
      _categories = categories;
      final previous = _subcategory?.id;
      _category = categories.firstWhere(
        (c) => c.code == _category.code,
        orElse: () => categories.first,
      );
      _subcategory = _category.children
          .where((s) => s.id == previous)
          .firstOrNull;
    });
  }

  void _selectCategory(ReportCategory category) {
    if (category.code == _category.code) return;
    setState(() {
      _category = category;
      _subcategory = null;
      _subcategoryMissing = false;
      _photoMissing = false;
    });
    _saveDraft();
  }

  @override
  void dispose() {
    if (_saveTimer?.isActive ?? false) {
      _saveTimer!.cancel();
      _writeDraft();
    }
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final token = await ApiClient.getToken() ?? '';
    if (!mounted) return;
    setState(() {
      _loggedIn = token.isNotEmpty;
      // Sans compte, le signalement ne peut être qu'anonyme.
      if (!_loggedIn) _anonymous = true;
    });
  }

  // ---------------------------------------------------------------- Position

  Future<void> _locate() async {
    if (mounted) setState(() => _locState = _LocState.loading);
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        _setLoc(_LocState.serviceOff);
        return;
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        _setLoc(_LocState.denied);
        return;
      }
      if (permission == LocationPermission.deniedForever) {
        _setLoc(_LocState.deniedForever);
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _positionAt = DateTime.now();
        _address = '';
        _locState = _LocState.ready;
      });
      _resolveAddress(position);
    } catch (e) {
      debugPrint('Position indisponible: $e');
      _setLoc(_LocState.error);
    }
  }

  void _setLoc(_LocState state) {
    if (mounted) setState(() => _locState = state);
  }

  /// Adresse lisible, purement indicative (non envoyée au serveur).
  Future<void> _resolveAddress(Position position) async {
    try {
      final places = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (places.isEmpty || !mounted || _position != position) return;
      final place = places.first;
      final parts = <String?>[
        place.street,
        place.locality,
        place.country,
      ].where((p) => p != null && p.trim().isNotEmpty).cast<String>().toList();
      setState(() => _address = parts.join(', '));
    } catch (_) {
      // Le géocodage est facultatif (réseau, service Google indisponible…).
    }
  }

  bool get _positionIsFresh =>
      _position != null &&
      _positionAt != null &&
      DateTime.now().difference(_positionAt!) < _positionMaxAge;

  // ------------------------------------------------------------------- Photo

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 80,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _image = File(picked.path);
        _photoMissing = false;
      });
      _saveDraft();
    } catch (e) {
      debugPrint('Erreur photo: $e');
      if (mounted) {
        _showError(context.l10n.photoAccessError);
      }
    }
  }

  void _showPhotoSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(sheetContext.l10n.takePhoto),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(sheetContext.l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_image != null)
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: Theme.of(context).colorScheme.error,
                ),
                title: Text(sheetContext.l10n.removePhoto),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() => _image = null);
                  _saveDraft();
                },
              ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------- Dialogues

  void _showSuccess(String? reference) => showAppDialog(
    context,
    title: context.l10n.reportSentTitle,
    message: reference == null
        ? context.l10n.reportSentMessage
        : '${context.l10n.reportSentMessage}\n${context.l10n.reportReference(reference)}',
    success: true,
  );

  void _showError(String message) =>
      showAppDialog(context, title: context.l10n.error, message: message);

  void _reset() {
    setState(() {
      _descriptionController.clear();
      _image = null;
      _photoMissing = false;
      _category = _categories.first;
      _subcategory = null;
      _subcategoryMissing = false;
      _danger = false;
    });
    _saveTimer?.cancel();
    _draft.clear();
  }

  // ------------------------------------------------------------------ Envoi

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();

    final formOk = _formKey.currentState!.validate();
    setState(() {
      _photoMissing = _category.photoRequired && _image == null;
      _subcategoryMissing =
          _category.children.isNotEmpty && _subcategory == null;
    });
    if (!formOk || _photoMissing || _subcategoryMissing) return;

    setState(() => _submitting = true);
    try {
      // Position récente exigée : on la relit si elle est absente ou ancienne.
      if (!_positionIsFresh) await _locate();
      final position = _position;
      if (position == null || _locState != _LocState.ready) {
        if (mounted) {
          _showError(context.l10n.gpsUnavailable);
        }
        return;
      }

      final account = await OfflineQueue.currentAccount();
      // Signalement anonyme : on n'envoie volontairement pas le jeton.
      final owner = _anonymous ? null : account;
      if (!mounted) return;
      final item = QueueItem(
        path: owner == null ? '/auth/reports/public' : '/auth/reports/$owner',
        label: reportTypeLabel(context, _category.type, label: _category.name),
        owner: owner,
        fields: {
          'description': _descriptionController.text.trim(),
          'type': _category.type,
          'category_id': _category.id,
          'subcategory_id': _subcategory?.id,
          if (_danger) 'danger': '1',
          'latitude': position.latitude,
          'longitude': position.longitude,
        },
      );

      final result = await OfflineQueue.instance.submit(item, [?_image]);
      if (result.state == QueueState.failed) {
        // La saisie est toujours à l'écran : on la corrige ici. La liste des
        // catégories a peut-être changé entre-temps.
        await OfflineQueue.instance.remove(item.id);
        _loadCategories();
        if (mounted) _showError(result.error ?? context.l10n.sendError);
        return;
      }

      if (!mounted) return;
      _reset();
      if (result.state == null) {
        final report = result.data is Map ? result.data['report'] : null;
        _showSuccess(report is Map ? report['reference']?.toString() : null);
      } else {
        showAppDialog(
          context,
          title: context.l10n.savedOfflineTitle,
          message: OfflineQueue.instance.needsLogin(item)
              ? context.l10n.queueLogin
              : context.l10n.savedOfflineMessage,
          success: true,
        );
      }
    } catch (e) {
      debugPrint('Erreur signalement: $e');
      if (mounted) _showError(context.l10n.sendError);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  // --------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              AppSpacing.md,
              AppSpacing.page,
              AppSpacing.xl,
            ),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Text(
                context.l10n.reportTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.reportSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              const QueueBanner(),
              _section(context.l10n.stepPhoto, 1, _photoCard(scheme)),
              _section(context.l10n.stepType, 2, _typePicker(scheme)),
              _section(context.l10n.stepLocation, 3, _locationCard(scheme)),
              _section(
                context.l10n.stepDescription,
                4,
                TextFormField(
                  controller: _descriptionController,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 4,
                  maxLength: 500,
                  decoration: InputDecoration(
                    hintText: context.l10n.descriptionHint,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? context.l10n.descriptionRequired
                      : null,
                ),
              ),
              _dangerCard(scheme),
              _section(context.l10n.stepVisibility, null, _visibilityPicker()),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: _submitting
                    ? context.l10n.sending
                    : context.l10n.sendReport,
                icon: Icons.send_rounded,
                loading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Danger immédiat : alerte la commune, mais ne remplace pas les secours.
  Widget _dangerCard(ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SwitchListTile(
              value: _danger,
              onChanged: (value) {
                setState(() => _danger = value);
                _saveDraft();
              },
              title: Text(context.l10n.dangerTitle),
              subtitle: Text(context.l10n.dangerSubtitle),
            ),
            if (_danger)
              Container(
                width: double.infinity,
                color: scheme.errorContainer,
                padding: const EdgeInsets.all(16),
                child: Text(
                  context.l10n.dangerEmergency,
                  style: TextStyle(
                    color: scheme.onErrorContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, int? step, Widget child) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (step != null) ...[
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$step',
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _photoCard(ColorScheme scheme) {
    final borderColor = _photoMissing ? scheme.error : scheme.outlineVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _showPhotoSheet,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: Container(
            height: 200,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: borderColor, width: 1.5),
              color: scheme.surface,
            ),
            child: _image == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add_a_photo_outlined,
                          size: 26,
                          color: scheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _category.photoRequired
                            ? context.l10n.addPhoto
                            : context.l10n.addPhotoOptional,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.cameraOrGallery,
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_image!, fit: BoxFit.cover),
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                context.l10n.edit,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_photoMissing)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              context.l10n.photoRequired,
              style: TextStyle(color: scheme.error, fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _typePicker(ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _categories.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _typeCard(_categories[i], scheme)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: i + 1 < _categories.length
                        ? _typeCard(_categories[i + 1], scheme)
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ),
        if (_category.children.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.stepSubtype,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final sub in _category.children)
                ChoiceChip(
                  label: Text(sub.name),
                  selected: _subcategory?.id == sub.id,
                  onSelected: (_) {
                    setState(() {
                      _subcategory = sub;
                      _subcategoryMissing = false;
                    });
                    _saveDraft();
                  },
                ),
            ],
          ),
          if (_subcategoryMissing)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                context.l10n.subtypeRequired,
                style: TextStyle(color: scheme.error, fontSize: 12),
              ),
            ),
        ],
      ],
    );
  }

  Widget _typeCard(ReportCategory category, ColorScheme scheme) {
    final selected = _category.code == category.code;
    final asset = _categoryAssets[category.code];
    return InkWell(
      onTap: () => _selectCategory(category),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          color: selected
              ? scheme.primary.withValues(alpha: 0.08)
              : scheme.surface,
        ),
        child: Column(
          children: [
            if (asset != null)
              Image.asset(asset, height: 64, fit: BoxFit.contain)
            else
              SizedBox(
                height: 64,
                child: Icon(
                  _categoryIcons[category.code] ?? Icons.report_outlined,
                  size: 40,
                  color: scheme.primary,
                ),
              ),
            const SizedBox(height: 10),
            Text(
              reportTypeLabel(context, category.type, label: category.name),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationCard(ColorScheme scheme) {
    late final IconData icon;
    late final String title;
    String? subtitle;
    Color color = scheme.onSurfaceVariant;
    Widget? action;

    switch (_locState) {
      case _LocState.loading:
        icon = Icons.my_location;
        title = context.l10n.locSearching;
      case _LocState.ready:
        icon = Icons.location_on_rounded;
        color = scheme.primary;
        title = _address.isNotEmpty ? _address : context.l10n.locSaved;
        subtitle =
            '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}'
            ' • ${context.l10n.locAccuracy(_position!.accuracy.round())}';
        action = IconButton(
          tooltip: context.l10n.refreshPosition,
          icon: const Icon(Icons.refresh_rounded),
          onPressed: _locate,
        );
      case _LocState.serviceOff:
        icon = Icons.location_off_rounded;
        color = scheme.error;
        title = context.l10n.locOffTitle;
        subtitle = context.l10n.locOffText;
        action = TextButton(
          onPressed: () async {
            await Geolocator.openLocationSettings();
          },
          child: Text(context.l10n.settings),
        );
      case _LocState.denied:
        icon = Icons.location_disabled_rounded;
        color = scheme.error;
        title = context.l10n.locDeniedTitle;
        subtitle = context.l10n.locDeniedText;
        action = TextButton(
          onPressed: _locate,
          child: Text(context.l10n.allow),
        );
      case _LocState.deniedForever:
        icon = Icons.location_disabled_rounded;
        color = scheme.error;
        title = context.l10n.locBlockedTitle;
        subtitle = context.l10n.locBlockedText;
        action = TextButton(
          onPressed: () async {
            await Geolocator.openAppSettings();
          },
          child: Text(context.l10n.settings),
        );
      case _LocState.error:
        icon = Icons.wifi_tethering_error_rounded;
        color = scheme.error;
        title = context.l10n.locNotFoundTitle;
        subtitle = context.l10n.locNotFoundText;
        action = TextButton(
          onPressed: _locate,
          child: Text(context.l10n.retry),
        );
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: _locState == _LocState.loading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }

  Widget _visibilityPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: SegmentedButton<bool>(
            showSelectedIcon: false,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            segments: [
              ButtonSegment(
                value: true,
                icon: const Icon(Icons.visibility_off_outlined),
                label: Text(context.l10n.anonymous),
              ),
              ButtonSegment(
                value: false,
                enabled: _loggedIn,
                icon: const Icon(Icons.person_outline_rounded),
                label: Text(context.l10n.myAccount),
              ),
            ],
            selected: {_anonymous},
            onSelectionChanged: (s) => setState(() => _anonymous = s.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8, left: 4),
          child: Text(
            !_loggedIn
                ? context.l10n.visNeedLogin
                : _anonymous
                ? context.l10n.visAnonymous
                : context.l10n.visAccount,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
