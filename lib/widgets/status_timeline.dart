import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../services/api_client.dart';
import 'app_widgets.dart';

/// Étapes du traitement d'un signalement. N'affiche rien si l'historique est
/// indisponible : le statut actuel reste visible au-dessus.
class StatusTimeline extends StatefulWidget {
  final int reportId;

  const StatusTimeline({super.key, required this.reportId});

  @override
  State<StatusTimeline> createState() => _StatusTimelineState();
}

class _StatusTimelineState extends State<StatusTimeline> {
  List<Map<String, dynamic>> _steps = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiClient.dio.get(
        '/auth/reports/${widget.reportId}/history',
      );
      if (!mounted) return;
      setState(
        () =>
            _steps = (res.data['history'] as List).cast<Map<String, dynamic>>(),
      );
    } on DioException catch (e) {
      debugPrint('Historique indisponible: ${e.response?.statusCode}');
    }
  }

  String _date(dynamic value) {
    final date = DateTime.tryParse('${value ?? ''}')?.toLocal();
    return date == null ? '' : DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.historyTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: muted,
              ),
            ),
            for (final step in _steps) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusBadge('${step['status'] ?? ''}'),
                  Text(
                    _date(step['at']),
                    style: TextStyle(fontSize: 13, color: muted),
                  ),
                ],
              ),
              if (step['reason'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('${step['reason']}'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
