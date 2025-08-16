class LeaveTypeModel {
  final int? idLeaveTypeModel;
  final String? name;
  final String? category;

  LeaveTypeModel({
    this.idLeaveTypeModel,
    this.name,
    this.category,
  });

  // Menambahkan toJson method
  Map<String, dynamic> toJson() {
    return {
      'idLeaveTypeModel': idLeaveTypeModel,
      'name': name,
      'category': category,
    };
  }

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) => LeaveTypeModel(
        idLeaveTypeModel: json['id_leave_type'],
        name: json['name'],
        category: json['category'],
      );
}
