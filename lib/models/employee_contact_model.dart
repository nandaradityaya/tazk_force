class EmployeeContact {
  final String fullname;
  final String nik;
  final String phone;
  final String email;
  final String jabatan;
  final String? profilePhoto;

  EmployeeContact({
    required this.fullname,
    required this.nik,
    required this.phone,
    required this.email,
    required this.jabatan,
    this.profilePhoto,
  });

  factory EmployeeContact.fromJson(Map<String, dynamic> json) {
    return EmployeeContact(
      fullname: json['fullname'] ?? '',
      nik: json['nik'] ?? '',
      phone: json['phone'] ?? '',
      email: json['email'] ?? '',
      jabatan: json['jabatan'] ?? '',
      profilePhoto: json['profilePhoto'],
    );
  }

  static List<EmployeeContact> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((e) => EmployeeContact.fromJson(e)).toList();
  }
}
