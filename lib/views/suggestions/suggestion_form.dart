import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import 'suggestions_screen.dart';

/// Se ferme avec le message du serveur une fois l'idée envoyée.
class SuggestionForm extends StatefulWidget {
  const SuggestionForm({
    super.key,
    required this.communeId,
    required this.themes,
    required this.consultations,
  });

  final int communeId;
  final Map<String, dynamic> themes;
  final List<Map<String, dynamic>> consultations;

  @override
  State<SuggestionForm> createState() => _SuggestionFormState();
}

class _SuggestionFormState extends State<SuggestionForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  late String _theme = widget.themes.keys.first;
  int? _consultationId;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_form.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final response = await ApiClient.dio.post(
        '/suggestions',
        data: {
          'commune_id': widget.communeId,
          'consultation_id': _consultationId,
          'theme': _theme,
          'title': _title.text.trim(),
          'body': _body.text.trim(),
        },
      );
      if (mounted) Navigator.pop(context, '${response.data['message']}');
    } on DioException catch (e) {
      // Le texte reste à l'écran : rien n'est à réécrire.
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = suggestionError(context, e);
      });
    }
  }

  String? _atLeast(String? value, int length) =>
      (value ?? '').trim().length < length
      ? context.l10n.suggestionTooShort
      : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.suggestionNew)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            DropdownButtonFormField<String>(
              initialValue: _theme,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.suggestionTheme),
              items: [
                for (final entry in widget.themes.entries)
                  DropdownMenuItem(
                    value: entry.key,
                    child: Text('${entry.value}'),
                  ),
              ],
              onChanged: (value) => _theme = value ?? _theme,
            ),
            if (widget.consultations.isNotEmpty) ...[
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                initialValue: _consultationId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Consultation'),
                items: [
                  const DropdownMenuItem(child: Text('—')),
                  for (final consultation in widget.consultations)
                    DropdownMenuItem(
                      value: consultation['id'] as int,
                      child: Text(
                        '${consultation['title']}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => _consultationId = value,
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              maxLength: 120,
              decoration: InputDecoration(labelText: l10n.suggestionTitle),
              validator: (value) => _atLeast(value, 5),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _body,
              maxLength: 2000,
              minLines: 4,
              maxLines: 10,
              decoration: InputDecoration(labelText: l10n.suggestionBody),
              validator: (value) => _atLeast(value, 10),
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                error,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            AppButton(
              label: l10n.suggestionSend,
              onPressed: _sending ? null : _send,
            ),
          ],
        ),
      ),
    );
  }
}
