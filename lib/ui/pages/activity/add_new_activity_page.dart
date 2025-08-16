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
import 'package:tazk_force/blocs/task/task_state.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/task_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/activity/add_activity_success.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';
import 'package:open_file/open_file.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AddNewActivityPage extends StatefulWidget {
  const AddNewActivityPage({super.key});

  @override
  State<AddNewActivityPage> createState() => _AddNewActivityPageState();
}

class _AddNewActivityPageState extends State<AddNewActivityPage> {
  // Form controller
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController activityTimeController = TextEditingController();
  final TextEditingController statusController =
      TextEditingController(text: 'Open');
  PlatformFile? evidenceFile;
  File? _selectedImage;

  DateTime date = DateTime.now();
  TimeOfDay timeStart = TimeOfDay.now();
  TimeOfDay timeEnd = TimeOfDay.fromDateTime(
    DateTime.now().add(const Duration(hours: 1)),
  );

  // Simpan value dropdown yang dipilih
  int? selectedTaskActivityId;
  int? selectedEmployeeId;

  bool isLoading = false; // Untuk loading indicator
  EmployeeModel? employee;
  @override
  void initState() {
    super.initState();
    loadEmployeeData();
    // Memicu fetch activities event saat page dimulai
    context.read<TaskBloc>().add(FetchTasks());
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
    final whiteColor = getWhiteColor(isDarkMode);
    final lightBackgroundColor = getBackgroundColor(isDarkMode);
    Size size = MediaQuery.of(context).size;

    Widget body() {
      return BlocBuilder<TaskBloc, TaskState>(
        builder: (context, state) {
          if (state is TaskSuccess) {
            return Stack(
              children: [
                ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Name Field
                    CustomTextFormField(
                      controller: nameController,
                      label: 'Aktivitas',
                      hintText: 'Masukkan aktivitas...',
                    ),
                    const SizedBox(height: 16),

                    // Description Field
                    CustomTextFormField(
                      controller: descriptionController,
                      label: 'Deskripsi',
                      hintText: 'Masukkan deskripsi...',
                    ),
                    const SizedBox(height: 16),
                    // Date Picker for Activity Time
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
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              foregroundColor: blackColor,
                              backgroundColor: whiteColor,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                                horizontal: 12.0,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () async {
                              DateTime? newDate = await showDatePicker(
                                context: context,
                                initialDate: date,
                                firstDate: DateTime(1900),
                                lastDate: DateTime(2100),
                              );

                              // if 'CANCEL' => null
                              if (newDate != null) {
                                setState(() {
                                  date = newDate; // Update the selected date
                                });
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DateFormat('d MMM yyyy').format(date),
                                  style: blackTextStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: regular,
                                  ),
                                ),
                                Icon(
                                  Icons.calendar_month_outlined,
                                  color: secondaryColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Time Start Picker
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Waktu Mulai",
                          style: blackTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: medium,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: blackColor,
                            backgroundColor: whiteColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 12.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final TimeOfDay? timeOfDay = await showTimePicker(
                              context: context,
                              initialTime: timeStart,
                              initialEntryMode: TimePickerEntryMode.dial,
                            );

                            if (timeOfDay != null) {
                              setState(() {
                                timeStart = timeOfDay;
                              });
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('HH:mm').format(
                                  DateTime(0, 0, 0, timeStart.hour,
                                      timeStart.minute),
                                ),
                                style: blackTextStyle.copyWith(
                                  fontSize: 14,
                                  fontWeight: regular,
                                ),
                              ),
                              Icon(
                                Icons.access_time_outlined,
                                color: secondaryColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Time End Picker
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Waktu Selesai",
                          style: blackTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: medium,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            foregroundColor: blackColor,
                            backgroundColor: whiteColor,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8.0,
                              horizontal: 12.0,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            final TimeOfDay? timeOfDay = await showTimePicker(
                              context: context,
                              initialTime: timeEnd,
                              initialEntryMode: TimePickerEntryMode.dial,
                            );

                            if (timeOfDay != null) {
                              setState(() {
                                timeEnd = timeOfDay;
                              });
                            }
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                DateFormat('HH:mm').format(
                                  DateTime(
                                      0, 0, 0, timeEnd.hour, timeEnd.minute),
                                ),
                                style: blackTextStyle.copyWith(
                                  fontSize: 14,
                                  fontWeight: regular,
                                ),
                              ),
                              Icon(
                                Icons.access_time_outlined,
                                color: secondaryColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Status Field
                    // CustomTextFormField(
                    //   controller: statusController,
                    //   label: 'Status',
                    //   hintText: 'Enter status...',
                    // ),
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
                          fillColor: whiteColor,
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
                    const SizedBox(height: 16),

                    // NEW CODE
                    // MaterialButton(
                    //   color: Colors.red,
                    //   child: Text(
                    //     "Pick Image from Camera",
                    //     style: whiteTextStyle.copyWith(
                    //       fontSize: 12,
                    //     ),
                    //   ),
                    //   onPressed: () {
                    //     _pickImageFromCamera();
                    //   },
                    // ),
                    // _selectedImage != null
                    //     ? Image.file(_selectedImage!)
                    //     : Container(),

                    // END NEW CODE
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
                        _pickImageFromCamera();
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
                                  ? Image.file(File(_selectedImage!.path),
                                      fit: BoxFit.cover)
                                  : Icon(
                                      Icons.camera_enhance_outlined,
                                      color: primaryColor,
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          } else if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TaskFailed) {
            return Center(child: Text('Error: ${state.error}'));
          }
          return const Center(child: Text('Tidak ada data'));
        },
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
              color: const Color(0xffFFFFFF),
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
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskEmployeePosted) {
            showCustomSnackbarSuccess(context, 'Aktivitas berhasil dibuat');
            setState(() {
              isLoading = false;
            });
            // Navigator.pop(context); // Navigasi ke halaman lain
            // Arahkan ke ApplyLeaveSuccess
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                  builder: (context) => const AddActivitySuccess()),
            );
          } else if (state is TaskFailed) {
            // Tampilkan pesan error
            showCustomSnackbarDanger(context, state.error);
            setState(() {
              isLoading = false;
            });
          }
        },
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
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: CustomFilledButton(
          title: 'Simpan',
          color: primaryColor,
          onPressed: () async {
            // print('Name: ${nameController.text}');
            // print('Description: ${descriptionController.text}');
            // print('Status: ${statusController.text}'); // Debugging status

            if (nameController.text.isNotEmpty) {
              setState(() {
                isLoading = true; // Tampilkan loading indicator
              });

              // Panggil `compressImage` untuk memastikan gambar terkompresi
              final compressedPhoto = _selectedImage != null
                  ? await compressImage(_selectedImage!.path)
                  : null;

              final taskEmployee = TaskModel(
                taskActivityId: 11,
                employeeId: employee!.idEmployee!,
                name: nameController.text,
                description: descriptionController.text.isNotEmpty
                    ? descriptionController.text
                    : '',
                timeStart: "${timeStart.hour}:${timeStart.minute}",
                timeEnd: "${timeEnd.hour}:${timeEnd.minute}",
                activityTime: DateFormat('yyyy-MM-dd').format(date),
                status: statusController.text.isNotEmpty
                    ? statusController.text
                    : '',
                evidence: compressedPhoto?.path ??
                    '', // Gunakan path gambar terkompresi
              );

              // Kirim event dengan `compressedPhoto` yang telah dikompresi
              context.read<TaskBloc>().add(
                    PostTaskEmployee(taskEmployee, compressedPhoto),
                  );
            } else {
              showCustomSnackbarDanger(context, 'Mohon isi semua data.');
            }
          },
        ),
      ),
    );
  }

  void openFile(PlatformFile file) {
    OpenFile.open(file.path!);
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
      ..writeAsBytesSync(result!); // Tulis hasil kompresi ke file
    return compressedFile;
  }

// Pada bagian `_pickImageFromCamera`, panggil fungsi kompresi sebelum menyimpan ke `_selectedImage`
  Future<void> _pickImageFromCamera() async {
    final pickedImage =
        await ImagePicker().pickImage(source: ImageSource.camera);

    if (pickedImage == null) return;

    final imageFile = File(pickedImage.path);

    // Kompres gambar yang dipilih dari kamera
    final compressedImage = await compressImage(imageFile.path);

    setState(() {
      _selectedImage =
          compressedImage; // Simpan gambar terkompresi di _selectedImage
    });
  }
}
