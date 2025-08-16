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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final secondaryTextStyle = getSecondaryTextStyle(isDarkMode);

    print("widget.idPayroll");
    print(widget.idPayroll);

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
            return Center(child: Text('Error: ${state.error}'));
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: secondaryTextStyle),
          Text(value, style: blackTextStyle),
        ],
      ),
    );
  }
}
