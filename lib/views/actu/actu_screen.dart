import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

import '../../constants/endpoints.dart';
import '../../services/api_client.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import 'detail_actu_screen.dart';

class ActuScreen extends StatefulWidget {
  const ActuScreen({super.key});

  @override
  State<ActuScreen> createState() => _ActuScreenState();
}

class _ActuScreenState extends State<ActuScreen> {
  static const int _perPage = 15;

  final List reports = [];
  final ScrollController _scrollController = ScrollController();

  int _currentPage = 0;
  int _lastPage = 1;
  bool _isLoading = false;
  bool _hasError = false;

  bool get _hasMore => _currentPage < _lastPage;

  // GET /auth/reports/all est paginé :
  // { reports: { data: [...], current_page, last_page, per_page, total } }
  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final res = await ApiClient.dio.get(
        '/auth/reports/all',
        queryParameters: {'page': _currentPage + 1, 'per_page': _perPage},
      );
      final pagination = res.data['reports'] as Map<String, dynamic>;

      if (!mounted) return;
      setState(() {
        reports.addAll(pagination['data'] as List);
        _currentPage = pagination['current_page'] as int;
        _lastPage = pagination['last_page'] as int;
      });
    } on DioException catch (e) {
      debugPrint('Erreur chargement signalements: ${e.message}');
      if (mounted) setState(() => _hasError = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> refresh() async {
    setState(() {
      reports.clear();
      _currentPage = 0;
      _lastPage = 1;
    });
    await loadNextPage();
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) {
      loadNextPage();
    }
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    loadNextPage();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                AppSpacing.md,
                AppSpacing.page,
                4,
              ),
              child: Text(
                context.l10n.newsTitle,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                0,
                AppSpacing.page,
                AppSpacing.md,
              ),
              child: Text(
                context.l10n.newsSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Expanded(
              child: reports.isEmpty && _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView.separated(
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.page,
                          4,
                          AppSpacing.page,
                          AppSpacing.lg,
                        ),
                        itemCount: reports.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          if (index == reports.length) {
                            return _buildFooter();
                          }
                          return _ReportTile(
                            report: reports[index],
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    DetailActuScreen(report: reports[index]),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_hasError) {
      return Center(
        child: TextButton.icon(
          onPressed: loadNextPage,
          icon: const Icon(Icons.refresh_rounded),
          label: Text(context.l10n.loadError),
        ),
      );
    }
    if (reports.isEmpty) {
      final scheme = Theme.of(context).colorScheme;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: scheme.outline),
            const SizedBox(height: 12),
            Text(
              context.l10n.noReports,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    return const SizedBox(height: 16);
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.report, required this.onTap});

  final Map<String, dynamic> report;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final description = (report['description'] ?? '').toString().trim();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: CachedNetworkImage(
                    imageUrl: '${Endpoints.baseUrl}/image/${report['image']}',
                    fit: BoxFit.cover,
                    placeholder: (_, _) =>
                        ColoredBox(color: scheme.surfaceContainerHighest),
                    errorWidget: (_, _, _) => ColoredBox(
                      color: scheme.surfaceContainerHighest,
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: scheme.outline,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reportTypeLabel(
                        context,
                        report['type']?.toString(),
                        label: report['category_label']?.toString(),
                      ),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    StatusBadge((report['status'] ?? '').toString()),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: scheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
