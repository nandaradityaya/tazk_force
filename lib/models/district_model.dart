class DistrictModel {
  final int? idDistrict;
  final int? cityId;
  final String? name;
  final String? code;

  DistrictModel({
    this.idDistrict,
    this.cityId,
    this.name,
    this.code,
  });

  // Implementasi operator '==' dan 'hashCode'
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DistrictModel && other.idDistrict == idDistrict;
  }

  @override
  int get hashCode => idDistrict.hashCode;

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idDistrict': idDistrict,
      'cityId': cityId,
      'name': name,
      'code': code,
    };
  }

  factory DistrictModel.fromJson(Map<String, dynamic> json) => DistrictModel(
        idDistrict: json['idDistrict'],
        cityId: json['cityId'],
        name: json['name'],
        code: json['code'],
      );

  // Method to update the model
  DistrictModel copyWith({
    int? idDistrict,
    int? cityId,
    String? name,
    String? code,
  }) {
    return DistrictModel(
      idDistrict: idDistrict ?? this.idDistrict,
      cityId: cityId ?? this.cityId,
      name: name ?? this.name,
      code: code ?? this.code,
    );
  }
}
