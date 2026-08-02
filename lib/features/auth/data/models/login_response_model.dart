class LoginResponseModel {
  final String token;

  const LoginResponseModel({
    required this.token,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      token: json['token'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token,
    };
  }

  LoginResponseModel copyWith({
    String? token,
  }) {
    return LoginResponseModel(
      token: token ?? this.token,
    );
  }
}
