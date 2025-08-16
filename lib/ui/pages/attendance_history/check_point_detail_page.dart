import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:tazk_force/blocs/absence/absence_bloc.dart';
import 'package:tazk_force/services/absence_service.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/card_check_point.dart';

class CheckPointDetailPage extends StatelessWidget {
  final String date;

  CheckPointDetailPage({super.key, required this.date});

  final List<double> markerColors = [
    BitmapDescriptor.hueRed,
    BitmapDescriptor.hueGreen,
    BitmapDescriptor.hueBlue,
    BitmapDescriptor.hueCyan,
    BitmapDescriptor.hueMagenta,
    BitmapDescriptor.hueYellow,
    BitmapDescriptor.hueOrange,
    BitmapDescriptor.hueViolet
  ];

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
              'Check Point',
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
      body: BlocProvider(
        create: (_) =>
            AbsenceBloc(AbsenceService())..add(FetchCheckPoints(date)),
        child: BlocBuilder<AbsenceBloc, AbsenceState>(
          builder: (context, state) {
            if (state is AbsenceLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is AbsenceCheckPointsSuccess) {
              if (state.checkPoints.isEmpty) {
                // Kondisi jika data checkpoint kosong
                return Center(
                  child: Text(
                    "Tidak ada data",
                    style: blackTextStyle.copyWith(
                      fontSize: 14,
                    ),
                  ),
                );
              } else {
                // Membuat list markers dinamis berdasarkan data dari API
                Set<Marker> markers = state.checkPoints.map((checkpoint) {
                  double lat = double.parse(checkpoint.latitude);
                  double lng = double.parse(checkpoint.longitude);

                  // Pilih warna marker secara acak dari daftar warna yang ada
                  final random = Random();
                  double markerColor =
                      markerColors[random.nextInt(markerColors.length)];

                  return Marker(
                    markerId: MarkerId(checkpoint.idCheckpoint.toString()),
                    position: LatLng(lat, lng),
                    infoWindow: InfoWindow(
                      title: checkpoint.checkPoint,
                      snippet: checkpoint.description,
                    ),
                    icon: BitmapDescriptor.defaultMarkerWithHue(markerColor),
                  );
                }).toSet();

                // Tentukan batas peta untuk menampilkan semua marker
                LatLngBounds bounds;
                LatLng southwest = LatLng(
                    state.checkPoints
                        .map((checkpoint) => double.parse(checkpoint.latitude))
                        .reduce((a, b) => a < b ? a : b),
                    state.checkPoints
                        .map((checkpoint) => double.parse(checkpoint.longitude))
                        .reduce((a, b) => a < b ? a : b));
                LatLng northeast = LatLng(
                    state.checkPoints
                        .map((checkpoint) => double.parse(checkpoint.latitude))
                        .reduce((a, b) => a > b ? a : b),
                    state.checkPoints
                        .map((checkpoint) => double.parse(checkpoint.longitude))
                        .reduce((a, b) => a > b ? a : b));

                bounds =
                    LatLngBounds(southwest: southwest, northeast: northeast);

                // Peta hanya akan ditampilkan sekali
                return Column(
                  children: [
                    SizedBox(
                      height: 250.0, // Sesuaikan dengan tinggi yang diinginkan
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            (southwest.latitude + northeast.latitude) / 2,
                            (southwest.longitude + northeast.longitude) / 2,
                          ),
                          zoom: 20.0,
                        ),
                        markers: markers, // Menampilkan markers dinamis
                        onMapCreated: (GoogleMapController controller) {
                          // Set camera to fit all markers in the bounds
                          controller.animateCamera(
                              CameraUpdate.newLatLngBounds(bounds, 50));
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(defaultMargin),
                        itemCount: state.checkPoints.length,
                        itemBuilder: (context, index) {
                          final checkpoint = state.checkPoints[index];
                          return Column(
                            children: [
                              CardCheckPoint(
                                date: checkpoint.checkPoint,
                                description: checkpoint.description,
                                avatar: checkpoint.photoCheck,
                                latitude: checkpoint.latitude,
                                longitude: checkpoint.longitude,
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              }
            } else if (state is AbsenceCheckPointsFailure) {
              return Center(child: Text('Error: ${state.error}'));
            }
            return Container();
          },
        ),
      ),
    );
  }
}
