import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tazk_force/blocs/leave/leave_bloc.dart';
import 'package:tazk_force/blocs/leave/leave_event.dart';
import 'package:tazk_force/blocs/leave/leave_state.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/leave_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_leave.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class LeavePage extends StatefulWidget {
  const LeavePage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _LeavePageState createState() => _LeavePageState();
}

class _LeavePageState extends State<LeavePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  final double maxLeave = 12.0;
  final double usedLeave = 8.0;

  double get remainingLeave => maxLeave - usedLeave;
  bool isLoading = false;
  EmployeeModel? employee;
  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Izin',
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
      body: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(
              top: 40,
              left: 20,
              right: 20,
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                children: [
                  // Stack(
                  //   alignment: Alignment.center,
                  //   children: [
                  //     SizedBox.square(
                  //       dimension: 170,
                  //       child: CircularProgressIndicator(
                  //         value: usedLeave / maxLeave,
                  //         color: primaryColor,
                  //         backgroundColor: const Color(0xffD9D9D9),
                  //         strokeWidth: 20.0,
                  //       ),
                  //     ),
                  //     Column(
                  //       mainAxisSize: MainAxisSize.min,
                  //       children: [
                  //         Text(
                  //           '${remainingLeave.toInt()}',
                  //           style: blackTextStyle.copyWith(
                  //             fontSize: 28.0,
                  //             fontWeight: semibold,
                  //             color: blackColor,
                  //           ),
                  //         ),
                  //         const SizedBox(
                  //           height: 2,
                  //         ),
                  //         Text(
                  //           'Leave Balance',
                  //           style: blackTextStyle.copyWith(
                  //             fontSize: 16.0,
                  //             fontWeight: semibold,
                  //             color: secondaryColor,
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ],
                  // ),
                  // const SizedBox(
                  //   height: 32,
                  // ),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                  //   children: [
                  //     const LeaveBalance(
                  //       title: 'Total Leave',
                  //       total: '12',
                  //       color: Color(0xffD9D9D9),
                  //     ),
                  //     LeaveBalance(
                  //       title: 'Used Leave',
                  //       total: '8',
                  //       color: primaryColor,
                  //     ),
                  //   ],
                  // ),
                  // Custom Tab Bar
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTabButton('Pengajuan ', 0),
                        _buildTabButton('Riwayat', 1),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildUpcomingLeave(),
                        _buildHistoryLeave(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: CustomFilledButton(
                title: 'Klik untuk mengajukan izin',
                color: primaryColor,
                onPressed: () {
                  Navigator.pushNamed(context, '/apply-leave');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _tabController.index = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13.0),
        width: 165,
        decoration: BoxDecoration(
            color: _tabController.index == index ? lightPrimary : null,
            borderRadius: BorderRadius.circular(100.0),
            border: Border.all(
                color: _tabController.index == index
                    ? lightPrimary
                    : secondaryColor)),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.manrope(
              color:
                  _tabController.index == index ? primaryColor : secondaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUpcomingLeave() {
    if (employee == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return BlocProvider(
      create: (context) => LeaveBloc(LeaveService())..add(FetchLeaves()),
      child: BlocBuilder<LeaveBloc, LeaveState>(
        builder: (context, state) {
          if (state is LeaveSuccess) {
            // Filter and sort leaves for upcoming (isApprove = 0) dan employee ID yang sesuai
            final upcomingLeaves = state.leaves
                .where((leave) =>
                    leave.isApprove == 0 &&
                    leave.employeeId == employee!.idEmployee)
                .toList()
              ..sort((a, b) {
                // Handle null values by treating them as DateTime.min
                final aDate =
                    a.dateStart ?? DateTime.fromMillisecondsSinceEpoch(0);
                final bDate =
                    b.dateStart ?? DateTime.fromMillisecondsSinceEpoch(0);
                return bDate.compareTo(aDate); // Sort by dateStart descending
              });

            return Column(
              children: [
                Expanded(
                  child: upcomingLeaves.isEmpty
                      ? Center(
                          child: Text(
                            "Tidak ada permintaan izin",
                            style: secondaryTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: semibold,
                            ),
                          ),
                        )
                      : ListView(
                          children: upcomingLeaves.map((leave) {
                            return CardLeave(leave: leave);
                          }).toList(),
                        ),
                ),
                Container(
                  height: 65, // Height of the empty container
                ),
              ],
            );
          } else if (state is LeaveFailed &&
              state.error == "No Leave Request") {
            // Tampilkan pesan khusus untuk data tidak ditemukan
            return Center(
              child: Text(
                "Tidak ada permintaan izin",
                style: secondaryTextStyle.copyWith(
                  fontSize: 14,
                  fontWeight: semibold,
                ),
              ),
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }

  Widget _buildHistoryLeave() {
    if (employee == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return BlocProvider(
      create: (context) => LeaveBloc(LeaveService())..add(FetchLeaves()),
      child: BlocBuilder<LeaveBloc, LeaveState>(
        builder: (context, state) {
          if (state is LeaveSuccess) {
            // Filter and sort leaves for history (isApprove = 1 atau 2) dan employee ID yang sesuai
            final historyLeaves = state.leaves
                .where((leave) =>
                    (leave.isApprove == 1 || leave.isApprove == 2) &&
                    leave.employeeId == employee!.idEmployee)
                .toList()
              ..sort((a, b) {
                // Handle null values by treating them as DateTime.min
                final aDate =
                    a.dateStart ?? DateTime.fromMillisecondsSinceEpoch(0);
                final bDate =
                    b.dateStart ?? DateTime.fromMillisecondsSinceEpoch(0);
                return bDate.compareTo(aDate); // Sort by dateStart descending
              });

            return Column(
              children: [
                Expanded(
                  child: historyLeaves.isEmpty
                      ? Center(
                          child: Text(
                            "Tidak ada riwayat izin",
                            style: secondaryTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: semibold,
                            ),
                          ),
                        )
                      : ListView(
                          children: historyLeaves.map((leave) {
                            return CardLeave(leave: leave);
                          }).toList(),
                        ),
                ),
                Container(
                  height: 55, // Height of the empty container
                ),
              ],
            );
          } else if (state is LeaveFailed &&
              state.error == "No Leave Request") {
            // Tampilkan pesan khusus untuk data tidak ditemukan
            return Center(
              child: Text(
                "Tidak ada permintaan izin",
                style: secondaryTextStyle.copyWith(
                  fontSize: 14,
                  fontWeight: semibold,
                ),
              ),
            );
          }

          return const Center(
            child: CircularProgressIndicator(),
          );
        },
      ),
    );
  }
}
