import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class DetailMapsScreen extends StatefulWidget {
  const DetailMapsScreen({super.key, required this.report});

  final Map<String, dynamic> report;

  @override
  State<DetailMapsScreen> createState() => _DetailMapsScreenState();
}

double? _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.trim());
  return null;
}

class _DetailMapsScreenState extends State<DetailMapsScreen> {
  @override
  Widget build(BuildContext context) {
    final double? latitude = _toDouble(widget.report['latitude']);
    final double? longitude = _toDouble(widget.report['longitude']);

    if (latitude == null || longitude == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Carte'),
        ),
        body: const Center(
          child: Text('Position non disponible pour ce signalement.'),
        ),
      );
    }

    return Scaffold(
        appBar: AppBar(
          title: const Text('Carte'),
        ),
        body: FlutterMap(
          options: MapOptions(
            initialCenter: LatLng(latitude, longitude),
            initialZoom: 14,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.duaneko_2',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  width: 50,
                  height: 50,
                  point: LatLng(latitude, longitude),
                  child: IconButton(
                    onPressed: () {},
                    icon: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 35,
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