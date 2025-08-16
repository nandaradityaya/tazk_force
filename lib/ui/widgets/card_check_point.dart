import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/shared/shared_values.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';

Future<void> requestLocationPermission() async {
  PermissionStatus status = await Permission.location.request();
  if (status.isGranted) {
    // Izin diberikan, peta dapat ditampilkan
  } else {
    // Izin ditolak, tampilkan pesan atau nonaktifkan fitur lokasi
  }
}

class CardCheckPoint extends StatelessWidget {
  final String date;
  final String description;
  final String avatar;
  final String? latitude;
  final String? longitude;

  const CardCheckPoint({
    super.key,
    required this.date,
    required this.description,
    required this.avatar,
    this.latitude,
    this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    // Fungsi untuk memformat tanggal
    String formatDate(String isoDate) {
      final DateTime dateTime =
          DateTime.parse(isoDate); // Mengubah string ISO ke DateTime
      final DateFormat timeFormat =
          DateFormat('HH.mm'); // Format untuk waktu (12.51)
      final DateFormat dateFormat =
          DateFormat('dd MMM yyyy'); // Format untuk tanggal (14 Feb 2025)

      final String time =
          timeFormat.format(dateTime); // Mengambil waktu dalam format 12.51
      final String date = dateFormat
          .format(dateTime); // Mengambil tanggal dalam format 14 Feb 2025

      return '$date • $time'; // Gabungkan waktu dan tanggal
    }

    return GestureDetector(
      onTap: () async {
        // Meminta izin lokasi sebelum menampilkan peta
        await requestLocationPermission();

        // Jika izin diberikan, buka dialog dengan peta
        showDialog<void>(
          context: context,
          barrierDismissible: true, // Klik di luar dialog untuk menutup
          builder: (BuildContext context) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(defaultMargin),
                decoration: BoxDecoration(
                  color: lightBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                width: double.infinity,
                height: 400, // Atur tinggi dialog agar peta dapat terlihat
                child: Column(
                  children: <Widget>[
                    // Text(
                    //   latitude ?? '',
                    //   style: blackTextStyle.copyWith(
                    //     fontSize: 14,
                    //     fontWeight: semibold,
                    //   ),
                    // ),
                    // Text(
                    //   longitude ?? '',
                    //   style: blackTextStyle.copyWith(
                    //     fontSize: 14,
                    //     fontWeight: semibold,
                    //   ),
                    // ),
                    Expanded(
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            double.parse(latitude ?? '0.0'),
                            double.parse(longitude ?? '0.0'),
                          ),
                          zoom: 15.0, // Zoom level, atur sesuai kebutuhan
                        ),
                        markers: {
                          Marker(
                            markerId: MarkerId('marker_1'),
                            position: LatLng(
                              double.parse(latitude ?? '0.0'),
                              double.parse(longitude ?? '0.0'),
                            ),
                            infoWindow: InfoWindow(
                              title: 'Lokasi Anda',
                            ),
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: whiteColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 7,
              offset: const Offset(3, 3),
            ),
          ],
        ),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvgPicture.asset(
                        'assets/ic_calendar_secondary.svg',
                        height: 12,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        formatDate(date),
                        style: blackTextStyle.copyWith(
                          fontSize: 14,
                          fontWeight: semibold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 4,
                  ),
                  Text(
                    description,
                    style: blackTextStyle.copyWith(
                      fontSize: 12,
                      fontWeight: medium,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            // Untuk menampilkan gambar
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: avatar.isNotEmpty
                      ? (avatar.startsWith('http')
                          ? NetworkImage(avatar) // Jika URL lengkap
                          : NetworkImage(
                              '$baseUrlImage$avatar')) // Jika nama file, tambahkan base URL
                      : const AssetImage('assets/avatar.png') as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CardCheckPointOnAbsence extends StatelessWidget {
  final String date;
  final String description;
  final String avatar;
  final String? latitude;
  final String? longitude;

  const CardCheckPointOnAbsence({
    super.key,
    required this.date,
    required this.description,
    required this.avatar,
    this.latitude,
    this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final whiteColor = getWhiteColor(isDarkMode);

    // Fungsi untuk memformat tanggal
    String formatDate(String isoDate) {
      final DateTime dateTime =
          DateTime.parse(isoDate); // Mengubah string ISO ke DateTime
      final DateFormat timeFormat =
          DateFormat('HH.mm'); // Format untuk waktu (12.51)
      final DateFormat dateFormat =
          DateFormat('dd MMM yyyy'); // Format untuk tanggal (14 Feb 2025)

      final String time =
          timeFormat.format(dateTime); // Mengambil waktu dalam format 12.51
      final String date = dateFormat
          .format(dateTime); // Mengambil tanggal dalam format 14 Feb 2025

      return '$date • $time'; // Gabungkan waktu dan tanggal
    }

    return GestureDetector(
      onTap: () async {
        // Meminta izin lokasi sebelum menampilkan peta
        await requestLocationPermission();

        // Jika izin diberikan, buka dialog dengan peta
        showDialog<void>(
          context: context,
          barrierDismissible: true, // Klik di luar dialog untuk menutup
          builder: (BuildContext context) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: const EdgeInsets.all(defaultMargin),
                decoration: BoxDecoration(
                  color: lightBackgroundColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                width: double.infinity,
                height: 400, // Atur tinggi dialog agar peta dapat terlihat
                child: Column(
                  children: <Widget>[
                    // Text(
                    //   latitude ?? '',
                    //   style: blackTextStyle.copyWith(
                    //     fontSize: 14,
                    //     fontWeight: semibold,
                    //   ),
                    // ),
                    // Text(
                    //   longitude ?? '',
                    //   style: blackTextStyle.copyWith(
                    //     fontSize: 14,
                    //     fontWeight: semibold,
                    //   ),
                    // ),
                    Expanded(
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            double.parse(latitude ?? '0.0'),
                            double.parse(longitude ?? '0.0'),
                          ),
                          zoom: 15.0, // Zoom level, atur sesuai kebutuhan
                        ),
                        markers: {
                          Marker(
                            markerId: MarkerId('marker_1'),
                            position: LatLng(
                              double.parse(latitude ?? '0.0'),
                              double.parse(longitude ?? '0.0'),
                            ),
                            infoWindow: InfoWindow(
                              title: 'Lokasi Anda',
                            ),
                          ),
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
            color: whiteColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 7,
                offset: const Offset(3, 3),
              ),
            ]),
        padding: const EdgeInsets.symmetric(
          vertical: 20,
          horizontal: 15,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          children: [
            Text(
              'Check Point',
              style: blackTextStyle.copyWith(
                fontSize: 12,
                fontWeight: semibold,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(
              height: 8,
            ),
            Divider(
              color: lightSecondary,
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          SvgPicture.asset(
                            'assets/ic_check_point.svg',
                            width: 32,
                          ),
                          const SizedBox(
                            width: 10,
                          ),
                          Text(
                            formatDate(date),
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: semibold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 6,
                      ),
                      Text(
                        description,
                        style: blackTextStyle.copyWith(
                          fontSize: 12,
                          fontWeight: medium,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Untuk menampilkan gambar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: avatar.isNotEmpty
                          ? (avatar.startsWith('http')
                              ? NetworkImage(avatar) // Jika URL lengkap
                              : NetworkImage(
                                  '$baseUrlImage$avatar')) // Jika nama file, tambahkan base URL
                          : const AssetImage('assets/avatar.png')
                              as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
