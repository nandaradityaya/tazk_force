import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/overtime/overtime_bloc.dart';
import 'package:tazk_force/blocs/overtime/overtime_event.dart';
import 'package:tazk_force/blocs/overtime/overtime_state.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/overtime_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/overtime/apply_overtime_success.dart';
import 'package:tazk_force/ui/widgets/button.dart';
// import 'package:tazk_force/ui/widgets/custom_dropdown.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class ApplyOvertime extends StatefulWidget {
  const ApplyOvertime({super.key});

  @override
  State<ApplyOvertime> createState() => _ApplyOvertimeState();
}

class _ApplyOvertimeState extends State<ApplyOvertime> {
  DateTime dateStart = DateTime.now();
  DateTime dateEnd = DateTime.now();
  TimeOfDay timeStart = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay timeEnd = const TimeOfDay(hour: 0, minute: 0);
  final TextEditingController _descriptionController = TextEditingController();
  bool isLoading = false;
  EmployeeModel? employee;
  Map<String, String>? selectedOvertimeType;
  File? _selectedImage;
  PlatformFile? attachmentFile;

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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final lightBackgroundColor = getBackgroundColor(isDarkMode);
    Size size = MediaQuery.of(context).size;

    // const List<Map<String, String>> overtimeTypes = [
    //   {'label': 'Lembur per jam', 'value': 'Hourly'},
    //   {'label': 'Lembur per hari', 'value': 'Daily'},
    // ];

    Widget body() {
      return ListView(
        padding: const EdgeInsets.only(left: 20, right: 20, top: 30),
        children: [
          // CustomDropdownNew<Map<String, String>>(
          //   label: 'Tipe Lembur',
          //   hintText: 'Pilih Tipe',
          //   value: selectedOvertimeType, // Menampilkan nilai yang sudah dipilih
          //   items: overtimeTypes,
          //   onChanged: (Map<String, String>? value) {
          //     setState(() {
          //       selectedOvertimeType = value; // Menyimpan nilai yang dipilih
          //       // Kamu bisa mengakses value['value'] untuk mendapatkan nilai yang dikirim ke API
          //     });
          //   },
          //   itemBuilder: (context, value) {
          //     return DropdownMenuItem<Map<String, String>>(
          //       value: value,
          //       child: Text(value['label']!),
          //     );
          //   },
          // ),
          // const SizedBox(
          //   height: 18,
          // ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildDatePicker(
                label: "Tanggal Mulai",
                initialDate: dateStart,
                onDateSelected: (selectedDate) {
                  setState(() {
                    dateStart = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      timeStart.hour,
                      timeStart.minute,
                    );
                  });
                },
              ),
              buildTimePicker(
                label: "Waktu Mulai",
                initialTime: timeStart,
                onTimeSelected: (selectedTime) {
                  setState(() {
                    timeStart = selectedTime;
                    dateStart = DateTime(
                      dateStart.year,
                      dateStart.month,
                      dateStart.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                  });
                },
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              buildDatePicker(
                label: "Tanggal Selesai",
                initialDate: dateEnd,
                onDateSelected: (selectedDate) {
                  setState(() {
                    dateEnd = DateTime(
                      selectedDate.year,
                      selectedDate.month,
                      selectedDate.day,
                      timeEnd.hour,
                      timeEnd.minute,
                    );
                  });
                },
              ),
              buildTimePicker(
                label: "Waktu Selesai",
                initialTime: timeEnd,
                onTimeSelected: (selectedTime) {
                  setState(() {
                    timeEnd = selectedTime;
                    dateEnd = DateTime(
                      dateEnd.year,
                      dateEnd.month,
                      dateEnd.day,
                      selectedTime.hour,
                      selectedTime.minute,
                    );
                  });
                },
              ),
            ],
          ),
          TextAreaField(
            label: 'Deskripsi',
            hintText: 'Deskripsi...',
            controller: _descriptionController,
          ),
          const SizedBox(height: 18),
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
                                        _pickImageFromFile();
                                      },
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Pilih File",
                                                style: blackTextStyle.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: semibold),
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
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Ambil Gambar",
                                                style: blackTextStyle.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: semibold),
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
                                        _pickImageFromGallery();
                                      },
                                      child: Column(
                                        children: [
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                "Ambil Gambar",
                                                style: blackTextStyle.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: semibold),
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
          _selectedImage != null ? Image.file(_selectedImage!) : Container(),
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
          const SizedBox(height: 18),
        ],
      );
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
                'Pengajuan lembur',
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
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
            ),
          ),
        ),
        body: BlocListener<OvertimeBloc, OvertimeState>(
          listener: (context, state) {
            if (state is OvertimeAdded) {
              showCustomSnackbarSuccess(context, 'Pengajuan lembur berhasil');
              setState(() {
                isLoading = false;
              });
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (context) => const ApplyOvertimeSuccess()),
              );
            } else if (state is OvertimeFailure) {
              showCustomSnackbarDanger(context, state.error);
              setState(() {
                isLoading = false;
              });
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
              color: primaryColor,
              onPressed: _onSubmit,
            ),
          ),
        ));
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

  Widget buildDatePicker({
    required String label,
    required DateTime initialDate,
    required void Function(DateTime) onDateSelected,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: blackTextStyle.copyWith(fontSize: 14, fontWeight: medium),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.45,
          child: ElevatedButton(
            onPressed: () async {
              DateTime? selectedDate = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: DateTime(1900),
                lastDate: DateTime(2100),
              );
              if (selectedDate != null) {
                onDateSelected(selectedDate);
              }
            },
            style: ElevatedButton.styleFrom(
              foregroundColor: blackColor,
              backgroundColor: whiteColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 12.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('d MMM yyyy').format(initialDate),
                  style: blackTextStyle.copyWith(
                      fontSize: 14, fontWeight: regular),
                ),
                Icon(Icons.calendar_today, color: secondaryColor),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Widget buildTimePicker({
    required String label,
    required TimeOfDay initialTime,
    required void Function(TimeOfDay) onTimeSelected,
  }) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: blackTextStyle.copyWith(fontSize: 14, fontWeight: medium),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.45,
          child: ElevatedButton(
            onPressed: () async {
              TimeOfDay? selectedTime = await showTimePicker(
                context: context,
                initialTime: initialTime,
              );
              if (selectedTime != null) {
                onTimeSelected(selectedTime);
              }
            },
            style: ElevatedButton.styleFrom(
              foregroundColor: blackColor,
              backgroundColor: whiteColor,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                vertical: 8,
                horizontal: 12.0,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  initialTime.format(context),
                  style: blackTextStyle.copyWith(
                      fontSize: 14, fontWeight: regular),
                ),
                Icon(Icons.access_time, color: secondaryColor),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
      ],
    );
  }

  Future<void> _onSubmit() async {
    if (dateEnd.isBefore(dateStart) ||
        (dateEnd.isAtSameMomentAs(dateStart) &&
            timeEnd.hour < timeStart.hour) ||
        (dateEnd.isAtSameMomentAs(dateStart) &&
            timeEnd.hour == timeStart.hour &&
            timeEnd.minute <= timeStart.minute)) {
      showCustomSnackbarDanger(
          context, 'Waktu selesai harus lebih besar dari waktu mulai');
      return;
    }

    // Kompres dan siapkan attachment
    File? compressedFile;
    PlatformFile? finalAttachment;

    if (_selectedImage != null) {
      compressedFile = await compressImage(_selectedImage!);
      if (compressedFile != null) {
        finalAttachment = await convertFileToPlatformFile(compressedFile);
      }
    } else if (attachmentFile != null && attachmentFile!.path != null) {
      compressedFile = await compressImage(File(attachmentFile!.path!));
      if (compressedFile != null) {
        finalAttachment = await convertFileToPlatformFile(compressedFile);
      }
    }

    final overtime = OvertimeModel(
      companyId: 1,
      employeeId: employee!.idEmployee,
      dateStart: dateStart,
      dateEnd: dateEnd,
      totalHour: dateEnd.difference(dateStart).inHours,
      description: _descriptionController.text,
      report: '',
      status: 'Pending',
      attachment: finalAttachment?.name ?? '', // nama file
      isApprove: 0,
      isApproveOn: null,
      isApproveBy: null,
      approvalStatus: null,
      createdBy: employee!.idEmployee,
      modifiedBy: employee!.idEmployee,
      overtimeType: 'Hourly',
    );

    context.read<OvertimeBloc>().add(AddOvertime(overtime, finalAttachment));
    Navigator.pushNamed(context, '/apply-overtime-success');
  }
}
