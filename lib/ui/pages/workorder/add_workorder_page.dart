import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/workorder_type_model.dart';
import 'package:tazk_force/services/employee_service.dart';
import 'package:tazk_force/services/work_order_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_dropdown.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';

class AddWorkorderPage extends StatefulWidget {
  const AddWorkorderPage({super.key});

  @override
  State<AddWorkorderPage> createState() => _AddWorkorderPageState();
}

class _AddWorkorderPageState extends State<AddWorkorderPage> {
  final nameController = TextEditingController();
  final targetController = TextEditingController();
  final descriptionController = TextEditingController();
  List<EmployeeModel> employeeLists = [];
  EmployeeModel? selectedListEmployee;
  WorkorderTypeModel? selectedTargetUnit;
  List<WorkorderTypeModel> workorderTypes = [];

  final List<String> items = [
    'A_Item1',
    'A_Item2',
    'A_Item3',
    'A_Item4',
    'B_Item1',
    'B_Item2',
    'B_Item3',
    'B_Item4',
  ];

  String? selectedValue;
  final TextEditingController textEditingController = TextEditingController();

  DateTimeRange dateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );
  bool isLoading = false; // Untuk loading indicator
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    fetchEmployees();
    WorkOrderService().fetchWorkorderType().then((types) {
      setState(() {
        workorderTypes = types;
      });
    });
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

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  String cleanInput(String input) {
    return input.replaceAll(RegExp(r'[.,]'), '');
  }

  void submitWorkOrder(BuildContext context) {
    if (isLoading) return; // Mencegah tombol diklik lebih dari sekali

    if (employee == null) {
      showCustomSnackbarDanger(context, 'Employee data not loaded yet');
      return;
    }
    // Validasi semua field wajib diisi
    if (nameController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        targetController.text.isEmpty ||
        selectedTargetUnit == null ||
        selectedListEmployee == null) {
      showCustomSnackbarDanger(context, 'Mohon lengkapi semua data');
      return;
    }

    setState(() {
      isLoading = true; // Mengatur flag menjadi true saat tombol diklik
    });

    String cleanedAmount = cleanInput(targetController.text);

    final workOrderData = {
      "employeeId": employee!.idEmployee,
      "employee": selectedListEmployee!.idEmployee, // untuk assign workorder
      "companyId": employee!.officeId, // Ubah sesuai kebutuhan
      "title": nameController.text,
      "description": descriptionController.text,
      "dateStart": dateRange.start.toIso8601String(),
      "dateEnd": dateRange.end.toIso8601String(),
      "target": double.parse(cleanedAmount),
      "targetUnit": selectedTargetUnit?.name,
      "parentId": 0, // 0 karna dia PARENT
      "status": "Open",
    };

    // print("workOrderData submitted");
    // print(workOrderData);

    context.read<WorkOrderBloc>().add(CreateWorkOrder(workOrderData));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    final start = dateRange.start;
    final end = dateRange.end;

    Future pickDateRange() async {
      DateTimeRange? newDateRange = await showDateRangePicker(
        context: context,
        initialDateRange: dateRange,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );

      if (newDateRange == null) return; // pressed 'X'

      setState(() => dateRange = newDateRange); // pressed 'Save'
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Tambah Work Order',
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
      body: BlocListener<WorkOrderBloc, WorkOrderState>(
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
            Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false);
            showCustomSnackbarSuccess(
                context, 'Work order berhasil ditambahkan!');
          }

          if (state is WorkOrderFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Gagal: ${state.error}')),
            );
          }
        },
        child: ListView(
          padding: const EdgeInsets.only(
            left: 20,
            right: 20,
            top: 30,
          ),
          children: [
            Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextFormField(
                      controller: nameController,
                      label: 'Judul Workorder',
                      hintText: 'Masukkan judul WO...',
                    ),
                    const SizedBox(height: 16),
                    TextAreaField(
                      controller:
                          descriptionController, // Gunakan controller alasan
                      label: 'Keterangan',
                      hintText: 'Keterangan...',
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Tanggal",
                      style: blackTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: medium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        SizedBox(
                          width: 160,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: blackColor,
                              backgroundColor: lightPrimary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                vertical: 10.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: pickDateRange,
                            child: Text(
                              DateFormat('d MMM yyyy').format(start),
                              style: primaryTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: regular,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          '-',
                          style: blackTextStyle.copyWith(
                              fontSize: 14, fontWeight: semibold),
                        ),
                        SizedBox(
                          width: 160,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: Colors.black,
                              backgroundColor: lightPrimary,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                vertical: 10.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: pickDateRange,
                            child: Text(
                              DateFormat('d MMM yyyy').format(end),
                              style: primaryTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: regular,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    SizedBox(
                      width: 170,
                      child: CustomNumberFormField(
                        controller: targetController,
                        label: 'Target',
                        hintText: 'Masukkan target...',
                        inputFormatters: [
                          FilteringTextInputFormatter
                              .digitsOnly, // Hanya angka yang diizinkan
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 170,
                      child: CustomDropdownNew<WorkorderTypeModel>(
                        label: 'Target Unit',
                        hintText: 'Pilih',
                        value:
                            selectedTargetUnit, // Menampilkan nilai yang sudah dipilih
                        items: workorderTypes,
                        onChanged: (WorkorderTypeModel? value) {
                          setState(() {
                            selectedTargetUnit = value;
                          });
                        },
                        itemBuilder: (context, value) {
                          return DropdownMenuItem<WorkorderTypeModel>(
                            value: value,
                            child: Text(value.name.toString()),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const SizedBox(height: 18),
                CustomDropdownButton2<EmployeeModel>(
                  label: 'Owner',
                  hintText: 'Pilih Karyawan',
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
                      child: Text('${employee.firstname} ${employee.lastname}'),
                    );
                  },
                  searchField: (employee) =>
                      '${employee.firstname} ${employee.lastname}',
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: CustomFilledButton(
          title: isLoading ? 'Loading...' : 'Kirim',
          color: isLoading ? secondaryColor : primaryColor,
          onPressed: () {
            submitWorkOrder(context);
          },
        ),
      ),
    );
  }
}
