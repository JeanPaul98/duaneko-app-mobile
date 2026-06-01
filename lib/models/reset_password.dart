import 'package:equatable/equatable.dart';

class ResetPassword extends Equatable {
  final int? id;
  final String? email;
  final String? code;

  const ResetPassword({
    this.id,
    this.email,
    this.code,
  });

  factory ResetPassword.fromJson(Map<String, dynamic> json) {
    return ResetPassword(
      id: json['id'],
      email: json['email'],
      code: json['code'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['email'] = email;
    data['code'] = code;

    return data;
  }

  @override
  List<Object?> get props => [email, code];
}
