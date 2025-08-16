import 'package:equatable/equatable.dart';

class PayrollModel extends Equatable {
  final int? idPayroll;
  final String? name;
  final DateTime? payrollDate;
  final int? payrollMonth;
  final int? payrollYear;

  const PayrollModel({
    this.idPayroll,
    this.name,
    this.payrollDate,
    this.payrollMonth,
    this.payrollYear,
  });

  Map<String, dynamic> toJson() {
    return {
      "idPayroll": idPayroll,
      "name": name,
      "payrollDate": payrollDate?.toIso8601String(), // Safe null check
      "payrollMonth": payrollMonth,
      "payrollYear": payrollYear,
    };
  }

  factory PayrollModel.fromJson(Map<String, dynamic> json) {
    return PayrollModel(
      idPayroll: json['idPayroll'] as int?,
      name: json['name'] as String?,
      payrollDate: json['payrollDate'] != null
          ? DateTime.tryParse(json['payrollDate'] as String) // Safe parsing
          : null,
      payrollMonth: json['payrollMonth'] as int?,
      payrollYear: json['payrollYear'] as int?,
    );
  }

  @override
  List<Object?> get props => [
        idPayroll,
        name,
        payrollDate,
        payrollMonth,
        payrollYear,
      ];
}
