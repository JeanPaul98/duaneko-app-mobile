import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import '../../l10n/l10n.dart';

import '../../constants/endpoints.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/status_timeline.dart';
import 'detail_maps_screen.dart';

class DetailActuScreen extends StatefulWidget {
  const DetailActuScreen({super.key, required this.report});

  final Map<String, dynamic> report;

  @override
  State<DetailActuScreen> createState() => _DetailActuScreenState();
}

class _DetailActuScreenState extends State<DetailActuScreen> {
  String? place;
  bool _collapsed = false;

  double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  Future<void> getPosition() async {
    final latitude = _toDouble(widget.report['latitude']);
    final longitude = _toDouble(widget.report['longitude']);
    if (latitude == null || longitude == null) return;

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        latitude,
        longitude,
      );
      if (!mounted || placemarks.isEmpty) return;
      setState(() {
        place = placemarks.first.locality;
      });
    } catch (_) {
      // Géocodage indisponible : on garde "…"
    }
  }

  @override
  void initState() {
    super.initState();
    getPosition();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final report = widget.report;
    final description = (report['description'] ?? '').toString().trim();
    final hasPosition =
        _toDouble(report['latitude']) != null &&
        _toDouble(report['longitude']) != null;

    // Icônes claires tant que la photo est visible, sombres une fois la barre
    // repliée sur fond clair (ou claires en thème sombre).
    final lightIcons = !_collapsed || theme.brightness == Brightness.dark;

    final overlayStyle = SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: lightIcons ? Brightness.light : Brightness.dark,
      statusBarBrightness: lightIcons ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: theme.brightness == Brightness.dark
          ? Brightness.light
          : Brightness.dark,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: Scaffold(
        body: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.metrics.axis != Axis.vertical) return false;
            final collapsed =
                n.metrics.pixels >
                320 - kToolbarHeight - MediaQuery.of(context).padding.top - 24;
            if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
            return false;
          },
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                systemOverlayStyle: overlayStyle,
                expandedHeight: 320,
                pinned: true,
                backgroundColor: scheme.surface,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: Colors.black.withValues(alpha: 0.45),
                    child: IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl:
                            '${Endpoints.baseUrl}/image/${report['image']}',
                        fit: BoxFit.cover,
                        placeholder: (_, _) =>
                            ColoredBox(color: scheme.surfaceContainerHighest),
                        errorWidget: (_, _, _) => ColoredBox(
                          color: scheme.surfaceContainerHighest,
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 48,
                            color: scheme.outline,
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.center,
                            colors: [
                              Colors.black.withValues(alpha: 0.45),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -24, 0),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.xl),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.page,
                    AppSpacing.lg,
                    AppSpacing.page,
                    AppSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatusBadge((report['status'] ?? '').toString()),
                      const SizedBox(height: 12),
                      Text(
                        reportTypeLabel(
                          context,
                          report['type']?.toString(),
                          label: report['category_label']?.toString(),
                        ),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            place ?? '…',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.l10n.stepDescription,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                description.isEmpty
                                    ? context.l10n.noDescription
                                    : description,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (report['id'] is int) ...[
                        StatusTimeline(reportId: report['id'] as int),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      AppButton(
                        label: context.l10n.seeOnMap,
                        icon: Icons.map_outlined,
                        onPressed: hasPosition
                            ? () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      DetailMapsScreen(report: report),
                                ),
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
