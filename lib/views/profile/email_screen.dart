import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../services/api_client.dart';
import '../../widgets/app_widgets.dart';

/// Ajoute, corrige et confirme l'adresse e-mail du compte.
class EmailScreen extends StatefulWidget {
  const EmailScreen({super.key, required this.email, required this.verified});

  final String email;
  final bool verified;

  @override
  State<EmailScreen> createState() => _EmailScreenState();
}

class _EmailScreenState extends State<EmailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();

  /// Adresse connue du serveur.
  late String _saved = widget.email;
  late bool _verified = widget.verified;
  bool _codeStep = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await action();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _error(String message) =>
      showAppDialog(context, title: context.l10n.error, message: message);

  Future<void> _send() async {
    final email = _email.text.trim();
    if (email == _saved && _verified) {
      Navigator.pop(context);
      return;
    }

    try {
      if (email != _saved) {
        await ApiClient.dio.put('/auth/me', data: {'email': email});
        _saved = email;
        _verified = false;
      }
    } on DioException catch (e) {
      if (!mounted) return;
      _error(
        e.response?.statusCode == 422
            ? context.l10n.errEmailInvalid
            : context.l10n.serverUnreachableRetry,
      );
      return;
    }

    try {
      await ApiClient.dio.post('/auth/me/email/code');
      if (mounted) setState(() => _codeStep = true);
    } on DioException catch (e) {
      if (!mounted) return;
      final tooMany = e.response?.statusCode == 429;
      // Un code récent existe sans doute déjà : on laisse le saisir.
      if (tooMany) setState(() => _codeStep = true);
      _error(
        tooMany
            ? context.l10n.emailCodeTooMany
            : context.l10n.serverUnreachableRetry,
      );
    }
  }

  Future<void> _verify() async {
    try {
      await ApiClient.dio.post(
        '/auth/me/email/verify',
        data: {'code': _code.text.trim()},
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.emailConfirmed)));
      Navigator.pop(context);
    } on DioException catch (e) {
      if (!mounted) return;
      _error(
        e.response?.statusCode == 422
            ? context.l10n.emailCodeWrong
            : context.l10n.serverUnreachableRetry,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: _codeStep ? context.l10n.codeTitle : context.l10n.emailAddress,
      subtitle: _codeStep
          ? context.l10n.emailCodeSentTo(_saved)
          : context.l10n.emailWhy,
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _codeStep ? _codeFields() : _emailFields(),
          ),
        ),
      ],
    );
  }

  List<Widget> _emailFields() => [
    AppTextField(
      key: const ValueKey('email'),
      label: context.l10n.email,
      hint: context.l10n.emailHint,
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      prefixIcon: Icons.mail_outline_rounded,
      validator: (value) =>
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((value ?? '').trim())
          ? null
          : context.l10n.invalidEmail,
    ),
    const SizedBox(height: 28),
    AppButton(
      label: context.l10n.sendCode,
      loading: _loading,
      onPressed: () => _run(_send),
    ),
  ];

  List<Widget> _codeFields() => [
    AppTextField(
      key: const ValueKey('code'),
      label: context.l10n.codeLabel,
      controller: _code,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        letterSpacing: 8,
      ),
      validator: (value) =>
          (value ?? '').length == 6 ? null : context.l10n.emailCodeSixDigits,
    ),
    const SizedBox(height: 28),
    AppButton(
      label: context.l10n.validate,
      loading: _loading,
      onPressed: () => _run(_verify),
    ),
    const SizedBox(height: 12),
    // Revient à l'adresse : permet de la corriger ou de redemander un code.
    TextButton(
      onPressed: _loading
          ? null
          : () => setState(() {
              _code.clear();
              _codeStep = false;
            }),
      child: Text(context.l10n.emailCodeMissing),
    ),
  ];
}
