class Country {
  final String name;
  final String isoCode;
  final String phoneCode;

  const Country({
    required this.name,
    required this.isoCode,
    required this.phoneCode,
  });

  factory Country.fromJson(Map<String, dynamic> json) => Country(
        name: json['name'],
        isoCode: json['iso_code'],
        phoneCode: json['phone_code'],
      );

  /// Drapeau emoji calculé à partir du code ISO (ex. TG -> 🇹🇬).
  String get flag => isoCode.length == 2
      ? String.fromCharCodes(
          isoCode.toUpperCase().codeUnits.map((c) => c - 0x41 + 0x1F1E6))
      : '';

  @override
  bool operator ==(Object other) =>
      other is Country && other.isoCode == isoCode;

  @override
  int get hashCode => isoCode.hashCode;
}
