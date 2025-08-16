import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tazk_force/blocs/employee/employee_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class UpdatePhotoProfile extends StatefulWidget {
  const UpdatePhotoProfile({
    super.key,
  });

  @override
  State<UpdatePhotoProfile> createState() => _UpdatePhotoProfileState();
}

class _UpdatePhotoProfileState extends State<UpdatePhotoProfile> {
  PlatformFile? attachmentFile;

  bool isLoading = true;
  EmployeeModel? employee;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    setState(() {
      isLoading = true;
    });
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
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    return BlocProvider(
      create: (context) => EmployeeBloc(),
      child: BlocListener<EmployeeBloc, EmployeeState>(
        listener: (context, state) {
          if (state is EmployeeLoading) {
            const CircularProgressIndicator();
          } else if (state is EmployeeSuccess) {
            // print("Success: Profile photo updated successfully.");
            Navigator.pushNamed(context, '/action-success');
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Foto profil berhasil diperbarui")),
            );
          } else if (state is EmployeeFailed) {
            // print("Error: ${state.e}");
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.e)),
            );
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
                  'Perbarui Foto Profil',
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
          body: Center(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 40,
              ),
              child: Column(
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: employee != null
                            ? (employee?.profilePhoto != null
                                ? NetworkImage(
                                    '$baseUrlImage${employee!.profilePhoto}')
                                : const AssetImage('assets/avatar.png')
                                    as ImageProvider)
                            : const AssetImage('assets/avatar.png')
                                as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Unggah Foto",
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
                                height: 200,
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
                                                        "Ambil Gambar",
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
                                  ? "Unggah Foto"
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
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, // Membuat bentuk lingkaran
                      image: _selectedImage != null
                          ? DecorationImage(
                              image: FileImage(File(_selectedImage!
                                  .path)), // Menggunakan FileImage untuk file
                              fit: BoxFit
                                  .cover, // Menyesuaikan gambar ke dalam lingkaran
                            )
                          : null,
                      color: _selectedImage == null
                          ? null
                          : null, // Warna latar jika tidak ada gambar
                    ),
                    child: _selectedImage == null ? null : null,
                  ),
                  Container(
                    margin: const EdgeInsets.fromLTRB(10, 0, 10, 20),
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, // Membuat bentuk lingkaran
                      image: attachmentFile != null
                          ? DecorationImage(
                              image: FileImage(File(attachmentFile!
                                  .path!)), // Menggunakan FileImage untuk file
                              fit: BoxFit
                                  .cover, // Menyesuaikan gambar ke dalam lingkaran
                            )
                          : null,
                      color: attachmentFile == null
                          ? null
                          : null, // Warna latar jika tidak ada gambar
                    ),
                    child: attachmentFile == null ? null : null,
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Padding(
            padding: const EdgeInsets.all(20.0),
            child: CustomFilledButton(
              title: 'Kirim',
              color: primaryColor,
              onPressed: () async {
                if ((attachmentFile != null || _selectedImage != null) &&
                    employee != null) {
                  File? compressedFile;

                  if (_selectedImage != null) {
                    // Gambar dari kamera
                    compressedFile = await compressImage(_selectedImage!);
                  } else if (attachmentFile!.path != null) {
                    // Gambar dari file picker
                    compressedFile =
                        await compressImage(File(attachmentFile!.path!));
                  }

                  if (compressedFile != null) {
                    context.read<EmployeeBloc>().add(
                          UpdateProfilePhoto(employee!.userId!, compressedFile),
                        );
                    showCustomSnackbarSuccess(
                        context, 'Foto profil berhasil diperbarui');
                    Navigator.pushNamed(context, '/action-success');
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Gagal memproses file gambar")),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Pilih file terlebih dahulu")),
                  );
                }
              },
            ),
          ),
        ),
      ),
    );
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
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result == null) return;

    final file = result.files.first;

    final compressedFile = await compressImage(File(file.path!));
    setState(() {
      attachmentFile = PlatformFile(
        name: file.name,
        path: compressedFile?.path,
        size: file.size,
        bytes: file.bytes,
      );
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
