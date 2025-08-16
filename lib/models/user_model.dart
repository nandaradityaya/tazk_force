class UserModel {
  final int? idUser;
  final int? uuid;
  final String? username;
  final String? password;
  final String? firebase_id;
  final String? fullname;
  final String? phone;
  final int? deleted;
  final String? token;
  final int? idEmployee;
  final EmployeeData? employeeData;

  UserModel({
    this.idUser,
    this.uuid,
    this.username,
    this.password,
    this.firebase_id,
    this.fullname,
    this.phone,
    this.deleted,
    this.token,
    this.idEmployee,
    this.employeeData,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        idUser: json['idUser'],
        uuid: json['uuid'],
        username: json['username'],
        password: json['password'],
        firebase_id: json['firebase_id'],
        fullname: json['fullname'],
        phone: json['phone'],
        deleted: json['deleted'],
        token: json['token'],
        idEmployee: json['idEmployee'],
        employeeData: json['employeeData'] != null
            ? EmployeeData.fromJson(json['employeeData'])
            : null,
      );

  // Perbarui copyWith agar mencakup semua atribut
  UserModel copyWith({
    int? idUser,
    int? uuid,
    String? username,
    String? password,
    String? firebase_id,
    String? fullname,
    String? phone,
    int? deleted,
    String? token,
    int? idEmployee,
    EmployeeData? employeeData,
  }) {
    return UserModel(
      idUser: idUser ?? this.idUser,
      uuid: uuid ?? this.uuid,
      username: username ?? this.username,
      password: password ?? this.password,
      firebase_id: firebase_id ?? this.firebase_id,
      fullname: fullname ?? this.fullname,
      phone: phone ?? this.phone,
      deleted: deleted ?? this.deleted,
      token: token ?? this.token,
      idEmployee: idEmployee ?? this.idEmployee,
      employeeData: employeeData ?? this.employeeData,
    );
  }
}

class EmployeeData {
  final int? isReset;

  EmployeeData({
    this.isReset,
  });

  factory EmployeeData.fromJson(Map<String, dynamic> json) => EmployeeData(
        isReset: json['isReset'],
      );

  // Tambahkan copyWith di sini
  EmployeeData copyWith({
    int? isReset,
  }) {
    return EmployeeData(
      isReset: isReset ?? this.isReset,
    );
  }
}
