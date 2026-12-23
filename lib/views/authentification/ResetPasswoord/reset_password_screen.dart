import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../l10n/l10n.dart';

import '../../../services/api_client.dart';
import '../../../widgets/app_widgets.dart';
import '../sign_in_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.email,
    required this.code,
  });

  final String email;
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
      final response = await ApiClient.dio.post(
        '/password/reset',
        data: {
          'email': widget.email,
          'code': widget.code,
          'password': _passwordController.text,
          'password_confirmation': _passwordController.text,
        },
        options: Options(
          extra: {'auth': false},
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
          title: context.l10n.resetSuccessTitle,
          message: context.l10n.resetSuccessMessage,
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
          title: context.l10n.resetFailedTitle,
          message: context.l10n.resetFailedMessage,
        );
      }
    } on DioException catch (e) {
      debugPrint('Erreur changement mot de passe: $e');
      if (mounted) {
        showAppDialog(
          context,
          title: context.l10n.connectionFailed,
          message: context.l10n.serverUnreachableRetry,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: context.l10n.newPasswordTitle,
      subtitle: context.l10n.newPasswordSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppPasswordField(
                label: context.l10n.newPasswordTitle,
                controller: _passwordController,
                validator: (value) =>
                    (value ?? '').length < 6 || value!.length > 20
                    ? context.l10n.errPasswordRange
                    : null,
              ),
              const SizedBox(height: 20),
              AppPasswordField(
                label: context.l10n.confirmPassword,
                controller: _confirmController,
                validator: (value) => value != _passwordController.text
                    ? context.l10n.passwordsMismatch
                    : null,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: context.l10n.changePassword,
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
