import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/payroll/payroll_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/payroll/payroll_detail_page.dart';
import 'package:tazk_force/ui/widgets/card_payroll.dart';
import 'package:tazk_force/ui/widgets/skeleton.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

final monthYearCtrl = TextEditingController();

class PayrollPage extends StatefulWidget {
  const PayrollPage({super.key});

  @override
  State<PayrollPage> createState() => _PayrollPageState();
}

class _PayrollPageState extends State<PayrollPage> {
  bool isLoading = true;
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    context.read<PayrollBloc>().add(FetchPayrolls());
  }

  Future<void> loadEmployeeData() async {
    setState(() {
      isLoading = true;
    });
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  Widget body() {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
      ),
      children: [
        const SizedBox(height: 30),
        BlocBuilder<PayrollBloc, PayrollState>(
          builder: (context, state) {
            if (state is PayrollLoading) {
              return ListView.builder(
                shrinkWrap:
                    true, // Mengatur ListView agar sesuai dengan tinggi konten
                physics:
                    const NeverScrollableScrollPhysics(), // Mencegah scroll di dalam ListView
                itemCount: 8,
                itemBuilder: (context, index) {
                  return Container(
                    width: double.infinity,
                    height: 60,
                    margin: const EdgeInsets.only(
                      bottom: 12,
                    ),
                    decoration: BoxDecoration(
                      color: whiteColor,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          spreadRadius: 2,
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: const Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Skeleton(
                              width: 60,
                              height: 10,
                            ),
                            SizedBox(
                              height: 8,
                            ),
                            Skeleton(
                              width: 80,
                              height: 10,
                            )
                          ],
                        ),
                        Spacer(),
                        Skeleton(
                          width: 60,
                          height: 10,
                        )
                      ],
                    ),
                  );
                },
              );
            } else if (state is PayrollSuccess) {
              // Pastikan employee sudah terisi sebelum melakukan filter
              if (employee == null) {
                return const Center(child: CircularProgressIndicator());
              }

              return Column(
                children: state.payrolls.isEmpty
                    ? [
                        Center(
                          child: Text(
                            "Tidak ada riwayat gaji",
                            style: secondaryTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: semibold,
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 35,
                        )
                      ]
                    : state.payrolls.map((payroll) {
                        return CardPayroll(
                          payrollId: payroll.idPayroll!,
                          name: payroll.name ?? "-",
                          period: DateFormat('dd MMM yyyy')
                              .format(payroll.payrollDate!),
                          onTap: () {
                            navigateToPayrollDetail(
                                context, payroll.idPayroll!);
                          },
                        );
                      }).toList(),
              );
            } else if (state is PayrollFailure) {
              // return Center(child: Text('Error: ${state.error}'));
              return const Center(
                  child: Text('Terjadi kesalahan. Silakan coba lagi nanti'));
            } else {
              return const SizedBox.shrink();
            }
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Gaji',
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
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      body: body(),
    );
  }
}
