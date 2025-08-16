import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/work_order_model.dart';
import 'package:tazk_force/services/employee_service.dart';
import 'package:tazk_force/services/work_order_service.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/workorder/add_comment_workorder_approval_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_comment_workorder.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';

class ApprovalWorkorderPage extends StatefulWidget {
  final WorkorderModel workorder;
  final EmployeeModel employee;

  const ApprovalWorkorderPage({
    super.key,
    required this.workorder,
    required this.employee,
  });

  @override
  _ApprovalWorkorderPageState createState() => _ApprovalWorkorderPageState();
}

class _ApprovalWorkorderPageState extends State<ApprovalWorkorderPage> {
  int progressCount = 0; // Initial progress count
  int get maxProgress => widget.workorder.target!;
  final TextEditingController realisasiController = TextEditingController();
  List<EmployeeModel> employeeLists = [];
  EmployeeModel? selectedListEmployee;
  bool isLoading = false;
  final TextEditingController notesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    EmployeeService().getEmployee().then((employee) {
      setState(() {
        employeeLists = employee;
      });
    });
    progressCount = widget.workorder.realisasi ?? 0;
  }

  void approveWorkOrder(String status) {
    if (isLoading) return;

    final workOrderData = WorkorderModel(
      idWorkorder: widget.workorder.idWorkorder,
      idEmployee: widget.workorder.idEmployee,
      companyId: widget.workorder.companyId,
      title: widget.workorder.title,
      description: widget.workorder.description,
      dateStart: widget.workorder.dateStart,
      dateEnd: widget.workorder.dateEnd,
      target: widget.workorder.target,
      targetUnit: widget.workorder.targetUnit,
      parentId: widget.workorder.parentId,
      status: status,
    );
    context.read<WorkOrderBloc>().add(UpdateWorkOrder(workOrderData));
  }

  void rejectWorkOrder(String status) {
    // if (isLoading) return;

    // setState(() {
    //   isLoading = true; // Mengatur flag menjadi true saat tombol diklik
    // });

    if (notesController.text.isEmpty) {
      showCustomSnackbarDanger(context, 'Mohon isi catatan');
      return;
    }

    final workOrderData = WorkorderModel(
      idWorkorder: widget.workorder.idWorkorder,
      idEmployee: widget.workorder.idEmployee,
      companyId: widget.workorder.companyId,
      title: widget.workorder.title,
      description: widget.workorder.description,
      dateStart: widget.workorder.dateStart,
      dateEnd: widget.workorder.dateEnd,
      target: widget.workorder.target,
      targetUnit: widget.workorder.targetUnit,
      parentId: widget.workorder.parentId,
      status: status,
      notes: notesController.text,
    );
    context.read<WorkOrderBloc>().add(UpdateWorkOrder(workOrderData));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final lightBackgroundColor = getBackgroundColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final secondaryTextStyle = getSecondaryTextStyle(isDarkMode);
    realisasiController.text = widget.workorder.realisasi.toString();

    String cleanInput(String input) {
      return input.replaceAll(RegExp(r'[.,]'), '');
    }

    String formatCurrency(int amount) {
      return NumberFormat.currency(
              locale: 'id_ID', symbol: 'Rp. ', decimalDigits: 0)
          .format(amount);
    }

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

    TextStyle getStatusTextStyle(String status) {
      switch (status.toLowerCase()) {
        case 'open':
          return primaryTextStyle;
        case 'progress':
          return warningTextStyle;
        case 'submit':
          return successTextStyle;
        case 'reject':
          return dangerTextStyle;
        case 'close':
          return secondaryTextStyle;
        default:
          return blackTextStyle; // fallback
      }
    }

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
          showCustomSnackbarSuccess(context, 'Realisasi berhasil diperbarui');
        }

        if (state is WorkOrderFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal: ${state.error}')),
          );
        }
        if (state is WorkOrderUpdatedSuccess) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
          showCustomSnackbarSuccess(context, 'Berhasil!');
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
                'Approval Work Orders',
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
        body: ListView(
          padding: const EdgeInsets.symmetric(horizontal: defaultMargin),
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 8, top: 30),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.workorder.title!,
                            style: blackTextStyle.copyWith(
                              fontSize: 18,
                              fontWeight: semibold,
                            ),
                          ),
                          const SizedBox(height: 11),
                          Row(
                            children: [
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/ic_user.svg',
                                    height: 12,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    widget.workorder.fullname ?? "-",
                                    style: secondaryTextStyle.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Row(
                                children: [
                                  SvgPicture.asset(
                                    'assets/ic_calendar_secondary.svg',
                                    height: 12,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${DateFormat('dd MMM yyyy').format(widget.workorder.dateStart!)} - ${DateFormat('dd MMM yyyy').format(widget.workorder.dateEnd!)}',
                                    style: secondaryTextStyle.copyWith(
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Status',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: widget.workorder.status.toString(),
                        titleColor: getStatusTextStyle(
                            widget.workorder.status.toString()),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Target',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: widget.workorder.targetUnit == 'Rp'
                            ? formatCurrency(widget.workorder.target!)
                            : '${widget.workorder.target!}'
                                ' '
                                '${widget.workorder.targetUnit}',
                        titleColor: blackTextStyle,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Pencapaian',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: widget.workorder.targetUnit == 'Rp'
                            ? formatCurrency(widget.workorder.realisasi!)
                            : '${widget.workorder.realisasi!}'
                                ' '
                                '${widget.workorder.targetUnit}',
                        titleColor: blackTextStyle,
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 24,
                  ),
                  if (widget.workorder.idEmployee == widget.employee.idEmployee)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 150,
                          height: 40,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      AddCommentWorkorderApprovalPage(
                                    workorderId: widget.workorder.idWorkorder!,
                                    workorder: widget.workorder,
                                  ),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              backgroundColor: whiteColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(100),
                                side: BorderSide(
                                  color: primaryColor,
                                  width: 2,
                                ),
                              ),
                            ),
                            child: Text(
                              "Tambah Komentar",
                              style: primaryTextStyle.copyWith(
                                fontSize: 12,
                                fontWeight: semibold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/ic_comment.svg',
                        width: 18,
                      ),
                      const SizedBox(width: 11),
                      Text(
                        "Komentar",
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  BlocProvider(
                    create: (context) => WorkOrderBloc(WorkOrderService())
                      ..add(FetchWorkOrderComments()),
                    child: BlocBuilder<WorkOrderBloc, WorkOrderState>(
                      builder: (context, state) {
                        if (state is WorkOrderLoading) {
                          return const Center(
                              child: CircularProgressIndicator());
                        } else if (state is WorkOrderCommentSuccess) {
                          final workOrderComments = state.workorderComments
                              .where((wo) =>
                                  wo.workorderId ==
                                      widget.workorder.idWorkorder &&
                                  wo.employeeId == widget.workorder.idEmployee)
                              .toList();

                          if (workOrderComments.isEmpty) {
                            return Center(
                              child: Text(
                                "Tidak ada Komentar",
                                style: secondaryTextStyle.copyWith(
                                  fontSize: 14,
                                  fontWeight: semibold,
                                ),
                              ),
                            );
                          }
                          return Column(
                            children: workOrderComments.map((comment) {
                              return CardCommentWorkorder(
                                idWorkorderComment: comment.workorderId ??
                                    0, // Handle null safely
                                name:
                                    "${comment.firstname} ${comment.lastname}",
                                comment: comment.comment ??
                                    '', // Default to empty string if null
                                date: comment.commentDate != null
                                    ? DateFormat('HH.mm, dd MMM yyyy')
                                        .format(comment.commentDate!)
                                    : "No Date", // Display default if null
                                onTap: () {
                                  showDialog<void>(
                                    context: context,
                                    barrierDismissible:
                                        true, // Klik di luar dialog untuk menutup
                                    builder: (BuildContext context) {
                                      return Dialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.all(
                                              defaultMargin),
                                          decoration: BoxDecoration(
                                            color: lightBackgroundColor,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          width: double.infinity,
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Column(
                                                children: [
                                                  Text(
                                                    'Detail',
                                                    style:
                                                        blackTextStyle.copyWith(
                                                      fontSize: 18,
                                                      fontWeight: semibold,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 24,
                                                  ),
                                                  Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      CustomText(
                                                        title: comment.comment!,
                                                        titleColor:
                                                            blackTextStyle,
                                                      ),
                                                      const SizedBox(
                                                        height: 12,
                                                      ),
                                                      CustomText(
                                                        title: comment
                                                                    .commentDate !=
                                                                null
                                                            ? DateFormat(
                                                                    'dd MMM yyyy')
                                                                .format(comment
                                                                    .commentDate!)
                                                            : "No Date",
                                                        titleColor:
                                                            secondaryTextStyle,
                                                      ),
                                                      const SizedBox(
                                                        height: 16,
                                                      ),
                                                      Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                          Image.network(
                                                            baseUrlImage +
                                                                comment
                                                                    .attachment!,
                                                            fit: BoxFit.cover,
                                                            loadingBuilder:
                                                                (context, child,
                                                                    loadingProgress) {
                                                              if (loadingProgress ==
                                                                  null) {
                                                                return child;
                                                              }
                                                              return const Center(
                                                                child:
                                                                    CircularProgressIndicator(), // Display loading spinner
                                                              );
                                                            },
                                                            errorBuilder:
                                                                (context, error,
                                                                    stackTrace) {
                                                              print(
                                                                  "Error loading image: $error");
                                                              return const Text(
                                                                  'Gagal memuat gambar'); // Error fallback
                                                            },
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            }).toList(),
                          );
                        } else if (state is WorkOrderFailure) {
                          return Center(child: Text('Error: ${state.error}'));
                        } else {
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: Container(
          margin: const EdgeInsets.all(defaultMargin),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: TextButton(
                    onPressed: () {
                      showDialog<void>(
                        context: context,
                        barrierDismissible:
                            true, // Klik di luar dialog untuk menutup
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
                                  TextAreaField(
                                    label: 'Catatan',
                                    hintText: 'Catatan...',
                                    controller: notesController,
                                  ),
                                  const SizedBox(height: 24),
                                  CustomFilledButton(
                                    title: 'Tolak',
                                    color: dangerColor,
                                    isLoading: isLoading,
                                    onPressed: isLoading
                                        ? null
                                        : () {
                                            rejectWorkOrder('reject');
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
                      backgroundColor: dangerColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: Text(
                      "Tolak",
                      style: whiteTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: CustomFilledButton(
                  title: 'Terima',
                  color: successColor,
                  isLoading: isLoading,
                  onPressed: isLoading
                      ? null
                      : () {
                          approveWorkOrder('close'); // Set status ke Close
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
