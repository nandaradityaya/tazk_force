class ReimbursementTypeModel {
  final int? idReimburseType;
  final String? name;

  ReimbursementTypeModel({
    this.idReimburseType,
    this.name,
  });

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idReimburseType': idReimburseType,
      'name': name,
    };
  }

  factory ReimbursementTypeModel.fromJson(Map<String, dynamic> json) =>
      ReimbursementTypeModel(
        idReimburseType: json['idReimburseType'],
        name: json['name'],
      );
}
