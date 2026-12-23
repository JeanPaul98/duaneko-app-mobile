import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/l10n.dart';

import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/language_sheet.dart';
import '../widgets/theme_sheet.dart';
import 'authentification/sign_in_screen.dart';
import 'profile/email_screen.dart';
import 'profile/statistiques_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  Map<String, dynamic> userInfo = <String, dynamic>{};

  static const _cacheKey = 'user_info_cache';

  /// Affiche tout de suite le dernier profil connu, avant la réponse du serveur.
  Future<void> _loadCachedUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null || !mounted || userInfo.isNotEmpty) return;
      setState(() => userInfo = jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
  }

  Future<void> getUserConnect() async {
    final wasLoggedIn = (await ApiClient.getToken() ?? '').isNotEmpty;
    try {
      Response response = await ApiClient.dio.get('/auth/me');

      if (!mounted) return;
      final user = response.data['user'] as Map<String, dynamic>;
      setState(() => userInfo = user);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(user));
      await _syncLanguage(user);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      debugPrint('Erreur /auth/me: $status');

      // Session refusée par le serveur (expirée ou compte désactivé). Un
      // visiteur sans compte reçoit aussi un 401, mais reste sur l'accueil.
      final refused =
          status == 403 ||
          (status == 401 && (await ApiClient.getToken() ?? '').isEmpty);
      if (wasLoggedIn && refused) await _endSession();
    }
  }

  /// Les e-mails suivent la langue choisie dans l'application.
  Future<void> _syncLanguage(Map<String, dynamic> user) async {
    if (!mounted || user['locale'] == null) return;
    final language = Localizations.localeOf(context).languageCode;
    if (user['locale'] == language) return;
    try {
      await ApiClient.dio.put('/auth/me', data: {'locale': language});
    } on DioException catch (e) {
      debugPrint('Langue non enregistrée: ${e.response?.statusCode}');
    }
  }

  Future<void> _setNotifyEmail(bool value) async {
    setState(() => userInfo = {...userInfo, 'notify_email': value});
    try {
      await ApiClient.dio.put('/auth/me', data: {'notify_email': value});
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(userInfo));
    } on DioException {
      if (!mounted) return;
      // Non enregistré : on revient à l'état réel.
      setState(() => userInfo = {...userInfo, 'notify_email': !value});
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.serverUnreachable)));
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCachedUser();
    getUserConnect();
  }

  String get _fullName {
    final name =
        '${userInfo['first_name'] ?? ''} ${userInfo['last_name'] ?? ''}'.trim();
    return name.isEmpty ? context.l10n.guest : name;
  }

  String get _initials {
    final first = '${userInfo['first_name'] ?? ''}'.trim();
    final last = '${userInfo['last_name'] ?? ''}'.trim();
    final letters =
        '${first.isEmpty ? '' : first[0]}${last.isEmpty ? '' : last[0]}';
    return letters.isEmpty ? '?' : letters.toUpperCase();
  }

  Future<void> _logout() async {
    await ApiClient.logout();
    await _endSession();
  }

  Future<void> _endSession() async {
    await ApiClient.clearToken();
    await (await SharedPreferences.getInstance()).remove(_cacheKey);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const SignInScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phone = '${userInfo['phone_number'] ?? ''}';
    final email = '${userInfo['email'] ?? ''}';
    final emailVerified = userInfo['email_verified_at'] != null;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            AppSpacing.md,
            AppSpacing.page,
            AppSpacing.xl,
          ),
          children: [
            Text(
              context.l10n.profileTitle,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            scheme.primary,
                            scheme.primary.withValues(alpha: 0.7),
                          ],
                        ),
                      ),
                      child: Text(
                        _initials,
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (phone.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.phone_outlined,
                                  size: 15,
                                  color: scheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    phone,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  ProfileMenu(
                    icon: Icons.language_rounded,
                    text: context.l10n.language,
                    press: () => showLanguageSheet(context),
                  ),
                  const Divider(indent: 68),
                  ProfileMenu(
                    icon: Icons.brightness_6_rounded,
                    text: context.l10n.theme,
                    press: () => showThemeSheet(context),
                  ),
                  const Divider(indent: 68),
                  // Absent pour un visiteur, ou si le serveur n'a pas encore
                  // cette option.
                  if (userInfo['notify_email'] case final bool notify) ...[
                    ProfileMenu(
                      icon: Icons.mail_outline_rounded,
                      text: email.isEmpty
                          ? context.l10n.emailAdd
                          : emailVerified
                          ? context.l10n.emailAddress
                          : context.l10n.emailConfirm,
                      press: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EmailScreen(
                              email: email,
                              verified: emailVerified,
                            ),
                          ),
                        );
                        await getUserConnect();
                      },
                    ),
                    const Divider(indent: 68),
                    if (emailVerified) ...[
                      SwitchListTile(
                        value: notify,
                        onChanged: _setNotifyEmail,
                        title: Text(context.l10n.emailUpdates),
                        subtitle: Text(email, overflow: TextOverflow.ellipsis),
                      ),
                      const Divider(indent: 68),
                    ],
                  ],
                  ProfileMenu(
                    icon: Icons.bar_chart_rounded,
                    text: context.l10n.statistics,
                    press: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const StatistiquesScreen(),
                      ),
                    ),
                  ),
                  const Divider(indent: 68),
                  ProfileMenu(
                    icon: Icons.swap_horiz_rounded,
                    text: context.l10n.switchAccount,
                    press: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SignInScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ProfileMenu(
                icon: Icons.logout_rounded,
                text: context.l10n.logout,
                destructive: true,
                press: _logout,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({
    super.key,
    required this.text,
    required this.icon,
    required this.press,
    this.destructive = false,
  });

  final String text;
  final IconData icon;
  final VoidCallback press;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.primary;

    return InkWell(
      onTap: press,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: destructive ? scheme.error : scheme.onSurface,
                ),
              ),
            ),
            if (!destructive)
              Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}
