import 'package:flutter/material.dart';
import 'package:tazk_force/models/office_model.dart';
import 'package:tazk_force/services/office_service.dart';

class TestPage extends StatefulWidget {
  const TestPage({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _TestPageState createState() => _TestPageState();
}

class _TestPageState extends State<TestPage> {
  late Future<List<OfficeModel>> futureOffices;

  @override
  void initState() {
    super.initState();
    // Ambil data office saat halaman dimuat
    futureOffices = OfficeService().fetchOffice();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Daftar Kantor'),
      ),
      body: FutureBuilder<List<OfficeModel>>(
        future: futureOffices,
        builder: (context, snapshot) {
          // Jika data masih dimuat, tampilkan indikator loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          // Jika ada error dalam pengambilan data
          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          // Jika data berhasil diambil, tampilkan daftar kantor
          if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            final offices = snapshot.data!;

            return ListView.builder(
              itemCount: offices.length,
              itemBuilder: (context, index) {
                final office = offices[index];

                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  child: ListTile(
                    title: Text(office.name.toString()),
                    subtitle: Text(
                        'Latitude: ${office.latitude}, Longitude: ${office.longitude}'),
                    trailing: Icon(Icons.location_on),
                    onTap: () {
                      // Tindakan saat item diklik, misalnya membuka detail kantor
                    },
                  ),
                );
              },
            );
          } else {
            // Jika tidak ada data
            return Center(child: Text('Tidak ada data kantor.'));
          }
        },
      ),
    );
  }
}
