import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_horizontal.dart';
import 'package:tazk_force/ui/widgets/coming_soon.dart';

class BusinessTripPage extends StatefulWidget {
  const BusinessTripPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BusinessTripPageState createState() => _BusinessTripPageState();
}

class _BusinessTripPageState extends State<BusinessTripPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
              'Business Trip',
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
      body: Stack(
        children: [
          const ComingSoon(),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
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
      // body: Stack(
      //   children: [
      //     Container(
      //       margin: const EdgeInsets.only(
      //         top: 40,
      //         left: 20,
      //         right: 20,
      //       ),
      //       child: Align(
      //         alignment: Alignment.topCenter,
      //         child: Column(
      //           children: [
      //             // Custom Tab Bar
      //             Container(
      //               margin: const EdgeInsets.only(bottom: 20.0),
      //               child: Row(
      //                 mainAxisAlignment: MainAxisAlignment.spaceAround,
      //                 children: [
      //                   _buildTabButton('Upcoming ', 0),
      //                   _buildTabButton('History', 1),
      //                 ],
      //               ),
      //             ),
      //             Expanded(
      //               child: TabBarView(
      //                 controller: _tabController,
      //                 children: [
      //                   _buildSubmission(),
      //                   _buildHistoryOvertime(),
      //                 ],
      //               ),
      //             ),
      //           ],
      //         ),
      //       ),
      //     ),
      //     Align(
      //       alignment: Alignment.bottomCenter,
      //       child: Container(
      //         width: double.infinity,
      //         margin: const EdgeInsets.only(bottom: 20),
      //         padding: const EdgeInsets.symmetric(horizontal: 20.0),
      //         child: CustomFilledButton(
      //           title: 'Apply for Business Trip',
      //           color: primaryColor,
      //           onPressed: () {
      //             Navigator.pushNamed(context, '/apply-business-trip');
      //           },
      //         ),
      //       ),
      //     ),
      //   ],
      // ),
    );
  }

  Widget _buildTabButton(String title, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _tabController.index = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13.0),
        width: 165,
        decoration: BoxDecoration(
            color: _tabController.index == index ? lightPrimary : null,
            borderRadius: BorderRadius.circular(100.0),
            border: Border.all(
                color: _tabController.index == index
                    ? lightPrimary
                    : secondaryColor)),
        child: Center(
          child: Text(
            title,
            style: GoogleFonts.manrope(
              color:
                  _tabController.index == index ? primaryColor : secondaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubmission() {
    return ListView(
      children: [
        CardHorizontal(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail');
          },
          title: 'Business Trip',
          date: '9 Sep 2024 - 11 Sep 2024',
          subTitle: "Samarinda",
          backgroundBadge: lightWarning,
          textBadge: 'Pending',
          colorTextBadge: warningTextStyle,
        ),
        Container(
          height: 55,
        )
      ],
    );
  }

  Widget _buildHistoryOvertime() {
    return ListView(
      children: [
        CardHorizontal(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail');
          },
          title: 'Business Trip',
          date: '15 Aug 2024 - 16 Aug 2024',
          subTitle: "Manado",
          backgroundBadge: lightSuccess,
          textBadge: 'Approved',
          colorTextBadge: successTextStyle,
        ),
        CardHorizontal(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail');
          },
          title: 'Business Trip',
          date: '11 Jul 2024 - 12 Jul 2024',
          subTitle: "Kupang",
          backgroundBadge: lightDanger,
          textBadge: 'Rejected',
          colorTextBadge: dangerTextStyle,
        ),
        CardHorizontal(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail');
          },
          title: 'Business Trip',
          date: '11 Jul 2024 - 12 Jul 2024',
          subTitle: "Banjarmasin",
          backgroundBadge: lightSuccess,
          textBadge: 'Approved',
          colorTextBadge: successTextStyle,
        ),
        CardHorizontal(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail');
          },
          title: 'Business Trip',
          date: '11 Jul 2024 - 12 Jul 2024',
          subTitle: "Malang",
          backgroundBadge: lightSuccess,
          textBadge: 'Approved',
          colorTextBadge: successTextStyle,
        ),
        Container(
          height: 55,
        )
      ],
    );
  }
}
