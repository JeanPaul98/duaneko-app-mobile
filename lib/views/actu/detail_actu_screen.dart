import 'package:duaneko_2/views/actu/detail_maps_screen.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/endpoints.dart';

class DetailActuScreen extends StatefulWidget {
  DetailActuScreen({super.key, required this.report});

  Map<String, dynamic> report = <String, dynamic>{};

  @override
  State<DetailActuScreen> createState() => _DetailActuScreenState();
}

class _DetailActuScreenState extends State<DetailActuScreen> {
  String? place;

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
      List<Placemark> placemarks =
          await placemarkFromCoordinates(latitude, longitude);
      if (!mounted || placemarks.isEmpty) return;
      setState(() {
        place = placemarks.first.locality;
      });
    } catch (_) {
      // Géocodage indisponible : on garde "..."
    }
    // print(place);
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getPosition();

    // print(getPosition());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail'),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            height: 220,
            decoration: BoxDecoration(
              image: DecorationImage(
                fit: BoxFit.cover,
                image: NetworkImage(
                  "${Endpoints.baseUrl}/image/" + widget.report['image'],
                ),
              ),
            ),
          ),
          // Image.network(
          //   // 'assets/images/depotSauvage.jpeg',
          //   "http://10.0.2.2:8000/api/public/${widget.report['image']}",
          //   // widget.report['image'],
          // ),
          const SizedBox(
            height: 15,
          ),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Type de Signalement :',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 15,
                          fontWeight: FontWeight.w400)),
                  Text(widget.report['type'],
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 15,
                          fontWeight: FontWeight.w400))
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('localité :',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 15,
                          fontWeight: FontWeight.w400)),
                  Text(place ?? "...",
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 15,
                          fontWeight: FontWeight.w400)),
                ],
              ),
              const SizedBox(
                height: 20,
              ),
              Column(
                children: [
                  Text('Description :',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 15,
                          fontWeight: FontWeight.w400)),
                  const SizedBox(
                    height: 8,
                  ),
                  Text(
                      (widget.report['description'] ?? '').toString().trim().isEmpty
                          ? 'Aucune description'
                          : widget.report['description'].toString(),
                      textAlign: TextAlign.center,
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 15,
                          fontWeight: FontWeight.w400))
                ],
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006D33),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => DetailMapsScreen(
                            report: widget.report,
                          )),
                );
              },
              child: const Text(
                'voir carte',
                style: TextStyle(color: Colors.white),
              ))
        ],
      ),
    );
  }
}
