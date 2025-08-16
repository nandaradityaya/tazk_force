import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tazk_force/blocs/reimbursement/reimbursement_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/reimbursement/reimbursement_detail_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/card_reimbursement.dart';

class ReimbursementPage extends StatefulWidget {
  const ReimbursementPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _ReimbursementPageState createState() => _ReimbursementPageState();
}

class _ReimbursementPageState extends State<ReimbursementPage>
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
              'Reimbursement',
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
                  Container(
                    margin: const EdgeInsets.only(
                      bottom: 20.0,
                    ),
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
                        _buildUpcomingReimbursement(),
                        _buildHistoryReimbursement(),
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
                title: 'Tambah Baru',
                color: primaryColor,
                onPressed: () {
                  Navigator.pushNamed(context, '/add-new-reimbursement');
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

  Widget _buildUpcomingReimbursement() {
    return BlocProvider(
      create: (context) => ReimbursementBloc()..add(ReimbursementGet()),
      child: BlocBuilder<ReimbursementBloc, ReimbursementState>(
        builder: (context, state) {
          if (state is ReimbursementSuccess) {
            // Filter and sort Reimbursements for upcoming (status = "pending")
            final upcomingReimbursements = state.reimbursements
                .where((reimbursement) => reimbursement.status == "pending")
                .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (upcomingReimbursements.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        "Tidak ada permintaan reimbursement",
                        style: secondaryTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: upcomingReimbursements.length,
                      itemBuilder: (context, index) {
                        final reimbursement = upcomingReimbursements[index];

                        return CardReimbursement(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReimbursementDetailPage(
                                    reimbursement: reimbursement),
                              ),
                            );
                          },
                          date: reimbursement.formattedDate,
                          description:
                              reimbursement.description ?? 'No Description',
                          backgroundBadge: reimbursement.status!
                                      .toLowerCase() ==
                                  "pending"
                              ? lightWarning
                              : reimbursement.status!.toLowerCase() == "reject"
                                  ? lightDanger
                                  : lightSuccess,
                          textBadge: reimbursement.status!.toUpperCase(),
                          colorTextBadge: reimbursement.status!.toLowerCase() ==
                                  "pending"
                              ? warningTextStyle
                              : reimbursement.status!.toLowerCase() == "reject"
                                  ? dangerTextStyle
                                  : successTextStyle,
                        );
                      },
                    ),
                  ),
                // Optional: You can add extra space below the list if needed
                SizedBox(height: 65), // Height of the empty container or space
              ],
            );
          } else if (state is ReimbursementFailed &&
              state.e == "No Reimbursement Request") {
            return Center(
              child: Text(
                "Tidak ada permintaan reimbursement",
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

  Widget _buildHistoryReimbursement() {
    return BlocProvider(
      create: (context) => ReimbursementBloc()..add(ReimbursementGet()),
      child: BlocBuilder<ReimbursementBloc, ReimbursementState>(
        builder: (context, state) {
          if (state is ReimbursementSuccess) {
            final historyReimbursements = state.reimbursements
                .where((reimbursement) => reimbursement.status != "pending")
                .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (historyReimbursements.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        "Tidak ada permintaan reimbursement",
                        style: secondaryTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      itemCount: historyReimbursements.length,
                      itemBuilder: (context, index) {
                        final reimbursement = historyReimbursements[index];

                        return CardReimbursement(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReimbursementDetailPage(
                                    reimbursement: reimbursement),
                              ),
                            );
                          },
                          date: reimbursement.formattedDate,
                          description:
                              reimbursement.description ?? 'No Description',
                          backgroundBadge: reimbursement.status!
                                      .toLowerCase() ==
                                  "pending"
                              ? lightWarning
                              : reimbursement.status!.toLowerCase() == "reject"
                                  ? lightDanger
                                  : lightSuccess,
                          textBadge: reimbursement.status!.toUpperCase(),
                          colorTextBadge: reimbursement.status!.toLowerCase() ==
                                  "pending"
                              ? warningTextStyle
                              : reimbursement.status!.toLowerCase() == "reject"
                                  ? dangerTextStyle
                                  : successTextStyle,
                        );
                      },
                    ),
                  ),
                // Optional: You can add extra space below the list if needed
                SizedBox(height: 65), // Height of the empty container or space
              ],
            );
          } else if (state is ReimbursementFailed &&
              state.e == "No Reimbursement Request") {
            return Center(
              child: Text(
                "Tidak ada permintaan reimbursement",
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
