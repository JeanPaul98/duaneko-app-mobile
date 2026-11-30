import 'package:equatable/equatable.dart';

class Report extends Equatable {
  final int? id;
  final String? image;
  final String? type;
  final double? latitude;
  final double? longitude;
  final String? description;
  final String? status;
  final int? user_id;

  const Report({
    this.id,
    this.image,
    required this.type,
    this.longitude,
    this.latitude,
    required this.description,
    this.status,
    this.user_id,
    List? reports,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    return Report(
      id: json['id'],
      image: json['image'],
      type: json['type'],
      longitude: json['longitude'] ?? 0.0,
      latitude: json['latitude'] ?? 0.0,
      description: json['description'],
      status: json['status'],
      user_id: json['user_id'],
      reports: [],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['image'] = image;
    data['type'] = type;
    data['longitude'] = longitude;
    data['latitude'] = latitude;
    data['description'] = description;
    data['status'] = status;
    data['user_id'] = user_id;
    return data;
  }

  @override
  List<Object?> get props => [
    image,
    type,
    latitude,
    longitude,
    description,
    status,
    user_id,
  ];
}
