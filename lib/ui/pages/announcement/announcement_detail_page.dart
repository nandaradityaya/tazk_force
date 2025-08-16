import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/announcement_model.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider/path_provider.dart';

class AnnouncementDetailPage extends StatefulWidget {
  final AnnouncementModel announcement;

  const AnnouncementDetailPage({super.key, required this.announcement});

  @override
  State<AnnouncementDetailPage> createState() => _AnnouncementDetailPageState();
}

class _AnnouncementDetailPageState extends State<AnnouncementDetailPage> {
  String _formatDate(DateTime? date) {
    if (date == null) return "Unknown Date";
    return DateFormat("dd MMM yyyy").format(date);
  }

  void _downloadAttachment(String url, BuildContext context) async {
    try {
      Dio dio = Dio();
      // Get the path for the Downloads directory
      Directory? downloadDir;

      if (Platform.isAndroid) {
        downloadDir = Directory('/storage/emulated/0/Download');
      } else if (Platform.isIOS) {
        // For iOS, you can store in app-specific directories
        final dir = await getApplicationDocumentsDirectory();
        downloadDir = Directory(dir.path);
      }

      // Ensure directory exists
      if (!await downloadDir!.exists()) {
        await downloadDir.create(recursive: true);
      }

      // Get the file name from the URL
      final fileName = url.split('/').last;
      final filePath = "${downloadDir.path}/$fileName";

      // Start downloading
      await dio.download(url, filePath);
      showCustomSnackbarSuccess(
          // ignore: use_build_context_synchronously
          context,
          'File berhasil diunduh. Silakan buka file manager');
    } catch (e) {
      // ignore: use_build_context_synchronously
      showCustomSnackbarDanger(context, 'Gagal mengunduh');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    Widget body() {
      return Container(
        margin: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 30,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.announcement.title ?? 'N/A',
              style: blackTextStyle.copyWith(
                fontSize: 20,
                fontWeight: bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                CustomText(
                  title: widget.announcement.sender ??
                      'N/A', // Use announcement type
                  titleColor: secondaryTextStyle,
                ),
                const SizedBox(
                  width: 4,
                ),
                CustomText(
                  title: '•', // Use announcement type
                  titleColor: secondaryTextStyle,
                ),
                const SizedBox(
                  width: 4,
                ),
                CustomText(
                  title: _formatDate(widget.announcement.tanggal),
                  titleColor: secondaryTextStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Text(
              widget.announcement.description ?? 'N/A',
              style: blackTextStyle.copyWith(
                fontSize: 14,
                fontWeight: bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 24,
              child: Row(
                children: [
                  Icon(
                    Icons.download, // Change to visibility icon
                    size: 20,
                    color: primaryColor,
                  ),
                  const SizedBox(width: 4),
                  // Button for viewing attachment
                  TextButton(
                    onPressed: () {
                      _downloadAttachment(
                          widget.announcement.attachment!, context);
                    },
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(
                      'Unduh Lampiran',
                      style: primaryTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: semibold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Spacer(),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20),
                child: CustomFilledButton(
                  title: 'Kembali',
                  color: secondaryColor,
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ),
          ],
        ),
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
              'Pengumuman',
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
    );
  }
}
