import 'package:duaneko_2/constants/constants.dart';
import 'package:duaneko_2/views/welcome/sign_in_or_up.dart';
import 'package:duaneko_2/views/welcome/welcome_page_second.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import 'package:google_fonts/google_fonts.dart';

class WelcomePageThird extends StatelessWidget {
  const WelcomePageThird({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      body: SingleChildScrollView(
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Image.asset(
                'assets/images/Winner.png',
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Container(
                margin: const EdgeInsets.only(top: 40),
                child: Image.asset('assets/images/logo.png'),

                // child: Image.asset('images/logo.png'),
              ),
            ],
          ),
          Card(
              margin: const EdgeInsets.only(bottom: 10),
              elevation: 6,
              shadowColor: Colors.white, // Change this

              child: SizedBox(
                  width: 336,
                  height: 370,
                  child: Container(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 13, right: 24),
                            child: Text(
                              'Recevez des récompenses',
                              style: GoogleFonts.roboto(
                                color: Colors.black,
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 28, right: 215),
                            width: 82,
                            decoration: const BoxDecoration(
                                border: Border(
                                    top: BorderSide(
                                        color: Colors.black, width: 3))),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 28),
                            child: Text(
                              'Faites un bon tri et vous serez récompenser. Il vous suffit de respecter les consignes de tri.',
                              style: GoogleFonts.roboto(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 28),
                            width: 81,
                            height: 8,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: Colors.white,
                                  ),
                                ),
                                Container(
                                  width: 25,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: kPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),
                          Column(
                            children: [
                              Container(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    Hover_Class(),
                                    hoverClass(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ))))
        ]),
      ),
    ));
  }
}

MouseRegion hoverClass() {
  return MouseRegion(
    child: ElevatedButton(
      onPressed: () => Get.to(SignInOrUp()),
      style: ElevatedButton.styleFrom(
        backgroundColor: kPrimaryColor,
        padding: const EdgeInsets.all(13.0),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.0)),
        minimumSize: const Size(130, 10),
      ),
      child: Text(
        'Démarrer',
        style: GoogleFonts.roboto(
            color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
      ),
    ),
  );
}

class Hover_Class extends StatefulWidget {
  const Hover_Class({super.key});

  @override
  State<Hover_Class> createState() => _Hover_ClassState();
}

class _Hover_ClassState extends State<Hover_Class> {
  var isHover = false;
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        setState(() {
          isHover = true;
        });
      },
      onExit: (event) {
        setState(() {
          isHover = false;
        });
      },
      child: ElevatedButton(
        onPressed: () => Get.to(WelcomePageSecond()),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF9F9FB),
          side: BorderSide(
              width: 1, color: isHover ? kPrimaryColor : Color(0xFFA6B3B4)),
          padding: const EdgeInsets.all(13.0),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.0)),
          minimumSize: const Size(130, 10),
        ),
        child: Text(
          'Précédent',
          style: GoogleFonts.roboto(
              color: Colors.black45, fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
