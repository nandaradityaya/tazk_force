import 'package:flutter/material.dart';

class TeamModel {
  final int? idEmployee;
  final int? userId;
  final String? firstname;
  final String? lastname;
  final String? code;
  final String? phone;
  final String? address;
  final String? jabatan;
  final TimeOfDay? timeStart;
  final TimeOfDay? timeEnd;
  final String? officeName;
  final int? officeId;
  final int? officeHourId;
  final DateTime? checkIn;
  final DateTime? checkOut;

  TeamModel({
    this.idEmployee,
    this.userId,
    this.code,
    this.firstname,
    this.lastname,
    this.phone,
    this.address,
    this.jabatan,
    this.timeStart,
    this.timeEnd,
    this.officeName,
    this.officeId,
    this.officeHourId,
    this.checkIn,
    this.checkOut,
  });

  factory TeamModel.fromJson(Map<String, dynamic> json) => TeamModel(
        idEmployee: json['idEmployee'],
        userId: json['userId'],
        code: json['code'],
        firstname: json['firstname'],
        lastname: json['lastname'],
        phone: json['phone'],
        jabatan: json['jabatan'],
        timeStart: _parseTimeOfDay(json['timeStart']),
        timeEnd: _parseTimeOfDay(json['timeEnd']),
        officeName: json['officeName'],
        officeId: json['officeId'],
        officeHourId: json['officeHourId'],
        checkIn:
            json['checkIn'] != null ? DateTime.parse(json['checkIn']) : null,
        checkOut:
            json['checkOut'] != null ? DateTime.parse(json['checkOut']) : null,
      );

  static TimeOfDay? _parseTimeOfDay(String? time) {
    if (time == null) return null;
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }

  // Fungsi untuk format time menjadi 24-jam
  String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return "$hour.$minute";
  }
}
