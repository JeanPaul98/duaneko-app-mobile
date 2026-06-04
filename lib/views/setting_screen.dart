import 'dart:async';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:duaneko_2/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/endpoints.dart';
import 'authentification/sign_in_screen.dart';
import 'profile/notification_screen.dart';
import 'profile/statistiques_screen.dart';
import 'dart:core';
import 'package:shared_preferences/shared_preferences.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({Key? key}) : super(key: key);

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  String token = '';
  SharedPreferences? sharedPreferences;

  Map<String, dynamic> userInfo = <String, dynamic>{};
  var timer;

  void logOut() async {
    final dio = Dio();
    try {
      await dio.post('${Endpoints.baseUrl}/auth/logout',
          options: Options(
              followRedirects: false,
              validateStatus: (status) => true,
              headers: {
                'Content-type': 'application/json',
                'Accept': 'application/json',
              }));
    } on DioError catch (e) {
      print('Erreur:$e');
    }
  }

  void getUserConnect() async {
    final dio = Dio();

    dio.options.headers["Authorization"] = "Bearer $token";
    try {
      Response response = await dio.get(
        '${Endpoints.baseUrl}/auth/me',
      );

      setState(() {
        userInfo = response.data['user'] as Map<String, dynamic>;

        print(userInfo);
      });
    } on DioError catch (e) {
      print('Erreur:${e.response!.data}');
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      sharedPreferences = await SharedPreferences.getInstance();
      token = sharedPreferences!.getString('access_token')!;

        getUserConnect();

    });
  }



  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          leading: Container(),
          title: const Text("Paramètres"),
        ),
        body: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 20),
              child: const SizedBox(
                height: 115,
                width: 115,
                child: Icon(
                  Icons.account_circle,
                  color: kPrimaryColor,
                  size: 125,
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(
                Icons.person,
                color: kPrimaryColor,
              ),
              const SizedBox(
                width: 7,
              ),
              Text(
                  "${userInfo['first_name'] ?? ""}"
                  ' '
                  "${userInfo['last_name'] ?? ""}",
                  style: GoogleFonts.roboto(
                      color: const Color(0xFF000000),
                      fontSize: 20,
                      fontWeight: FontWeight.w400)),
            ]),
            const SizedBox(
              height: 15,
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(
                Icons.phone,
                color: kPrimaryColor,
              ),
              const SizedBox(
                width: 7,
              ),
              Text("${userInfo['phone_number'] ?? ""}",
                  style: GoogleFonts.roboto(
                      color: const Color(0xFF000000),
                      fontSize: 20,
                      fontWeight: FontWeight.w400)),
            ]),
            const SizedBox(
              height: 20,
            ),
            ProfileMenu(
              icon: Icon(Icons.bar_chart),
              text: 'Statistiques',
              press: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const StatistiquesScreen()),
                );
              },
            ),
            ProfileMenu(
              icon: const Icon(Icons.change_circle),
              text: 'Changer Compte',
              press: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignInScreen()),
                );
              },
            ),
            ProfileMenu(
              icon: const Icon(Icons.logout),
              text: 'Deconnexion',
              press: () {
                logOut();
                sharedPreferences!.remove('access_token');

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignInScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.text,
    required this.icon,
    required this.press,
  });
  final String text;
  final Icon icon;
  final VoidCallback press;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: ElevatedButton(
          onPressed: press,
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(15),
                child: icon,
              ),
              const SizedBox(
                width: 20,
              ),
              Expanded(
                  child: Text(
                text,
                style: const TextStyle(color: Colors.black),
              )),
              const Icon(
                Icons.arrow_forward_ios,
                color: Colors.black,
              ),
            ],
          )),
    );
  }
}
