class WorkorderTypeModel {
  final int? idUnit;
  final String? name;

  WorkorderTypeModel({
    this.idUnit,
    this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'idUnit': idUnit,
      'name': name,
    };
  }

  factory WorkorderTypeModel.fromJson(Map<String, dynamic> json) {
    return WorkorderTypeModel(
      idUnit: json['idUnit'],
      name: json['name'],
    );
  }
}
