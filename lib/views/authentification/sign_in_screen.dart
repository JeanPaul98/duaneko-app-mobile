import 'package:dio/dio.dart';
import 'package:duaneko_2/views/authentification/ResetPasswoord/send_mail.dart';
import 'package:duaneko_2/constants/endpoints.dart';
import 'package:duaneko_2/views/authentification/sign_up_screen.dart';
import 'package:duaneko_2/views/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../../constants/constants.dart';
import '../welcome/sign_in_or_up.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      var sharedPreference = await SharedPreferences.getInstance();
      var tok = sharedPreference.getString('access_token');
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Image.asset(
                  'assets/images/backgroundgreens.png',
                  width: double.infinity,
                  color: kPrimaryColor,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 60,
                  left: 12,
                  child: IconButton(
                      onPressed: (() => Get.to(const SignInOrUp())),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 41,
                      )),
                ),
                Positioned(
                  top: 30,
                  left: 120,
                  child: Image.asset('assets/images/logo.png'),
                ),
              ],
            ),
            Card(
              margin: const EdgeInsets.only(top: 35),
              elevation: 6,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25))),
              shadowColor: Colors.white,
              child: SizedBox(
                width: 310,
                height: 435,
                child: Container(
                  margin: const EdgeInsets.only(top: 18),
                  padding: const EdgeInsets.all(30.0),
                  child: Column(
                    children: const [
                      fomulaire_connexion(),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    ));
  }
}

class fomulaire_connexion extends StatefulWidget {
  // final VoidCallback onClickedSignUp;
  const fomulaire_connexion({super.key});

  @override
  State<fomulaire_connexion> createState() => _fomulaire_connexionState();
}

class _fomulaire_connexionState extends State<fomulaire_connexion> {
  String phone_number = '';
  String password = '';
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _textEditingController = TextEditingController();
  final TextEditingController _textEditingPassword = TextEditingController();
  SharedPreferences? sharedPreferences;
  bool isEmailCorrcet = false;
  bool isUserLoggedIn = false;
  late bool isVisible;
  String? token;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    initSharedPref();
    isVisible = true;
  }

  void initSharedPref() async {
    sharedPreferences = await SharedPreferences.getInstance();
  }

  Future<void> signUp() async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        });
    final dio = Dio();
    try {
      var response = await dio.post('${Endpoints.baseUrl}/auth/login',
          data: {
            'phone_number': _textEditingController.text,
            'password': _textEditingPassword.text,
          },
          options: Options(
              followRedirects: false,
              validateStatus: (status) => true,
              headers: {
                'Content-type': 'application/json',
                'Accept': 'application/json',
              }));

      if (response.statusCode == 200) {
        Navigator.of(context).pop();
        if (response.data['success'] == true) {
          print(response.data['message']);
          var mytoken = response.data['access_token'];
          sharedPreferences!.setString('access_token', mytoken);

          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const HomeScreen()));
        }
      }

      if (response.data['success'] == false) {
        Navigator.of(context).pop();

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          padding: EdgeInsets.all(12),
          backgroundColor: Colors.red,
          content: Text('Téléphone ou mot de passe incorrect'),
          duration: Duration(seconds: 5),
        ));
        print(response.data['message']);
      }
    } on DioException catch (e) {
      print('Erreur:$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
        key: _formKey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  child: Text(
                    'Telephone',
                    style: GoogleFonts.roboto(
                        color: const Color(0xFF38385E),
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 13),
                  height: 50,
                  width: 264,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: TextFormField(
                      keyboardType: TextInputType.phone,
                      controller: _textEditingController,
                      showCursor: true,
                      onChanged: (value) {
                        phone_number = value;
                      },
                      decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          hintText: '+21277888765',
                          hintStyle: const TextStyle(
                              fontSize: 14, color: Color(0xFF9BA2B1))),
                      validator: (value) {
                        if (isEmailCorrcet == false) {
                          if (value == null || value.isEmpty) {
                            return 'le champ ne doit pas etre vide';
                          }
                        }
                        return null;
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 45.0,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(left: 6),
                  child: Text(
                    'Mot de Passe',
                    style: GoogleFonts.roboto(
                        color: const Color(0xFF38385E),
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(top: 13),
                  height: 50,
                  width: 264,
                  child: TextFormField(
                    controller: _textEditingPassword,
                    decoration: InputDecoration(
                        suffixIcon: IconButton(
                          color: kPrimaryColor,
                          onPressed: () {
                            setState(() {
                              isVisible = !isVisible;
                            });
                          },
                          icon: isVisible
                              ? const Icon(Icons.visibility)
                              : const Icon(Icons.visibility_off),
                        ),
                        focusedBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                              color: kPrimaryColor,
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(15.0)),
                        enabledBorder: OutlineInputBorder(
                            borderSide: const BorderSide(
                                color: kPrimaryColor, width: 1),
                            borderRadius: BorderRadius.circular(15.0)),
                        hintText: 'Your password',
                        border: InputBorder.none,
                        hintStyle: const TextStyle(
                            fontSize: 13, color: Color(0xFF9BA2B1))),
                    obscureText: isVisible,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'le champ ne doit pas etre vide';
                      }

                      return null;
                    },
                    onChanged: (value) => password = value,
                  ),
                ),
                Container(
                  height: 26,
                  margin: const EdgeInsets.only(right: 7),
                  alignment: Alignment.bottomRight,
                  child: GestureDetector(
                    onTap: (() {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SendMail()));
                    }),
                    child: Text('Mot de passe oublié ?',
                        style: GoogleFonts.roboto(
                            color: Colors.black,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      signUp();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    padding: const EdgeInsets.all(8.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0)),
                    minimumSize: const Size(264, 50),
                  ),
                  child: Text(
                    'Connexion',
                    style: GoogleFonts.roboto(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(
                  height: 6,
                ),
                const SizedBox(
                  height: 3,
                ),
                SignUpOption()
              ],
            ),
          ],
        ));
  }

  Row SignUpOption() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Vous n\'avez pas de Compte ?   ',
            style: GoogleFonts.roboto(
                color: Colors.black,
                fontSize: 10,
                fontWeight: FontWeight.bold)),
        GestureDetector(
          onTap: (() {
            Navigator.push(context,
                MaterialPageRoute(builder: (context) => const SignUpScreen()));
          }),
          child: Text('Inscrivez-vous',
              style: GoogleFonts.roboto(
                  decoration: TextDecoration.underline,
                  color: kPrimaryColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        )
      ],
    );
  }

  void getUserConnect() async {
    final dio = Dio();
    try {
      var response = await dio.get('${Endpoints.baseUrl}/auth/me',
          options: Options(
              followRedirects: false,
              validateStatus: (status) => true,
              headers: {
                'Authorization': token,
                'Content-type': 'application/json',
                'Accept': 'application/json',
              }));

      print(response);
      if (response.statusCode == 200) {
        if (response.data['success'] == true) {
          // print(response.data['access_token']);
        }
      }
    } on DioException catch (e) {
      print('Erreur:${e.response!.data}');
    }
  }
}
