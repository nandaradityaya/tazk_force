import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardContact extends StatelessWidget {
  final String name;
  final String jabatan;
  final String phone;
  final String mail;
  final String avatar;

  const CardContact({
    super.key,
    required this.name,
    required this.jabatan,
    required this.phone,
    required this.mail,
    required this.avatar,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    // final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: (avatar.trim().isNotEmpty)
                            ? (avatar.startsWith('http')
                                ? NetworkImage(avatar)
                                : NetworkImage('$baseUrlImage$avatar'))
                            : const AssetImage('assets/avatar.png')
                                as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 150,
                        child: Text(
                          name,
                          style: blackTextStyle.copyWith(
                            fontSize: 16,
                            fontWeight: medium,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(
                        width: 150,
                        child: Text(
                          jabatan,
                          style: secondaryTextStyle.copyWith(
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Row(
                children: [
                  GestureDetector(
                    onTap: () async {
                      final url = Uri.parse('https://wa.me/$phone');
                      try {
                        final launched = await launchUrl(url,
                            mode: LaunchMode.externalApplication);
                        if (!launched) {
                          print('Gagal membuka WhatsApp');
                        }
                      } catch (e) {
                        print('Terjadi kesalahan saat membuka WhatsApp: $e');
                      }
                    },
                    child: SvgPicture.asset(
                      'assets/ic_whatsapp.svg',
                      width: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () async {
                      final url = Uri.parse('mailto:$mail');
                      try {
                        final launched = await launchUrl(url,
                            mode: LaunchMode.externalApplication);
                        if (!launched) {
                          print('Gagal membuka email');
                        }
                      } catch (e) {
                        print('Terjadi kesalahan saat membuka email: $e');
                      }
                    },
                    child: SvgPicture.asset(
                      'assets/ic_mail.svg',
                      width: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () async {
                      final url = Uri.parse('tel:$phone');
                      try {
                        final launched = await launchUrl(url,
                            mode: LaunchMode.externalApplication);
                        if (!launched) {
                          print('Gagal melakukan panggilan');
                        }
                      } catch (e) {
                        print('Terjadi kesalahan saat melakukan panggilan: $e');
                      }
                    },
                    child: SvgPicture.asset(
                      'assets/ic_phone.svg',
                      width: 22,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(
            color: secondaryColor,
            thickness: 0.5,
          ),
        ],
      ),
    );
  }
}
