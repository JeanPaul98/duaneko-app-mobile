import 'package:duaneko_2/views/welcome/sign_in_or_up.dart';
import 'package:duaneko_2/views/welcome/welcome_page_first.dart';
import 'package:duaneko_2/views/welcome/welcome_page_third.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../constants/constants.dart';

class WelcomePageSecond extends StatelessWidget {
  const WelcomePageSecond({super.key});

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
                'assets/images/ordure.png',
                width: double.infinity,
                fit: BoxFit.cover,
              ),
              Container(
                margin: const EdgeInsets.only(top: 40),
                child: Image.asset('assets/images/logo.png'),
              ),
            ],
          ),
          Card(
              margin: const EdgeInsets.only(bottom: 10),
              elevation: 4,
              shadowColor: Colors.white,
              child: SizedBox(
                  width: 336,
                  height: 400,
                  child: Container(
                      padding: const EdgeInsets.all(22.0),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 14),
                            child: Text(
                              'Participez aux actions de nettoyage',
                              style: GoogleFonts.roboto(
                                color: Colors.black,
                                fontSize: 20,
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
                            margin: const EdgeInsets.only(top: 21),
                            child: Text(
                              'Recevez des notifications pour participer aux actions de nettoyage.',
                              style: GoogleFonts.roboto(
                                  color: Colors.black,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(top: 31),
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
                                      color: Colors.white),
                                ),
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
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          Column(
                            children: [
                              Container(
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  children: [
                                    ElevatedButton(
                                      onPressed: () =>
                                          Get.to(const WelcomePageFirst()),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(0xFFF9F9FB),
                                        side: const BorderSide(
                                            width: 1,
                                            color: const Color(0xFFA6B3B4)),
                                        padding: const EdgeInsets.all(13.0),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(13.0)),
                                        minimumSize: const Size(130, 10),
                                      ),
                                      child: Text(
                                        'Précédent',
                                        style: GoogleFonts.roboto(
                                            color: Colors.black45,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Get.to(const WelcomePageThird()),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: kPrimaryColor,
                                        padding: const EdgeInsets.all(13.0),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(13.0)),
                                        minimumSize: const Size(130, 10),
                                      ),
                                      child: Text(
                                        'Suivant',
                                        style: GoogleFonts.roboto(
                                            color: Colors.white,
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () => Get.to(const SignInOrUp()),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                      width: 1, color: Colors.green),
                                  padding: const EdgeInsets.all(13.0),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(13.0)),
                                  minimumSize: const Size(270, 10),
                                ),
                                child: Text(
                                  'Démarrer',
                                  style: GoogleFonts.roboto(
                                      color: kPrimaryColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold),
                                ),
                              )
                            ],
                          ),
                        ],
                      ))))
        ]),
      ),
    ));
  }
}
