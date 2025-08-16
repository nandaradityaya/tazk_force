class BirthdateModel {
  final int? idEmployee;
  final int? userId;
  final String? firstname;
  final String? lastname;
  final String? jabatan;
  final String? office_name;

  BirthdateModel({
    this.idEmployee,
    this.userId,
    this.firstname,
    this.lastname,
    this.jabatan,
    this.office_name,
  });

  factory BirthdateModel.fromJson(Map<String, dynamic> json) => BirthdateModel(
        idEmployee: json['idEmployee'],
        userId: json['userId'],
        firstname: json['firstname'],
        lastname: json['lastname'],
        jabatan: json['jabatan'],
        office_name: json['office_name'],
      );
}
