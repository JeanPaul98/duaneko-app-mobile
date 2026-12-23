import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/l10n.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';

/// Avancées des signalements du compte connecté.
class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Map<String, dynamic>>? _items;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final response = await ApiClient.dio.get('/auth/notifications');
      final items = [
        for (final item in response.data['notifications'] as List)
          Map<String, dynamic>.from(item as Map),
      ];
      if (!mounted) return;
      setState(() {
        _items = items;
        _error = null;
      });
      // Les points « non lu » restent visibles jusqu'à la prochaine ouverture.
      if (items.any((item) => item['read'] == false)) {
        await ApiClient.dio.post(
          '/auth/notifications/read',
          data: {'id': items.first['id']},
        );
      }
    } on DioException catch (e) {
      if (!mounted || _items != null) return;
      setState(
        () => _error = e.response?.statusCode == 401
            ? context.l10n.notificationsGuest
            : context.l10n.serverUnreachable,
      );
    }
  }

  String _date(dynamic value) {
    final date = DateTime.tryParse('${value ?? ''}')?.toLocal();
    return date == null ? '' : DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.notificationsTitle)),
      body: RefreshIndicator(
        onRefresh: _load,
        child: items == null && _error == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.page),
                children: items == null || items.isEmpty
                    ? [_message(context)]
                    : [for (final item in items) _card(context, item)],
              ),
      ),
    );
  }

  Widget _message(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final error = _items == null ? _error : null;

    return Padding(
      padding: const EdgeInsets.only(top: 96),
      child: Column(
        children: [
          Icon(
            error == null
                ? Icons.notifications_none_rounded
                : Icons.cloud_off_rounded,
            size: 48,
            color: scheme.primary,
          ),
          const SizedBox(height: 20),
          Text(
            error ?? context.l10n.noNotifications,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          if (error == null)
            Text(
              context.l10n.notificationsHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant, height: 1.4),
            )
          else
            TextButton(onPressed: _load, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Map<String, dynamic> item) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(fontSize: 13, color: scheme.onSurfaceVariant);
    final unread = item['read'] == false;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (unread) Icon(Icons.circle, size: 10, color: scheme.primary),
                StatusBadge('${item['status'] ?? ''}'),
                Text(_date(item['created_at']), style: muted),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${item['message'] ?? ''}',
              style: TextStyle(
                fontWeight: unread ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
            if (item['reason'] != null) Text('${item['reason']}'),
            const SizedBox(height: 4),
            Text('${item['reference'] ?? ''}', style: muted),
          ],
        ),
      ),
    );
  }
}
