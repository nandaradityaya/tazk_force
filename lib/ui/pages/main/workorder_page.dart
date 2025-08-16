import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/workorder/approval_workorder_page.dart';
import 'package:tazk_force/ui/pages/workorder/workorder_detail_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_work_order.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class WorkorderPage extends StatefulWidget {
  const WorkorderPage({
    super.key,
  });

  @override
  State<WorkorderPage> createState() => _WorkorderPageState();
}

class _WorkorderPageState extends State<WorkorderPage> {
  bool isLoading = true;
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    context.read<WorkOrderBloc>().add(FetchWorkOrders());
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
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    Color getStatusColor(String status) {
      switch (status.toLowerCase()) {
        case 'open':
          return primaryColor;
        case 'progress':
          return warningColor;
        case 'submit':
          return successColor;
        case 'reject':
          return dangerColor;
        case 'cancel':
        case 'close':
          return secondaryColor;
        default:
          return Colors.grey;
      }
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
              'Work Orders',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          automaticallyImplyLeading: false,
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
          BlocBuilder<WorkOrderBloc, WorkOrderState>(
            builder: (context, state) {
              if (state is WorkOrderLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is WorkOrderSuccess) {
                if (employee == null) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Filter work orders by employee ID
                final filteredWorkOrders = state.workorders
                    .where((workorder) =>
                        workorder.idEmployee == employee!.idEmployee)
                    .toList()
                  ..sort((a, b) {
                    return b.dateStart!
                        .compareTo(a.dateStart!); // Sort by date descending
                  });

                return ListView(
                  padding:
                      const EdgeInsets.symmetric(horizontal: defaultMargin),
                  children: [
                    const SizedBox(height: 30),
                    const TitleMenu(title: "Work Orders"),
                    const SizedBox(height: 8),
                    if (filteredWorkOrders.isEmpty)
                      Center(
                        child: Text(
                          "No Work Orders",
                          style: secondaryTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: semibold,
                          ),
                        ),
                      ),
                    if (filteredWorkOrders.isEmpty) const SizedBox(height: 35),
                    ...filteredWorkOrders.map((workorder) {
                      // Safely handle null 'realisasi' value, default to 0 if null
                      num realisasi = workorder.realisasi ?? 0;
                      num realisasiPercentage = realisasi;

                      return CardWorkOrder(
                        idWorkorder: workorder.idWorkorder!,
                        title: workorder.title!,
                        status: workorder.status!,
                        textColorStatus: getStatusColor(workorder.status!),
                        targetValue: workorder.target.toString(),
                        pic: workorder.fullname ??
                            '-', // Replace with actual PIC if available
                        dateStart: DateFormat('dd MMM yyyy')
                            .format(workorder.dateStart!),
                        target: workorder.target!.toDouble(),
                        realisasiValue: realisasi.toString(),
                        realisasi: realisasiPercentage
                            .toDouble(), // Percentage for progress bar
                        onTap: () {
                          if (workorder.status?.toLowerCase() == 'submit' &&
                              workorder.idEmployee == employee!.idEmployee) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ApprovalWorkorderPage(
                                  workorder: workorder,
                                  employee: employee!,
                                ),
                              ),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    WorkorderDetailPage(workorder: workorder),
                              ),
                            );
                          }
                        },
                      );
                    }).toList(),
                    const SizedBox(
                      height: 90,
                    ),
                  ],
                );
              } else if (state is WorkOrderFailure) {
                return Center(child: Text('Error: ${state.error}'));
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 32),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: CustomFilledButton(
                title: 'Tambah Work Order',
                color: primaryColor,
                onPressed: () {
                  Navigator.pushNamed(context, '/add-new-workorder');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
