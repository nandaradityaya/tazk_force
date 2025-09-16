import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
import 'package:tazk_force/ui/widgets/title_menu.dart';

class AttendanceHistoryPage extends StatefulWidget {
  const AttendanceHistoryPage({super.key});

  @override
  State<AttendanceHistoryPage> createState() => _AttendanceHistoryPageState();
}

class _AttendanceHistoryPageState extends State<AttendanceHistoryPage> {
  final filterAttendanceCtrl = TextEditingController();
  bool isLoading = true;
  EmployeeModel? employee;

  // 🔹 state baru
  DateTime? selectedMonthYear;
  List<String> availableMonths = [];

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

  // 🔹 helper untuk parsing string "September 2025" → DateTime(2025, 9)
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

  Widget myAttendance(BuildContext context) {
    // kalau belum pilih, default bulan ini
    final targetDate = selectedMonthYear ?? DateTime.now();
    final daysInMonth = getDaysInMonth(targetDate);

    return Container(
      margin: const EdgeInsets.only(top: 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BlocProvider(
            create: (context) =>
                AbsenceBloc(AbsenceService())..add(FetchAbsences()),
            child: BlocBuilder<AbsenceBloc, AbsenceState>(
              builder: (context, state) {
                if (state is AbsenceLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is AbsenceSuccess) {
                  if (employee == null) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // 🔹 generate daftar bulan dinamis dari API
                  if (availableMonths.isEmpty) {
                    final months = state.absences
                        .where((a) => a.absenceDate != null)
                        .map((a) =>
                            DateFormat('MMMM yyyy').format(a.absenceDate!))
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
                          if (selectedMonthYear == null) {
                            final nowMonthYear =
                                DateFormat('MMMM yyyy').format(DateTime.now());
                            if (availableMonths.contains(nowMonthYear)) {
                              selectedMonthYear = parseMonthYear(nowMonthYear);
                              filterAttendanceCtrl.text = nowMonthYear;
                            }
                          }
                        });
                      }
                    });
                  }

                  // 🔹 filter absensi berdasarkan employeeId & bulan terpilih
                  final employeeAbsences = state.absences.where((absence) {
                    return absence.employeeId == employee!.idEmployee &&
                        absence.absenceDate != null &&
                        absence.absenceDate!.year == targetDate.year &&
                        absence.absenceDate!.month == targetDate.month;
                  }).toList();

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
                            const SizedBox(height: 35)
                          ]
                        : daysInMonth.map((day) {
                            final absenceForDay = employeeAbsences.firstWhere(
                              (absence) =>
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
                              employee: employee!,
                            );
                          }).toList(),
                  );
                } else if (state is AbsenceFailure) {
                  return Center(child: Text('Failed to load absences'));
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
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          const SizedBox(height: 20),
          const TitleMenu(title: "Filter"),
          const SizedBox(height: 8),
          CustomDropdown(
            hintText: 'Month and Year',
            items: availableMonths.isEmpty ? ['Pilih bulan'] : availableMonths,
            controller: filterAttendanceCtrl,
            onChanged: (value) {
              setState(() {
                selectedMonthYear = parseMonthYear(value);
              });
            },
          ),
          myAttendance(context),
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
