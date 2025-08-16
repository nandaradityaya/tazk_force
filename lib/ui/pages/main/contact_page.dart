import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:tazk_force/models/employee_contact_model.dart';
import 'package:tazk_force/services/employee_service.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';
import 'package:tazk_force/ui/widgets/card_contact.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  late Future<List<EmployeeContact>> _contactsFuture;
  late List<EmployeeContact> _allContacts; // Menyimpan daftar kontak asli
  List<EmployeeContact> _filteredContacts =
      []; // Menyimpan daftar kontak yang difilter
  final TextEditingController _searchController =
      TextEditingController(); // Controller pencarian

  @override
  void initState() {
    super.initState();
    _contactsFuture = EmployeeService().getContacts();
    _contactsFuture.then((contacts) {
      _allContacts =
          contacts; // Menyimpan semua kontak saat pertama kali diambil
      _filteredContacts = contacts; // Menampilkan semua kontak awalnya
    });

    // Listener untuk menangani perubahan pencarian
    _searchController.addListener(() {
      _filterContacts();
    });
  }

  // Fungsi untuk memfilter kontak berdasarkan pencarian
  void _filterContacts() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      _filteredContacts = _allContacts
          .where((contact) => contact.fullname
              .toLowerCase()
              .contains(query)) // Mencari berdasarkan nama
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final whiteColor = getWhiteColor(isDarkMode);

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Kontak',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          automaticallyImplyLeading: false,
          backgroundColor: primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      body: Container(
        margin: const EdgeInsets.only(
            top: defaultMargin, left: defaultMargin, right: defaultMargin),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: TextField(
                controller: _searchController,
                style: blackTextStyle.copyWith(
                  fontSize: 14,
                  fontWeight: regular,
                ),
                decoration: InputDecoration(
                  hintText: 'Cari kontak...',
                  prefixIcon: Icon(Icons.search),
                  hintStyle: secondaryTextStyle,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
            const SizedBox(
              height: 12,
            ),
            Expanded(
              child: FutureBuilder<List<EmployeeContact>>(
                future: _contactsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text('Terjadi kesalahan: ${snapshot.error}'));
                  } else if (_filteredContacts.isEmpty) {
                    return const Center(child: Text('Tidak kontak tersedia.'));
                  }

                  return ListView.builder(
                    itemCount: _filteredContacts.length,
                    itemBuilder: (context, index) {
                      final contact = _filteredContacts[index];
                      return CardContact(
                        name: contact.fullname,
                        jabatan: contact.jabatan,
                        phone: contact.phone,
                        mail: contact.email,
                        avatar: contact.profilePhoto ?? '',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
