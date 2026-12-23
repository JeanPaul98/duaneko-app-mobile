import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../l10n/l10n.dart';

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
          title: context.l10n.invalidCodeTitle,
          message: context.l10n.invalidCodeMessage,
        );
      }
    } on DioException catch (e) {
      debugPrint('Erreur vérification code: $e');
      if (mounted) {
        showAppDialog(
          context,
          title: context.l10n.error,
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
      title: context.l10n.codeTitle,
      subtitle: context.l10n.codeSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: context.l10n.codeLabel,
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
                    ? context.l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: context.l10n.validate,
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
