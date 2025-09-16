import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Import Bloc
import 'package:tazk_force/blocs/leave/leave_event.dart';
import 'package:tazk_force/blocs/leave/leave_state.dart';
import 'package:tazk_force/models/leave_type_model.dart';
import 'package:tazk_force/services/leave_service.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/leave/apply_leave_success.dart';
import 'package:tazk_force/ui/widgets/custom_dropdown.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/menu_item.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/blocs/leave/leave_bloc.dart'; // Import LeaveBloc
import 'package:tazk_force/models/leave_model.dart'; // Import LeaveModel
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class ApplyLeave extends StatefulWidget {
  const ApplyLeave({super.key});

  @override
  State<ApplyLeave> createState() => _ApplyLeaveState();
}

class _ApplyLeaveState extends State<ApplyLeave> {
  final reasonCtrl = TextEditingController(); // Controller untuk alasan
  PlatformFile? attachmentFile;

  DateTimeRange dateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );
  bool isLoading = false; // Untuk loading indicator
  EmployeeModel? employee; // Store the employee data
  List<LeaveTypeModel> leaveTypes = [];
  LeaveTypeModel? selectedLeaveType;
  bool isLeaveLimitExceeded = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    LeaveService().fetchLeaveType().then((types) {
      setState(() {
        leaveTypes = types;
      });
    });
    // Memicu fetch activities event saat page dimulai
    context.read<LeaveBloc>().add(FetchLeaves());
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
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    final start = dateRange.start;
    final end = dateRange.end;
    final difference = dateRange.duration;
    final totalDays = difference.inDays + 1;
    Size size = MediaQuery.of(context).size;

    // Validasi jika tipe cuti adalah "Cuti Tahunan" dan total hari lebih dari sisa cuti tahunan
    if (selectedLeaveType?.name == "Cuti Tahunan" &&
        totalDays > (employee?.quotaCutiTahunan ?? 0)) {
      setState(() {
        isLeaveLimitExceeded = true;
      });
    } else if (selectedLeaveType?.name == "Cuti Besar" &&
        totalDays > (employee?.quotaCutiBesar ?? 0)) {
      setState(() {
        isLeaveLimitExceeded = true;
      });
    } else {
      setState(() {
        isLeaveLimitExceeded = false;
      });
    }

    Widget body() {
      return BlocBuilder<LeaveBloc, LeaveState>(
        builder: (context, state) {
          if (state is LeaveSuccess) {
            return ListView(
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
                        CustomDropdownNew<LeaveTypeModel>(
                          label: 'Tipe Izin',
                          hintText: 'Pilih Tipe',
                          value: selectedLeaveType,
                          items: leaveTypes,
                          onChanged: (LeaveTypeModel? value) {
                            setState(() {
                              selectedLeaveType = value;
                            });
                          },
                          itemBuilder: (context, value) {
                            return DropdownMenuItem<LeaveTypeModel>(
                              value: value,
                              child: Text(value.name.toString()),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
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
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Total: $totalDays hari",
                              style: blackTextStyle.copyWith(
                                fontSize: 14,
                                fontWeight: medium,
                              ),
                            ),
                            Column(
                              children: [
                                Text(
                                  employee != null
                                      ? "Sisa Cuti Tahunan: ${employee!.quotaCutiTahunan} hari"
                                      : 'Employee not found',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: medium,
                                  ),
                                ),
                                Text(
                                  employee != null
                                      ? "Sisa Cuti Besar: ${employee!.quotaCutiBesar} hari"
                                      : 'Employee not found',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: medium,
                                  ),
                                ),
                              ],
                            )
                          ],
                        )
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextAreaField(
                      controller: reasonCtrl, // Gunakan controller alasan
                      label: 'Keterangan',
                      hintText: 'Keterangan...',
                    ),
                    const SizedBox(height: 18),
                    // File Picker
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
                            backgroundColor:
                                isDarkMode ? darkColor : whiteColor,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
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
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            children: [
                                              GestureDetector(
                                                onTap: () {
                                                  _pickImageFromFile();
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
                                                          style: blackTextStyle
                                                              .copyWith(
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
                                                  _pickImageFromCamera();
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
                                                          style: blackTextStyle
                                                              .copyWith(
                                                                  fontSize: 16,
                                                                  fontWeight:
                                                                      semibold),
                                                        ),
                                                        Icon(
                                                          Icons
                                                              .camera_alt_outlined,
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
                                                  _pickImageFromGallery();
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
                                                          style: blackTextStyle
                                                              .copyWith(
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
                    _selectedImage != null
                        ? Image.file(_selectedImage!)
                        : Container(),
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
                    if (isLeaveLimitExceeded)
                      Text(
                        "Total hari anda melebihi sisa cuti",
                        style: dangerTextStyle.copyWith(
                            fontSize: 12, fontWeight: semibold),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ],
            );
          } else if (state is LeaveLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is LeaveFailed) {
            return Center(child: Text('Error: ${state.error}'));
          }
          return const Center(child: Text('No data available'));
        },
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
                'Pengajuan Izin',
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
        body: BlocListener<LeaveBloc, LeaveState>(
          listener: (context, state) {
            if (state is LeaveApplied) {
              showCustomSnackbarSuccess(context, "Pengajuan izin berhasil!");
              // Arahkan ke ApplyLeaveSuccess
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const ApplyLeaveSuccess()),
              );
            } else if (state is LeaveFailed) {
              showCustomSnackbarDanger(context, state.error);
            }
          },
          child: GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus(); // Menutup keyboard
            },
            behavior: HitTestBehavior
                .opaque, // Penting agar area kosong bisa disentuh
            child: Stack(
              children: [
                body(),
                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.all(defaultMargin),
            child: CustomFilledButton(
              title: 'Kirim',
              color: isLeaveLimitExceeded ? secondaryColor : primaryColor,
              onPressed: isLeaveLimitExceeded
                  ? null
                  : () async {
                      if (reasonCtrl.text.isNotEmpty) {
                        setState(() {
                          isLoading = true;
                        });

                        File? compressedFile;
                        PlatformFile? finalAttachment;

                        if (_selectedImage != null) {
                          // Jika dari kamera
                          compressedFile = await compressImage(_selectedImage!);
                          if (compressedFile != null) {
                            finalAttachment =
                                await convertFileToPlatformFile(compressedFile);
                          }
                        } else if (attachmentFile != null &&
                            attachmentFile!.path != null) {
                          // Jika dari file picker
                          compressedFile =
                              await compressImage(File(attachmentFile!.path!));
                          if (compressedFile != null) {
                            finalAttachment =
                                await convertFileToPlatformFile(compressedFile);
                          }
                        }

                        final leave = LeaveModel(
                          employeeId: employee!.idEmployee,
                          dateStart: dateRange.start,
                          dateEnd: dateRange.end,
                          leaveType: selectedLeaveType?.name,
                          reason: reasonCtrl.text,
                          attachment: finalAttachment?.name ?? '',
                          status: "Pending",
                        );

                        context
                            .read<LeaveBloc>()
                            .add(SubmitLeave(leave, finalAttachment));
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Mohon lengkapi semua data')),
                        );
                      }
                    },
            ),
          ),
        ));
  }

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

  Future<void> _pickImageFromGallery() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.gallery);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari galeri
    final compressedImage = await compressImage(imageFile);

    setState(() {
      _selectedImage = compressedImage;
    });
  }

  Future<void> _pickImageFromCamera() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari kamera
    final compressedImage = await compressImageCamera(imageFile.path);

    setState(() {
      _selectedImage =
          compressedImage; // Simpan gambar terkompresi di _selectedImage
    });
  }

  Future<void> _pickImageFromFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;
    final file = result.files.first;

    if (file.extension == 'jpg' ||
        file.extension == 'png' ||
        file.extension == 'jpeg') {
      final compressedFile = await compressImage(File(file.path!));
      setState(() {
        attachmentFile = PlatformFile(
          name: file.name,
          path: compressedFile?.path, // Set path ke file yang sudah terkompres
          size: file.size,
          bytes: file.bytes,
        );
      });
    } else {
      setState(() {
        attachmentFile = file; // Simpan file tanpa kompresi jika bukan gambar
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
