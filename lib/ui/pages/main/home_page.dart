import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/absence/absence_bloc.dart';
import 'package:tazk_force/blocs/announcement/announcement_bloc.dart';
import 'package:tazk_force/blocs/birthdate/birthdate_bloc.dart';
import 'package:tazk_force/blocs/dashboard/dashboard_bloc.dart';
import 'package:tazk_force/models/check_point_model.dart';
import 'package:tazk_force/models/dashboard_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/office_model.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/services/dashboard_service.dart';
import 'package:tazk_force/services/office_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/get_days.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/announcement/announcement_detail_page.dart';
import 'package:tazk_force/ui/widgets/badge.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_announcement.dart';
import 'package:tazk_force/ui/widgets/card_birthday.dart';
import 'package:tazk_force/ui/widgets/card_monthly_activity.dart';
import 'package:tazk_force/ui/widgets/card_today_attendance.dart';
import 'package:tazk_force/ui/widgets/skeleton.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';
import 'package:tazk_force/ui/widgets/menu_home.dart';
import 'package:tazk_force/ui/widgets/card_history_attendance.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoading = true;
  EmployeeModel? employee;
  final DashboardService dashboardService = DashboardService();
  late Future<DashboardModel> dashboardData; // Deklarasi variabel future

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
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

  @override
  Widget build(BuildContext context) {
    // Mendapatkan hari dan tanggal saat ini
    DateTime now = DateTime.now();
    String formattedDate = DateFormat('EEEE • dd MMM yyyy').format(now);
    String _formatDate(DateTime? date) {
      if (date == null) return "Unknown Date";
      return DateFormat("dd MMM yyyy").format(date);
    }

    final themeProvider = Provider.of<ThemeProvider>(context);
    final lightBackgroundColor = getBackgroundColor(themeProvider.isDarkMode);
    final isDarkMode = themeProvider.isDarkMode;

    // Membuat header sebagai bagian dari AppBar
    PreferredSizeWidget customAppBar() {
      return PreferredSize(
        preferredSize:
            const Size.fromHeight(245.0), // Tinggi appbar disesuaikan
        child: AppBar(
          backgroundColor: Colors.transparent, // Membuat appbar transparan
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(100),
            ),
          ),
          flexibleSpace: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: 245,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: isDarkMode
                        ? const AssetImage('assets/header_dark.jpg')
                        : const AssetImage('assets/header_tazkforce.png'),
                    fit: BoxFit.cover,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(50),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(
                    top: 35,
                    left: defaultMargin,
                    right: defaultMargin,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      isLoading
                          ? const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Skeleton(
                                  width: 80,
                                  height: 20,
                                ),
                              ],
                            )
                          : FutureBuilder<OfficeModel>(
                              future: employee!.officeId != null
                                  ? OfficeService()
                                      .fetchOfficeById(employee!.officeId!)
                                  : Future.error('Office ID is null'),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Skeleton(
                                    width: 80,
                                    height: 20,
                                  );
                                }
                                if (snapshot.hasError) {
                                  return Center(
                                      child: Text(
                                          'Terjadi kesalahan: ${snapshot.error}'));
                                }
                                if (snapshot.hasData) {
                                  final office = snapshot.data!;
                                  return CustomBadge(
                                    title: employee != null
                                        ? '${office.name}'
                                        // Use empty string if lastname is null
                                        : 'Employee not found',
                                    backgroundColor: const Color(0xff4270FF),
                                    titleColor: whiteTextStyle,
                                  );
                                } else {
                                  return CustomBadge(
                                    title: 'Employee not found',
                                    backgroundColor: const Color(0xff4270FF),
                                    titleColor: whiteTextStyle,
                                  );
                                }
                              },
                            ),
                      const SizedBox(
                        height: 12,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: isLoading
                                ? const Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Skeleton(
                                        width: 80,
                                        height: 14,
                                      ),
                                      SizedBox(
                                        height: 12,
                                      ),
                                      Skeleton(
                                        width: 60,
                                        height: 10,
                                      ),
                                    ],
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        employee != null
                                            ? '${employee!.firstname} ${employee!.lastname ?? ''}' // Use empty string if lastname is null
                                            : 'Employee not found',
                                        style: whiteTextStyle.copyWith(
                                          fontSize: 18,
                                          fontWeight: semibold,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 4,
                                      ),
                                      Text(
                                        employee != null
                                            ? employee!.jabatan.toString()
                                            : 'No Position Available',
                                        style: whiteTextStyle.copyWith(
                                          fontSize: 12,
                                          fontWeight: medium,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                          Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              image: DecorationImage(
                                image: employee != null
                                    ? (employee?.profilePhoto != null
                                        ? NetworkImage(
                                            '$baseUrlImage${employee!.profilePhoto}')
                                        : const AssetImage('assets/avatar.png')
                                            as ImageProvider)
                                    : const AssetImage('assets/avatar.png')
                                        as ImageProvider,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 24,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formattedDate,
                              style: whiteTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: semibold,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              isLoading
                                  ? const Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Skeleton(
                                          width: 80,
                                          height: 14,
                                        ),
                                      ],
                                    )
                                  : Text(
                                      employee != null
                                          ? '${employee!.shift}, ${employee!.formatTimeOfDay(employee!.timeStart!)} - ${employee!.formatTimeOfDay(employee!.timeEnd!)}'
                                          : 'Employee not found',
                                      style: whiteTextStyle.copyWith(
                                        fontSize: 14,
                                        fontWeight: semibold,
                                      ),
                                    ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                  bottom: -30, // Mengatur posisi setengah keluar
                  left: 20,
                  right: 20,
                  child: employee == null
                      ? const Center(child: StatusAttendanceLoading())
                      : BlocProvider(
                          create: (context) => AbsenceBloc(AbsenceService())
                            ..add(FetchAbsences()),
                          child: BlocBuilder<AbsenceBloc, AbsenceState>(
                            builder: (context, state) {
                              if (state is AbsenceLoading) {
                                return const StatusAttendanceLoading();
                              } else if (state is AbsenceSuccess) {
                                if (employee == null ||
                                    state.absences.isEmpty) {
                                  return const Center(
                                      child: StatusAttendanceEmpty());
                                }

                                final filteredAbsences = state.absences
                                    .where((absence) =>
                                        absence.employeeId ==
                                            employee!.idEmployee &&
                                        absence.checkIn != null)
                                    .toList();

                                // Urutkan berdasarkan 'checkIn' yang terbaru (dari yang paling baru ke yang paling lama)
                                filteredAbsences.sort(
                                    (a, b) => b.checkIn!.compareTo(a.checkIn!));

                                final lastAbsence = filteredAbsences.isNotEmpty
                                    ? filteredAbsences.first
                                    : null;

                                if (lastAbsence == null) {
                                  return const StatusAttendanceEmpty();
                                }

                                final lastCheckInDate = DateFormat('yyyy-MM-dd')
                                    .format(lastAbsence.checkIn!);
                                final todayDate = DateFormat('yyyy-MM-dd')
                                    .format(DateTime.now());

                                if (lastCheckInDate != todayDate) {
                                  return const StatusAttendanceEmpty();
                                }

                                return Column(
                                  children: [
                                    FutureBuilder<CheckPointModel?>(
                                      future: AbsenceService()
                                          .getCheckPoints(
                                            DateFormat('yyyy-MM-dd').format(
                                                lastAbsence.absenceDate!),
                                          )
                                          .then((list) => list.isNotEmpty
                                              ? list.first
                                              : null),
                                      builder: (context, snapshot) {
                                        if (snapshot.connectionState ==
                                            ConnectionState.waiting) {
                                          return const StatusAttendanceLoading();
                                        }

                                        final checkPointTime =
                                            snapshot.data != null
                                                ? DateTime.tryParse(
                                                    snapshot.data!.checkPoint)
                                                : null;

                                        return CardTodayAttendance(
                                          absence: lastAbsence,
                                          employee:
                                              employee!, // langsung pakai employee dari Home
                                          checkPointTime: checkPointTime,
                                        );
                                      },
                                    ),
                                  ],
                                );
                              } else if (state is AbsenceFailure) {
                                return Center(
                                  child: Text(
                                      'Failed to load absences: ${state.error}'),
                                );
                              } else {
                                return const Center(
                                    child: Text('No absences available'));
                              }
                            },
                          ),
                        ))
            ],
          ),
          automaticallyImplyLeading: false,
        ),
      );
    }

    Widget menu() {
      return Container(
        margin: const EdgeInsets.only(left: defaultMargin),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TitleMenu(
              title: "Menu",
            ),
            const SizedBox(
              height: 16,
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  MenuHome(
                    icon: "assets/ic_calendar.svg",
                    title: "Izin",
                    onTap: () {
                      Navigator.pushNamed(context, '/leave');
                    },
                  ),
                  MenuHome(
                    icon: "assets/ic_overtime.svg",
                    title: "Lembur",
                    onTap: () {
                      Navigator.pushNamed(context, '/overtime');
                    },
                  ),
                  MenuHome(
                    icon: "assets/ic_payroll.svg",
                    title: "Gaji",
                    onTap: () {
                      Navigator.pushNamed(context, '/payroll');
                    },
                  ),
                  MenuHome(
                    icon: "assets/ic_reimburse.svg",
                    title: "Reimburse",
                    onTap: () {
                      Navigator.pushNamed(context, '/reimbursement');
                    },
                  ),
                  if (employee != null && employee!.isManagement == 1)
                    MenuHome(
                      icon: "assets/ic_dashboard.svg",
                      title: "Dashboard",
                      onTap: () {
                        Navigator.pushNamed(context, '/dashboard');
                      },
                    ),
                  const SizedBox(
                    width: 16,
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 24,
            ),
          ],
        ),
      );
    }

    // Widget approval(int countApproval) {
    //   // Terima countApproval sebagai parameter
    //   return Container(
    //     margin: const EdgeInsets.symmetric(horizontal: 16.0),
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.start,
    //       children: [
    //         const TitleMenu(
    //           title: "Approval",
    //         ),
    //         const SizedBox(
    //           height: 16,
    //         ),
    //         CardMonthlyActivity(
    //           title: "Approval",
    //           imageUrl: 'assets/ic_approval.svg',
    //           total: '$countApproval', // Masukkan countApproval ke dalam total
    //           onTap: () {
    //             Navigator.pushNamed(context, '/approval');
    //           },
    //         ),
    //       ],
    //     ),
    //   );
    // }

    Widget attendanceHistory() {
      final today = DateTime.now();
      final daysInMonth = getDaysInMonth(today);

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const TitleMenu(
                  title: "Kehadiran",
                ),
                CustomTextButton(
                  title: "Lihat semua",
                  onPressed: () {
                    Navigator.pushNamed(context, '/attendance-history');
                  },
                ),
              ],
            ),
            const SizedBox(
              height: 16,
            ),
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
                    if (employee == null) {
                      return const Center(child: CircularProgressIndicator());
                    }

// Filter absensi berdasarkan employeeId dan urutkan berdasarkan checkIn terbaru (dengan pengecekan null)
                    final filteredAbsences = state.absences
                        .where((absence) =>
                            absence.employeeId == employee!.idEmployee)
                        .toList()
                      ..sort((a, b) {
                        // Pastikan checkIn tidak null sebelum melakukan perbandingan
                        final aCheckIn = a.checkIn;
                        final bCheckIn = b.checkIn;

                        if (aCheckIn == null && bCheckIn == null) return 0;
                        if (aCheckIn == null)
                          return 1; // Tempatkan null di paling belakang
                        if (bCheckIn == null)
                          return -1; // Tempatkan null di paling belakang

                        return bCheckIn.compareTo(
                            aCheckIn); // Urutkan berdasarkan checkIn terbaru
                      });

// Ambil 10 data absensi terakhir
                    final limitedAbsences = filteredAbsences.take(10).toList();

                    return Column(
                      children: limitedAbsences.isEmpty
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
                          : limitedAbsences.map((absence) {
                              return CardHistoryAttendance(
                                absence: absence,
                                employee: employee!,
                              );
                            }).toList(),
                    );
                  } else if (state is AbsenceFailure) {
                    return Center(
                      child: Text('Failed to load absences: ${state.error}'),
                    );
                  } else {
                    return const Center(child: Text('No absences available'));
                  }
                },
              ),
            )
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: customAppBar(),
      body: ListView(
        children: [
          const SizedBox(
            height: 24,
          ),
          menu(),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isLoading || employee == null
                    ? const Center(
                        child: SizedBox(), // no loading for birthdate
                      )
                    : BlocProvider(
                        create: (context) =>
                            BirthdateBloc()..add(FetchBirthdates(2)),
                        child: BlocBuilder<BirthdateBloc, BirthdateState>(
                          builder: (context, state) {
                            if (state is BirthdateLoading) {
                              return const Center(
                                child: SizedBox(), // no loading for birthdate
                              );
                            } else if (state is BirthdateSuccess) {
                              if (state.birthdates.isEmpty) {
                                return const SizedBox();
                              }

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const TitleMenu(
                                          title: "Selamat Ulang Tahun"),
                                      const SizedBox(width: 8),
                                      SvgPicture.asset(
                                        'assets/ic_party.svg',
                                        width: 24,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  ...state.birthdates.map(
                                    (birthdate) => CardBirthday(
                                      name:
                                          '${birthdate.firstname} ${birthdate.lastname ?? ''}',
                                      jabatan: birthdate.office_name ??
                                          'Unknown Office',
                                    ),
                                  ),
                                ],
                              );
                            } else if (state is BirthdateFailed) {
                              return Center(
                                child: Text(state.e),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
              ],
            ),
          ),
          BlocProvider(
            create: (context) => AnnouncementBloc()..add(AnnouncementGet()),
            child: BlocBuilder<AnnouncementBloc, AnnouncementState>(
              builder: (context, state) {
                if (state is AnnouncementLoading) {
                  return const Center(
                      child: SizedBox()); // no loading for announcement
                } else if (state is AnnouncementFailed) {
                  return Center(child: Text("Error: ${state.e}"));
                } else if (state is AnnouncementSuccess) {
                  if (state.announcements.isEmpty) {
                    return const SizedBox();
                  }

                  return Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: defaultMargin),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const TitleMenu(
                                  title: "Pengumuman",
                                ),
                                CustomTextButton(
                                  title: "Lihat semua",
                                  onPressed: () {
                                    Navigator.pushNamed(
                                        context, '/announcement-history');
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 16,
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            const SizedBox(width: defaultMargin),
                            ...state.announcements.map((announcement) {
                              return Row(
                                children: [
                                  CardAnnouncement(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              AnnouncementDetailPage(
                                                  announcement: announcement),
                                        ),
                                      );
                                    },
                                    title: announcement.title ?? "No Title",
                                    date: _formatDate(announcement.tanggal),
                                    sender:
                                        announcement.sender ?? "Unknown Sender",
                                    description: announcement.description ??
                                        "No Description",
                                    attachment: announcement.attachment,
                                  ),
                                ],
                              );
                            }).toList(),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return const Center(child: Text("No Data Available"));
              },
            ),
          ),
          const SizedBox(
            height: 16,
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TitleMenu(
                  title: "Approval",
                ),
                const SizedBox(
                  height: 16,
                ),
                isLoading || employee == null
                    ? const CardLoadingMonthlyActivity(
                        imageUrl: 'assets/ic_approval.svg',
                      )
                    : BlocProvider(
                        create: (context) => DashboardBloc()
                          ..add(FetchDashboards(employee!.idEmployee!)),
                        child: BlocBuilder<DashboardBloc, DashboardState>(
                          builder: (context, state) {
                            if (state is DashboardLoading) {
                              return const CardLoadingMonthlyActivity(
                                imageUrl: 'assets/ic_approval.svg',
                              );
                            } else if (state is DashboardSuccess) {
                              // Ambil data dari dashboard tunggal
                              return Column(
                                children: [
                                  CardMonthlyActivity(
                                    title: "Approval",
                                    imageUrl: 'assets/ic_approval.svg',
                                    total:
                                        '${state.dashboard.countApproval}', // Gunakan data tunggal
                                    onTap: () {
                                      Navigator.pushNamed(context, '/approval');
                                    },
                                  ),
                                ],
                              );
                            } else if (state is DashboardFailed) {
                              return Center(child: Text(state.e));
                            }
                            return const Center(
                                child: Text('No Approval Today.'));
                          },
                        ),
                      ),
              ],
            ),
          ),
          const SizedBox(
            height: 24,
          ),
          attendanceHistory(),
        ],
      ),
    );
  }
}
