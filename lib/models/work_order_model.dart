class WorkorderModel {
  final int? idWorkorder;
  final int? companyId;
  final String? title;
  final String? description;
  final DateTime? dateStart;
  final DateTime? dateEnd;
  final int? target;
  final String? targetUnit;
  final String? tags;
  final int? parentId;
  final int? idEmployee;
  int? realisasi; // Make realisasi mutable for updates
  final String? fullname;
  final String? status;
  final String? notes;

  WorkorderModel({
    required this.idWorkorder,
    required this.companyId,
    required this.title,
    required this.description,
    required this.dateStart,
    required this.dateEnd,
    required this.target,
    required this.targetUnit,
    this.tags,
    this.parentId,
    required this.idEmployee,
    this.realisasi,
    this.fullname,
    this.status,
    this.notes,
  });

  Map<String, dynamic> toJson() {
    return {
      'idWorkorder': idWorkorder,
      'companyId': companyId,
      'title': title,
      'description': description,
      'dateStart': dateStart?.toIso8601String(),
      'dateEnd': dateEnd?.toIso8601String(),
      'target': target,
      'targetUnit': targetUnit,
      'tags': tags,
      'parentId': parentId,
      'idEmployee': idEmployee,
      'realisasi': realisasi,
      'fullname': fullname,
      'status': status,
      'notes': notes,
    };
  }

  factory WorkorderModel.fromJson(Map<String, dynamic> json) => WorkorderModel(
        idWorkorder: json['idWorkorder'],
        companyId: json['companyId'],
        title: json['title'],
        description: json['description'],
        dateStart: DateTime.parse(json['dateStart']),
        dateEnd: DateTime.parse(json['dateEnd']),
        target: json['target'],
        targetUnit: json['targetUnit'],
        tags: json['tags'],
        parentId: json['parentId'],
        idEmployee: json['idEmployee'],
        realisasi: json['realisasi'],
        fullname: json['fullname'],
        status: json['status'],
        notes: json['notes'],
      );

  WorkorderModel copyWith({
    int? idWorkorder,
    int? companyId,
    String? title,
    String? description,
    DateTime? dateStart,
    DateTime? dateEnd,
    int? target,
    String? targetUnit,
    String? tags,
    int? parentId,
    int? idEmployee,
    int? realisasi,
    String? fullname,
    String? status,
    String? notes,
  }) {
    return WorkorderModel(
      idWorkorder: idWorkorder ?? this.idWorkorder,
      companyId: companyId ?? this.companyId,
      title: title ?? this.title,
      description: description ?? this.description,
      dateStart: dateStart ?? this.dateStart,
      dateEnd: dateEnd ?? this.dateEnd,
      target: target ?? this.target,
      targetUnit: targetUnit ?? this.targetUnit,
      tags: tags ?? this.tags,
      parentId: parentId ?? this.parentId,
      idEmployee: idEmployee ?? this.idEmployee,
      realisasi: realisasi ?? this.realisasi,
      fullname: fullname ?? this.fullname,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  List<Object?> get props => [
        idWorkorder,
        companyId,
        title,
        description,
        dateStart,
        dateEnd,
        target,
        targetUnit,
        tags,
        parentId,
        idEmployee,
        realisasi,
        fullname,
        status,
        notes,
      ];
}
