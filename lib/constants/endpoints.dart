class Endpoints {
  Endpoints._();

  // base url — surchargeable au lancement, sans modifier le code :
  //   flutter run --dart-define=API_URL=http://192.168.1.20:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.116.247:8000/api',
  );
}
