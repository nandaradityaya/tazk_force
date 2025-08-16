import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/shared/shared_method.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
// ignore: depend_on_referenced_packages
import 'package:path_provider/path_provider.dart';

class CardAnnouncement extends StatelessWidget {
  final String title;
  final String date;
  final String sender;
  final String description;
  final String? attachment;
  final VoidCallback? onTap;

  const CardAnnouncement({
    super.key,
    required this.title,
    required this.date,
    required this.sender,
    required this.description,
    this.attachment,
    this.onTap,
  });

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
    final whiteColor = getWhiteColor(isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 7,
              offset: const Offset(3, 3),
            ),
          ],
        ),
        width: 330,
        height: 118,
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: blackTextStyle.copyWith(
                      fontSize: 18,
                      fontWeight: semibold,
                    ),
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Text(
                    description,
                    style: blackTextStyle.copyWith(
                      fontSize: 12,
                      fontWeight: medium,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/ic_calendar_secondary.svg',
                            height: 12,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            date,
                            style: secondaryTextStyle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/ic_user.svg',
                            height: 12,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            sender,
                            style: secondaryTextStyle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Menambahkan ikon download jika ada lampiran
            if (attachment != null && attachment!.isNotEmpty)
              IconButton(
                icon: Icon(
                  Icons.download,
                  size: 20,
                  color: primaryColor,
                ),
                onPressed: () => _downloadAttachment(attachment!, context),
              ),
          ],
        ),
      ),
    );
  }
}

class CardAnnouncementHistory extends StatelessWidget {
  final String title;
  final String date;
  final String sender;
  final String description;
  final String? attachment;
  final VoidCallback? onTap;

  const CardAnnouncementHistory({
    super.key,
    required this.title,
    required this.date,
    required this.sender,
    required this.description,
    this.attachment,
    this.onTap,
  });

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
    final whiteColor = getWhiteColor(isDarkMode);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 7,
                offset: const Offset(3, 3),
              ),
            ]),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: blackTextStyle.copyWith(
                      fontSize: 18,
                      fontWeight: semibold,
                    ),
                  ),
                  const SizedBox(
                    height: 2,
                  ),
                  Text(
                    description,
                    style: blackTextStyle.copyWith(
                      fontSize: 12,
                      fontWeight: medium,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/ic_calendar_secondary.svg',
                            height: 12,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            date,
                            style: secondaryTextStyle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/ic_user.svg',
                            height: 12,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            sender,
                            style: secondaryTextStyle.copyWith(
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (attachment != null && attachment!.isNotEmpty)
              IconButton(
                icon: Icon(
                  Icons.download,
                  size: 20,
                  color: primaryColor,
                ),
                onPressed: () => _downloadAttachment(attachment!, context),
              ),
          ],
        ),
      ),
    );
  }
}
