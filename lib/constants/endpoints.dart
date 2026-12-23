class Endpoints {
  Endpoints._();

  // base url — surchargeable au lancement, sans modifier le code :
  //   flutter run --dart-define=API_URL=http://192.168.1.20:8000/api
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    // Serveur en ligne (désactivé pendant le développement local) :
    // defaultValue: 'https://duaneko.173-212-204-129.sslip.io/api',
    //
    // Serveur local : adresse Wi-Fi du PC, à adapter si elle change.
    // Émulateur Android : http://10.0.2.2:8000/api
    defaultValue: 'http://192.168.88.61:8000/api',
  );
}
