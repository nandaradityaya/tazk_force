import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';
import 'package:open_file/open_file.dart';

class ApplyBusinessTrip extends StatefulWidget {
  const ApplyBusinessTrip({super.key});

  @override
  State<ApplyBusinessTrip> createState() => _ApplyBusinessTripState();
}

class _ApplyBusinessTripState extends State<ApplyBusinessTrip> {
  DateTimeRange dateRange = DateTimeRange(
    start: DateTime.now(),
    end: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final start = dateRange.start;
    final end = dateRange.end;
    final difference = dateRange.duration;
    final totalDays = difference.inDays + 1;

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
                  Text(
                    "Date",
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: medium,
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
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
                              borderRadius:
                                  BorderRadius.circular(12), // Border radius 12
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
                              borderRadius:
                                  BorderRadius.circular(12), // Border radius 12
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
                  const SizedBox(
                    height: 8,
                  ),
                  Text(
                    "Total: $totalDays days",
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: medium,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 18,
              ),
              const CustomTextFormField(
                label: 'Destination',
                hintText: 'Destination...',
              ),
              const SizedBox(
                height: 18,
              ),
              const CustomTextFormField(
                label: 'Transportation',
                hintText: 'Transportation...',
              ),
              const SizedBox(
                height: 18,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "File Attachment",
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: medium,
                    ),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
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
                          borderRadius:
                              BorderRadius.circular(12), // Border radius 12
                        ),
                      ),
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles();
                        if (result == null) return;
                        final file = result.files.first;
                        openFile(file);
                      },
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween, // Atur posisi
                        children: [
                          Text(
                            "Upload File",
                            style: secondaryTextStyle.copyWith(
                                fontSize: 14, fontWeight: regular),
                          ),
                          Icon(
                            Icons.insert_drive_file_outlined,
                            color: secondaryColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 18,
              ),
              const TextAreaField(
                label: 'Reason',
                hintText: 'Reason...',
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
              'Apply For Business Trip',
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
          backgroundColor: primaryColor,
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
          title: 'Apply',
          color: primaryColor,
          onPressed: () {
            Navigator.pushNamed(context, '/apply-business-trip-success');
          },
        ),
      ),
    );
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

  void openFile(PlatformFile file) {
    OpenFile.open(file.path!);
  }
}
