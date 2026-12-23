import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../l10n/l10n.dart';

import '../../../services/api_client.dart';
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
      final response = await ApiClient.dio.post(
        '/password/email',
        data: {'email': _emailController.text.trim()},
        options: Options(
          extra: {'auth': false},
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
          title: context.l10n.codeSentTitle,
          message: context.l10n.codeSentMessage,
          success: true,
        );
        if (!mounted) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                CodeVerification(email: _emailController.text.trim()),
          ),
        );
      } else {
        showAppDialog(
          context,
          title: context.l10n.error,
          message: switch (response.statusCode) {
            422 => context.l10n.invalidEmail,
            429 => context.l10n.emailCodeTooMany,
            _ => context.l10n.serverUnreachableRetry,
          },
        );
      }
    } on DioException catch (e) {
      debugPrint('Erreur envoi e-mail: $e');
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
      title: context.l10n.forgotTitle,
      subtitle: context.l10n.forgotSubtitle,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextField(
                label: context.l10n.email,
                hint: context.l10n.emailHint,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.mail_outline_rounded,
                validator: (value) =>
                    RegExp(
                      r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                    ).hasMatch((value ?? '').trim())
                    ? null
                    : context.l10n.invalidEmail,
              ),
              const SizedBox(height: 28),
              AppButton(
                label: context.l10n.sendCode,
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
