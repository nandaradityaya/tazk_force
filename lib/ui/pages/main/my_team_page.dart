import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/team/team_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/card_team.dart';
import 'package:tazk_force/ui/widgets/skeleton.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class MyTeamPage extends StatefulWidget {
  const MyTeamPage({super.key});

  @override
  State<MyTeamPage> createState() => _MyTeamPageState();
}

class _MyTeamPageState extends State<MyTeamPage> {
  bool isLoading = true;
  EmployeeModel? employee;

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
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final primaryColor = getPrimaryColor(isDarkMode);
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    return isLoading || employee == null
        ? Scaffold(
            backgroundColor: lightBackgroundColor,
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          )
        : BlocProvider(
            create: (context) =>
                TeamBloc()..add(FetchTeams(employee!.officeId!)), // ID kantor 1
            child: Scaffold(
              backgroundColor: lightBackgroundColor,
              appBar: PreferredSize(
                preferredSize: const Size.fromHeight(90.0),
                child: AppBar(
                  centerTitle: true,
                  title: Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Text(
                      'Tim',
                      style: whiteTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  automaticallyImplyLeading: false,
                  backgroundColor: primaryColor,
                  elevation: 0,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(40),
                    ),
                  ),
                ),
              ),
              body: const BodyWidget(),
            ),
          );
  }
}

class BodyWidget extends StatelessWidget {
  const BodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);

    final dateFormat = DateFormat('HH.mm');

    return ListView(
      children: [
        Container(
          margin: const EdgeInsets.only(
              top: 40, left: defaultMargin, right: defaultMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<TeamBloc, TeamState>(
                builder: (context, state) {
                  if (state is TeamLoading) {
                    return ListView.builder(
                      shrinkWrap:
                          true, // Mengatur ListView agar sesuai dengan tinggi konten
                      physics:
                          const NeverScrollableScrollPhysics(), // Mencegah scroll di dalam ListView
                      itemCount: 6, // Jumlah pengulangan sebanyak 6
                      itemBuilder: (context, index) {
                        return Container(
                          width: double.infinity,
                          height: 90,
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
                          padding: const EdgeInsets.all(20),
                          child: const Row(
                            children: [
                              Skeleton(
                                width: 40,
                                height: 40,
                              ),
                              SizedBox(
                                width: 14,
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    height: 5,
                                  ),
                                  Skeleton(
                                    width: 85,
                                    height: 13,
                                  ),
                                  SizedBox(
                                    height: 10,
                                  ),
                                  Skeleton(
                                    width: 60,
                                    height: 10,
                                  )
                                ],
                              ),
                              Spacer(),
                              Skeleton(
                                width: 80,
                                height: 20,
                              )
                            ],
                          ),
                        );
                      },
                    );
                  } else if (state is TeamSuccess) {
                    return Column(
                      children: state.teams.map((team) {
                        return CardTeam(
                          name: '${team.firstname} ${team.lastname ?? ''}',
                          jabatan: team.jabatan ?? 'Unknown Position',
                          checkIn: team.checkIn != null
                              ? dateFormat.format(team.checkIn!)
                              : '--:--',
                          checkOut: team.checkOut != null
                              ? dateFormat.format(team.checkOut!)
                              : '--:--',
                        );
                      }).toList(),
                    );
                  } else if (state is TeamFailed) {
                    return Center(child: Text(state.e));
                  }
                  return const Center(child: Text('Tidak ada member tim.'));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
