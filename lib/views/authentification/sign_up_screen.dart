import 'package:dio/dio.dart';
import 'package:duaneko_2/views/authentification/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';
import '../../constants/constants.dart';
import '../../constants/endpoints.dart';
import '../welcome/sign_in_or_up.dart';

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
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
                  top: 50,
                  left: 12,
                  child: IconButton(
                      onPressed: (() => Get.to(SignInOrUp())),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 41,
                      )),
                ),
                Positioned(
                  top: 15,
                  left: 120,
                  child: Image.asset('assets/images/logo.png'),
                ),
              ],
            ),
            Card(
              elevation: 6,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(25))),
              shadowColor: Colors.white,
              child: SizedBox(
                width: 350,
                height: 610,
                child: Container(
                  padding: const EdgeInsets.all(11.0),
                  child: Column(
                    children: const [
                      formulaire_inscription(),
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

class formulaire_inscription extends StatefulWidget {
  const formulaire_inscription({super.key});

  @override
  State<formulaire_inscription> createState() => _formulaire_inscriptionState();
}

class _formulaire_inscriptionState extends State<formulaire_inscription> {
  String first_name = '';
  String last_name = '';
  String email = '';
  String telephone = '';
  String password = '';
  String confirmPassword = '';

  final TextEditingController textEditName = TextEditingController();
  final TextEditingController textEditingPassword = TextEditingController();
  final TextEditingController textEditPhoneNumber = TextEditingController();
  final TextEditingController textEditFirstName = TextEditingController();
  final TextEditingController textEditEmail = TextEditingController();

  late bool isVisible;
  bool isVisibles = true;

  bool isEmailCorrcet = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isVisible = true;
    isVisibles = true;
  }

  final _formKey = GlobalKey<FormState>();
  void showAlert() {
    QuickAlert.show(
      title: "Inscription",
      context: context,
      type: QuickAlertType.success,
      text: 'Inscription réussie avec succés!',
      confirmBtnColor: const Color(0xFF006D33),
    );
  }

  Future<void> signUp() async {
    final dio = Dio();
    try {
      var response = await dio.post('${Endpoints.baseUrl}/auth/register',
          data: {
            'first_name': textEditFirstName.text,
            'last_name': textEditName.text,
            'email': textEditEmail.text,
            'phone_number': textEditPhoneNumber.text,
            'password': textEditingPassword.text,
            'password_confirmation': textEditingPassword.text,
          },
          options: Options(
              followRedirects: false,
              validateStatus: (status) {
                return status! < 500;
              },
              headers: {
                'Content-type': 'application/json',
                'Accept': 'application/json',
              }));
      if (response.statusCode == 201) {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => SignInScreen()));
        showAlert();
      } else {
        Navigator.of(context).pop();
      }
    } on DioException catch (e) {
      print('Erreur:$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Form(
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
                      'Prenom',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF38385E),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                      margin: const EdgeInsets.only(top: 5),
                      height: 50,
                      width: 264,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: textform(),
                      )),
                ],
              ),
              const SizedBox(
                height: 10.0,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    child: Text(
                      'Nom',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF38385E),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    height: 50,
                    width: 264,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: textformName(),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10.0,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    child: Text(
                      'Email',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF38385E),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    height: 50,
                    width: 264,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: textformEmail(),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10.0,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    child: Text(
                      'Telephone',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF38385E),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    height: 50,
                    width: 264,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: textforms(),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10.0,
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
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    height: 50,
                    width: 264,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: formpass(),
                    ),
                  ),
                  const SizedBox(
                    height: 13.0,
                  ),
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    child: Text(
                      'Confirmer Mot de Passe',
                      style: GoogleFonts.roboto(
                          color: const Color(0xFF38385E),
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 5),
                    height: 50,
                    width: 264,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: textforPassword(),
                    ),
                  ),
                  const SizedBox(
                    height: 17.0,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        signUp();
                        // ScaffoldMessenger.of(context)
                        //     .showSnackBar(const SnackBar(
                        //   padding: EdgeInsets.all(12),
                        //   backgroundColor: kPrimaryColor,
                        //   content: Text('Inscription réussie avec succés!'),
                        //   duration: Duration(seconds: 2),
                        // ));
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //       builder: (context) => const SignInScreen()),
                        // );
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
                      'Inscription',
                      style: GoogleFonts.roboto(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ],
          )),
    );
  }

  TextFormField formpass() {
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: textEditingPassword,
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
            borderSide: const BorderSide(color: kPrimaryColor, width: 1),
            borderRadius: BorderRadius.circular(15.0)),
        enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: kPrimaryColor, width: 1),
            borderRadius: BorderRadius.circular(15.0)),
        hintText: 'Your password',
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9BA2B1)),
        // border: InputBorder.none,
      ),
      obscureText: isVisible,
      validator: (value) {
        if (value == null || value.length < 6) {
          return 'le mot de passe doit contenir au moins 6 caractéres';
        }

        return null;
      },
      onChanged: (value) => password = value,
    );
  }

  TextFormField textforPassword() {
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
          suffixIcon: IconButton(
            color: kPrimaryColor,
            onPressed: () {
              setState(() {
                isVisibles = !isVisibles;
              });
            },
            icon: isVisibles
                ? const Icon(Icons.visibility)
                : const Icon(Icons.visibility_off),
          ),
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          hintText: 'Confirm password',
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9BA2B1))),
      obscureText: isVisibles,
      validator: (value) {
        if (confirmPassword != password) {
          return 'les deux mots de passent ne c\'orrespondent pas';
        }

        return null;
      },
      onChanged: (value) => confirmPassword = value,
    );
  }

  TextFormField textformName() {
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: textEditName,
      showCursor: true,
      onChanged: (value) {
        last_name = value;
      },
      keyboardType: TextInputType.name,
      decoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          hintText: 'kilawate',
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9BA2B1))),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'le champ ne doit pas etre vide';
        }

        return null;
      },
    );
  }

  TextFormField textformEmail() {
    return TextFormField(
      autovalidateMode: AutovalidateMode.onUserInteraction,
      controller: textEditEmail,
      showCursor: true,
      onChanged: (value) {
        email = value;
      },
      keyboardType: TextInputType.emailAddress,
      decoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          hintText: 'kilawate@gmail.com',
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9BA2B1))),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'le champ ne doit pas etre vide';
        }

        return null;
      },
    );
  }

  TextFormField textform() {
    return TextFormField(
      keyboardType: TextInputType.text,
      controller: textEditFirstName,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          hintText: 'E.g. John Smith',
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9BA2B1))),
      validator: (value) {
        if (value!.isEmpty) {
          return 'le champ ne doit pas etre vide';
        }
        return null;
      },
      onChanged: (value) => first_name = value,
    );
  }

  TextFormField textforms() {
    return TextFormField(
      keyboardType: TextInputType.phone,
      controller: textEditPhoneNumber,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(
          focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          enabledBorder: OutlineInputBorder(
              borderSide: const BorderSide(color: kPrimaryColor, width: 1),
              borderRadius: BorderRadius.circular(15.0)),
          hintText: '+22377887888',
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFF9BA2B1))),
      validator: (value) {
        if (value!.isEmpty) {
          return 'le champ ne doit pas etre vide';
        }
        return null;
      },
      onChanged: (value) => first_name = value,
    );
  }
}
