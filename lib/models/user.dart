class User {
  final int? id;
  final String first_name;
  final String last_name;
  final String? email;
  final String phone_number;
  final String? password;
  final String? password_confirmation;
  final String? token;

  User({
    required this.first_name,
    this.email,
    required this.last_name,
    required this.phone_number,
    this.password,
    this.password_confirmation,
    this.token,
    this.id,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      first_name: json['first_name'],
      last_name: json['last_name'],
      email: json['email'],
      phone_number: json['phone_number'],
      password: json['password'],
      password_confirmation: json['password_confirmation'],
      token: json['token'],
    );
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = first_name;
    data['last_name'] = last_name;
    data['phone_number'] = phone_number;
    data['password'] = password;
    data['password_confirmation'] = password_confirmation;
    data['token'] = token;

    return data;
  }
}
