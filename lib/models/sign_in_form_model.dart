class SignInFormModel {
  final String? username;
  final String? password;
  final String? firebaseId; // Tambahkan firebaseId
  final String? deviceId;

  SignInFormModel({
    this.username,
    this.password,
    this.firebaseId,
    this.deviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'firebase_id': firebaseId,
      'device_id': deviceId,
    };
  }
}
