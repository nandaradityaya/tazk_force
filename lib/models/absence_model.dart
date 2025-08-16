class AbsenceModel {
  final int? idAbsence;
  final int? employeeId;
  final DateTime? absenceDate;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final DateTime? checkPoint;
  final String? latitude;
  final String? longitude;
  final String? latitudeIn;
  final String? longitudeIn;
  final String? latitudeOut;
  final String? longitudeOut;
  final int? officeId;
  final String? photoIn;
  final String? photoOut;
  final String? photoCheck;
  final String? status;
  final String? description;
  final String? statusCheckIn;
  final String? statusCheckOut;

  AbsenceModel({
    this.idAbsence,
    this.employeeId,
    this.absenceDate,
    this.checkIn,
    this.checkOut,
    this.checkPoint,
    this.latitude,
    this.longitude,
    this.latitudeIn,
    this.longitudeIn,
    this.latitudeOut,
    this.longitudeOut,
    this.officeId,
    this.photoIn,
    this.photoOut,
    this.photoCheck,
    this.status,
    this.description,
    this.statusCheckIn,
    this.statusCheckOut,
  });

  // Factory method to create an instance from a JSON map
  factory AbsenceModel.fromJson(Map<String, dynamic> json) => AbsenceModel(
        idAbsence: json['idAbsence'],
        employeeId: json['employeeId'],
        absenceDate: json['absenceDate'] != null
            ? DateTime.parse(json['absenceDate'])
            : null,
        checkIn:
            json['checkIn'] != null ? DateTime.parse(json['checkIn']) : null,
        checkOut:
            json['checkOut'] != null ? DateTime.parse(json['checkOut']) : null,
        checkPoint: json['checkPoint'] != null
            ? DateTime.parse(json['checkPoint'])
            : null,
        latitude: json['latitude'],
        longitude: json['longitude'],
        latitudeIn: json['latitudeIn'],
        longitudeIn: json['longitudeIn'],
        latitudeOut: json['latitudeOut'],
        longitudeOut: json['longitudeOut'],
        officeId: json['officeId'],
        photoIn: json['photoIn'],
        photoOut: json['photoOut'],
        photoCheck: json['photoCheck'],
        status: json['status'],
        description: json['description'],
        statusCheckIn: json['statusCheckIn'],
        statusCheckOut: json['statusCheckOut'],
      );

  // Method to convert the instance into a JSON map
  Map<String, dynamic> toJson() => {
        "idAbsence": idAbsence,
        "employeeId": employeeId,
        "absenceDate": absenceDate?.toIso8601String(),
        "checkIn": checkIn?.toIso8601String(),
        "checkOut": checkOut?.toIso8601String(),
        "checkPoint": checkPoint?.toIso8601String(),
        "latitude": latitude,
        "longitude": longitude,
        "latitudeIn": latitudeIn,
        "longitudeIn": longitudeIn,
        "latitudeOut": latitudeOut,
        "longitudeOut": longitudeOut,
        "officeId": officeId,
        "photoIn": photoIn,
        "photoOut": photoOut,
        "photoCheck": photoCheck,
        "status": status,
        "description": description,
        "statusCheckIn": statusCheckIn,
        "statusCheckOut": statusCheckOut,
      };

  // copyWith method
  AbsenceModel copyWith({
    int? idAbsence,
    int? employeeId,
    DateTime? absenceDate,
    DateTime? checkIn,
    DateTime? checkOut,
    DateTime? checkPoint,
    String? latitude,
    String? longitude,
    String? latitudeIn,
    String? longitudeIn,
    String? latitudeOut,
    String? longitudeOut,
    int? officeId,
    String? photoIn,
    String? photoOut,
    String? photoCheck,
    String? status,
    String? description,
    String? statusCheckIn,
    String? statusCheckOut,
  }) {
    return AbsenceModel(
      idAbsence: idAbsence ?? this.idAbsence,
      employeeId: employeeId ?? this.employeeId,
      absenceDate: absenceDate ?? this.absenceDate,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      checkPoint: checkPoint ?? this.checkPoint,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      latitudeIn: latitudeIn ?? this.latitudeIn,
      longitudeIn: longitudeIn ?? this.longitudeIn,
      latitudeOut: latitudeOut ?? this.latitudeOut,
      longitudeOut: longitudeOut ?? this.longitudeOut,
      officeId: officeId ?? this.officeId,
      photoIn: photoIn ?? this.photoIn,
      photoOut: photoOut ?? this.photoOut,
      photoCheck: photoCheck ?? this.photoCheck,
      status: status ?? this.status,
      description: description ?? this.description,
      statusCheckIn: statusCheckIn ?? this.statusCheckIn,
      statusCheckOut: statusCheckOut ?? this.statusCheckOut,
    );
  }
}

class AbsenceDetailModel {
  final bool? success;
  final int? code;
  final String? status;
  final String? message;
  final List<AbsenceData>? data;

  AbsenceDetailModel({
    this.success,
    this.code,
    this.status,
    this.message,
    this.data,
  });

  factory AbsenceDetailModel.fromJson(Map<String, dynamic> json) {
    return AbsenceDetailModel(
      success: json['success'],
      code: json['code'],
      status: json['status'],
      message: json['message'],
      data: (json['data'] as List<dynamic>)
          .map((item) => AbsenceData.fromJson(item))
          .toList(),
    );
  }
}

class AbsenceData {
  final int? idAbsence;
  final String? typeAbsen;
  final DateTime? tanggalAbsen;
  final String? statusAbsen;
  final String? photo;
  final String? description;

  AbsenceData({
    this.idAbsence,
    this.typeAbsen,
    this.tanggalAbsen,
    this.statusAbsen,
    this.photo,
    this.description,
  });

  factory AbsenceData.fromJson(Map<String, dynamic> json) {
    return AbsenceData(
      idAbsence: json['idAbsence'],
      typeAbsen: json['typeAbsen'],
      tanggalAbsen: json['tanggalAbsen'] != null
          ? DateTime.parse(json['tanggalAbsen'])
          : null,
      statusAbsen: json['statusAbsen'],
      photo: json['photo'],
      description: json['description'],
    );
  }
}
