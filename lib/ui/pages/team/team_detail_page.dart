import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/badge.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';

class TeamDetailPage extends StatelessWidget {
  const TeamDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Team',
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
      body:
          // onWork(context),
          onLeave(context),
      // onLeave(context)
    );
  }
}

Widget onWork(BuildContext context) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.only(
        left: 20,
        right: 20,
        top: 40,
      ),
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle, // Mengubah bentuk container menjadi bulat
              image: DecorationImage(
                image: AssetImage('assets/avatar.png'),
                fit: BoxFit
                    .cover, // Memastikan gambar memenuhi seluruh container tanpa terdistorsi
              ),
            ),
          ),
          const SizedBox(
            height: 25,
          ),
          Text(
            'Annisa',
            style: blackTextStyle.copyWith(
              fontSize: 18,
              fontWeight: semibold,
            ),
          ),
          const SizedBox(
            height: 7,
          ),
          CustomBadge(
            title: 'On Work',
            backgroundColor: lightSuccess,
            titleColor: successTextStyle,
          ),
          const SizedBox(
            height: 40,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                title: 'Company',
                titleColor: secondaryTextStyle,
              ),
              CustomText(
                title: 'COMPANY',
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
                title: 'Location of Attendance',
                titleColor: secondaryTextStyle,
              ),
              CustomText(
                title: 'Office',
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
                title: 'Check In Time',
                titleColor: secondaryTextStyle,
              ),
              CustomText(
                title: '07.53',
                titleColor: successTextStyle,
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
                title: 'Check Out Time',
                titleColor: secondaryTextStyle,
              ),
              CustomText(
                title: '17.14',
                titleColor: successTextStyle,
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
                title: 'Back',
                color: secondaryColor,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget onLeave(BuildContext context) {
  return Center(
    child: Padding(
      padding: const EdgeInsets.only(
        left: 20,
        right: 20,
        top: 40,
      ),
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: const BoxDecoration(
              shape: BoxShape.circle, // Mengubah bentuk container menjadi bulat
              image: DecorationImage(
                image: AssetImage('assets/avatar.png'),
                fit: BoxFit
                    .cover, // Memastikan gambar memenuhi seluruh container tanpa terdistorsi
              ),
            ),
          ),
          const SizedBox(
            height: 25,
          ),
          Text(
            'Annisa',
            style: blackTextStyle.copyWith(
              fontSize: 18,
              fontWeight: semibold,
            ),
          ),
          const SizedBox(
            height: 7,
          ),
          CustomBadge(
            title: 'On Work',
            backgroundColor: lightSuccess,
            titleColor: successTextStyle,
          ),
          const SizedBox(
            height: 40,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CustomText(
                title: 'Company',
                titleColor: secondaryTextStyle,
              ),
              CustomText(
                title: 'COMPANY',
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
                title: 'Leave Type',
                titleColor: secondaryTextStyle,
              ),
              CustomText(
                title: 'Cuti Tahunan',
                titleColor: blackTextStyle,
              ),
            ],
          ),
          const SizedBox(
            height: 28,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    title: 'Reason',
                    titleColor: secondaryTextStyle,
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  CustomText(
                    title: 'Liburan Bersama Keluarga',
                    titleColor: blackTextStyle,
                  ),
                ],
              ),
              Container()
            ],
          ),
          const Spacer(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              child: CustomFilledButton(
                title: 'Back',
                color: secondaryColor,
                onPressed: () {
                  Navigator.pop(context);
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
