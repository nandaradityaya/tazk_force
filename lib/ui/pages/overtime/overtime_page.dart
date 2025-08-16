import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tazk_force/blocs/overtime/overtime_bloc.dart';
import 'package:tazk_force/blocs/overtime/overtime_event.dart';
import 'package:tazk_force/blocs/overtime/overtime_state.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/overtime_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_overtime.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class OvertimePage extends StatefulWidget {
  const OvertimePage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _OvertimePageState createState() => _OvertimePageState();
}

class _OvertimePageState extends State<OvertimePage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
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
              'Lembur',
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
                  // Custom Tab Bar
                  Container(
                    margin: const EdgeInsets.only(bottom: 20.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildTabButton('Pengajuan', 0),
                        _buildTabButton('Riwayat', 1),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSubmission(),
                        _buildHistoryOvertime(),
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
                title: 'Klik untuk mengajukan lembur',
                color: primaryColor,
                onPressed: () {
                  Navigator.pushNamed(context, '/apply-overtime');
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

  Widget _buildSubmission() {
    if (employee == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return BlocProvider(
      create: (context) =>
          OvertimeBloc(OvertimeService())..add(FetchOvertimes()),
      child: BlocBuilder<OvertimeBloc, OvertimeState>(
        builder: (context, state) {
          if (state is OvertimeSuccess) {
            final submissionOvertimes = state.overtimes
                .where((overtime) =>
                    (overtime.isApprove == 0 || overtime.isApprove == null) &&
                    overtime.employeeId == employee!.idEmployee)
                .toList()
              ..sort((a, b) {
                // Sort berdasarkan dateStart descending
                return b.dateStart!.compareTo(a.dateStart!);
              });

            return Column(
              children: [
                Expanded(
                  child: submissionOvertimes.isEmpty
                      ? Center(
                          child: Text(
                            "Tidak ada pengajuan lembur",
                            style: secondaryTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: semibold,
                            ),
                          ),
                        )
                      : ListView(
                          children: submissionOvertimes.map((overtime) {
                            return CardOvertime(overtime: overtime);
                          }).toList(),
                        ),
                ),
                Container(
                  height: 65, // Empty space for bottom navigation
                ),
              ],
            );
          } else if (state is OvertimeFailure &&
              state.error == "No Overtime Request") {
            // Tampilkan pesan khusus untuk data tidak ditemukan
            return Center(
              child: Text(
                "Tidak ada pengajuan lembur",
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

  Widget _buildHistoryOvertime() {
    if (employee == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return BlocProvider(
      create: (context) =>
          OvertimeBloc(OvertimeService())..add(FetchOvertimes()),
      child: BlocBuilder<OvertimeBloc, OvertimeState>(
        builder: (context, state) {
          if (state is OvertimeSuccess) {
            final historyOvertimes = state.overtimes
                .where((overtime) =>
                    (overtime.isApprove == 1 || overtime.isApprove == 2) &&
                    overtime.employeeId == employee!.idEmployee)
                .toList()
              ..sort((a, b) {
                return b.dateStart!.compareTo(a.dateStart!);
              });

            return Column(
              children: [
                Expanded(
                  child: historyOvertimes.isEmpty
                      ? Center(
                          child: Text(
                            "Tidak ada riwayat lembur",
                            style: secondaryTextStyle.copyWith(
                              fontSize: 14,
                              fontWeight: semibold,
                            ),
                          ),
                        )
                      : ListView(
                          children: historyOvertimes.map((overtime) {
                            return CardOvertime(overtime: overtime);
                          }).toList(),
                        ),
                ),
                Container(
                  height: 65,
                ),
              ],
            );
          } else if (state is OvertimeFailure &&
              state.error == "No Overtime Request") {
            // Tampilkan pesan khusus untuk data tidak ditemukan
            return Center(
              child: Text(
                "Tidak ada riwayat lembur",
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
