import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

import '../../services/api_client.dart';
import '../../theme/app_theme.dart';

class StatistiquesScreen extends StatefulWidget {
  const StatistiquesScreen({super.key});

  @override
  State<StatistiquesScreen> createState() => _StatistiquesScreenState();
}

class _StatistiquesScreenState extends State<StatistiquesScreen> {
  int totalCount = 0;
  int doneCount = 0;
  int mineCount = 0;
  int mineDoneCount = 0;
  bool loading = true;
  bool failed = false;

  @override
  void initState() {
    super.initState();
    getStats();
  }

  // GET /auth/reports/stats : compteurs calculés côté serveur sur l'ensemble
  // des signalements (et non plus sur une page de 50 côté client).
  Future<void> getStats() async {
    try {
      final res = await ApiClient.dio.get('/auth/reports/stats');
      final stats = res.data['stats'] as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        totalCount = stats['total'] as int;
        doneCount = stats['done'] as int;
        mineCount = stats['mine'] as int;
        mineDoneCount = stats['mine_done'] as int;
        failed = false;
        loading = false;
      });
    } on DioException catch (e) {
      debugPrint('Erreur statistiques: ${e.response?.statusCode}');
      if (!mounted) return;
      setState(() {
        failed = true;
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.statistics)),
      body: RefreshIndicator(
        onRefresh: getStats,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.sm,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          children: [
            if (failed)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: scheme.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.l10n.statsLoadFailed,
                        style: TextStyle(color: scheme.error),
                      ),
                    ),
                  ],
                ),
              ),
            _sectionTitle(context, context.l10n.statsMine),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.flag_rounded,
                    label: context.l10n.statsSent,
                    value: mineCount,
                    loading: loading,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.check_circle_rounded,
                    label: context.l10n.statsDone,
                    value: mineDoneCount,
                    loading: loading,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionTitle(context, context.l10n.statsCommunity),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.public_rounded,
                    label: context.l10n.statsReports,
                    value: totalCount,
                    loading: loading,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.recycling_rounded,
                    label: context.l10n.statsDone,
                    value: doneCount,
                    loading: loading,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.loading,
  });

  final IconData icon;
  final String label;
  final int value;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: scheme.primary, size: 22),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 40,
              child: loading
                  ? const Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$value',
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
