import 'package:dio/dio.dart';
import 'package:duaneko_2/views/authentification/ResetPasswoord/reset_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quickalert/quickalert.dart';

import '../../../constants/constants.dart';
import '../../../constants/endpoints.dart';

class CodeVerification extends StatefulWidget {
  const CodeVerification({super.key});

  @override
  State<CodeVerification> createState() => _CodeVerificationState();
}

class _CodeVerificationState extends State<CodeVerification> {
  final _formKey = GlobalKey<FormState>();
  String code = '';
  final TextEditingController _codeEditingController = TextEditingController();

  void showAlertError() {
    QuickAlert.show(
      title: "Code Verification",
      context: context,
      type: QuickAlertType.error,
      text: 'Veuillez vérifier l\'écriture de votre code',
      confirmBtnColor: const Color(0xFF006D33),
    );
  }

  Future<void> sendCode() async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        });
    final dio = Dio();
    try {
      Response response = await dio.post(
          "${Endpoints.baseUrl}/password/code/check",
          data: {
            'code': _codeEditingController.text,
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

        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ResetPasswordScreen(
                      code: _codeEditingController.text,
                    )));
      } else {
        Navigator.of(context).pop();
        showAlertError();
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
            title: const Text('Code de validation'),
          ),
          body: Form(
              key: _formKey,
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: TextFormField(
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      controller: _codeEditingController,
                      showCursor: true,
                      onChanged: (value) {
                        code = value;
                      },
                      decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          enabledBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: kPrimaryColor, width: 1),
                              borderRadius: BorderRadius.circular(15.0)),
                          hintText: '44673',
                          labelText: 'Code *',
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
                  const SizedBox(
                    height: 15,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        sendCode();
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
