import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/dashboard_management/dashboard_management_bloc.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/appbar.dart';
import 'package:tazk_force/ui/widgets/card_dahboard.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DateTime date = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  void _fetchDashboardData() {
    context
        .read<DashboardManagementBloc>()
        .add(FetchDashboardData(DateFormat('yyyy-MM-dd').format(date)));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Scaffold(
      appBar: CustomAppBar(
        title: "Employee Dashboard",
        onPressed: () {
          Navigator.pushNamed(context, '/home');
        },
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(defaultMargin),
            children: [
              Text(
                "Filter Date",
                style: blackTextStyle.copyWith(
                  fontSize: 14,
                  fontWeight: medium,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    foregroundColor: blackColor,
                    backgroundColor: whiteColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                        vertical: 8.0, horizontal: 12.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () async {
                    DateTime? newDate = await showDatePicker(
                      context: context,
                      initialDate: date,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2100),
                    );

                    if (newDate == null) return;

                    setState(() {
                      date = newDate; // Update tanggal di UI
                      _fetchDashboardData();
                    });
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('d MMM yyyy').format(date),
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: regular,
                        ),
                      ),
                      Icon(Icons.calendar_month_outlined,
                          color: secondaryColor),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              BlocBuilder<DashboardManagementBloc, DashboardManagementState>(
                builder: (context, state) {
                  if (state is DashboardManagementLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is DashboardManagementFailure) {
                    return Center(child: Text("Error: ${state.error}"));
                  } else if (state is DashboardManagementSuccess) {
                    final data = state.dashboard;
                    return Column(
                      children: [
                        CardTotalEmployee(
                          title: "Total Employee",
                          imageUrl: 'assets/ic_total_employee.svg',
                          totalEmployee: data.totalEmployee.toString(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CardAttendanceDahboard(
                              title: "Check In",
                              imageUrl: 'assets/ic_clockin_widget.svg',
                              totalAttendance: data.totalCheckIn.toString(),
                              titleOnTime: "On Time",
                              totalOnTime: data.totalOnTimeIn.toString(),
                              titleLate: "Late",
                              totalLate:
                                  (data.totalCheckIn - data.totalOnTimeIn)
                                      .toString(),
                            ),
                            CardAttendanceDahboard(
                              title: "Check Out",
                              imageUrl: 'assets/ic_clockout_widget.svg',
                              totalAttendance: "${data.totalCheckIn}",
                              titleOnTime: "On Time",
                              totalOnTime: "${data.totalOnTimeOut}",
                              titleLate: "Early",
                              totalLate: "${data.totalEarlyOut}",
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CardCheckPointDahboard(
                          title: "Check Point",
                          imageUrl: 'assets/ic_check_point.svg',
                          activities: data.totalActivity.toString(),
                          employee: data.totalEmployeeActivity.toString(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            CardOvertimeDashboard(
                              title: "Lembur",
                              totalOvertime: data.totalLembur.toString(),
                            ),
                            CardLeaveDashboard(
                              title: "Cuti",
                              totalCuti: data.totalCuti.toString(),
                              totalIjin: data.totalIjin.toString(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        CardWorkorderDashboard(
                          totalWoOpen: "${data.totalWoOpen}",
                          totalWoClose: "${data.totalWoClose}",
                          totalWoProgress: "${data.totalWoProgress}",
                          totalWoOnTime: "${data.totalWoOnTime}",
                          totalWoOverdue: "${data.totalWoOverdue}",
                        ),
                      ],
                    );
                  }
                  return const Center(child: Text("No data available"));
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
