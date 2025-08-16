class SignUpFormModel {
  final String? username;
  final String? password;
  final String? fullname;
  final String? phone;
  SignUpFormModel({
    this.username,
    this.password,
    this.fullname,
    this.phone,
  });

// ubah ke dalam bentuk json (namanya sesuaikan dengan postman)
  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'fullname': fullname,
      'phone': phone,
    };
  }
}
