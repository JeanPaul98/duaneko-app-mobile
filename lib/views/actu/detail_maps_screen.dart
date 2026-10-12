import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class DetailMapsScreen extends StatelessWidget {
  const DetailMapsScreen({super.key, required this.report});

  final Map<String, dynamic> report;

  static double? _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value.trim());
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final double? latitude = _toDouble(report['latitude']);
    final double? longitude = _toDouble(report['longitude']);

    if (latitude == null || longitude == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Carte')),
        body: const Center(
          child: Text('Position non disponible pour ce signalement.'),
        ),
      );
    }

    final point = LatLng(latitude, longitude);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: scheme.surface,
            child: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: Icon(Icons.arrow_back_rounded, color: scheme.onSurface),
            ),
          ),
        ),
      ),
      body: FlutterMap(
        options: MapOptions(initialCenter: point, initialZoom: 15),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.duaneko_2',
          ),
          MarkerLayer(
            markers: [
              Marker(
                width: 56,
                height: 56,
                point: point,
                child: Container(
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    color: scheme.primary,
                    size: 36,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
