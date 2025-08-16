class WorkorderParticipantModel {
  final int idWorkorder;
  final int idWorkorderEmployee;
  final int idEmployee;
  final String? firstname;
  final String? lastname;

  WorkorderParticipantModel({
    required this.idWorkorder,
    required this.idWorkorderEmployee,
    required this.idEmployee,
    required this.firstname,
    required this.lastname,
  });

  Map<String, dynamic> toJson() {
    return {
      'idWorkorder': idWorkorder,
      'idWorkorderEmployee': idWorkorderEmployee,
      'idEmployee': idEmployee,
      'firstname': firstname,
      'lastname': lastname,
    };
  }

  factory WorkorderParticipantModel.fromJson(Map<String, dynamic> json) =>
      WorkorderParticipantModel(
        idWorkorder: json['idWorkorder'],
        idWorkorderEmployee: json['idWorkorderEmployee'],
        idEmployee: json['idEmployee'],
        firstname: json['firstname'],
        lastname: json['lastname'],
      );

  WorkorderParticipantModel copyWith({
    int? idWorkorder,
    int? idWorkorderEmployee,
    int? idEmployee,
    String? firstname,
    String? lastname,
  }) {
    return WorkorderParticipantModel(
      idWorkorder: idWorkorder ?? this.idWorkorder,
      idWorkorderEmployee: idWorkorderEmployee ?? this.idWorkorderEmployee,
      idEmployee: idEmployee ?? this.idEmployee,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
    );
  }

  List<Object?> get props => [
        idWorkorder,
        idWorkorderEmployee,
        idEmployee,
        firstname,
        lastname,
      ];
}
