import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MyAccountScreen extends StatelessWidget {
  MyAccountScreen({super.key, required this.userInfo});
  Map<String, dynamic> userInfo = <String, dynamic>{};

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 70,
            child: Card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Nom Complet :',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 20,
                          fontWeight: FontWeight.w400)),
                  Text(
                      "${userInfo['first_name']}"
                      ' '
                      "${userInfo['last_name']}",
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 20,
                          fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          SizedBox(
            height: 70,
            child: Card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Text('Telephone :',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 20,
                          fontWeight: FontWeight.w400)),
                  Text("${userInfo['phone_number']}",
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF000000),
                          fontSize: 20,
                          fontWeight: FontWeight.w400)),
                ],
              ),
            ),
          ),
        ],
      ),
    ));
  }
}
