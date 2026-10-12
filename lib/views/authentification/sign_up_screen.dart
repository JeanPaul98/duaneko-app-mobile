import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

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
    const messages = {
      'phone_number': 'Ce numéro de téléphone est déjà utilisé.',
      'email': "L'adresse e-mail n'est pas valide.",
      'password': 'Le mot de passe doit contenir entre 6 et 20 caractères.',
      'first_name': 'Le prénom doit contenir entre 2 et 30 caractères.',
      'last_name': 'Le nom est obligatoire.',
    };
    return errors.keys
        .map((field) => messages[field] ?? (errors[field] as List).first)
        .join('\n');
  }

  void _showError(String message) =>
      showAppDialog(context, title: 'Inscription impossible', message: message);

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
          title: 'Inscription réussie',
          message:
              'Votre compte a bien été créé. Connectez-vous pour continuer.',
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
        _showError("L'inscription a échoué. Veuillez réessayer.");
      }
    } on DioException catch (e) {
      debugPrint('Erreur inscription: ${e.type} ${e.response?.statusCode}');
      if (!mounted) return;
      _showError(
        e.type == DioExceptionType.connectionError ||
                e.type == DioExceptionType.connectionTimeout
            ? 'Impossible de joindre le serveur. Vérifiez votre connexion.'
            : 'Une erreur est survenue (${e.type.name}${e.response?.statusCode != null ? ' ${e.response!.statusCode}' : ''}). ${e.message ?? ''}',
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _required(String? value) =>
      (value == null || value.trim().isEmpty) ? 'Champ obligatoire' : null;

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Créer un compte',
      subtitle: 'Rejoignez la communauté et agissez pour votre ville.',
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
                      label: 'Prénom',
                      hint: 'Kossi',
                      controller: _firstNameController,
                      textCapitalization: TextCapitalization.words,
                      keyboardType: TextInputType.name,
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        final v = (value ?? '').trim();
                        if (v.isEmpty) return 'Champ obligatoire';
                        if (v.length < 2 || v.length > 30) {
                          return '2 à 30 caractères';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppTextField(
                      label: 'Nom',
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
                label: 'E-mail',
                hint: 'nom@exemple.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return 'Champ obligatoire';
                  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
                    return "Adresse e-mail invalide";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              PhoneNumberField(controller: _phoneController),
              const SizedBox(height: 20),
              AppPasswordField(
                label: 'Mot de passe',
                controller: _passwordController,
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'Au moins 6 caractères';
                  }
                  if (value.length > 20) return '20 caractères maximum';
                  return null;
                },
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
                label: 'Créer mon compte',
                loading: _submitting,
                onPressed: _signUp,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Déjà inscrit ?',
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
                    child: const Text('Se connecter'),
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
