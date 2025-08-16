import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/announcement/announcement_bloc.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/announcement/announcement_detail_page.dart';
import 'package:tazk_force/ui/widgets/card_announcement.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AnnouncementPage extends StatelessWidget {
  const AnnouncementPage({super.key});
  String _formatDate(DateTime? date) {
    if (date == null) return "Unknown Date";
    return DateFormat("dd MMM yyyy").format(date);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);
    final primaryColor = getPrimaryColor(isDarkMode);
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    Widget body() {
      return Stack(
        children: [
          const SizedBox(
            height: 30,
          ),
          BlocProvider(
            create: (context) => AnnouncementBloc()..add(AnnouncementGet()),
            child: BlocBuilder<AnnouncementBloc, AnnouncementState>(
              builder: (context, state) {
                if (state is AnnouncementLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is AnnouncementFailed) {
                  return Center(child: Text("Error: ${state.e}"));
                } else if (state is AnnouncementSuccess) {
                  if (state.announcements.isEmpty) {
                    return const SizedBox();
                  }

                  return ListView(
                    padding:
                        const EdgeInsets.symmetric(horizontal: defaultMargin),
                    children: [
                      const SizedBox(
                          height: 20), // Menambahkan SizedBox di atas ListView
                      ...state.announcements.map((announcement) {
                        return Column(
                          children: [
                            CardAnnouncementHistory(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AnnouncementDetailPage(
                                            announcement: announcement),
                                  ),
                                );
                              },
                              title: announcement.title ?? "No Title",
                              date: _formatDate(announcement.tanggal),
                              sender: announcement.sender ?? "Unknown Sender",
                              description:
                                  announcement.description ?? "No Description",
                              attachment: announcement.attachment,
                            ),
                            const SizedBox(height: 12),
                          ],
                        );
                      }).toList(),
                    ],
                  );
                }
                return const Center(child: Text("Tidak ada pengumuman"));
              },
            ),
          ),
          // buildResults(context),
        ],
      );
    }

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Pengumuman',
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
      body: body(),
    );
  }
}
