import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/reimbursement/reimbursement_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/reimbursement_type_model.dart';
import 'package:tazk_force/services/reimbursement_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_dropdown.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AddNewReimbursementPage extends StatefulWidget {
  const AddNewReimbursementPage({super.key});

  @override
  State<AddNewReimbursementPage> createState() =>
      _AddNewReimbursementPageState();
}

class _AddNewReimbursementPageState extends State<AddNewReimbursementPage> {
  final descriptionCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  DateTime selectedDate = DateTime.now();
  bool isLoading = false;
  List<ReimbursementTypeModel> reimbursementTypes = [];
  ReimbursementTypeModel? selectedReimburseType;
  PlatformFile? attachmentFile1;
  PlatformFile? attachmentFile2;
  PlatformFile? attachmentFile3;
  EmployeeModel? employee;
  bool isReimburseLimitExceeded = false;
  File? _selectedImage1;
  File? _selectedImage2;
  File? _selectedImage3;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    ReimbursementService().fetchReimbursementType().then((types) {
      setState(() {
        reimbursementTypes = types;
      });
    });
  }

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  // Fungsi untuk mengompres gambar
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
    Size size = MediaQuery.of(context).size;

    String cleanInput(String input) {
      return input.replaceAll(RegExp(r'[.,]'), '');
    }

    if (selectedReimburseType?.name == "Medical Check Up" &&
        (employee?.quotaMedCheck == 0)) {
      setState(() {
        isReimburseLimitExceeded = true;
      });
    } else if (selectedReimburseType?.name == "Kacamata" &&
        (employee?.quotaKacamata == 0)) {
      setState(() {
        isReimburseLimitExceeded = true;
      });
    } else if (selectedReimburseType?.name == "Bantuan Kesehatan" &&
        (employee?.quotaKesehatan == 0)) {
      setState(() {
        isReimburseLimitExceeded = true;
      });
    } else {
      setState(() {
        isReimburseLimitExceeded = false;
      });
    }

    Widget body() {
      return ListView(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 30,
        ),
        children: [
          Column(
            children: [
              CustomDropdownNew<ReimbursementTypeModel>(
                label: 'Tipe Reimburse',
                hintText: 'Pilih Tipe',
                value: selectedReimburseType,
                items: reimbursementTypes,
                onChanged: (ReimbursementTypeModel? value) {
                  setState(() {
                    selectedReimburseType = value;
                  });
                },
                itemBuilder: (context, value) {
                  return DropdownMenuItem<ReimbursementTypeModel>(
                    value: value,
                    child: Text(value.name.toString()),
                  );
                },
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        employee != null
                            ? "Kuota Bantuan Kesehatan: ${NumberFormat("#,##0", "id_ID").format(employee!.quotaKesehatan)}"
                            : 'Mohon tunggu...',
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: medium,
                        ),
                      ),
                      Text(
                        employee != null
                            ? "Kuota Medical Check Up: ${NumberFormat("#,##0", "id_ID").format(employee!.quotaMedCheck)}"
                            : 'Mohon tunggu...',
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: medium,
                        ),
                      ),
                      Text(
                        employee != null
                            ? "Kuota Kacamata: ${NumberFormat("#,##0", "id_ID").format(employee!.quotaKacamata)}"
                            : 'Mohon tunggu...',
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: medium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 18),
              TextAreaField(
                controller: descriptionCtrl, // Gunakan controller alasan
                label: 'Deskripsi',
                hintText: 'Deskripsi...',
              ),
              const SizedBox(height: 18),
              CustomNumberFormField(
                controller: amountCtrl,
                label: 'Nilai (Rp.)',
                hintText: 'Masukkan Nilai...',
                inputFormatters: [
                  FilteringTextInputFormatter
                      .digitsOnly, // Hanya angka yang diizinkan
                ],
              ),
              const SizedBox(height: 18),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lampiran 1",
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
                      showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (BuildContext context) {
                          return Container(
                            height: 250,
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(50),
                                topRight: Radius.circular(50),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'Pilih Dokumen',
                                    style: blackTextStyle.copyWith(
                                      fontSize: 18,
                                      fontWeight: semibold,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: whiteColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromFile1();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Pilih File",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons
                                                        .insert_drive_file_outlined,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        const Divider(),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromCamera1();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Ambil Foto",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons.camera_alt_outlined,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        const Divider(),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromGallery1();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Ambil Gambar",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons.image,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          attachmentFile1 == null
                              ? "Lampiran 1"
                              : attachmentFile1!.name,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lampiran 2",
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
                      showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (BuildContext context) {
                          return Container(
                            height: 250,
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(50),
                                topRight: Radius.circular(50),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'Pilih Dokumen',
                                    style: blackTextStyle.copyWith(
                                      fontSize: 18,
                                      fontWeight: semibold,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: whiteColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromFile2();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Pilih File",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons
                                                        .insert_drive_file_outlined,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        const Divider(),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromCamera2();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Ambil Foto",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons.camera_alt_outlined,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        const Divider(),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromGallery2();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Ambil Gambar",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons.image,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          attachmentFile2 == null
                              ? "Lampiran 2"
                              : attachmentFile2!.name,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Lampiran 3",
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
                      showModalBottomSheet<void>(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (BuildContext context) {
                          return Container(
                            height: 250,
                            decoration: BoxDecoration(
                              color: whiteColor,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(50),
                                topRight: Radius.circular(50),
                              ),
                            ),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Text(
                                    'Pilih Dokumen',
                                    style: blackTextStyle.copyWith(
                                      fontSize: 18,
                                      fontWeight: semibold,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: whiteColor,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromFile3();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Pilih File",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons
                                                        .insert_drive_file_outlined,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        const Divider(),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromCamera3();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Ambil Foto",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons.camera_alt_outlined,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        const Divider(),
                                        const SizedBox(
                                          height: 8,
                                        ),
                                        GestureDetector(
                                          onTap: () {
                                            _pickImageFromGallery3();
                                          },
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    "Ambil Gambar",
                                                    style:
                                                        blackTextStyle.copyWith(
                                                            fontSize: 16,
                                                            fontWeight:
                                                                semibold),
                                                  ),
                                                  Icon(
                                                    Icons.image,
                                                    color: blackColor,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          attachmentFile3 == null
                              ? "Lampiran 3"
                              : attachmentFile3!.name,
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: _selectedImage1 != null
                          ? DecorationImage(
                              image: FileImage(_selectedImage1!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: _selectedImage2 != null
                          ? DecorationImage(
                              image: FileImage(_selectedImage2!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: _selectedImage3 != null
                          ? DecorationImage(
                              image: FileImage(_selectedImage3!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                    width: 80,
                    height: 80,
                    child: attachmentFile1 != null
                        ? Image.file(
                            File(attachmentFile1!
                                .path!), // Pastikan attachmentFile memiliki path
                            fit: BoxFit.cover,
                          )
                        : const SizedBox(),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                    width: 80,
                    height: 80,
                    child: attachmentFile2 != null
                        ? Image.file(
                            File(attachmentFile2!
                                .path!), // Pastikan attachmentFile memiliki path
                            fit: BoxFit.cover,
                          )
                        : const SizedBox(),
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                    width: 80,
                    height: 80,
                    child: attachmentFile3 != null
                        ? Image.file(
                            File(attachmentFile3!
                                .path!), // Pastikan attachmentFile memiliki path
                            fit: BoxFit.cover,
                          )
                        : const SizedBox(),
                  ),
                ],
              ),
              if (isReimburseLimitExceeded)
                Text(
                  "Total kuota anda tidak cukup",
                  style: dangerTextStyle.copyWith(
                      fontSize: 12, fontWeight: semibold),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
        ],
      );
    }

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
        body: BlocListener<ReimbursementBloc, ReimbursementState>(
          listener: (context, state) {
            if (state is ReimbursementCreated) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/apply-reimbursement-success', (route) => false);
            }
            if (state is ReimbursementFailed) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.e)),
              );
            }
          },
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus(); // Menutup keyboard
            },
            behavior: HitTestBehavior
                .opaque, // Penting agar area kosong bisa disentuh
            child: body(),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(defaultMargin),
            child: CustomFilledButton(
              title: 'Kirim',
              color: isReimburseLimitExceeded ? secondaryColor : primaryColor,
              isLoading: isLoading, // Use isLoading parameter
              onPressed: isLoading || isReimburseLimitExceeded
                  ? null
                  : () async {
                      if (isLoading) return;

                      if (descriptionCtrl.text.isEmpty ||
                          amountCtrl.text.isEmpty) {
                        showCustomSnackbarDanger(
                            context, 'Mohon lengkapi semua data');
                        return;
                      }

                      setState(() {
                        isLoading = true;
                      });

                      String cleanedAmount = cleanInput(amountCtrl.text);

                      PlatformFile? finalAttachment1;
                      PlatformFile? finalAttachment2;
                      PlatformFile? finalAttachment3;

                      // Kompres dan konversi file dari kamera
                      if (_selectedImage1 != null) {
                        final compressed =
                            await compressImage(_selectedImage1!);
                        if (compressed != null) {
                          finalAttachment1 =
                              await convertFileToPlatformFile(compressed);
                        }
                      } else if (attachmentFile1 != null &&
                          attachmentFile1!.path != null) {
                        final compressed =
                            await compressImage(File(attachmentFile1!.path!));
                        if (compressed != null) {
                          finalAttachment1 =
                              await convertFileToPlatformFile(compressed);
                        }
                      }

                      // Kompres dan konversi file dari kamera
                      if (_selectedImage2 != null) {
                        final compressed =
                            await compressImage(_selectedImage2!);
                        if (compressed != null) {
                          finalAttachment2 =
                              await convertFileToPlatformFile(compressed);
                        }
                      } else if (attachmentFile2 != null &&
                          attachmentFile2!.path != null) {
                        final compressed =
                            await compressImage(File(attachmentFile2!.path!));
                        if (compressed != null) {
                          finalAttachment2 =
                              await convertFileToPlatformFile(compressed);
                        }
                      }

                      if (_selectedImage3 != null) {
                        final compressed =
                            await compressImage(_selectedImage3!);
                        if (compressed != null) {
                          finalAttachment3 =
                              await convertFileToPlatformFile(compressed);
                        }
                      } else if (attachmentFile3 != null &&
                          attachmentFile3!.path != null) {
                        final compressed =
                            await compressImage(File(attachmentFile3!.path!));
                        if (compressed != null) {
                          finalAttachment3 =
                              await convertFileToPlatformFile(compressed);
                        }
                      }

                      if (selectedReimburseType != null &&
                          descriptionCtrl.text.isNotEmpty &&
                          amountCtrl.text.isNotEmpty) {
                        context.read<ReimbursementBloc>().add(
                              ReimbursementCreate(
                                dateReimburse: DateTime.now().toString(),
                                reimburseTypeId:
                                    selectedReimburseType!.idReimburseType!,
                                amount: double.parse(cleanedAmount),
                                description: descriptionCtrl.text,
                                attachment:
                                    finalAttachment1, // gunakan hasil dari kamera/file picker
                                attachment2: finalAttachment2,
                                attachment3: finalAttachment3,
                              ),
                            );
                      }
                    },
            ),
          ),
        ));
  }

  Future<File> compressImageCamera(String imagePath) async {
    final result = await FlutterImageCompress.compressWithFile(
      imagePath,
      minWidth: 800,
      minHeight: 600,
      quality: 50,
    );

    final compressedFile = File('${imagePath}_compressed.jpg')
      ..writeAsBytesSync(result!); // Tulis hasil kompresi ke file
    return compressedFile;
  }

  Future<void> _pickImageFromGallery1() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari galeri
    final compressedImage = await compressImage(imageFile);

    setState(() {
      _selectedImage1 = compressedImage;
    });
  }

  Future<void> _pickImageFromGallery2() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari galeri
    final compressedImage = await compressImage(imageFile);

    setState(() {
      _selectedImage2 = compressedImage;
    });
  }

  Future<void> _pickImageFromGallery3() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari galeri
    final compressedImage = await compressImage(imageFile);

    setState(() {
      _selectedImage3 = compressedImage;
    });
  }

  Future<void> _pickImageFromCamera1() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari kamera
    final compressedImage = await compressImageCamera(imageFile.path);

    setState(() {
      _selectedImage1 =
          compressedImage; // Simpan gambar terkompresi di _selectedImage1
    });
  }

  Future<void> _pickImageFromCamera2() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari kamera
    final compressedImage = await compressImageCamera(imageFile.path);

    setState(() {
      _selectedImage2 =
          compressedImage; // Simpan gambar terkompresi di _selectedImage2
    });
  }

  Future<void> _pickImageFromCamera3() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari kamera
    final compressedImage = await compressImageCamera(imageFile.path);

    setState(() {
      _selectedImage3 =
          compressedImage; // Simpan gambar terkompresi di _selectedImage3
    });
  }

  Future<void> _pickImageFromFile1() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;
    final file = result.files.first;

    if (file.extension == 'jpg' ||
        file.extension == 'png' ||
        file.extension == 'jpeg') {
      final compressedFile = await compressImage(File(file.path!));
      setState(() {
        attachmentFile1 = PlatformFile(
          name: file.name,
          path: compressedFile?.path, // Set path ke file yang sudah terkompres
          size: file.size,
          bytes: file.bytes,
        );
      });
    } else {
      setState(() {
        attachmentFile1 = file; // Simpan file tanpa kompresi jika bukan gambar
      });
    }
  }

  Future<void> _pickImageFromFile2() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;
    final file = result.files.first;

    if (file.extension == 'jpg' ||
        file.extension == 'png' ||
        file.extension == 'jpeg') {
      final compressedFile = await compressImage(File(file.path!));
      setState(() {
        attachmentFile2 = PlatformFile(
          name: file.name,
          path: compressedFile?.path, // Set path ke file yang sudah terkompres
          size: file.size,
          bytes: file.bytes,
        );
      });
    } else {
      setState(() {
        attachmentFile2 = file; // Simpan file tanpa kompresi jika bukan gambar
      });
    }
  }

  Future<void> _pickImageFromFile3() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;
    final file = result.files.first;

    if (file.extension == 'jpg' ||
        file.extension == 'png' ||
        file.extension == 'jpeg') {
      final compressedFile = await compressImage(File(file.path!));
      setState(() {
        attachmentFile3 = PlatformFile(
          name: file.name,
          path: compressedFile?.path, // Set path ke file yang sudah terkompres
          size: file.size,
          bytes: file.bytes,
        );
      });
    } else {
      setState(() {
        attachmentFile3 = file; // Simpan file tanpa kompresi jika bukan gambar
      });
    }
  }

  Future<PlatformFile> convertFileToPlatformFile(File file) async {
    final fileBytes = await file.readAsBytes();
    return PlatformFile(
      name: file.path.split('/').last,
      path: file.path,
      size: fileBytes.length,
      bytes: fileBytes,
    );
  }
}
