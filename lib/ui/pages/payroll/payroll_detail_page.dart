import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/payroll_detail/payroll_detail_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/payroll_detail_model.dart';
import 'package:tazk_force/services/payroll_detail_service.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

// Tambahan untuk PDF
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

void navigateToPayrollDetail(BuildContext context, int idPayroll) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => BlocProvider(
        create: (context) => PayrollDetailBloc(PayrollDetailService()),
        child: PayrollDetailPage(idPayroll: idPayroll),
      ),
    ),
  );
}

class PayrollDetailPage extends StatefulWidget {
  final int idPayroll;

  const PayrollDetailPage({super.key, required this.idPayroll});

  @override
  _PayrollDetailPageState createState() => _PayrollDetailPageState();
}

class _PayrollDetailPageState extends State<PayrollDetailPage> {
  PayrollDetailModel? payrollDetail;
  bool isLoading = true;
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
  }

  // Fungsi generate PDF
  Future<void> _generatePdf(PayrollDetailModel detail) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Center(
            child: pw.Text("Slip Gaji",
                style:
                    pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 20),

          // Bagian Data Karyawan
          pw.Text("Informasi Karyawan",
              style:
                  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headerAlignment: pw.Alignment.centerLeft,
            cellAlignment: pw.Alignment.centerLeft,
            data: [
              ["Office", detail.office ?? ""],
              ["Nama Karyawan", "${detail.firstname} ${detail.lastname}"],
              ["NIP", detail.nip ?? ""],
              ["Jabatan", detail.jabatan ?? ""],
              [
                "No Rekening",
                "${detail.bankName ?? ""} ${detail.bankAccountNo ?? ""}"
              ],
            ],
          ),
          pw.SizedBox(height: 20),

          // Pendapatan
          pw.Text("Pendapatan",
              style:
                  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: ["Keterangan", "Jumlah"],
            data: [
              ["Gaji Pokok", _formatNumber(detail.gajiPokok)],
              ["Tunjangan Jabatan", _formatNumber(detail.tunjanganJabatan)],
              [
                "Tunjangan Operasional",
                _formatNumber(detail.tunjanganOperasional)
              ],
              ["Tunjangan Pulsa", _formatNumber(detail.tunjanganPulsa)],
              ["Tunjangan Lainnya", _formatNumber(detail.tunjanganLainnya)],
              ["Tax Allowance", _formatNumber(detail.tunjanganTax)],
              ["Lembur", _formatNumber(detail.tunjanganLemburJam)],
              ["TOTAL", _formatNumber(detail.totalPendapatan)],
            ],
          ),
          pw.SizedBox(height: 20),

          // Potongan
          pw.Text("Potongan",
              style:
                  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headers: ["Keterangan", "Jumlah"],
            data: [
              ["Potongan Absen", _formatNumber(detail.iuranAlpha)],
              [
                "Potongan Keterlambatan",
                _formatNumber(detail.iuranKeterlambatan)
              ],
              ["Potongan Tidak CI/CO", _formatNumber(detail.iuranCico)],
              ["Jaminan Pensiun", _formatNumber(detail.iuranDplk)],
              ["Potongan PPH21", _formatNumber(detail.iuranPph)],
              ["Potongan Lainnya", _formatNumber(detail.iuranLainnya ?? 0)],
              ["TOTAL", _formatNumber(detail.totalPotongan)],
            ],
          ),
          pw.SizedBox(height: 20),

          // Sub Total & Take Home Pay
          pw.Text("Ringkasan",
              style:
                  pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table.fromTextArray(
            headerAlignment: pw.Alignment.centerLeft,
            cellAlignment: pw.Alignment.centerLeft,
            data: [
              ["Sub Total", _formatNumber(detail.total)],
              ["Pinjaman Koperasi", _formatNumber(detail.iuranPinjaman)],
              ["Iuran Koperasi", _formatNumber(detail.iuranKoperasi)],
              ["Iuran Baziz", _formatNumber(detail.iuranBazis)],
              ["Take Home Pay", _formatNumber(detail.total)],
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  static String _formatNumber(num? value) {
    return NumberFormat("#,##0", "id_ID").format(value ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final secondaryTextStyle = getSecondaryTextStyle(isDarkMode);

    context.read<PayrollDetailBloc>().add(FetchPayrollDetail(widget.idPayroll));

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Detail Gaji',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          leading: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              color: whiteColor,
              iconSize: 14,
              onPressed: () {
                Navigator.pop(context);
              },
            ),
          ),
          backgroundColor: isDarkMode ? darkColor : primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
          ),
          actions: [
            // Tambah tombol Download PDF
            BlocBuilder<PayrollDetailBloc, PayrollDetailState>(
              builder: (context, state) {
                if (state is PayrollDetailSuccess) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 20.0, right: 10),
                    child: IconButton(
                      icon: const Icon(Icons.download),
                      color: whiteColor,
                      onPressed: () {
                        _generatePdf(state.payrollDetail);
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
      body: BlocBuilder<PayrollDetailBloc, PayrollDetailState>(
        builder: (context, state) {
          if (state is PayrollDetailLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is PayrollDetailSuccess) {
            final detail = state.payrollDetail;
            return ListView(
              children: [
                Container(
                  margin: const EdgeInsets.only(
                    top: defaultMargin,
                    left: defaultMargin,
                    right: defaultMargin,
                    bottom: 50,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.30,
                            child: CustomText(
                              title: 'Office',
                              titleColor: secondaryTextStyle,
                            ),
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: Text(
                              ": ${detail.office}",
                              style: blackTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Nama Karyawan',
                            titleColor: secondaryTextStyle,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: Text(
                              ": ${detail.firstname} ${detail.lastname}",
                              style: blackTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'NIP',
                            titleColor: secondaryTextStyle,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: Text(
                              ": ${detail.nip}",
                              style: blackTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Jabatan',
                            titleColor: secondaryTextStyle,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: Text(
                              ": ${detail.jabatan}",
                              style: blackTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'No Rekening',
                            titleColor: secondaryTextStyle,
                          ),
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: Text(
                              ": ${detail.bankName} ${detail.bankAccountNo}",
                              style: blackTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                              textAlign: TextAlign.start,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "PENDAPATAN",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            "JUMLAH",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Gaji Pokok',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.gajiPokok),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Tunjangan Jabatan',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.tunjanganJabatan),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Tunjangan Operasional',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.tunjanganOperasional),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Tunjangan Pulsa',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.tunjanganPulsa),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Tunjangan Lainnya',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.tunjanganLainnya),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Tax Allowance',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.tunjanganTax),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Lembur',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.tunjanganLemburJam),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "TOTAL PENDAPATAN",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.totalPendapatan),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "POTONGAN",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            "JUMLAH",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Potongan Absen',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranAlpha),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Potongan Keterlambatan',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranKeterlambatan),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: 'Potongan Tidak CI/CO',
                            titleColor: secondaryTextStyle,
                          ),
                          CustomText(
                            title: NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranCico),
                            titleColor: blackTextStyle,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: "Jaminan Pensiun",
                            titleColor: secondaryTextStyle,
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranDplk),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: "Potongan PPH21",
                            titleColor: secondaryTextStyle,
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranPph),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: "Potongan Lainnya",
                            titleColor: secondaryTextStyle,
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranLainnya ?? 0),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "TOTAL POTONGAN",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.totalPotongan),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "SUB TOTAL",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID").format(detail.total),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: "Pinjaman Koperasi",
                            titleColor: secondaryTextStyle,
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranPinjaman),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: "Iuran Koperasi",
                            titleColor: secondaryTextStyle,
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranKoperasi),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CustomText(
                            title: "Iuran Baziz",
                            titleColor: secondaryTextStyle,
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID")
                                .format(detail.iuranBazis),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 8,
                      ),
                      Divider(
                        color: lightSecondary,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "TAKE HOME PAY",
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                          Text(
                            NumberFormat("#,##0", "id_ID").format(detail.total),
                            style: blackTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          } else if (state is PayrollDetailFailure) {
            return const Center(child: Text('Error'));
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
