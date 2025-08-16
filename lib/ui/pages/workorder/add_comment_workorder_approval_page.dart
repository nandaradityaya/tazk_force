import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/work_order_comment_model.dart';
import 'package:tazk_force/models/work_order_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/pages/workorder/workorder_detail_page_after_comment.dart';
import 'package:tazk_force/ui/pages/workorder/workorder_detail_page_after_comment_approval.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';

class AddCommentWorkorderApprovalPage extends StatefulWidget {
  final WorkorderModel workorder;
  final int workorderId;

  const AddCommentWorkorderApprovalPage({
    super.key,
    required this.workorderId,
    required this.workorder,
  });

  @override
  State<AddCommentWorkorderApprovalPage> createState() =>
      _AddCommentWorkorderApprovalPageState();
}

class _AddCommentWorkorderApprovalPageState
    extends State<AddCommentWorkorderApprovalPage> {
  final TextEditingController commentController = TextEditingController();
  PlatformFile? attachmentFile;

  bool isLoading = false; // Untuk loading indicator
  EmployeeModel? employee;
  DateTime date = DateTime.now();
  TimeOfDay timeStart = TimeOfDay.now();
  TimeOfDay timeEnd = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(hours: 1)),
  );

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

  Future<File?> compressImage(File file) async {
    final result = await FlutterImageCompress.compressWithFile(
      file.path,
      minWidth: 800, // Set minimum width
      minHeight: 600, // Set minimum height
      quality: 50, // Set kualitas gambar (0-100)
      rotate: 0, // Jika ingin rotasi gambar
    );
    if (result != null) {
      return File(file.path)
        ..writeAsBytesSync(result); // Kembalikan file yang sudah terkompres
    }
    return file;
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    Size size = MediaQuery.of(context).size;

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
          // Navigator.pop(context, true);
          // Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WorkorderDetailPageAfterCommentApproval(
                workorderId: widget.workorderId,
                workorder: widget.workorder,
              ),
            ),
          );
          showCustomSnackbarSuccess(context, 'Komentar berhasil ditambahkan');
        }

        if (state is WorkOrderFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal: ${state.error}')),
          );
        }
      },
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: const Size.fromHeight(90.0),
          child: AppBar(
            centerTitle: true,
            title: Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Text(
                'Komentar Work Order',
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
        body: Container(
          margin: const EdgeInsets.only(
            top: defaultMargin,
            left: defaultMargin,
            right: defaultMargin,
          ),
          child: ListView(
            children: [
              TextAreaField(
                label: 'Komentar',
                hintText: 'Komentar...',
                controller: commentController,
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lampiran",
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: medium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: blackColor,
                      backgroundColor: isDarkMode ? darkColor : whiteColor,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                          vertical: 8.0, horizontal: 12.0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      final result = await FilePicker.platform.pickFiles();
                      if (result == null) return;
                      final file = result.files.first;

                      if (file.extension == 'jpg' ||
                          file.extension == 'png' ||
                          file.extension == 'jpeg') {
                        final compressedFile =
                            await compressImage(File(file.path!));
                        setState(() {
                          attachmentFile = PlatformFile(
                            name: file.name,
                            path: compressedFile
                                ?.path, // Set path ke file yang sudah terkompres
                            size: file.size,
                            bytes: file.bytes,
                          );
                        });
                      } else {
                        setState(() {
                          attachmentFile =
                              file; // Simpan file tanpa kompresi jika bukan gambar
                        });
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          attachmentFile == null
                              ? "Lampiran"
                              : attachmentFile!.name,
                          style: secondaryTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: regular,
                          ),
                        ),
                        Icon(
                          Icons.insert_drive_file_outlined,
                          color: secondaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                width: size.width,
                child: attachmentFile != null
                    ? Image.file(
                        File(attachmentFile!
                            .path!), // Pastikan attachmentFile memiliki path
                        fit: BoxFit.cover,
                      )
                    : const SizedBox(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(defaultMargin),
          child: CustomFilledButton(
            title: isLoading ? "Loading..." : 'Simpan',
            color: isLoading ? secondaryColor : primaryColor,
            onPressed: () {
              if (commentController.text.isEmpty) {
                showCustomSnackbarDanger(context, 'Mohon isi komentar');
                return;
              }

              if (employee == null) {
                showCustomSnackbarDanger(
                    context, 'Employee Data Tidak Ditemukan');
                return;
              }

              setState(() {
                isLoading =
                    true; // Mengatur flag menjadi true saat tombol diklik
              });

              final newComment = WorkOrderComment(
                workorderId: widget.workorderId, // Ambil ID dari parameter
                comment: commentController.text,
                attachment: attachmentFile?.name ?? '',
                employeeId: employee!.idEmployee!,
                commentDate: DateTime.now(),
                firstname: employee!.firstname.toString(),
                lastname: employee!.lastname.toString(),
              );

              context
                  .read<WorkOrderBloc>()
                  .add(AddWorkOrderComment(newComment, attachmentFile));
            },
          ),
        ),
      ),
    );
  }
}
