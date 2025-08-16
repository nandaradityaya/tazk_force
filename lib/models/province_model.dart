class ProvinceModel {
  final int? idProvince;
  final int? countryId;
  final String? name;
  final String? code;

  ProvinceModel({
    this.idProvince,
    this.countryId,
    this.name,
    this.code,
  });

  // Implementasi operator '==' dan 'hashCode'
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProvinceModel && other.idProvince == idProvince;
  }

  @override
  int get hashCode => idProvince.hashCode;

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idProvince': idProvince,
      'countryId': countryId,
      'name': name,
      'code': code,
    };
  }

  factory ProvinceModel.fromJson(Map<String, dynamic> json) => ProvinceModel(
        idProvince: json['idProvince'],
        countryId: json['countryId'],
        name: json['name'],
        code: json['code'],
      );

  // Method to update the model
  ProvinceModel copyWith({
    int? idProvince,
    int? countryId,
    String? name,
    String? code,
  }) {
    return ProvinceModel(
      idProvince: idProvince ?? this.idProvince,
      countryId: countryId ?? this.countryId,
      name: name ?? this.name,
      code: code ?? this.code,
    );
  }
}
