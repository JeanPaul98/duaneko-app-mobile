import 'package:duaneko_2/views/welcome/sign_in_or_up.dart';
import 'package:duaneko_2/views/welcome/welcome_page_second.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/constants.dart';

class WelcomePageFirst extends StatelessWidget {
  const WelcomePageFirst({super.key});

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
                'assets/images/imagepoubeille.jpg',
                width: double.infinity,
                fit: BoxFit.cover,
              ),

              // ignore: avoid_unnecessary_containers
              Container(
                margin: const EdgeInsets.only(top: 30),
                // child: const Text(
                //   'Logo',
                //   style: TextStyle(color: Colors.white, fontSize: 30),
                // ),
                child: Image.asset('assets/images/logo.png'),
              ),
            ],
          ),
          Card(
              margin: const EdgeInsets.only(bottom: 18),
              elevation: 4,
              shadowColor: Colors.white, // Change this

              child: SizedBox(
                  width: 336,
                  height: 400,
                  child: Container(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 14),
                            child: Text(
                              'Bienvenue sur ...',
                              style: GoogleFonts.roboto(
                                  color: kPrimaryColor,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w500),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 14),
                            child: Text(
                              'Signalez les zones polluées de votre ville',
                              style: GoogleFonts.roboto(
                                color: Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 18, right: 215),
                            width: 82,
                            decoration: const BoxDecoration(
                                border: Border(
                                    top: BorderSide(
                                        color: Colors.black, width: 3))),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 18),
                            child: Text(
                              'Contribuez à assainir votre ville en partageant les photos des zones polluées(dépotoirs sauvages, caniveaux bouchés...).',
                              style: GoogleFonts.roboto(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          SizedBox(
                            width: 81,
                            height: 8,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  width: 25,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: kPrimaryColor,
                                  ),
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      color: Colors.white),
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 23),
                          Column(
                            children: [
                              ElevatedButton(
                                onPressed: () =>
                                    Get.to(const WelcomePageSecond()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: kPrimaryColor,
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(14.0)),
                                  minimumSize: const Size(180, 40),
                                ),
                                child: Text(
                                  'Suivant',
                                  style: GoogleFonts.roboto(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 5),
                              ElevatedButton(
                                onPressed: () => Get.to(const SignInOrUp()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                      width: 1, color: Colors.green),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(14.0)),
                                  minimumSize: const Size(180, 40),
                                ),
                                child: Text(
                                  'Démarrer',
                                  style: GoogleFonts.roboto(
                                      color: kPrimaryColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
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
