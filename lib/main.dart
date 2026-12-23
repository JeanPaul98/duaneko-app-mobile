import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'services/locale_service.dart';
import 'services/theme_service.dart';
import 'theme/app_theme.dart';
import 'routes/routes.dart';

/// Icônes de la barre de statut : sombres sur fond clair, claires sur fond
/// sombre (thème sombre). `brightness` est la luminosité du thème actif.
SystemUiOverlayStyle statusBarStyleFor(Brightness brightness) {
  final isLight = brightness == Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
    statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: isLight
        ? Brightness.dark
        : Brightness.light,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(statusBarStyleFor(Brightness.light));
  runApp(
    MyApp(
      token: prefs.getString('access_token'),
      locale: LocaleService.initial(prefs),
      themeMode: ThemeService.initial(prefs),
    ),
  );
}

/// Un utilisateur déjà connecté arrive directement sur l'accueil ; les autres
/// voient la présentation. Un jeton expiré est renouvelé au premier appel API.
String initialRouteFor(String? token) =>
    token == null || token.isEmpty ? '/home1' : '/home';

class MyApp extends StatelessWidget {
  final token;
  final Locale locale;
  final ThemeMode themeMode;
  const MyApp({
    @required this.token,
    required this.locale,
    required this.themeMode,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      locale: locale,
      fallbackLocale: LocaleService.fallback,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      initialRoute: initialRouteFor(token),
      getPages: appRoutes(),
      builder: (context, child) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: statusBarStyleFor(Theme.of(context).brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
