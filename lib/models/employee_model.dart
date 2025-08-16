import 'package:flutter/material.dart';

class EmployeeModel {
  final int? idEmployee;
  final int? userId;
  final String? firstname;
  final String? lastname;
  final String? code;
  final String? phone;
  final String? address;
  final String? jabatan;
  final TimeOfDay? timeStart;
  final TimeOfDay? timeEnd;
  // final String? officeName;
  final int? officeId;
  final String? latitude;
  final String? longitude;
  final int? radius;
  final String? profilePhoto;
  final String? shift;
  final String? birthdate;
  final String? birthplace;
  final String? idType;
  final String? idNo;
  final String? postalCode;
  final String? sex;
  final String? martialStatus;
  final String? bloodType;
  final String? religion;
  final String? noBpjs;
  final String? noBpjsTk;
  final String? noNpwp;
  final String? bankName;
  final String? bankAccountNo;
  final String? bankAccountName;
  final int? departmentId;
  final int? provinceId;
  final int? cityId;
  final int? districtId;
  final int? jabatanId;
  final int? quotaCutiTahunan;
  final int? quotaCutiBesar;
  final int? quotaKesehatan;
  final int? quotaMedCheck;
  final int? quotaKacamata;
  final int? isManagement;

  EmployeeModel({
    this.idEmployee,
    this.userId,
    this.code,
    this.firstname,
    this.lastname,
    this.phone,
    this.address,
    this.jabatan,
    this.timeStart,
    this.timeEnd,
    // this.officeName,
    this.officeId,
    this.latitude,
    this.longitude,
    this.radius,
    this.profilePhoto,
    this.shift,
    this.birthdate,
    this.birthplace,
    this.idType,
    this.idNo,
    this.postalCode,
    this.sex,
    this.martialStatus,
    this.bloodType,
    this.religion,
    this.noBpjs,
    this.noBpjsTk,
    this.noNpwp,
    this.bankName,
    this.bankAccountNo,
    this.bankAccountName,
    this.departmentId,
    this.provinceId,
    this.cityId,
    this.districtId,
    this.jabatanId,
    this.quotaCutiTahunan,
    this.quotaCutiBesar,
    this.quotaKesehatan,
    this.quotaMedCheck,
    this.quotaKacamata,
    this.isManagement,
  });

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idEmployee': idEmployee,
      'firstname': firstname,
      'lastname': lastname,
      'phone': phone,
      'address': address,
      'jabatan': jabatan,
      'officeId': officeId,
      // 'officeName': officeName,
      'birthdate': birthdate,
      'birthplace': birthplace,
      'idType': idType,
      'idNo': idNo,
      'postalCode': postalCode,
      'sex': sex,
      'martialStatus': martialStatus,
      'bloodType': bloodType,
      'religion': religion,
      'noBpjs': noBpjs,
      'noBpjsTk': noBpjsTk,
      'noNpwp': noNpwp,
      'bankName': bankName,
      'bankAccountNo': bankAccountNo,
      'bankAccountName': bankAccountName,
      'departmentId': departmentId,
      'provinceId': provinceId,
      'cityId': cityId,
      'districtId': districtId,
      'jabatanId': jabatanId,
      'quotaCutiTahunan': quotaCutiTahunan,
      'quotaCutiBesar': quotaCutiBesar,
      'quotaKesehatan': quotaKesehatan,
      'quotaMedCheck': quotaMedCheck,
      'quotaKacamata': quotaKacamata,
      'isManagement': isManagement
    };
  }

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
        idEmployee: json['idEmployee'],
        userId: json['userId'],
        code: json['code'],
        firstname: json['firstname'],
        lastname: json['lastname'],
        phone: json['phone'],
        jabatan: json['jabatan'],
        address: json['address'],
        timeStart: _parseTimeOfDay(json['timeStart']),
        timeEnd: _parseTimeOfDay(json['timeEnd']),
        // officeName: json['officeName'],
        officeId: json['officeId'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        radius: json['radius'],
        profilePhoto: json['profilePhoto'],
        shift: json['shift'],
        birthdate: json['birthdate'],
        birthplace: json['birthplace'],
        idType: json['idType'],
        idNo: json['idNo'],
        postalCode: json['postalCode'],
        sex: json['sex'],
        martialStatus: json['martialStatus'],
        bloodType: json['bloodType'],
        religion: json['religion'],
        noBpjs: json['noBpjs'],
        noBpjsTk: json['noBpjsTk'],
        noNpwp: json['noNpwp'],
        bankName: json['bankName'],
        bankAccountNo: json['bankAccountNo'],
        bankAccountName: json['bankAccountName'],
        departmentId: json['departmentId'],
        provinceId: json['provinceId'],
        cityId: json['cityId'],
        districtId: json['districtId'],
        jabatanId: json['jabatanId'],
        quotaCutiTahunan: json['quotaCutiTahunan'],
        quotaCutiBesar: json['quotaCutiBesar'],
        quotaKesehatan: json['quotaKesehatan'],
        quotaMedCheck: json['quotaMedCheck'],
        quotaKacamata: json['quotaKacamata'],
        isManagement: json['isManagement'],
      );

  static TimeOfDay? _parseTimeOfDay(String? time) {
    if (time == null) return null;
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }

  // Fungsi untuk format time menjadi 24-jam
  String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour.$minute";
  }

  // Method to update the model
  EmployeeModel copyWith({
    String? firstname,
    String? lastname,
    String? phone,
    String? address,
    String? birthdate,
    String? birthplace,
    String? idType,
    String? idNo,
    String? postalCode,
    String? sex,
    String? martialStatus,
    String? bloodType,
    String? religion,
    String? noBpjs,
    String? noBpjsTk,
    String? noNpwp,
    String? bankName,
    String? bankAccountNo,
    String? bankAccountName,
    int? departmentId,
    int? provinceId,
    int? cityId,
    int? districtId,
    int? jabatanId,
    String? jabatan,
    int? quotaCutiTahunan,
    int? quotaCutiBesar,
    int? quotaKesehatan,
    int? quotaMedCheck,
    int? quotaKacamata,
    int? isManagement,
  }) {
    return EmployeeModel(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      birthdate: birthdate ?? this.birthdate,
      birthplace: birthplace ?? this.birthplace,
      idType: idType ?? this.idType,
      idNo: idNo ?? this.idNo,
      postalCode: postalCode ?? this.postalCode,
      sex: sex ?? this.sex,
      martialStatus: martialStatus ?? this.martialStatus,
      bloodType: bloodType ?? this.bloodType,
      religion: religion ?? this.religion,
      noBpjs: noBpjs ?? this.noBpjs,
      noBpjsTk: noBpjsTk ?? this.noBpjsTk,
      noNpwp: noNpwp ?? this.noNpwp,
      bankName: bankName ?? this.bankName,
      bankAccountNo: bankAccountNo ?? this.bankAccountNo,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      departmentId: departmentId ?? this.departmentId,
      provinceId: provinceId ?? this.provinceId,
      cityId: cityId ?? this.cityId,
      districtId: districtId ?? this.districtId,
      jabatanId: jabatanId ?? this.jabatanId,
      jabatan: jabatan ?? this.jabatan,
      quotaCutiBesar: quotaCutiBesar ?? this.quotaCutiBesar,
      quotaCutiTahunan: quotaCutiTahunan ?? this.quotaCutiBesar,
      quotaKesehatan: quotaKesehatan ?? this.quotaKesehatan,
      quotaMedCheck: quotaMedCheck ?? this.quotaMedCheck,
      quotaKacamata: quotaKacamata ?? this.quotaKacamata,
      isManagement: isManagement ?? this.isManagement,
    );
  }
}

class EmployeeProfileModel {
  final int? idEmployee;
  final int? userId;
  final String? firstname;
  final String? lastname;
  final String? code;
  final String? phone;
  final String? address;
  final String? jabatan;
  final TimeOfDay? timeStart;
  final TimeOfDay? timeEnd;
  // final String? officeName;
  final int? officeId;
  final String? latitude;
  final String? longitude;
  final int? radius;
  final String? profilePhoto;
  final String? shift;
  final String? birthdate;
  final String? birthplace;
  final String? idType;
  final String? idNo;
  final String? postalCode;
  final String? sex;
  final String? martialStatus;
  final String? bloodType;
  final String? religion;
  final String? noBpjs;
  final String? noBpjsTk;
  final String? noNpwp;
  final String? bankName;
  final String? bankAccountNo;
  final String? bankAccountName;
  final int? departmentId;
  final int? provinceId;
  final int? cityId;
  final int? districtId;
  final int? jabatanId;

  EmployeeProfileModel({
    this.idEmployee,
    this.userId,
    this.code,
    this.firstname,
    this.lastname,
    this.phone,
    this.address,
    this.jabatan,
    this.timeStart,
    this.timeEnd,
    // this.officeName,
    this.officeId,
    this.latitude,
    this.longitude,
    this.radius,
    this.profilePhoto,
    this.shift,
    this.birthdate,
    this.birthplace,
    this.idType,
    this.idNo,
    this.postalCode,
    this.sex,
    this.martialStatus,
    this.bloodType,
    this.religion,
    this.noBpjs,
    this.noBpjsTk,
    this.noNpwp,
    this.bankName,
    this.bankAccountNo,
    this.bankAccountName,
    this.departmentId,
    this.provinceId,
    this.cityId,
    this.districtId,
    this.jabatanId,
  });

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idEmployee': idEmployee,
      'firstname': firstname,
      'lastname': lastname,
      'phone': phone,
      'address': address,
      'jabatan': jabatan,
      'officeId': officeId,
      // 'officeName': officeName,
      'birthdate': birthdate,
      'birthplace': birthplace,
      'idType': idType,
      'idNo': idNo,
      'postalCode': postalCode,
      'sex': sex,
      'martialStatus': martialStatus,
      'bloodType': bloodType,
      'religion': religion,
      'noBpjs': noBpjs,
      'noBpjsTk': noBpjsTk,
      'noNpwp': noNpwp,
      'bankName': bankName,
      'bankAccountNo': bankAccountNo,
      'bankAccountName': bankAccountName,
      'departmentId': departmentId,
      'provinceId': provinceId,
      'cityId': cityId,
      'districtId': districtId,
      'jabatanId': jabatanId,
    };
  }

  factory EmployeeProfileModel.fromJson(Map<String, dynamic> json) =>
      EmployeeProfileModel(
        idEmployee: json['idEmployee'],
        userId: json['userId'],
        code: json['code'],
        firstname: json['firstname'],
        lastname: json['lastname'],
        phone: json['phone'],
        jabatan: json['jabatan'],
        address: json['address'],
        timeStart: _parseTimeOfDay(json['timeStart']),
        timeEnd: _parseTimeOfDay(json['timeEnd']),
        // officeName: json['officeName'],
        officeId: json['officeId'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        radius: json['radius'],
        profilePhoto: json['profilePhoto'],
        shift: json['shift'],
        birthdate: json['birthdate'],
        birthplace: json['birthplace'],
        idType: json['idType'],
        idNo: json['idNo'],
        postalCode: json['postalCode'],
        sex: json['sex'],
        martialStatus: json['martialStatus'],
        bloodType: json['bloodType'],
        religion: json['religion'],
        noBpjs: json['noBpjs'],
        noBpjsTk: json['noBpjsTk'],
        noNpwp: json['noNpwp'],
        bankName: json['bankName'],
        bankAccountNo: json['bankAccountNo'],
        bankAccountName: json['bankAccountName'],
        departmentId: json['departmentId'],
        provinceId: json['provinceId'],
        cityId: json['cityId'],
        districtId: json['districtId'],
        jabatanId: json['jabatanId'],
      );

  static TimeOfDay? _parseTimeOfDay(String? time) {
    if (time == null) return null;
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }

  // Fungsi untuk format time menjadi 24-jam
  String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour.$minute";
  }

  // Method to update the model
  EmployeeProfileModel copyWith({
    String? firstname,
    String? lastname,
    String? phone,
    String? address,
    String? birthdate,
    String? birthplace,
    String? idType,
    String? idNo,
    String? postalCode,
    String? sex,
    String? martialStatus,
    String? bloodType,
    String? religion,
    String? noBpjs,
    String? noBpjsTk,
    String? noNpwp,
    String? bankName,
    String? bankAccountNo,
    String? bankAccountName,
    int? departmentId,
    int? provinceId,
    int? cityId,
    int? districtId,
    int? jabatanId,
    String? jabatan,
  }) {
    return EmployeeProfileModel(
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      birthdate: birthdate ?? this.birthdate,
      birthplace: birthplace ?? this.birthplace,
      idType: idType ?? this.idType,
      idNo: idNo ?? this.idNo,
      postalCode: postalCode ?? this.postalCode,
      sex: sex ?? this.sex,
      martialStatus: martialStatus ?? this.martialStatus,
      bloodType: bloodType ?? this.bloodType,
      religion: religion ?? this.religion,
      noBpjs: noBpjs ?? this.noBpjs,
      noBpjsTk: noBpjsTk ?? this.noBpjsTk,
      noNpwp: noNpwp ?? this.noNpwp,
      bankName: bankName ?? this.bankName,
      bankAccountNo: bankAccountNo ?? this.bankAccountNo,
      bankAccountName: bankAccountName ?? this.bankAccountName,
      departmentId: departmentId ?? this.departmentId,
      provinceId: provinceId ?? this.provinceId,
      cityId: cityId ?? this.cityId,
      districtId: districtId ?? this.districtId,
      jabatanId: jabatanId ?? this.jabatanId,
      jabatan: jabatan ?? this.jabatan,
    );
  }
}
