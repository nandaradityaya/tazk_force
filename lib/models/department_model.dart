class DepartmentModel {
  final int? id;
  final int? companyId;
  final String? name;
  final String? title;

  DepartmentModel({
    this.id,
    this.companyId,
    this.name,
    this.title,
  });

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'companyId': companyId,
      'name': name,
      'title': title,
    };
  }

  factory DepartmentModel.fromJson(Map<String, dynamic> json) =>
      DepartmentModel(
        id: json['id'],
        companyId: json['company_id'],
        name: json['name'],
        title: json['title'],
      );

  // Method to update the model
  DepartmentModel copyWith({
    int? id,
    int? companyId,
    String? name,
    String? title,
  }) {
    return DepartmentModel(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      name: name ?? this.name,
      title: title ?? this.title,
    );
  }
}
