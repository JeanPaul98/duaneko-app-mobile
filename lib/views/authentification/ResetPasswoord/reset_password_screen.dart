import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../constants/endpoints.dart';
import '../../../widgets/app_widgets.dart';
import '../sign_in_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.code});

  final String code;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final response = await Dio().post(
        '${Endpoints.baseUrl}/password/reset',
        data: {
          'code': widget.code,
          'password': _passwordController.text,
          'password_confirmation': _passwordController.text,
        },
        options: Options(
          followRedirects: false,
          validateStatus: (status) => status! < 500,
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
          title: 'Mot de passe modifié',
          message:
              'Votre mot de passe a été changé. Vous pouvez vous connecter.',
          success: true,
        );
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const SignInScreen()),
          (route) => route.isFirst,
        );
      } else {
        showAppDialog(
          context,
          title: 'Échec',
          message:
              'Le mot de passe n\'a pas pu être changé. Le code a peut-être expiré.',
        );
      }
    } on DioException catch (e) {
      debugPrint('Erreur changement mot de passe: $e');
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
      title: 'Nouveau mot de passe',
      subtitle: 'Choisissez un mot de passe sécurisé pour votre compte.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPasswordField(
                label: 'Nouveau mot de passe',
                controller: _passwordController,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Champ obligatoire'
                    : null,
              ),
              const SizedBox(height: 20),
              AppPasswordField(
                label: 'Confirmer le mot de passe',
                controller: _confirmController,
                validator: (value) => value != _passwordController.text
                    ? 'Les mots de passe ne correspondent pas'
                    : null,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: 'Changer le mot de passe',
                loading: _loading,
                onPressed: _changePassword,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
