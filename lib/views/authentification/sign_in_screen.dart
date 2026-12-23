import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

import '../../constants/endpoints.dart';
import '../../services/api_client.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/phone_number_field.dart';
import '../home_screen.dart';
import 'ResetPasswoord/send_mail.dart';
import 'sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final PhoneNumberController _phoneController = PhoneNumberController();
  final TextEditingController _passwordController = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      final response = await Dio().post(
        '${Endpoints.baseUrl}/auth/login',
        data: {
          'phone_number': _phoneController.fullNumber,
          'password': _passwordController.text,
        },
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

      if (response.statusCode == 200 && response.data['success'] == true) {
        await ApiClient.saveToken(response.data['access_token']);
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
        return;
      }

      showAppDialog(
        context,
        title: context.l10n.error,
        message: response.statusCode == 403
            ? context.l10n.accountInactive
            : context.l10n.wrongCredentials,
      );
    } on DioException catch (e) {
      if (!mounted) return;
      debugPrint('Erreur connexion: $e');
      showAppDialog(
        context,
        title: context.l10n.error,
        message:
            e.type == DioExceptionType.connectionError ||
                e.type == DioExceptionType.connectionTimeout
            ? context.l10n.serverUnreachable
            : context.l10n.genericError,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AuthScaffold(
      title: context.l10n.signInTitle,
      subtitle: context.l10n.signInSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhoneNumberField(controller: _phoneController),
              const SizedBox(height: 20),
              AppPasswordField(
                label: context.l10n.password,
                controller: _passwordController,
                validator: (value) => (value == null || value.isEmpty)
                    ? context.l10n.requiredField
                    : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SendMail()),
                  ),
                  child: Text(context.l10n.forgotPassword),
                ),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: context.l10n.signInButton,
                loading: _loading,
                onPressed: _signIn,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.noAccountYet,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignUpScreen(),
                      ),
                    ),
                    child: Text(context.l10n.signUpLink),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
