import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../constants/endpoints.dart';
import '../../../widgets/app_widgets.dart';
import 'reset_password_screen.dart';

class CodeVerification extends StatefulWidget {
  const CodeVerification({super.key});

  @override
  State<CodeVerification> createState() => _CodeVerificationState();
}

class _CodeVerificationState extends State<CodeVerification> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final response = await Dio().post(
        '${Endpoints.baseUrl}/password/code/check',
        data: {'code': _codeController.text.trim()},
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
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResetPasswordScreen(code: _codeController.text.trim()),
          ),
        );
      } else {
        showAppDialog(
          context,
          title: 'Code invalide',
          message: "Veuillez vérifier l'écriture de votre code.",
        );
      }
    } on DioException catch (e) {
      debugPrint('Erreur vérification code: $e');
      if (mounted) {
        showAppDialog(
          context,
          title: 'Erreur',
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
      title: 'Code de validation',
      subtitle: "Entrez le code reçu par e-mail pour continuer.",
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: 'Code',
                hint: '44673',
                controller: _codeController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 8,
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Champ obligatoire'
                    : null,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'Valider',
                loading: _loading,
                onPressed: _sendCode,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
