import 'dart:io';

import 'package:animated_custom_dropdown/custom_dropdown.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/task/task_bloc.dart';
import 'package:tazk_force/blocs/task/task_event.dart';
import 'package:tazk_force/models/task_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/activity/add_activity_success.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CheckActivityPage extends StatefulWidget {
  const CheckActivityPage({super.key});

  @override
  State<CheckActivityPage> createState() => _CheckActivityPageState();
}

class _CheckActivityPageState extends State<CheckActivityPage> {
  late TaskModel task;
  PlatformFile? selectedFile;
  final TextEditingController notesController = TextEditingController();
  final TextEditingController statusController =
      TextEditingController(text: 'Open');

  bool isLoading = false;
  File? _selectedImage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments as TaskModel?;
    if (args != null) {
      task = args;
      notesController.text = task.description; // Set initial notes
    }
  }

  // Fungsi untuk memformat waktu menjadi 'HH.mm'
  String formatTime(String time) {
    try {
      // Parsing waktu dengan asumsi format 'HH:mm:ss'
      final dateTime = DateFormat('HH:mm:ss').parse(time);
      // Format waktu ke 'HH.mm'
      return DateFormat('HH.mm').format(dateTime);
    } catch (e) {
      // Jika ada error parsing, kembalikan waktu asli
      print('Error parsing time: $e');
      return time;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    Size size = MediaQuery.of(context).size;

    // UI for file selection
    Future<void> pickFile() async {
      final result = await FilePicker.platform.pickFiles();
      if (result != null) {
        setState(() {
          selectedFile = result.files.first;
        });
      }
    }

    // Fungsi kompresi gambar
    Future<File> compressImage(String imagePath) async {
      final result = await FlutterImageCompress.compressWithFile(
        imagePath,
        minWidth: 800,
        minHeight: 600,
        quality: 50,
      );

      final compressedFile = File('${imagePath}_compressed.jpg')
        ..writeAsBytesSync(result!);
      return compressedFile;
    }

    // Fungsi untuk mengambil gambar dari kamera dan mengompresnya
    Future<void> pickImageFromCamera() async {
      final pickedImage =
          await ImagePicker().pickImage(source: ImageSource.camera);

      if (pickedImage == null) return;

      final imageFile = File(pickedImage.path);

      // Kompres gambar yang dipilih dari kamera
      final compressedImage = await compressImage(imageFile.path);

      setState(() {
        _selectedImage = compressedImage;
      });
    }

    // UI body with task details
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Aktivitas',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: task.name,
                        titleColor: blackTextStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.30,
                        child: CustomText(
                          title: 'Deskripsi',
                          titleColor: secondaryTextStyle,
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.50,
                        child: Text(
                          task.description,
                          style: blackTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: semibold,
                          ),
                          textAlign: TextAlign.end,
                          overflow: TextOverflow
                              .visible, // Memastikan teks tetap terlihat
                          softWrap: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Tanggal',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: DateFormat('dd MMM yyyy').format(
                          DateTime.parse(task.activityTime),
                        ),
                        titleColor: blackTextStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Mulai',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: formatTime(task.timeStart),
                        titleColor: blackTextStyle,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomText(
                        title: 'Selesai',
                        titleColor: secondaryTextStyle,
                      ),
                      CustomText(
                        title: formatTime(task.timeEnd),
                        titleColor: blackTextStyle,
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Status",
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: medium,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CustomDropdown(
                        fillColor: isDarkMode ? darkColor : whiteColor,
                        hintText: 'Status Type',
                        items: const [
                          'Open',
                          'On Progress',
                          'Finished',
                        ],
                        controller: statusController,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Image.network(
                  //   baseUrlImage + task.evidence!,
                  //   fit: BoxFit.cover,
                  //   loadingBuilder: (context, child, loadingProgress) {
                  //     if (loadingProgress == null) {
                  //       return child; // Image has loaded, so display it
                  //     }
                  //     return const Center(
                  //       child:
                  //           CircularProgressIndicator(), // Display loading spinner
                  //     );
                  //   },
                  //   errorBuilder: (context, error, stackTrace) {
                  //     print("Error loading image: $error");
                  //     return const Text(
                  //         'Failed to load image'); // Error fallback
                  //   },
                  // ),

                  // NEW CODE
                  Text(
                    "Lampiran",
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: medium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () {
                      pickImageFromCamera();
                    },
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                      width: size.width,
                      height: 204,
                      child: DottedBorder(
                        radius: const Radius.circular(10),
                        borderType: BorderType.RRect,
                        color: primaryColor,
                        strokeWidth: 1,
                        dashPattern: const [5, 5],
                        child: SizedBox.expand(
                          child: FittedBox(
                            child: _selectedImage != null
                                ? Image.file(
                                    File(_selectedImage!.path),
                                    fit: BoxFit.cover,
                                  )
                                : (task.evidence != null &&
                                        task.evidence!.isNotEmpty)
                                    ? Image.network(
                                        baseUrlImage + task.evidence!,
                                        fit: BoxFit.cover,
                                        loadingBuilder:
                                            (context, child, loadingProgress) {
                                          if (loadingProgress == null) {
                                            return child; // Image has loaded, so display it
                                          }
                                          return const Center(
                                            child:
                                                CircularProgressIndicator(), // Display loading spinner
                                          );
                                        },
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          print("Error loading image: $error");
                                          return const Text(
                                              'Gagal memuat gambar'); // Error fallback
                                        },
                                      )
                                    : Icon(
                                        Icons.camera_enhance_outlined,
                                        color: primaryColor,
                                      ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // END CODE
                ],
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
              'Aktivitas',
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
      body: body(),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: CustomFilledButton(
          title: isLoading ? 'Loading...' : 'Simpan', // Tampilkan loading
          color: primaryColor,
          onPressed: isLoading
              ? null // Jika loading, nonaktifkan tombol
              : () async {
                  setState(() {
                    isLoading = true; // Set isLoading ke true saat diklik
                  });

                  // Kompres gambar hanya jika ada gambar yang dipilih
                  File? compressedPhoto;
                  if (_selectedImage != null) {
                    compressedPhoto = await compressImage(_selectedImage!.path);
                  }

                  // Kirim event untuk memperbarui task
                  context.read<TaskBloc>().add(
                        UpdateTaskEmployee(
                          task.idTaskEmployee!,
                          task.copyWith(
                            status: statusController.text, // Kirim status
                          ),
                          compressedPhoto, // Kirim foto jika ada
                        ),
                      );

                  // Tunda untuk menunggu response dari API
                  await Future.delayed(
                      const Duration(seconds: 5)); // simulasi delay API

                  setState(() {
                    isLoading = false; // Set isLoading ke false setelah selesai
                  });

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const AddActivitySuccess()),
                  );
                },
        ),
      ),
    );
  }
}
