class CheckPointModel {
  final int idCheckpoint;
  final int employeeId;
  final String absenceDate;
  final String checkPoint;
  final String latitude;
  final String longitude;
  final String photoCheck;
  final String description;

  CheckPointModel({
    required this.idCheckpoint,
    required this.employeeId,
    required this.absenceDate,
    required this.checkPoint,
    required this.latitude,
    required this.longitude,
    required this.photoCheck,
    required this.description,
  });

  factory CheckPointModel.fromJson(Map<String, dynamic> json) {
    return CheckPointModel(
      idCheckpoint: json['idCheckpoint'],
      employeeId: json['employeeId'],
      absenceDate: json['absenceDate'],
      checkPoint: json['checkPoint'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      photoCheck: json['photoCheck'],
      description: json['description'],
    );
  }
}
