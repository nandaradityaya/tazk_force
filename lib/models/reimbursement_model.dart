import 'package:intl/intl.dart'; // Import untuk format tanggal

class ReimbursementModel {
  final int? idReimburse;
  final int? amount;
  final String? reimburseType;
  final String? description;
  final String? fullname;
  final String? status;
  final DateTime? dateReimburse;
  final String? attachment;
  final String? attachment2;
  final String? attachment3;

  ReimbursementModel({
    this.idReimburse,
    this.amount,
    this.reimburseType,
    this.description,
    this.fullname,
    this.status,
    this.dateReimburse,
    this.attachment,
    this.attachment2,
    this.attachment3,
  });

  // Factory method untuk parsing JSON
  factory ReimbursementModel.fromJson(Map<String, dynamic> json) =>
      ReimbursementModel(
        idReimburse: json['idReimburse'],
        amount: int.tryParse(json['amount'].toString()),
        reimburseType: json['reimburseType'],
        description: json['description'],
        fullname: json['fullname'],
        status: json['status'],
        dateReimburse: DateTime.tryParse(json['dateReimburse']),
        attachment: json['attachment'] as String?,
        attachment2: json['attachment2'] as String?,
        attachment3: json['attachment3'] as String?,
      );

  // Method untuk memformat tanggal menjadi string yang lebih mudah dibaca
  String get formattedDate {
    if (dateReimburse != null) {
      return DateFormat('dd MMM yyyy').format(dateReimburse!); // Format tanggal
    }
    return 'No Date';
  }
}
