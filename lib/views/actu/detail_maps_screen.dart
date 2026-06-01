import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class DetailMapsScreen extends StatefulWidget {
  DetailMapsScreen({super.key, required this.report});
  Map<String, dynamic> report = <String, dynamic>{};

  @override
  State<DetailMapsScreen> createState() => _DetailMapsScreenState();
}

class _DetailMapsScreenState extends State<DetailMapsScreen> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      body: Scaffold(
          appBar: AppBar(
            title: Text('Carte'),
          ),
          body: Stack(
            children: [
              FlutterMap(
                options: MapOptions(
                    center: LatLng(
                        widget.report['latitude'], widget.report['longitude']),
                    zoom: 14),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    subdomains: const ['a', 'b', 'c'],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                          width: 20,
                          height: 20,
                          point: LatLng(widget.report['latitude'],
                              widget.report['longitude']),
                          builder: ((context) {
                            return Container(
                              child: IconButton(
                                  onPressed: () {},
                                  icon: Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                    size: 30,
                                  )),
                            );
                          }))
                    ],
                  )
                ],
              ),
            ],
          )),
    ));
  }
}
