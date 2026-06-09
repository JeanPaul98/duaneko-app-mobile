import 'package:dio/dio.dart';
import 'package:duaneko_2/views/authentification/ResetPasswoord/code_verification.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quickalert/models/quickalert_type.dart';
import 'package:quickalert/widgets/quickalert_dialog.dart';

import '../../../constants/constants.dart';
import '../../../constants/endpoints.dart';

class SendMail extends StatefulWidget {
  const SendMail({super.key});

  @override
  State<SendMail> createState() => _SendMailState();
}

class _SendMailState extends State<SendMail> {
  final _formKey = GlobalKey<FormState>();
  String email = '';
  final TextEditingController _emailEditingController = TextEditingController();

  void showAlertError() {
    QuickAlert.show(
      title: "Email Verification",
      context: context,
      type: QuickAlertType.error,
      text: 'Veuillez vérifier l\'écriture de votre mail',
      confirmBtnColor: const Color(0xFF006D33),
    );
  }

  void showAlert() {
    QuickAlert.show(
      title: "Email Verification",
      context: context,
      type: QuickAlertType.success,
      text: 'Veuillez vérifier le code d\'activation',
      confirmBtnColor: const Color(0xFF006D33),
    );
  }

  Future<void> sendMail() async {
    showDialog(
        context: context,
        builder: (context) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        });
    final dio = Dio();
    try {
      Response response = await dio.post("${Endpoints.baseUrl}/password/email",
          data: {
            'email': _emailEditingController.text,
          },
          options: Options(
              followRedirects: false,
              validateStatus: (status) => true,
              headers: {
                'Content-type': 'application/json',
                'Accept': 'application/json',
              }));
      if (response.statusCode == 200) {
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const CodeVerification()));
        showAlert();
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
        title: Text('Veuillez renseigner votre mail'),
      ),
      body: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: TextFormField(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  controller: _emailEditingController,
                  showCursor: true,
                  onChanged: (value) {
                    email = value;
                  },
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                      focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: kPrimaryColor, width: 1),
                          borderRadius: BorderRadius.circular(15.0)),
                      enabledBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: kPrimaryColor, width: 1),
                          borderRadius: BorderRadius.circular(15.0)),
                      hintText: 'kilawate@gmail.com',
                      labelText: 'Email *',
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
                    sendMail();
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
          )),
    ));
  }
}
