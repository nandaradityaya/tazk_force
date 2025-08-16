import 'package:equatable/equatable.dart';

class PayrollDetailModel extends Equatable {
  final int? idPayrollDetail;
  final int? payrollId;
  final DateTime? payrollDate;
  final int? employeeId;
  final int? totalHariKerja;
  final int? totalHadir;
  final int? totalLemburJam;
  final int? totalLemburHari;
  final int? totalIjin;
  final int? totalSakit;
  final int? totalAlpha;
  final int? totalCuti;
  final double? gajiPokok;
  final double? tunjanganJabatan;
  final double? tunjanganTransport;
  final double? tunjanganOperasional;
  final double? tunjanganLembur;
  final double? tunjanganLemburJam;
  final double? tunjanganHk;
  final double? tunjanganMakan;
  final double? tunjanganInsentive;
  final double? tunjanganKesehatan;
  final double? tunjanganBonus;
  final double? tunjanganLainnya;
  final double? tunjanganTax;
  final double? tunjanganPulsa;
  final double? iuranBpjs;
  final double? iuranBpjsTk;
  final double? iuranArisan;
  final double? iuranCicilan;
  final double? iuranAdmBank;
  final double? iuranDplk;
  final double? iuranSakit;
  final double? iuranIjin;
  final double? iuranAlpha;
  final double? iuranPph;
  final double? iuranKoperasi;
  final double? iuranPinjaman;
  final double? iuranKeterlambatan;
  final double? iuranCico;
  final double? iuranBazis;
  final double? iuranLainnya;
  final double? denda;
  final double? nilaiLembur;
  final double? nilaiLemburJam;
  final double? nilaiProporsional;
  final double? totalPendapatan;
  final double? totalPotongan;
  final double? total;
  final double? thp;
  final String? status;
  final String? bankName;
  final String? bankAccountNo;
  final String? bankAccountName;
  final String? firstname;
  final String? lastname;
  final String? jabatan;
  final String? nip;
  final String? office;
  final String? picHcName;
  final String? note;
  final int? deleted;
  final DateTime? createdOn;
  final int? createdBy;
  final DateTime? modifiedOn;
  final int? modifiedBy;

  const PayrollDetailModel({
    this.idPayrollDetail,
    this.payrollId,
    this.payrollDate,
    this.employeeId,
    this.totalHariKerja,
    this.totalHadir,
    this.totalLemburJam,
    this.totalLemburHari,
    this.totalIjin,
    this.totalSakit,
    this.totalAlpha,
    this.totalCuti,
    this.gajiPokok,
    this.tunjanganJabatan,
    this.tunjanganTransport,
    this.tunjanganOperasional,
    this.tunjanganLembur,
    this.tunjanganLemburJam,
    this.tunjanganHk,
    this.tunjanganMakan,
    this.tunjanganInsentive,
    this.tunjanganKesehatan,
    this.tunjanganBonus,
    this.tunjanganLainnya,
    this.tunjanganTax,
    this.tunjanganPulsa,
    this.iuranBpjs,
    this.iuranBpjsTk,
    this.iuranArisan,
    this.iuranCicilan,
    this.iuranAdmBank,
    this.iuranDplk,
    this.iuranSakit,
    this.iuranIjin,
    this.iuranAlpha,
    this.iuranPph,
    this.iuranKoperasi,
    this.iuranPinjaman,
    this.iuranKeterlambatan,
    this.iuranCico,
    this.iuranBazis,
    this.iuranLainnya,
    this.denda,
    this.nilaiLembur,
    this.nilaiLemburJam,
    this.nilaiProporsional,
    this.totalPendapatan,
    this.totalPotongan,
    this.total,
    this.thp,
    this.status,
    this.bankName,
    this.bankAccountNo,
    this.bankAccountName,
    this.firstname,
    this.lastname,
    this.jabatan,
    this.nip,
    this.office,
    this.picHcName,
    this.note,
    this.deleted,
    this.createdOn,
    this.createdBy,
    this.modifiedOn,
    this.modifiedBy,
  });

  factory PayrollDetailModel.fromJson(Map<String, dynamic> json) {
    return PayrollDetailModel(
      idPayrollDetail: json['idPayrollDetail'] as int?,
      payrollId: json['payrollId'] as int?,
      payrollDate: json['payrollDate'] != null
          ? DateTime.tryParse(json['payrollDate'])
          : null,
      employeeId: json['employeeId'] as int?,
      totalHariKerja: json['totalHariKerja'] as int?,
      totalHadir: json['totalHadir'] as int?,
      totalLemburJam: json['totalLemburJam'] as int?,
      totalLemburHari: json['totalLemburHari'] as int?,
      totalIjin: json['totalIjin'] as int?,
      totalSakit: json['totalSakit'] as int?,
      totalAlpha: json['totalAlpha'] as int?,
      totalCuti: json['totalCuti'] as int?,
      gajiPokok: (json['gajiPokok'] as num?)?.toDouble(),
      tunjanganJabatan: (json['tunjanganJabatan'] as num?)?.toDouble(),
      tunjanganTransport: (json['tunjanganTransport'] as num?)?.toDouble(),
      tunjanganOperasional: (json['tunjanganOperasional'] as num?)?.toDouble(),
      tunjanganLembur: (json['tunjanganLembur'] as num?)?.toDouble(),
      tunjanganLemburJam: (json['tunjanganLemburJam'] as num?)?.toDouble(),
      tunjanganHk: (json['tunjanganHk'] as num?)?.toDouble(),
      tunjanganMakan: (json['tunjanganMakan'] as num?)?.toDouble(),
      tunjanganInsentive: (json['tunjanganInsentive'] as num?)?.toDouble(),
      tunjanganKesehatan: (json['tunjanganKesehatan'] as num?)?.toDouble(),
      tunjanganBonus: (json['tunjanganBonus'] as num?)?.toDouble(),
      tunjanganLainnya: (json['tunjanganLainnya'] as num?)?.toDouble(),
      tunjanganTax: (json['tunjanganTax'] as num?)?.toDouble(),
      tunjanganPulsa: (json['tunjanganPulsa'] as num?)?.toDouble(),
      iuranBpjs: (json['iuranBpjs'] as num?)?.toDouble(),
      iuranBpjsTk: (json['iuranBpjsTk'] as num?)?.toDouble(),
      iuranArisan: (json['iuranArisan'] as num?)?.toDouble(),
      iuranCicilan: (json['iuranCicilan'] as num?)?.toDouble(),
      iuranAdmBank: (json['iuranAdmBank'] as num?)?.toDouble(),
      iuranDplk: (json['iuranDplk'] as num?)?.toDouble(),
      iuranSakit: (json['iuranSakit'] as num?)?.toDouble(),
      iuranIjin: (json['iuranIjin'] as num?)?.toDouble(),
      iuranAlpha: (json['iuranAlpha'] as num?)?.toDouble(),
      iuranPph: (json['iuranPph'] as num?)?.toDouble(),
      iuranKoperasi: (json['iuranKoperasi'] as num?)?.toDouble(),
      iuranPinjaman: (json['iuranPinjaman'] as num?)?.toDouble(),
      iuranKeterlambatan: (json['iuranKeterlambatan'] as num?)?.toDouble(),
      iuranCico: (json['iuranCico'] as num?)?.toDouble(),
      iuranBazis: (json['iuranBazis'] as num?)?.toDouble(),
      iuranLainnya: (json['iuranLainnya'] as num?)?.toDouble(),
      denda: (json['denda'] as num?)?.toDouble(),
      nilaiLembur: (json['nilaiLembur'] as num?)?.toDouble(),
      nilaiLemburJam: (json['nilaiLemburJam'] as num?)?.toDouble(),
      nilaiProporsional: (json['nilaiProporsional'] as num?)?.toDouble(),
      totalPendapatan: (json['totalPendapatan'] as num?)?.toDouble(),
      totalPotongan: (json['totalPotongan'] as num?)?.toDouble(),
      total: (json['total'] as num?)?.toDouble(),
      thp: (json['thp'] as num?)?.toDouble(),
      status: json['status'] as String?,
      bankName: json['bankName'] as String?,
      bankAccountNo: json['bankAccountNo'] as String?,
      bankAccountName: json['bankAccountName'] as String?,
      firstname: json['firstname'] as String?,
      lastname: json['lastname'] as String?,
      jabatan: json['jabatan'] as String?,
      nip: json['nip'] as String?,
      office: json['office'] as String?,
      picHcName: json['picHcName'] as String?,
      note: json['note'] as String?,
      deleted: json['deleted'] as int?,
      createdOn: json['createdOn'] != null
          ? DateTime.tryParse(json['createdOn'])
          : null,
      createdBy: json['createdBy'] as int?,
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.tryParse(json['modifiedOn'])
          : null,
      modifiedBy: json['modifiedBy'] as int?,
    );
  }

  @override
  List<Object?> get props => [
        idPayrollDetail,
        payrollId,
        payrollDate,
        employeeId,
        totalHariKerja,
        totalHadir,
        totalLemburJam,
        totalLemburHari,
        totalIjin,
        totalSakit,
        totalAlpha,
        totalCuti,
        gajiPokok,
        tunjanganJabatan,
        tunjanganTransport,
        tunjanganOperasional,
        tunjanganLembur,
        tunjanganLemburJam,
        tunjanganHk,
        tunjanganMakan,
        tunjanganInsentive,
        tunjanganKesehatan,
        tunjanganBonus,
        tunjanganLainnya,
        tunjanganTax,
        tunjanganPulsa,
        iuranBpjs,
        iuranBpjsTk,
        iuranArisan,
        iuranCicilan,
        iuranAdmBank,
        iuranDplk,
        iuranSakit,
        iuranIjin,
        iuranAlpha,
        iuranPph,
        iuranKoperasi,
        iuranPinjaman,
        iuranKeterlambatan,
        iuranCico,
        iuranBazis,
        iuranLainnya,
        denda,
        nilaiLembur,
        nilaiLemburJam,
        nilaiProporsional,
        totalPendapatan,
        totalPotongan,
        total,
        thp,
        status,
        bankName,
        bankAccountNo,
        bankAccountName,
        firstname,
        lastname,
        jabatan,
        nip,
        office,
        picHcName,
        note,
        deleted,
        createdOn,
        createdBy,
        modifiedOn,
        modifiedBy,
      ];
}
