import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/approval_level/approval_level_bloc.dart';
import 'package:tazk_force/models/overtime_model.dart';
import 'package:tazk_force/services/approval_service.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_approval_level.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:provider/provider.dart';

class OvertimeDetailPage extends StatefulWidget {
  final OvertimeModel overtime;

  const OvertimeDetailPage({super.key, required this.overtime});

  @override
  State<OvertimeDetailPage> createState() => _OvertimeDetailPageState();
}

class _OvertimeDetailPageState extends State<OvertimeDetailPage> {
  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    // Helper function to format DateTime to string
    String formatDateTime(DateTime? date) {
      if (date == null) return '-';
      return DateFormat('dd MMM yyyy HH:mm').format(date);
    }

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  title: 'Status',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: widget.overtime.isApprove == 0
                      ? 'MENUNGGU'
                      : widget.overtime.isApprove == 1
                          ? 'DITERIMA'
                          : widget.overtime.isApprove == 2
                              ? 'DITOLAK'
                              : 'Unknown',
                  titleColor: widget.overtime.isApprove == 1
                      ? successTextStyle
                      : widget.overtime.isApprove == 2
                          ? dangerTextStyle
                          : warningTextStyle,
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
                  title: 'Tipe Lembur',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: widget.overtime.overtimeType == "Daily"
                      ? "Per Hari"
                      : widget.overtime.overtimeType == "Hourly"
                          ? "Per Jam"
                          : "-",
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
                  title: 'Waktu Mulai',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: DateFormat('HH.mm, dd MMM yyyy')
                      .format(widget.overtime.dateStart!),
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
                  title: 'Waktu Selesai',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: DateFormat('HH.mm, dd MMM yyyy')
                      .format(widget.overtime.dateEnd!),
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
                  title: 'Total Jam',
                  titleColor: secondaryTextStyle,
                ),
                CustomText(
                  title: '${widget.overtime.totalHour} Jam',
                  titleColor: blackTextStyle,
                ),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.30,
                  child: CustomText(
                    title: 'Keterangan',
                    titleColor: secondaryTextStyle,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.50,
                  child: Text(
                    widget.overtime.description!,
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: semibold,
                    ),
                    textAlign: TextAlign.end,
                    overflow:
                        TextOverflow.visible, // Memastikan teks tetap terlihat
                    softWrap: true,
                  ),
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
                        Icons.visibility, // Change to visibility icon
                        size: 20,
                        color: primaryColor,
                      ),
                      const SizedBox(width: 4),
                      // Button for viewing attachment
                      TextButton(
                        onPressed: () {
                          _viewAttachment(widget.overtime.attachment);
                        },
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                        ),
                        child: Text(
                          'Lihat',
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
            const Divider(),
            CustomText(title: 'Approval Status', titleColor: blackTextStyle),
            const SizedBox(height: 12),
            BlocProvider(
              create: (context) => ApprovalLevelBloc(ApprovalService())
                ..add(FetchApprovalLevel(
                    'overtimes', widget.overtime.idOvertime!)),
              child: BlocBuilder<ApprovalLevelBloc, ApprovalLevelState>(
                builder: (context, state) {
                  if (state is ApprovalLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ApprovalSuccess) {
                    return Column(
                      children: state.approvals.map((approvalLevel) {
                        return CardApprovalLevel(
                          fullname: approvalLevel.fullname!,
                          isApprove: approvalLevel.isApprove == "approve"
                              ? "Approve"
                              : "Pending",
                          isApproveOn: approvalLevel.isApproveOn != null
                              ? DateFormat('HH.mm, dd MMM yyyy')
                                  .format(approvalLevel.isApproveOn!)
                              : 'Tanggal belum disetujui',
                          isApproveNote: approvalLevel.isApproveNote ?? '-',
                          textColor: approvalLevel.isApprove == "approve"
                              ? successColor
                              : warningColor,
                        );
                      }).toList(),
                    );
                  } else if (state is ApprovalFailure) {
                    return Center(
                        child: Text(
                            "Gagal memuat data approval level: ${state.error}"));
                  }
                  return const SizedBox();
                },
              ),
            ),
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
              'Detail Lembur',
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

  void _viewAttachment(String? attachment) {
    if (attachment != null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(
                  baseUrlImage + widget.overtime.attachment!,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) {
                      return child; // Image has loaded, so display it
                    }
                    return const Center(
                      child:
                          CircularProgressIndicator(), // Display loading spinner
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print("Error loading image: $error");
                    return const Text('Gagal memuat gambar'); // Error fallback
                  },
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close the dialog
                  },
                  child: const Text('Tutup'),
                ),
              ],
            ),
          );
        },
      );
    } else {
      showCustomSnackbarDangerBottom(
          context, 'Tidak ada lampiran'); // No attachment text
    }
  }
}
