class OfficeModel {
  final int? idOffice;
  final int? companyId;
  final String? name;
  final String? latitude;
  final String? longitude;
  final int? departmentId;
  final int? radius;

  OfficeModel({
    this.idOffice,
    this.companyId,
    this.name,
    this.latitude,
    this.longitude,
    this.departmentId,
    this.radius,
  });

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idOffice': idOffice,
      'companyId': companyId,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'departmentId': departmentId,
      'radius': radius
    };
  }

  factory OfficeModel.fromJson(Map<String, dynamic> json) => OfficeModel(
        idOffice: json['idOffice'],
        companyId: json['companyId'],
        name: json['name'],
        latitude: json['latitude'],
        longitude: json['longitude'],
        departmentId: json['departmentId'],
        radius: json['radius'],
      );

  // Method to update the model
  OfficeModel copyWith({
    int? idOffice,
    int? companyId,
    String? name,
    String? latitude,
    String? longitude,
    int? departmentId,
    int? radius,
  }) {
    return OfficeModel(
        idOffice: idOffice ?? this.idOffice,
        companyId: companyId ?? this.companyId,
        name: name ?? this.name,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        departmentId: departmentId ?? this.departmentId,
        radius: radius ?? this.radius);
  }
}
