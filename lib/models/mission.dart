/// Mission confiée à l'agent connecté.
class Mission {
  const Mission(this.json);

  /// Réponse du serveur, gardée telle quelle pour le cache.
  final Map<String, dynamic> json;

  int get id => json['id'] as int;
  int get attempt => json['attempt'] as int;

  /// assigned, accepted, in_progress ou done.
  String get state => json['state'] as String;
  String get reference => '${json['reference'] ?? ''}';
  String get label => '${json['label'] ?? ''}';
  String get description => '${json['description'] ?? ''}';
  String? get image => json['image'] as String?;
  double get latitude => (json['latitude'] as num).toDouble();
  double get longitude => (json['longitude'] as num).toDouble();
  String? get priority => json['priority'] as String?;
  bool get danger => json['danger'] == true;
  bool get proofRequired => json['proof_required'] == true;
  String get currency => '${json['currency'] ?? ''}';
  String? get note => json['note'] as String?;
  DateTime? get dueAt => DateTime.tryParse('${json['due_at']}')?.toLocal();
  List<String> get checklist =>
      List<String>.from(json['checklist'] as List? ?? const []);
}
