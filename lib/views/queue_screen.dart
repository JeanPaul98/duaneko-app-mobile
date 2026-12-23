import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../services/offline_queue.dart';
import '../theme/app_theme.dart';

/// Bandeau affiché tant que des envois attendent sur le téléphone.
class QueueBanner extends StatelessWidget {
  const QueueBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final queue = OfflineQueue.instance;
    return ListenableBuilder(
      listenable: queue,
      builder: (context, _) {
        if (queue.items.isEmpty) return const SizedBox.shrink();
        final scheme = Theme.of(context).colorScheme;
        final problem = queue.items.any((i) => i.state != QueueState.pending);
        final color = problem ? scheme.error : scheme.primary;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: Icon(
                problem ? Icons.sync_problem_rounded : Icons.cloud_upload,
                color: color,
              ),
              title: Text(context.l10n.queueCount(queue.items.length)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QueueScreen()),
              ),
            ),
          ),
        );
      },
    );
  }
}

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  Future<void> _delete(BuildContext context, QueueItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(item.label),
        content: Text(dialogContext.l10n.queueDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(dialogContext.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(dialogContext.l10n.queueDelete),
          ),
        ],
      ),
    );
    if (confirmed == true) await OfflineQueue.instance.remove(item.id);
  }

  String _explain(BuildContext context, QueueItem item) {
    final error = item.error == OfflineQueue.fileMissing
        ? context.l10n.queueFileMissing
        : item.error ?? '';
    return switch (item.state) {
      QueueState.pending =>
        OfflineQueue.instance.needsLogin(item)
            ? context.l10n.queueLogin
            : context.l10n.queuePending,
      QueueState.failed => '${context.l10n.queueFailed}\n$error',
      QueueState.conflict => '${context.l10n.queueConflict}\n$error',
    };
  }

  @override
  Widget build(BuildContext context) {
    final queue = OfflineQueue.instance;
    final scheme = Theme.of(context).colorScheme;
    final dates = DateFormat.yMd(
      Localizations.localeOf(context).languageCode,
    ).add_Hm();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.queueTitle)),
      body: ListenableBuilder(
        listenable: queue,
        builder: (context, _) => queue.items.isEmpty
            ? Center(child: Text(context.l10n.queueEmpty))
            : ListView(
                padding: const EdgeInsets.all(AppSpacing.page),
                children: [
                  for (final item in queue.items)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(dates.format(item.createdAt)),
                            const SizedBox(height: 8),
                            Text(
                              _explain(context, item),
                              style: TextStyle(
                                color: item.state == QueueState.pending
                                    ? scheme.onSurfaceVariant
                                    : scheme.error,
                              ),
                            ),
                            Wrap(
                              spacing: 8,
                              children: [
                                TextButton(
                                  onPressed: () => queue.retry(item.id),
                                  child: Text(context.l10n.retry),
                                ),
                                TextButton(
                                  onPressed: () => _delete(context, item),
                                  child: Text(context.l10n.queueDelete),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
