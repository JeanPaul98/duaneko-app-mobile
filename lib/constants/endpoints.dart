class Endpoints {
  Endpoints._();

  // base url — surchargeable au lancement, sans modifier le code :
  //   flutter run --dart-define=API_URL=http://192.168.1.20:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'https://duaneko.173-212-204-129.sslip.io/api',
  );
}
