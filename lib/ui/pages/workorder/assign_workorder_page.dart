import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/employee_service.dart';
import 'package:tazk_force/services/work_order_service.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_dropdown.dart';

class AssignWorkorderPage extends StatefulWidget {
  final int workorderId;
  const AssignWorkorderPage({
    super.key,
    required this.workorderId,
  });

  @override
  State<AssignWorkorderPage> createState() => _AssignWorkorderPageState();
}

class _AssignWorkorderPageState extends State<AssignWorkorderPage> {
  List<EmployeeModel> employeeLists = [];
  EmployeeModel? selectedListEmployee;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchEmployees();
  }

  Future<void> fetchEmployees() async {
    try {
      final employees = await EmployeeService().getEmployee();
      setState(() {
        employeeLists = employees;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load employees: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    return BlocListener<WorkOrderBloc, WorkOrderState>(
      listener: (context, state) {
        if (state is WorkOrderLoading) {
          setState(() {
            isLoading = true;
          });
        } else {
          setState(() {
            isLoading = false;
          });
        }

        if (state is WorkOrderProgressUpdated) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
          showCustomSnackbarSuccess(context, 'Assign Work Order berhasil');
        }

        if (state is WorkOrderFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal: ${state.error}')),
          );
        }
      },
      child: Scaffold(
        backgroundColor: lightBackgroundColor,
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90.0),
          child: AppBar(
            centerTitle: true,
            title: Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Text(
                'Partisipan Work Orders',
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
        body: BlocProvider(
          create: (context) => WorkOrderBloc(WorkOrderService())
            ..add(FetchParticipant(widget.workorderId)),
          child: BlocBuilder<WorkOrderBloc, WorkOrderState>(
            builder: (context, state) {
              if (state is WorkOrderLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
                  ),
                );
              } else if (state is WorkOrderParticipantSuccess) {
                return Container(
                  margin: const EdgeInsets.all(defaultMargin),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: state.workordersParticipant.length,
                    itemBuilder: (context, index) {
                      var participant = state.workordersParticipant[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                // Menampilkan nomor urut
                                Text(
                                  '${index + 1}.', // Menambahkan nomor urut (dimulai dari 1)
                                  style: blackTextStyle.copyWith(
                                    fontSize: 16,
                                    fontWeight: semibold,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                // Menampilkan nama depan
                                Text(
                                  participant.firstname ?? '',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 16,
                                    fontWeight: semibold,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                // Menampilkan nama belakang
                                Text(
                                  participant.lastname ?? '',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 16,
                                    fontWeight: semibold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Divider(
                              color: secondaryColor,
                              thickness: 0.5,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              } else if (state is WorkOrderFailure) {
                return Center(child: Text(state.error)); // Menampilkan error
              }
              return const Center(
                  child: Text(
                      'Tidak ada member tim.')); // Pesan ketika tidak ada data
            },
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(defaultMargin),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: TextButton(
              onPressed: () {
                showDialog<void>(
                  context: context,
                  barrierDismissible: true, // Klik di luar dialog untuk menutup
                  builder: (BuildContext context) {
                    return Dialog(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(defaultMargin),
                        decoration: BoxDecoration(
                          color: lightBackgroundColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        width: double.infinity,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'Assign Work Order',
                              style: blackTextStyle.copyWith(
                                fontSize: 18,
                                fontWeight: semibold,
                              ),
                            ),
                            const SizedBox(height: 24),
                            CustomDropdownButton2<EmployeeModel>(
                              label: 'Owner',
                              hintText: 'Pilih Owner',
                              value: selectedListEmployee,
                              items: employeeLists,
                              onChanged: (EmployeeModel? value) {
                                setState(() {
                                  selectedListEmployee = value;
                                });
                              },
                              itemBuilder: (context, employee) {
                                return DropdownMenuItem<EmployeeModel>(
                                  value: employee,
                                  child: Text(
                                      '${employee.firstname} ${employee.lastname}'),
                                );
                              },
                              searchField: (employee) =>
                                  '${employee.firstname} ${employee.lastname}',
                            ),
                            const SizedBox(height: 24),
                            CustomFilledButton(
                              title: isLoading ? "Loading..." : 'Simpan',
                              color: isLoading ? secondaryColor : primaryColor,
                              isLoading: isLoading,
                              onPressed: () {
                                if (isLoading) return;

                                setState(() {
                                  isLoading = true;
                                });

                                if (selectedListEmployee == null) {
                                  // Handle jika user belum memilih employee
                                  showCustomSnackbarDanger(
                                      context, 'Pilih Owner terlebih dahulu');
                                  setState(() {
                                    isLoading = false;
                                  });
                                  return;
                                }

                                final assignWorkOrderData = {
                                  "idWorkorder": widget.workorderId,
                                  "idEmployee": selectedListEmployee!
                                      .idEmployee, // Kirim ID karyawan
                                };

                                context
                                    .read<WorkOrderBloc>()
                                    .add(AssignWorkOrder(assignWorkOrderData));
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              style: TextButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              child: Text(
                "Assign Work Order",
                style: whiteTextStyle.copyWith(
                  fontSize: 16,
                  fontWeight: semibold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
