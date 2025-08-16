import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/absence/absence_bloc.dart';
import 'package:tazk_force/models/absence_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/get_days.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/card_history_attendance.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  final filterAttendanceCtrl = TextEditingController();
  bool isLoading = true;
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  Widget myAttendance(BuildContext context) {
    final today = DateTime.now();
    final daysInMonth = getDaysInMonth(today);

    return Container(
      margin: const EdgeInsets.only(
        top: 40,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocProvider(
            create: (context) =>
                AbsenceBloc(AbsenceService())..add(FetchAbsences()),
            child: BlocBuilder<AbsenceBloc, AbsenceState>(
              builder: (context, state) {
                if (state is AbsenceLoading) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                } else if (state is AbsenceSuccess) {
                  // Filter absences berdasarkan employeeId yang sesuai
                  if (employee == null) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Menyimpan absensi yang sudah ada
                  final employeeAbsences = state.absences
                      .where((absence) =>
                          absence.employeeId == employee!.idEmployee)
                      .toList();

                  return Column(
                    children: daysInMonth.isEmpty
                        ? [
                            Center(
                              child: Text(
                                "Tidak ada riwayat kehadiran",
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
                        : daysInMonth.map((day) {
                            final absenceForDay = employeeAbsences.firstWhere(
                              (absence) =>
                                  absence.absenceDate != null &&
                                  absence.absenceDate!.year == day.year &&
                                  absence.absenceDate!.month == day.month &&
                                  absence.absenceDate!.day == day.day,
                              orElse: () => AbsenceModel(
                                absenceDate: day,
                                checkIn: null,
                                checkPoint: null,
                                checkOut: null,
                                status: 'Kosong',
                              ),
                            );

                            return CardHistoryAttendance(
                              absence: absenceForDay,
                            );
                          }).toList(),
                  );
                } else if (state is AbsenceFailure) {
                  return Center(
                    child: Text('Failed to load absences: ${state.error}'),
                  );
                } else {
                  return const Center(
                      child: Text('Tidak ada riwayat kehadiran'));
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lightBackgroundColor = getBackgroundColor(themeProvider.isDarkMode);
    final primaryColor = getPrimaryColor(themeProvider.isDarkMode);
    Widget body() {
      return ListView(
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
        ),
        children: [
          const SizedBox(
            height: 20,
          ),
          // const TitleMenu(
          //   title: "Filter",
          // ),
          // const SizedBox(
          //   height: 8,
          // ),
          // CustomDropdown(
          //   hintText: 'Month and Year',
          //   items: const [
          //     'September 2024',
          //     'August 2024',
          //     'July 2024',
          //   ],
          //   controller: filterAttendanceCtrl,
          // ),
          myAttendance(context),
          // buildResults(context),
        ],
      );
    }

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Kehadiran',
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
          backgroundColor: primaryColor,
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
