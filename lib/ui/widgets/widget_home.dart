import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/card_monthly_activity.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';

class NoApprovalData extends StatelessWidget {
  const NoApprovalData({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TitleMenu(
            title: "Approval",
          ),
          const SizedBox(
            height: 16,
          ),
          CardMonthlyActivity(
            title: "Approval",
            imageUrl: 'assets/ic_approval.svg',
            total: '0',
            onTap: () {
              Navigator.pushNamed(context, '/approval');
            },
          ),
        ],
      ),
    );
  }
}

class ApprovalLoading extends StatelessWidget {
  const ApprovalLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleMenu(
            title: "Approval",
          ),
          SizedBox(
            height: 16,
          ),
          CardLoadingMonthlyActivity(imageUrl: 'assets/ic_approval.svg'),
        ],
      ),
    );
  }
}

class NoHistoryData extends StatelessWidget {
  const NoHistoryData({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TitleMenu(
            title: "History",
          ),
          const SizedBox(
            height: 16,
          ),
          CardMonthlyActivity(
            title: "Leave",
            imageUrl: 'assets/ic_calendar.svg',
            total: '0',
            onTap: () {
              Navigator.pushNamed(context, '/approval');
            },
          ),
        ],
      ),
    );
  }
}

class HistoryLoading extends StatelessWidget {
  const HistoryLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: defaultMargin),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleMenu(
            title: "History",
          ),
          SizedBox(
            height: 16,
          ),
          CardLoadingMonthlyActivity(imageUrl: 'assets/ic_calendar.svg'),
        ],
      ),
    );
  }
}
