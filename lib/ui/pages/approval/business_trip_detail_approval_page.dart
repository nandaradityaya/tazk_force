import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/appbar.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';

class BusinessTripDetailApprovalPage extends StatelessWidget {
  const BusinessTripDetailApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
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
            const TitleMenu(
              title: "Detail",
            ),
            const SizedBox(
              height: 20,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Status',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: 'PENDING',
                  titleColor: warningTextStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Tanggal',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: '9 Sep 2024 - 11 Sep 2024',
                  titleColor: blackTextStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Tujuan',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: 'Manado',
                  titleColor: blackTextStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Transportasi',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: 'Pesawat',
                  titleColor: blackTextStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Lampiran',
                  titleColor: secondaryTextStyle,
                ),
                SizedBox(
                  height: 24,
                  child: Row(
                    children: [
                      Icon(
                        Icons.download_rounded,
                        size: 20,
                        color: primaryColor,
                      ),
                      const SizedBox(
                        width: 4,
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'Download',
                          style: primaryTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: semibold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 28,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  title: 'Keterangan',
                  titleColor: blackTextStyle,
                ),
                const SizedBox(
                  height: 8,
                ),
                CustomText(
                  title: 'Audit Cabang Manado',
                  titleColor: blackTextStyle,
                ),
              ],
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 20),
                child: CustomFilledButton(
                  title: 'Terima',
                  color: primaryColor,
                  onPressed: () {
                    Navigator.pushNamed(context, '/approval-success');
                  },
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(
        title: "Business Trip Detail's",
        onPressed: () {
          Navigator.pushNamed(context, '/business-trip-approval');
        },
      ),
      body: body(),
    );
  }
}
