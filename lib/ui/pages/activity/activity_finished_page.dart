import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/task_model.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class ActivityFinishedPage extends StatefulWidget {
  const ActivityFinishedPage({super.key});

  @override
  State<ActivityFinishedPage> createState() => _ActivityFinishedPageState();
}

class _ActivityFinishedPageState extends State<ActivityFinishedPage> {
  late TaskModel task;
  PlatformFile? selectedFile;
  final TextEditingController notesController = TextEditingController();
  final TextEditingController statusController =
      TextEditingController(text: 'Open');

  bool isLoading = false;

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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.30,
                        child: CustomText(
                          title: 'Status',
                          titleColor: secondaryTextStyle,
                        ),
                      ),
                      CustomText(
                        title: task.status,
                        titleColor: successTextStyle,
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
                  const SizedBox(height: 20),
                  Container(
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
                          child: Image.network(
                            baseUrlImage + task.evidence!,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child; // Image has loaded, so display it
                              }
                              return const Center(
                                child:
                                    CircularProgressIndicator(), // Display loading spinner
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              print("Error loading image: $error");
                              return const Text(
                                  'Gagal memuat gambar'); // Error fallback
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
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
          title: 'Kembali',
          color: secondaryColor,
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
    );
  }
}
