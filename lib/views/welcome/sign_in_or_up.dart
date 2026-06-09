import 'package:duaneko_2/views/authentification/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/constants.dart';
import '../authentification/sign_up_screen.dart';

class SignInOrUp extends StatelessWidget {
  const SignInOrUp({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height,
                    decoration: BoxDecoration(
                        image: DecorationImage(
                      image: const AssetImage('assets/images/forest.jpg'),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                          Colors.black.withValues(alpha: 0.6), BlendMode.darken),
                    )),
                  ),
                  Positioned(
                    top: 115,
                    left: 125,
                    child: Image.asset('assets/images/logo.png'),
                  ),
                  Positioned(
                      top: 270,
                      left: 110,
                      child: Text(
                        'Bienvenue',
                        style: GoogleFonts.roboto(
                            color: Colors.white,
                            fontSize: 40,
                            fontWeight: FontWeight.w600),
                      )),
                  Positioned(
                    top: 420,
                    left: 63,
                    child: Column(
                      children: [
                        ElevatedButton(
                          onPressed: () => Get.to(const SignInScreen()),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            padding: const EdgeInsets.all(8.0),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.0)),
                            minimumSize: const Size(270, 59),
                          ),
                          child: Text(
                            'Connexion',
                            style: GoogleFonts.roboto(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(height: 50),
                        const HoverClass()
                      ],
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HoverClass extends StatefulWidget {
  const HoverClass({super.key});

  @override
  State<HoverClass> createState() => _HoverClassState();
}

class _HoverClassState extends State<HoverClass> {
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
        onPressed: () => Get.to(const SignUpScreen()),
        style: ElevatedButton.styleFrom(
          backgroundColor: isHover ? kPrimaryColor : Colors.transparent,
          side: BorderSide(
              width: 2, color: isHover ? kPrimaryColor : Colors.white),
          padding: const EdgeInsets.all(8.0),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(13.0)),
          minimumSize: const Size(270, 59),
        ),
        child: Text(
          'Inscription',
          style: GoogleFonts.roboto(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
