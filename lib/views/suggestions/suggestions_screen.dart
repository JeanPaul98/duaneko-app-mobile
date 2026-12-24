import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import 'suggestion_form.dart';

/// Message du serveur, ou un texte compréhensible à défaut.
String suggestionError(BuildContext context, DioException e) {
  final status = e.response?.statusCode;
  if (status == 401) return context.l10n.suggestionSignIn;
  final data = e.response?.data;
  if (status != null && status < 500 && data is Map && data['message'] is String) {
    return data['message'] as String;
  }
  return context.l10n.serverUnreachable;
}

/// Idées des habitants publiées par leur commune.
class SuggestionsScreen extends StatefulWidget {
  const SuggestionsScreen({super.key});

  @override
  State<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends State<SuggestionsScreen> {
  List<Map<String, dynamic>> _communes = const [];
  int? _communeId;
  List<Map<String, dynamic>> _items = const [];
  List<Map<String, dynamic>> _mine = const [];
  List<Map<String, dynamic>> _consultations = const [];
  Map<String, dynamic> _themes = const {};
  List<String> _rules = const [];
  int? _nextPage;
  bool _loading = true;
  String? _error;

  /// Votes en cours d'envoi : un second appui est ignoré.
  final Set<int> _voting = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  static List<Map<String, dynamic>> _maps(dynamic list) => [
    for (final item in list as List? ?? const [])
      Map<String, dynamic>.from(item as Map),
  ];

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      if (_communes.isEmpty) {
        final response = await ApiClient.dio.get('/communes');
        _communes = _maps(response.data['communes']);
        _communeId ??= _communes.isEmpty ? null : _communes.first['id'] as int;
      }
      if (_communeId != null) await _loadPage(1);
      await _loadMine();
    } on DioException catch (e) {
      if (mounted) _error = suggestionError(context, e);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _loadPage(int page) async {
    final communeId = _communeId;
    final response = await ApiClient.dio.get(
      '/suggestions',
      queryParameters: {'commune_id': communeId, 'page': page},
    );
    // La commune a changé pendant le chargement.
    if (!mounted || communeId != _communeId) return;
    final data = response.data as Map;
    setState(() {
      final items = _maps(data['suggestions']);
      final known = {for (final item in _items) item['id']};
      _items = page == 1
          ? items
          : [..._items, ...items.where((i) => !known.contains(i['id']))];
      _consultations = _maps(data['consultations']);
      _themes = Map<String, dynamic>.from(data['themes'] as Map);
      _rules = [for (final rule in data['rules'] as List) '$rule'];
      _nextPage = data['next_page'] as int?;
    });
  }

  /// Facultatif : un visiteur sans compte n'a pas de suggestions.
  Future<void> _loadMine() async {
    if ((await ApiClient.getToken() ?? '').isEmpty) return;
    try {
      final response = await ApiClient.dio.get('/suggestions/mine');
      if (mounted) {
        setState(() => _mine = _maps(response.data['suggestions']));
      }
    } on DioException catch (e) {
      debugPrint('Mes suggestions non chargées: ${e.response?.statusCode}');
    }
  }

  void _say(String text) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _more() async {
    try {
      await _loadPage(_nextPage!);
    } on DioException catch (e) {
      if (mounted) _say(suggestionError(context, e));
    }
  }

  Future<void> _vote(Map<String, dynamic> item) async {
    final id = item['id'] as int;
    if (!_voting.add(id)) return;
    try {
      final path = '/suggestions/$id/vote';
      final response = item['voted'] == true
          ? await ApiClient.dio.delete(path)
          : await ApiClient.dio.post(path);
      if (!mounted) return;
      setState(() {
        item['votes'] = response.data['votes'];
        item['voted'] = response.data['voted'];
      });
    } on DioException catch (e) {
      if (mounted) _say(suggestionError(context, e));
    } finally {
      _voting.remove(id);
    }
  }

  Future<void> _propose() async {
    final message = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => SuggestionForm(
          communeId: _communeId!,
          themes: _themes,
          consultations: _consultations,
        ),
      ),
    );
    if (message == null || !mounted) return;
    _say(message);
    await _loadMine();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.suggestionsTitle)),
      floatingActionButton: _themes.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: _propose,
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: Text(l10n.suggestionNew),
            ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.page,
            AppSpacing.page,
            96,
          ),
          children: [
            if (_communes.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: DropdownButtonFormField<int>(
                  initialValue: _communeId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.suggestionCommune),
                  items: [
                    for (final commune in _communes)
                      DropdownMenuItem(
                        value: commune['id'] as int,
                        child: Text(
                          '${commune['name']}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (id) {
                    _communeId = id;
                    _load();
                  },
                ),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (error != null) ...[
              Text(error, textAlign: TextAlign.center),
              TextButton(onPressed: _load, child: Text(l10n.retry)),
            ] else ...[
              for (final consultation in _consultations)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.campaign_outlined),
                    title: Text('${consultation['title']}'),
                    subtitle: Text('${consultation['description']}'),
                  ),
                ),
              if (_items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    l10n.suggestionsEmpty,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final item in _items) _card(context, item),
              if (_nextPage != null)
                TextButton(onPressed: _more, child: Text(l10n.suggestionsMore)),
              if (_mine.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  l10n.suggestionsMine,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                for (final item in _mine) _mineTile(context, item),
              ],
              if (_rules.isNotEmpty)
                ExpansionTile(
                  title: Text(l10n.suggestionsRules),
                  children: [
                    for (final rule in _rules)
                      ListTile(dense: true, title: Text(rule)),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context, Map<String, dynamic> item) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final voted = item['voted'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                '${_themes[item['theme']] ?? item['theme']}',
                if (item['zone'] != null) '${item['zone']}',
              ].join(' · '),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${item['title']}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text('${item['body']}'),
            if (item['response'] != null) ...[
              const SizedBox(height: 12),
              Text(l10n.suggestionResponse, style: theme.textTheme.labelLarge),
              Text('${item['response']}'),
            ],
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _vote(item),
              icon: Icon(
                voted ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
              ),
              label: Text(
                '${voted ? l10n.suggestionSupported : l10n.suggestionSupport} '
                '(${item['votes']})',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _mineTile(BuildContext context, Map<String, dynamic> item) {
    final l10n = context.l10n;
    final state = switch (item['status']) {
      'published' => l10n.suggestionPublished,
      'rejected' => l10n.suggestionRejected,
      _ => l10n.suggestionPending,
    };
    final reason = item['reason'];

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text('${item['title']}'),
      subtitle: Text(reason == null ? state : '$state : $reason'),
    );
  }
}
