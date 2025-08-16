import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/approval_detail/approval_detail_bloc.dart';
import 'package:tazk_force/blocs/approval_level/approval_level_bloc.dart';
import 'package:tazk_force/models/approval_model.dart';
import 'package:tazk_force/services/approval_detail_service.dart';
import 'package:tazk_force/services/approval_service.dart';
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/appbar.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_approval_level.dart';
import 'package:tazk_force/ui/widgets/custom_text.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';
import 'package:path_provider/path_provider.dart';

class LeaveDetailApprovalPage extends StatefulWidget {
  final int idApproval;
  final ApprovalModel approval;

  const LeaveDetailApprovalPage(
      {super.key, required this.idApproval, required this.approval});

  @override
  State<LeaveDetailApprovalPage> createState() =>
      _LeaveDetailApprovalPageState();
}

class _LeaveDetailApprovalPageState extends State<LeaveDetailApprovalPage> {
  void _downloadAttachment(String url, BuildContext context) async {
    try {
      Dio dio = Dio();
      // Dapatkan path direktori Downloads
      Directory? downloadDir;

      if (Platform.isAndroid) {
        downloadDir = Directory('/storage/emulated/0/Download');
      } else if (Platform.isIOS) {
        // Untuk iOS, simpan di direktori aplikasi
        final dir = await getApplicationDocumentsDirectory();
        downloadDir = Directory(dir.path);
      }

      // Pastikan direktori ada
      if (!await downloadDir!.exists()) {
        await downloadDir.create(recursive: true);
      }

      // Ambil nama file dari URL
      final fileName = url.split('/').last;
      final filePath = "${downloadDir.path}/$fileName";

      // Mulai mendownload
      await dio.download(url, filePath);
      showCustomSnackbarSuccess(
        context,
        'File berhasil diunduh. Silakan buka file manager',
      );
    } catch (e) {
      showCustomSnackbarDanger(context, 'Gagal mengunduh');
    }
  }

  @override
  Widget build(BuildContext context) {
    final noteController = TextEditingController();
    bool isLoading = false;

    return Scaffold(
      appBar: CustomAppBar(
        title: "Persetujuan Ijin/Cuti",
        onPressed: () {
          Navigator.pushNamed(context, '/approval');
        },
      ),
      body: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => ApprovalDetailBloc(ApprovalDetailService())
              ..add(FetchApprovalDetail(widget.idApproval)),
          ),
          BlocProvider(
            create: (context) => ApprovalLevelBloc(ApprovalService()),
          ),
        ],
        child: BlocListener<ApprovalDetailBloc, ApprovalDetailState>(
          listener: (context, state) {
            if (state is ApprovalDetailSuccess) {
              final approval = state.approvalDetail;

              // Pastikan approvalDetail tidak null sebelum mengirim event
              if (approval.approvalDetail != null) {
                context.read<ApprovalLevelBloc>().add(
                      FetchApprovalLevel(widget.approval.module!,
                          approval.approvalDetail!.idLeave!),
                    );
              }
            }

            if (state is ApprovalDetailApproved) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/approval', (route) => false);
              showCustomSnackbarSuccess(context, 'Berhasil diterima!');
            }

            if (state is ApprovalDetailRejected) {
              Navigator.pushNamedAndRemoveUntil(
                  context, '/approval', (route) => false);
              showCustomSnackbarDanger(context, 'Berhasil ditolak!');
            }
          },
          child: BlocBuilder<ApprovalDetailBloc, ApprovalDetailState>(
            builder: (context, state) {
              if (state is ApprovalDetailLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is ApprovalDetailSuccess) {
                final approval = state.approvalDetail;
                final attachment = approval.approvalDetail!.attachment;
                return ListView(
                  children: [
                    Container(
                      margin:
                          const EdgeInsets.only(left: 20, right: 20, top: 30),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const TitleMenu(title: "Detail"),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                title: 'Nama',
                                titleColor: secondaryTextStyle,
                              ),
                              CustomText(
                                title: '${approval.approvalDetail!.fullname}',
                                titleColor: blackTextStyle,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                title: 'Tipe',
                                titleColor: secondaryTextStyle,
                              ),
                              CustomText(
                                title: '${approval.approvalDetail!.leaveType}',
                                titleColor: blackTextStyle,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              CustomText(
                                title: 'Tanggal',
                                titleColor: secondaryTextStyle,
                              ),
                              CustomText(
                                title:
                                    '${DateFormat('dd MMM yyyy').format(approval.approvalDetail!.dateStart!)} - ${DateFormat('dd MMM yyyy').format(approval.approvalDetail!.dateEnd!)}',
                                titleColor: blackTextStyle,
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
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
                                  approval.approvalDetail!.reason ?? 'N/A',
                                  style: blackTextStyle.copyWith(
                                    fontSize: 14,
                                    fontWeight: semibold,
                                  ),
                                  textAlign: TextAlign.end,
                                  overflow: TextOverflow.visible,
                                  softWrap: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          approval.approvalDetail?.attachment != null
                              ? Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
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
                                            Icons.visibility,
                                            size: 20,
                                            color: primaryColor,
                                          ),
                                          const SizedBox(width: 4),
                                          TextButton(
                                            onPressed: () {
                                              showDialog(
                                                context: context,
                                                builder:
                                                    (BuildContext context) {
                                                  return AlertDialog(
                                                    contentPadding:
                                                        const EdgeInsets.all(
                                                            0), // supaya X rapih di pojok
                                                    content: Stack(
                                                      children: [
                                                        Padding(
                                                          padding: const EdgeInsets
                                                              .all(
                                                              16.0), // jarak isi dialog
                                                          child: Column(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Image.network(
                                                                baseUrlImage +
                                                                    approval
                                                                        .approvalDetail!
                                                                        .attachment!,
                                                                fit: BoxFit
                                                                    .cover,
                                                                loadingBuilder:
                                                                    (context,
                                                                        child,
                                                                        loadingProgress) {
                                                                  if (loadingProgress ==
                                                                      null) {
                                                                    return child;
                                                                  }
                                                                  return const Center(
                                                                    child:
                                                                        CircularProgressIndicator(),
                                                                  );
                                                                },
                                                                errorBuilder:
                                                                    (context,
                                                                        error,
                                                                        stackTrace) {
                                                                  print(
                                                                      "Error loading image: $error");
                                                                  return const Text(
                                                                      'Gagal memuat gambar');
                                                                },
                                                              ),
                                                              const SizedBox(
                                                                  height: 10),
                                                              CustomFilledButton(
                                                                title:
                                                                    'Download',
                                                                color:
                                                                    primaryColor,
                                                                onPressed: () {
                                                                  _downloadAttachment(
                                                                    baseUrlImage +
                                                                        approval
                                                                            .approvalDetail!
                                                                            .attachment!,
                                                                    context,
                                                                  );
                                                                },
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                        // Tombol X merah di pojok kanan atas
                                                        Positioned(
                                                          right: 8,
                                                          top: 8,
                                                          child: IconButton(
                                                            icon: const Icon(
                                                              Icons.close,
                                                              color: Colors
                                                                  .red, // merah
                                                              size:
                                                                  32, // ukuran besar
                                                            ),
                                                            onPressed: () {
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                            },
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              );
                                            },
                                            style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero),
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
                                )
                              : const SizedBox.shrink(),

                          const Divider(),
                          const SizedBox(height: 6),
                          CustomText(
                              title: 'Approval Status',
                              titleColor: blackTextStyle),
                          const SizedBox(height: 12),

                          // BlocBuilder untuk Approval Level
                          BlocBuilder<ApprovalLevelBloc, ApprovalLevelState>(
                            builder: (context, state) {
                              if (state is ApprovalLoading) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              } else if (state is ApprovalSuccess) {
                                return Column(
                                  children:
                                      state.approvals.map((approvalLevel) {
                                    return CardApprovalLevel(
                                      fullname: approvalLevel.fullname!,
                                      isApprove:
                                          approvalLevel.isApprove == "approve"
                                              ? "Approve"
                                              : "Pending",
                                      isApproveOn: approvalLevel.isApproveOn !=
                                              null
                                          ? DateFormat('HH.mm, dd MMM yyyy')
                                              .format(
                                                  approvalLevel.isApproveOn!)
                                          : 'Tanggal belum disetujui',
                                      isApproveNote:
                                          approvalLevel.isApproveNote ?? '-',
                                      textColor:
                                          approvalLevel.isApprove == "approve"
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

                          // const Spacer(),
                          TextAreaField(
                              controller: noteController,
                              label: 'Catatan',
                              hintText: 'Catatan...'),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Expanded(
                                    child: CustomFilledButton(
                                      title: 'Terima',
                                      color: successColor,
                                      isLoading: isLoading,
                                      onPressed: isLoading
                                          ? null
                                          : () {
                                              if (isLoading) return;

                                              if (noteController.text.isEmpty) {
                                                showCustomSnackbarDanger(
                                                    context,
                                                    'Mohon lengkapi catatan');
                                                return;
                                              }

                                              setState(() {
                                                isLoading =
                                                    true; // Start loading
                                              });

                                              if (noteController
                                                  .text.isNotEmpty) {
                                                context
                                                    .read<ApprovalDetailBloc>()
                                                    .add(ApproveApproval(
                                                        widget.idApproval,
                                                        noteController.text));
                                              }
                                            },
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CustomFilledButton(
                                      title: 'Tolak',
                                      color: dangerColor,
                                      isLoading: isLoading,
                                      onPressed: isLoading
                                          ? null
                                          : () {
                                              if (isLoading) return;

                                              if (noteController.text.isEmpty) {
                                                showCustomSnackbarDanger(
                                                    context,
                                                    'Mohon lengkapi catatan');
                                                return;
                                              }

                                              setState(() {
                                                isLoading =
                                                    true; // Start loading
                                              });

                                              if (noteController
                                                  .text.isNotEmpty) {
                                                context
                                                    .read<ApprovalDetailBloc>()
                                                    .add(RejectApproval(
                                                        widget.idApproval,
                                                        noteController.text));
                                              }
                                            },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              } else if (state is ApprovalDetailFailure) {
                return Center(child: Text('Error: ${state.error}'));
              } else {
                return Center(child: Text('Unknown state'));
              }
            },
          ),
        ),
      ),
    );
  }
}
