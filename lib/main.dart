import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'color_schemes.g.dart';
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
    systemNavigationBarIconBrightness:
        isLight ? Brightness.dark : Brightness.light,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences prefs = await SharedPreferences.getInstance();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(statusBarStyleFor(Brightness.light));
  runApp(MyApp(
    token: prefs.getString('access_token'),
  ));
}

class MyApp extends StatelessWidget {
  final token;
  const MyApp({
    @required this.token,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorScheme: lightColorScheme),
        darkTheme: ThemeData(useMaterial3: true, colorScheme: darkColorScheme),
        initialRoute: '/home1',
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
