import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/work_order_model.dart';
import 'package:tazk_force/models/workorder_type_model.dart';
import 'package:tazk_force/services/work_order_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_dropdown.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';

class EditWorkOrderPage extends StatefulWidget {
  final WorkorderModel workorder;
  const EditWorkOrderPage({super.key, required this.workorder});

  @override
  State<EditWorkOrderPage> createState() => _EditWorkOrderPageState();
}

class _EditWorkOrderPageState extends State<EditWorkOrderPage> {
  final nameController = TextEditingController();
  final targetController = TextEditingController();
  final descriptionController = TextEditingController();
  WorkorderTypeModel? selectedTargetUnit;
  List<WorkorderTypeModel> workorderTypes = [];
  final TextEditingController statusController = TextEditingController();

  DateTimeRange? dateRange;
  bool isLoading = false;
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    loadWorkorderTypes();
    // Set the initial values from the workorder passed to the page
    nameController.text = widget.workorder.title!;
    descriptionController.text = widget.workorder.description!;
    targetController.text = widget.workorder.target.toString();

    statusController.text = widget.workorder.status ?? 'open';
    dateRange = DateTimeRange(
      start: widget.workorder.dateStart!,
      end: widget.workorder.dateEnd!,
    );
  }

  Future<void> loadWorkorderTypes() async {
    final data = await WorkOrderService().fetchWorkorderType();
    setState(() {
      workorderTypes = data;

      // Set selectedTargetUnit setelah data dari API sudah tersedia
      selectedTargetUnit = workorderTypes.firstWhere(
        (type) => type.name == widget.workorder.targetUnit,
        orElse: () => WorkorderTypeModel(),
      );
    });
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
    if (isLoading) return;

    if (employee == null) {
      showCustomSnackbarDanger(context, 'Employee data not loaded yet');
      return;
    }
    if (nameController.text.isEmpty ||
        descriptionController.text.isEmpty ||
        targetController.text.isEmpty ||
        selectedTargetUnit == null) {
      showCustomSnackbarDanger(context, 'Mohon lengkapi semua data');
      return;
    }

    setState(() {
      isLoading = true;
    });

    String cleanedAmount = cleanInput(targetController.text);

    final workOrderData = WorkorderModel(
      idWorkorder: widget.workorder.idWorkorder,
      idEmployee: employee!.idEmployee,
      companyId: employee!.officeId,
      title: nameController.text,
      description: descriptionController.text,
      dateStart: dateRange?.start ?? DateTime.now(),
      dateEnd: dateRange?.end ?? DateTime.now(),
      target: int.tryParse(cleanedAmount) ?? 0,
      targetUnit: selectedTargetUnit?.name,
      parentId: widget.workorder.parentId ?? 0,
      status: statusController.text,
    );

    context.read<WorkOrderBloc>().add(UpdateWorkOrder(workOrderData));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    final start = dateRange?.start ?? DateTime.now();
    final end = dateRange?.end ?? DateTime.now();

    Future pickDateRange() async {
      DateTimeRange? newDateRange = await showDateRangePicker(
        context: context,
        initialDateRange: dateRange!,
        firstDate: DateTime(1900),
        lastDate: DateTime(2100),
      );

      if (newDateRange == null) return;

      setState(() => dateRange = newDateRange);
    }

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Perbarui Work Order',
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

          if (state is WorkOrderUpdatedSuccess) {
            Navigator.pushNamedAndRemoveUntil(
                context, '/home', (route) => false);
            showCustomSnackbarSuccess(
                context, 'Work order berhasil diperbarui!');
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
                      controller: descriptionController,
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
                CustomDropdownNew<String>(
                  label: 'Status',
                  hintText: 'Pilih status',
                  value: statusController.text.isNotEmpty
                      ? statusController.text
                      : 'open',
                  items: const [
                    'open',
                    'progress',
                    'submit',
                    'reject',
                    'cancel',
                    'close',
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        statusController.text = value;
                      });
                    }
                  },
                  itemBuilder: (context, value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  },
                ),
                const SizedBox(height: 18),
                CustomNumberFormField(
                  controller: targetController,
                  label: 'Target',
                  hintText: 'Masukkan target...',
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                ),
                const SizedBox(height: 18),
                CustomDropdownNew<WorkorderTypeModel>(
                  label: 'Target Unit',
                  hintText: 'Pilih',
                  value: selectedTargetUnit,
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
                const SizedBox(height: 18),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: CustomFilledButton(
          title: isLoading ? "Loading..." : 'Perbarui',
          color: isLoading ? secondaryColor : primaryColor,
          onPressed: () {
            submitWorkOrder(context);
          },
        ),
      ),
    );
  }
}
