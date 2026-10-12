
import 'package:dio/dio.dart';
import 'package:duaneko_2/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_client.dart';
import 'authentification/sign_in_screen.dart';
import 'profile/statistiques_screen.dart';
import 'dart:convert';
import 'dart:core';
import 'package:shared_preferences/shared_preferences.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  Map<String, dynamic> userInfo = <String, dynamic>{};
  var timer;

  static const _cacheKey = 'user_info_cache';

  /// Affiche tout de suite le dernier profil connu, avant la réponse du serveur.
  Future<void> _loadCachedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || !mounted || userInfo.isNotEmpty) return;
      setState(() => userInfo = jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
  }

  Future<void> getUserConnect() async {
    try {
      Response response = await ApiClient.dio.get('/auth/me');

      if (!mounted) return;
      final user = response.data['user'] as Map<String, dynamic>;
      setState(() => userInfo = user);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(user));
    } on DioException catch (e) {
      debugPrint('Erreur /auth/me: ${e.response?.statusCode}');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCachedUser();
    getUserConnect();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              press: () async {
                await ApiClient.logout();
                (await SharedPreferences.getInstance()).remove(_cacheKey);
                if (!context.mounted) return;

                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SignInScreen()),
                );
              },
            ),
          ],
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
