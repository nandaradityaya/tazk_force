import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/appbar.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_approval.dart';
import 'package:tazk_force/ui/widgets/coming_soon.dart';

class BusinessTripApprovalPage extends StatefulWidget {
  const BusinessTripApprovalPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _BusinessTripApprovalPageState createState() =>
      _BusinessTripApprovalPageState();
}

class _BusinessTripApprovalPageState extends State<BusinessTripApprovalPage>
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
      appBar: CustomAppBar(
        title: "Persetujuan Perjalanan Bisnis",
        onPressed: () {
          Navigator.pushNamed(context, '/approval');
        },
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
      //                   _buildTabButton('Pending ', 0),
      //                   _buildTabButton('Approved', 1),
      //                 ],
      //               ),
      //             ),
      //             Expanded(
      //               child: TabBarView(
      //                 controller: _tabController,
      //                 children: [
      //                   _buildPending(),
      //                   _buildApproved(),
      //                 ],
      //               ),
      //             ),
      //           ],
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

  Widget _buildPending() {
    return ListView(
      children: [
        CardBusinessTripApproval(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail-approval');
          },
          date: '7 Oct 2024 - 17 Oct 2024',
          name: 'Annisa Az-zahra',
          location: "Manado",
          backgroundBadge: lightWarning,
          textBadge: 'Pending',
          colorTextBadge: warningTextStyle,
        ),
        CardBusinessTripApproval(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail-approval');
          },
          date: '3 Oct 2024 - 10 Oct 2024',
          name: 'Hari Riyaldi',
          location: "Belitung",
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

  Widget _buildApproved() {
    return ListView(
      children: [
        CardBusinessTripApproval(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail-approval');
          },
          date: '3 Oct 2024 - 10 Oct 2024',
          name: 'Hari Riyaldi',
          location: "Belitung",
          backgroundBadge: lightSuccess,
          textBadge: 'Approved',
          colorTextBadge: successTextStyle,
        ),
        CardBusinessTripApproval(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail-approval');
          },
          date: '3 Oct 2024 - 10 Oct 2024',
          name: 'Hari Riyaldi',
          location: "Belitung",
          backgroundBadge: lightSuccess,
          textBadge: 'Approved',
          colorTextBadge: successTextStyle,
        ),
        CardBusinessTripApproval(
          onTap: () {
            Navigator.pushNamed(context, '/business-trip-detail-approval');
          },
          date: '3 Oct 2024 - 10 Oct 2024',
          name: 'Hari Riyaldi',
          location: "Belitung",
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
