import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';

import '../../constants/endpoints.dart';
import '../../widgets/app_widgets.dart';
import '../../widgets/phone_number_field.dart';
import 'sign_in_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final PhoneNumberController _phoneController = PhoneNumberController();

  bool _submitting = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // Traduit les erreurs de validation Laravel (422) en messages lisibles.
  String _validationMessage(Map errors) {
    final messages = {
      'phone_number': context.l10n.errPhoneTaken,
      'email': context.l10n.errEmailInvalid,
      'password': context.l10n.errPasswordRange,
      'first_name': context.l10n.errFirstNameRange,
      'last_name': context.l10n.errLastNameRequired,
    };
    return errors.keys
        .map((field) => messages[field] ?? (errors[field] as List).first)
        .join('\n');
  }

  void _showError(String message) => showAppDialog(
    context,
    title: context.l10n.signUpFailedTitle,
    message: message,
  );

  Future<void> _signUp() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);

    try {
      final response = await Dio().post(
        '${Endpoints.baseUrl}/auth/register',
        data: {
          'first_name': _firstNameController.text.trim(),
          'last_name': _lastNameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone_number': _phoneController.fullNumber,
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
      if (response.statusCode == 201) {
        await showAppDialog(
          context,
          title: context.l10n.signUpSuccessTitle,
          message: context.l10n.signUpSuccessMessage,
          success: true,
        );
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const SignInScreen()),
        );
      } else if (response.statusCode == 422 && response.data['errors'] is Map) {
        _showError(_validationMessage(response.data['errors']));
      } else {
        _showError(context.l10n.signUpFailed);
      }
    } on DioException catch (e) {
      debugPrint('Erreur inscription: ${e.type} ${e.response?.statusCode}');
      if (!mounted) return;
      _showError(
        e.type == DioExceptionType.connectionError ||
                e.type == DioExceptionType.connectionTimeout
            ? context.l10n.serverUnreachable
            : context.l10n.errorWithDetails(
                '${e.type.name}${e.response?.statusCode != null ? ' ${e.response!.statusCode}' : ''}',
              ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _required(String? value) => (value == null || value.trim().isEmpty)
      ? context.l10n.requiredField
      : null;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: context.l10n.createAccount,
      subtitle: context.l10n.signUpSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: context.l10n.firstName,
                      hint: 'Kossi',
                      controller: _firstNameController,
                      textCapitalization: TextCapitalization.words,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return context.l10n.requiredField;
                        if (v.length < 2 || v.length > 30) {
                          return context.l10n.range2to30;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: context.l10n.lastName,
                      hint: 'Agbodjan',
                      controller: _lastNameController,
                      textCapitalization: TextCapitalization.words,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: _required,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: context.l10n.email,
                hint: context.l10n.emailHint,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return context.l10n.requiredField;
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                    return context.l10n.invalidEmail;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              PhoneNumberField(controller: _phoneController),
              const SizedBox(height: 20),
              AppPasswordField(
                label: context.l10n.password,
                controller: _passwordController,
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return context.l10n.min6;
                  }
                  if (value.length > 20) return context.l10n.max20;
                  return null;
                },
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
                label: context.l10n.createMyAccount,
                loading: _submitting,
                onPressed: _signUp,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.alreadyRegistered,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignInScreen(),
                      ),
                    ),
                    child: Text(context.l10n.signInButton),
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
