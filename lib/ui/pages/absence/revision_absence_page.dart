import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';

class RevisionAbsencePage extends StatefulWidget {
  final int? idAbsence;

  const RevisionAbsencePage({super.key, required this.idAbsence});

  @override
  _RevisionAbsencePageState createState() => _RevisionAbsencePageState();
}

class _RevisionAbsencePageState extends State<RevisionAbsencePage> {
  final TextEditingController absenceDateController = TextEditingController();
  final TextEditingController checkInController = TextEditingController();
  final TextEditingController checkOutController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  DateTime dateStart = DateTime.now();
  DateTime dateEnd = DateTime.now();
  TimeOfDay timeStart = const TimeOfDay(hour: 0, minute: 0);
  TimeOfDay timeEnd = const TimeOfDay(hour: 0, minute: 0);
  bool isLoading = false;
  PlatformFile? attachmentFile;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    // Inisialisasi absenceDateController agar sesuai dengan tanggal check in saat pertama kali dibuka
    absenceDateController.text = DateFormat('d MMM yyyy').format(dateStart);
  }

  Future<void> submitRevision() async {
    setState(() {
      isLoading = true;
    });

    final absenceDate =
        DateFormat('yyyy-MM-dd').format(dateStart); // Tanggal Check-In
    final checkIn = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime(
        dateStart.year,
        dateStart.month,
        dateStart.day,
        timeStart.hour,
        timeStart.minute)); // Check-In
    final checkOut = DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime(
        dateEnd.year,
        dateEnd.month,
        dateEnd.day,
        timeEnd.hour,
        timeEnd.minute)); // Check-Out

    final description = descriptionController.text;

    if (widget.idAbsence == null) {
      // Tampilkan error jika idAbsence null
      setState(() {
        isLoading = false;
      });
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('ID Absence is required'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    try {
      await AbsenceService().submitAbsenceRevision(
        widget.idAbsence!, // Force unwrapping if not null
        absenceDate,
        checkIn,
        checkOut,
        description,
        attachmentFile,
      );
      // After success, navigate back or show a success message
      Navigator.pop(context, true);
      // ignore: use_build_context_synchronously
      showCustomSnackbarSuccess(context, 'Revisi berhasil dikirim');
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      // Show error message
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('Failed to revise absence: $e'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text('OK'),
              ),
            ],
          );
        },
      );
    }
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
              'Revisi Absen',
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
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus(); // Menutup keyboard
        },
        behavior:
            HitTestBehavior.opaque, // Penting agar area kosong bisa disentuh
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(
                left: 16,
                right: 16,
              ),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    buildDatePicker(
                      label: "Tanggal Check In",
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
                          absenceDateController.text =
                              DateFormat('d MMM yyyy').format(dateStart);
                        });
                      },
                    ),
                    buildTimePicker(
                      label: "Waktu Check In",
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
                      label: "Tanggal Check Out",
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
                      label: "Waktu Check Out",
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
                  controller: descriptionController,
                ),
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
                                            onTap: _pickImageFromFile,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  "Pilih File",
                                                  style:
                                                      blackTextStyle.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: semibold,
                                                  ),
                                                ),
                                                Icon(
                                                    Icons
                                                        .insert_drive_file_outlined,
                                                    color: blackColor),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Divider(),
                                          const SizedBox(height: 8),
                                          GestureDetector(
                                            onTap: _pickImageFromCamera,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  "Ambil Foto",
                                                  style:
                                                      blackTextStyle.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: semibold,
                                                  ),
                                                ),
                                                Icon(Icons.camera_alt_outlined,
                                                    color: blackColor),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          const Divider(),
                                          const SizedBox(height: 8),
                                          GestureDetector(
                                            onTap: _pickImageFromGallery,
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  "Ambil Gambar",
                                                  style:
                                                      blackTextStyle.copyWith(
                                                    fontSize: 16,
                                                    fontWeight: semibold,
                                                  ),
                                                ),
                                                Icon(Icons.image,
                                                    color: blackColor),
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
                          Icon(Icons.insert_drive_file_outlined,
                              color: secondaryColor),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                attachmentFile != null
                    ? Container(
                        margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                        width: MediaQuery.of(context).size.width,
                        child: Image.file(
                          File(attachmentFile!.path!),
                          fit: BoxFit.cover,
                        ),
                      )
                    : const SizedBox(),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: CustomFilledButton(
          title: 'Kirim',
          color: primaryColor,
          onPressed: isLoading ? null : submitRevision,
        ),
      ),
    );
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
}
