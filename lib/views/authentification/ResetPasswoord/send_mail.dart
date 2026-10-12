import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../constants/endpoints.dart';
import '../../../widgets/app_widgets.dart';
import 'code_verification.dart';

class SendMail extends StatefulWidget {
  const SendMail({super.key});

  @override
  State<SendMail> createState() => _SendMailState();
}

class _SendMailState extends State<SendMail> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _sendMail() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final response = await Dio().post(
        '${Endpoints.baseUrl}/password/email',
        data: {'email': _emailController.text.trim()},
        options: Options(
          followRedirects: false,
          validateStatus: (status) => true,
          headers: {
            'Content-type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      );
      if (!mounted) return;

      if (response.statusCode == 200) {
        await showAppDialog(
          context,
          title: 'Code envoyé',
          message: "Un code d'activation vient de vous être envoyé par e-mail.",
          success: true,
        );
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CodeVerification()),
        );
      } else {
        showAppDialog(
          context,
          title: 'E-mail introuvable',
          message: "Veuillez vérifier l'écriture de votre e-mail.",
        );
      }
    } on DioException catch (e) {
      debugPrint('Erreur envoi e-mail: $e');
      if (mounted) {
        showAppDialog(
          context,
          title: 'Connexion impossible',
          message: 'Impossible de joindre le serveur. Réessayez plus tard.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Mot de passe oublié',
      subtitle:
          'Saisissez votre adresse e-mail, nous vous enverrons un code pour réinitialiser votre mot de passe.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'E-mail',
                hint: 'nom@exemple.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Champ obligatoire'
                    : null,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'Envoyer le code',
                loading: _loading,
                onPressed: _sendMail,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
