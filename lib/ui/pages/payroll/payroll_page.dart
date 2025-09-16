import 'package:animated_custom_dropdown/custom_dropdown.dart';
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
import 'package:tazk_force/ui/widgets/title_menu.dart';

class PayrollPage extends StatefulWidget {
  const PayrollPage({super.key});

  @override
  State<PayrollPage> createState() => _PayrollPageState();
}

class _PayrollPageState extends State<PayrollPage> {
  bool isLoading = true;
  EmployeeModel? employee;
  DateTime? selectedMonthYear;
  List<String> availableMonths = [];
  final monthYearCtrl = TextEditingController();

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

  DateTime parseMonthYear(String value) {
    final parts = value.split(' ');
    final month = parts[0];
    final year = int.parse(parts[1]);

    final monthMap = {
      'January': 1,
      'February': 2,
      'March': 3,
      'April': 4,
      'May': 5,
      'June': 6,
      'July': 7,
      'August': 8,
      'September': 9,
      'October': 10,
      'November': 11,
      'December': 12,
    };

    return DateTime(year, monthMap[month]!);
  }

  Widget body() {
    return ListView(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
      ),
      children: [
        const SizedBox(height: 20),
        const TitleMenu(title: "Filter"),
        const SizedBox(height: 8),
        availableMonths.isEmpty
            ? const Center(child: SizedBox())
            : CustomDropdown(
                hintText: 'Month and Year',
                items: availableMonths,
                controller: monthYearCtrl,
                onChanged: (value) {
                  setState(() {
                    selectedMonthYear = parseMonthYear(value);
                  });
                },
              ),
        const SizedBox(height: 20),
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

              // 🔹 generate daftar bulan dinamis
              if (availableMonths.isEmpty) {
                final months = state.payrolls
                    .where((p) => p.payrollDate != null)
                    .map((p) => DateFormat('MMMM yyyy').format(p.payrollDate!))
                    .toSet()
                    .toList();

                months.sort((a, b) {
                  final dateA = parseMonthYear(a);
                  final dateB = parseMonthYear(b);
                  return dateB.compareTo(dateA); // descending
                });

                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) {
                    setState(() {
                      availableMonths = months;
                      // awalnya tidak pilih bulan, tampilkan semua
                      selectedMonthYear = null;
                    });
                  }
                });
              }

              // 🔹 filter payrolls by bulan & tahun
              final filteredPayrolls = selectedMonthYear == null
                  ? state.payrolls // kalau belum pilih bulan → tampilkan semua
                  : state.payrolls.where((payroll) {
                      if (payroll.payrollDate == null) return false;
                      return payroll.payrollDate!.year ==
                              selectedMonthYear!.year &&
                          payroll.payrollDate!.month ==
                              selectedMonthYear!.month;
                    }).toList();

              return Column(
                children: filteredPayrolls.isEmpty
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
                        const SizedBox(height: 35),
                      ]
                    : filteredPayrolls.map((payroll) {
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
              // return Center(child: Text('Error'));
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
