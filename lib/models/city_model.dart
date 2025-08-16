class CityModel {
  final int? idCity;
  final int? provinceId;
  final String? name;
  final String? code;

  CityModel({
    this.idCity,
    this.provinceId,
    this.name,
    this.code,
  });

  // Implementasi operator '==' dan 'hashCode'
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CityModel && other.idCity == idCity;
  }

  @override
  int get hashCode => idCity.hashCode;

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idCity': idCity,
      'provinceId': provinceId,
      'name': name,
      'code': code,
    };
  }

  factory CityModel.fromJson(Map<String, dynamic> json) => CityModel(
        idCity: json['idCity'],
        provinceId: json['provinceId'],
        name: json['name'],
        code: json['code'],
      );

  // Method to update the model
  CityModel copyWith({
    int? idCity,
    int? provinceId,
    String? name,
    String? code,
  }) {
    return CityModel(
      idCity: idCity ?? this.idCity,
      provinceId: provinceId ?? this.provinceId,
      name: name ?? this.name,
      code: code ?? this.code,
    );
  }
}
