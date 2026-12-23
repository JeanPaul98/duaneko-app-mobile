/// Catégorie de signalement configurée côté back-office.
class ReportCategory {
  /// Absent pour les catégories intégrées, utilisées sans réseau.
  final int? id;
  final String code;

  /// Valeur comprise par l'ancienne API, envoyée quand [id] est inconnu.
  final String type;
  final String name;
  final bool photoRequired;
  final List<ReportSubcategory> children;

  const ReportCategory({
    this.id,
    required this.code,
    required this.type,
    required this.name,
    this.photoRequired = false,
    this.children = const [],
  });

  factory ReportCategory.fromJson(Map<String, dynamic> json) => ReportCategory(
    id: json['id'] as int,
    code: json['code'] as String,
    type: json['type'] as String,
    name: json['name'] as String,
    photoRequired: json['photo_required'] == true,
    children: [
      for (final child in json['children'] as List? ?? const [])
        ReportSubcategory(
          id: child['id'] as int,
          name: child['name'] as String,
        ),
    ],
  );
}

class ReportSubcategory {
  final int id;
  final String name;

  const ReportSubcategory({required this.id, required this.name});
}
