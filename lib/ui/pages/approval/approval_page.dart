import 'package:flutter/material.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/approval/absence_detail_approval_page.dart';
import 'package:tazk_force/ui/pages/approval/leave_detail_approval_page.dart';
import 'package:tazk_force/ui/pages/approval/overtime_detail_approval_page.dart';
import 'package:tazk_force/ui/pages/approval/reimbursement_detail_approval_page.dart';
import 'package:tazk_force/ui/widgets/appbar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/approval/approval_bloc.dart';
import 'package:tazk_force/ui/widgets/card_approval_new.dart';

class ApprovalPage extends StatelessWidget {
  const ApprovalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(
        title: "Persetujuan",
        onPressed: () {
          Navigator.pushNamed(context, '/home');
        },
      ),
      body: Stack(
        children: [
          BlocProvider(
            create: (_) => ApprovalBloc()
              ..add(FetchApprovals()), // Fetch approvals when page is loaded
            child: BlocBuilder<ApprovalBloc, ApprovalState>(
              builder: (context, state) {
                if (state is ApprovalLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is ApprovalFailure) {
                  return Center(
                      child: Text('Failed to load approvals: ${state.error}'));
                } else if (state is ApprovalSuccess) {
                  // When the data is successfully loaded
                  final approvals = state.approvals
                    ..sort((a, b) {
                      // Handle null values by treating them as DateTime.min
                      final aDate =
                          a.createdOn ?? DateTime.fromMillisecondsSinceEpoch(0);
                      final bDate =
                          b.createdOn ?? DateTime.fromMillisecondsSinceEpoch(0);
                      return bDate
                          .compareTo(aDate); // Sort by dateStart descending
                    });

                  if (approvals.isEmpty) {
                    return Center(
                      child: Text(
                        "No Approval Data",
                        style: secondaryTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                      ),
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.all(defaultMargin),
                    children: approvals.map((approval) {
                      String moduleName;
                      if (approval.module == 'leaves') {
                        moduleName = 'Ijin/Cuti';
                      } else if (approval.module == 'overtimes') {
                        moduleName = 'Lembur';
                      } else if (approval.module == 'reimburses') {
                        moduleName = 'Reimburse';
                      } else if (approval.module == 'attendances') {
                        moduleName = 'Absen';
                      } else {
                        moduleName = approval.module ?? '';
                      }

                      return CardApprovalNew(
                        onTap: () {
                          // Arahkan berdasarkan module
                          if (approval.module == 'leaves') {
                            // Navigasi ke halaman LeaveDetailApprovalPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => LeaveDetailApprovalPage(
                                    idApproval: approval.idApproval!,
                                    approval: approval),
                              ),
                            );
                          } else if (approval.module == 'overtimes') {
                            // Navigasi ke halaman OvertimeDetailApprovalPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    OvertimeDetailApprovalPage(
                                        idApproval: approval.idApproval!,
                                        approval: approval),
                              ),
                            );
                          } else if (approval.module == 'reimburses') {
                            // Navigasi ke halaman ReimbursementDetailApprovalPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ReimbursementDetailApprovalPage(
                                        idApproval: approval.idApproval!,
                                        approval: approval),
                              ),
                            );
                          } else if (approval.module == 'attendances') {
                            // Navigasi ke halaman AbsenceDetailApprovalPage
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AbsenceDetailApprovalPage(
                                    idApproval: approval.idApproval!,
                                    approval: approval),
                              ),
                            );
                          }
                        },
                        module: moduleName,
                        fullname: approval.fullname ?? '',
                        date: approval.createdOn != null
                            ? DateFormat('dd MMM yyyy')
                                .format(approval.createdOn!)
                            : 'Unknown Date',
                      );
                    }).toList(),
                  );
                } else {
                  return const Center(child: Text('No approvals available.'));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
