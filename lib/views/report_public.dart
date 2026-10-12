import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jwt_decode/jwt_decode.dart';
import 'package:quickalert/quickalert.dart';

import '../constants/constants.dart';
import '../services/api_client.dart';

class ReportPublic extends StatefulWidget {
  const ReportPublic({super.key});

  @override
  State<ReportPublic> createState() => _ReportPublicState();
}

enum _LocState { loading, ready, serviceOff, denied, deniedForever, error }

class _ReportType {
  final String value;
  final String label;
  final String asset;
  const _ReportType(this.value, this.label, this.asset);
}

const _types = <_ReportType>[
  _ReportType('depots sauvages', 'Dépôt sauvage', 'assets/images/ds.png'),
  _ReportType(
      'cannivaux bouches', 'Caniveau bouché', 'assets/images/cannivaux.png'),
];

class _ReportPublicState extends State<ReportPublic> {
  static const _positionMaxAge = Duration(minutes: 2);

  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();

  File? _image;
  bool _photoMissing = false;
  String _type = _types.first.value;

  Position? _position;
  DateTime? _positionAt;
  String _address = '';
  _LocState _locState = _LocState.loading;

  bool _anonymous = true;
  bool _loggedIn = false;
  String _token = '';
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _loadSession();
    _locate();
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final token = await ApiClient.getToken() ?? '';
    if (!mounted) return;
    setState(() {
      _token = token;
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
      final places =
          await placemarkFromCoordinates(position.latitude, position.longitude);
      if (places.isEmpty || !mounted || _position != position) return;
      final place = places.first;
      final parts = <String?>[place.street, place.locality, place.country]
          .where((p) => p != null && p.trim().isNotEmpty)
          .cast<String>()
          .toList();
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
    } catch (e) {
      debugPrint('Erreur photo: $e');
      if (mounted) {
        _showError("Impossible d'accéder à l'appareil photo ou à la galerie.");
      }
    }
  }

  void _showPhotoSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choisir dans la galerie'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_image != null)
              ListTile(
                leading: Icon(Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error),
                title: const Text('Retirer la photo'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  setState(() => _image = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------- Dialogues

  void _showSuccess() {
    QuickAlert.show(
      title: 'Signalement envoyé',
      context: context,
      type: QuickAlertType.success,
      text: 'Merci ! Votre signalement a bien été enregistré.',
      confirmBtnColor: kPrimaryColor,
    );
  }

  void _showError(String message) {
    QuickAlert.show(
      title: 'Erreur',
      context: context,
      type: QuickAlertType.error,
      text: message,
      confirmBtnColor: kPrimaryColor,
    );
  }

  void _reset() {
    setState(() {
      _descriptionController.clear();
      _image = null;
      _photoMissing = false;
      _type = _types.first.value;
    });
  }

  // ------------------------------------------------------------------ Envoi

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();

    final formOk = _formKey.currentState!.validate();
    setState(() => _photoMissing = _image == null);
    if (!formOk || _image == null) return;

    setState(() => _submitting = true);
    try {
      // Position récente exigée : on la relit si elle est absente ou ancienne.
      if (!_positionIsFresh) await _locate();
      final position = _position;
      if (position == null || _locState != _LocState.ready) {
        if (mounted) {
          _showError(
              'Position GPS indisponible. Activez la localisation, puis réessayez.');
        }
        return;
      }

      final form = FormData.fromMap({
        'image': await MultipartFile.fromFile(_image!.path,
            filename: _image!.path.split(RegExp(r'[\\/]')).last),
        'description': _descriptionController.text.trim(),
        'type': _type,
        'latitude': position.latitude,
        'longitude': position.longitude,
      });

      if (_anonymous || !_loggedIn) {
        // Signalement anonyme : on n'envoie volontairement pas le jeton.
        await ApiClient.dio.post('/auth/reports/public',
            data: form, options: Options(extra: {'auth': false}));
      } else {
        final userId = Jwt.parseJwt(_token)['sub'];
        await ApiClient.dio.post('/auth/reports/$userId', data: form);
      }

      if (!mounted) return;
      _reset();
      _showSuccess();
    } on DioException catch (e) {
      debugPrint(
          'Erreur signalement: ${e.type} ${e.response?.statusCode} ${e.response?.data ?? e.message}');
      if (mounted) _showError(_errorMessage(e));
    } catch (e) {
      debugPrint('Erreur signalement: $e');
      if (mounted) {
        _showError("Une erreur est survenue lors de l'envoi du signalement.");
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _errorMessage(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    if (status == 401) {
      return 'Votre session a expiré. Reconnectez-vous ou envoyez le signalement en anonyme.';
    }
    if (status == 422 && data is Map && data['errors'] is Map) {
      return (data['errors'] as Map)
          .values
          .expand((v) => v is List ? v : [v])
          .join('\n');
    }
    if (status == 413) return 'La photo est trop lourde.';

    final network = e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout;
    if (network) {
      return 'Impossible de joindre le serveur. Vérifiez votre connexion et réessayez.';
    }

    final detail = data is Map ? (data['message'] ?? '').toString() : '';
    return "Échec de l'envoi du signalement (${e.type.name}${status != null ? ' $status' : ''}). $detail"
        .trim();
  }

  // --------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Je signale un problème'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              _sectionTitle('1. Photo'),
              _photoCard(scheme),
              const SizedBox(height: 20),
              _sectionTitle('2. Type de problème'),
              _typePicker(scheme),
              const SizedBox(height: 20),
              _sectionTitle('3. Localisation'),
              _locationCard(scheme),
              const SizedBox(height: 20),
              _sectionTitle('4. Description'),
              TextFormField(
                controller: _descriptionController,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Taille, type de déchets, accès, repère proche…',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Ajoutez une courte description.'
                    : null,
              ),
              const SizedBox(height: 12),
              _sectionTitle('5. Visibilité'),
              _visibilityPicker(),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submitting ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                icon: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _submitting ? 'Envoi en cours…' : 'Envoyer le signalement',
                  style: GoogleFonts.roboto(
                      fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text,
            style: GoogleFonts.roboto(
                fontSize: 16, fontWeight: FontWeight.w600)),
      );

  Widget _photoCard(ColorScheme scheme) {
    final borderColor = _photoMissing ? scheme.error : scheme.outlineVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: _showPhotoSheet,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 200,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor, width: 1.5),
              color: scheme.surfaceContainerHighest.withValues(alpha: 0.4),
            ),
            child: _image == null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_a_photo_outlined,
                          size: 44, color: kPrimaryColor),
                      const SizedBox(height: 8),
                      const Text('Appuyez pour ajouter une photo'),
                    ],
                  )
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.file(_image!, fit: BoxFit.cover),
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Chip(
                          avatar: const Icon(Icons.edit, size: 16),
                          label: const Text('Changer'),
                          backgroundColor: scheme.surface,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_photoMissing)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text('Une photo est obligatoire.',
                style: TextStyle(color: scheme.error, fontSize: 12)),
          ),
      ],
    );
  }

  Widget _typePicker(ColorScheme scheme) {
    return Row(
      children: [
        for (var i = 0; i < _types.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(child: _typeCard(_types[i], scheme)),
        ],
      ],
    );
  }

  Widget _typeCard(_ReportType type, ColorScheme scheme) {
    final selected = _type == type.value;
    return InkWell(
      onTap: () => setState(() => _type = type.value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: selected ? kPrimaryColor : scheme.outlineVariant,
              width: selected ? 2 : 1),
          color: selected ? kPrimaryColor.withValues(alpha: 0.08) : null,
        ),
        child: Column(
          children: [
            Image.asset(type.asset, height: 60, fit: BoxFit.contain),
            const SizedBox(height: 8),
            Text(type.label,
                textAlign: TextAlign.center,
                style: GoogleFonts.roboto(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500)),
            const SizedBox(height: 4),
            Icon(
              selected ? Icons.check_circle : Icons.radio_button_unchecked,
              color: selected ? kPrimaryColor : scheme.outline,
              size: 20,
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
        title = 'Recherche de votre position…';
      case _LocState.ready:
        icon = Icons.location_on;
        color = kPrimaryColor;
        title = _address.isNotEmpty ? _address : 'Position enregistrée';
        subtitle =
            '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}'
            ' • précision ~${_position!.accuracy.round()} m';
        action = IconButton(
          tooltip: 'Actualiser la position',
          icon: const Icon(Icons.refresh),
          onPressed: _locate,
        );
      case _LocState.serviceOff:
        icon = Icons.location_off;
        color = scheme.error;
        title = 'La localisation est désactivée';
        subtitle = 'Activez le GPS du téléphone.';
        action = TextButton(
            onPressed: () async {
              await Geolocator.openLocationSettings();
            },
            child: const Text('Réglages'));
      case _LocState.denied:
        icon = Icons.location_disabled;
        color = scheme.error;
        title = 'Autorisation de localisation refusée';
        subtitle = 'Elle est nécessaire pour situer le problème.';
        action = TextButton(onPressed: _locate, child: const Text('Autoriser'));
      case _LocState.deniedForever:
        icon = Icons.location_disabled;
        color = scheme.error;
        title = 'Autorisation de localisation bloquée';
        subtitle = "Activez-la dans les réglages de l'application.";
        action = TextButton(
            onPressed: () async {
              await Geolocator.openAppSettings();
            },
            child: const Text('Réglages'));
      case _LocState.error:
        icon = Icons.wifi_tethering_error;
        color = scheme.error;
        title = 'Position introuvable';
        subtitle = 'Placez-vous en extérieur puis réessayez.';
        action = TextButton(onPressed: _locate, child: const Text('Réessayer'));
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          _locState == _LocState.loading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: GoogleFonts.roboto(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                if (subtitle != null)
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          if (action != null) action,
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
            segments: [
              const ButtonSegment(
                  value: true,
                  icon: Icon(Icons.visibility_off_outlined),
                  label: Text('Anonyme')),
              ButtonSegment(
                  value: false,
                  enabled: _loggedIn,
                  icon: const Icon(Icons.person_outline),
                  label: const Text('Avec mon compte')),
            ],
            selected: {_anonymous},
            onSelectionChanged: (s) => setState(() => _anonymous = s.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(
            !_loggedIn
                ? 'Connectez-vous pour associer le signalement à votre compte.'
                : _anonymous
                    ? "Votre identité n'est pas liée au signalement."
                    : 'Le signalement apparaîtra dans « mes signalements ».',
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
