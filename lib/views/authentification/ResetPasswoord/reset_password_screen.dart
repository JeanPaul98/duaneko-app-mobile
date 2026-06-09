import 'package:dio/dio.dart';
import 'package:duaneko_2/views/authentification/sign_in_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quickalert/quickalert.dart';
import '../../../constants/constants.dart';
import '../../../constants/endpoints.dart';

class ResetPasswordScreen extends StatefulWidget {
  ResetPasswordScreen({super.key, required this.code});
  String code = "";

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  String password = '';
  String confirmPassword = '';
  final _formKey = GlobalKey<FormState>();
  late bool isVisible;
  late bool isVisibles;
  final TextEditingController _passwordEditingController =
      TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    isVisible = true;
    isVisibles = true;
  }

  void showAlert() {
    QuickAlert.show(
      title: "Changer Mot de passe",
      context: context,
      type: QuickAlertType.success,
      text: 'Mot de passe changé avec succés',
      confirmBtnColor: const Color(0xFF006D33),
    );
  }

  Future<void> changePassword() async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        });
    final dio = Dio();
    try {
      Response response = await dio.post("${Endpoints.baseUrl}/password/reset",
          data: {
            'code': widget.code,
            'password': _passwordEditingController.text,
            'password_confirmation': _passwordEditingController.text,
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
      if (response.statusCode == 200) {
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
    return SafeArea(
      child: Scaffold(
          appBar: AppBar(
            title: const Text('Changer votre mot de passe'),
          ),
          body: Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      obscureText: isVisible,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: _passwordEditingController,
                      showCursor: true,
                      onChanged: (value) {
                        password = value;
                      },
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
                                  color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          enabledBorder: OutlineInputBorder(
                              borderSide: const BorderSide(
                                  color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          hintText: '**********',
                          labelText: 'Password *',
                          hintStyle: const TextStyle(
                              fontSize: 14, color: Color(0xFF9BA2B1))),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'le champ ne doit pas etre vide';
                        }

                        return null;
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      showCursor: true,
                      onChanged: (value) => confirmPassword = value,
                      obscureText: isVisibles,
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
                              borderSide: const BorderSide(
                                  color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          hintText: '**********',
                          labelText: 'Confirmation Password *',
                          hintStyle: const TextStyle(
                              fontSize: 14, color: Color(0xFF9BA2B1))),
                      validator: (value) {
                        if (confirmPassword != password) {
                          return 'les deux mots de passes ne c\'orrespondent pas';
                        }

                        return null;
                      },
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        changePassword();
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
                      'valider',
                      style: GoogleFonts.roboto(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ))),
    );
  }
}
