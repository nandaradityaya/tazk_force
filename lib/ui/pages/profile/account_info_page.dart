import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/blocs/employee/employee_bloc.dart';
import 'package:tazk_force/models/city_model.dart';
import 'package:tazk_force/models/department_model.dart';
import 'package:tazk_force/models/district_model.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/office_model.dart';
import 'package:tazk_force/models/province_model.dart';
import 'package:tazk_force/services/city_service.dart';
import 'package:tazk_force/services/department_service.dart';
import 'package:tazk_force/services/district_service.dart';
import 'package:tazk_force/services/office_service.dart';
import 'package:tazk_force/services/province_service.dart';
import 'package:tazk_force/shared/shared_values.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/profile/edit_profile_page.dart';
import 'package:tazk_force/ui/pages/profile/update_photo_profile.dart';
import 'package:tazk_force/ui/widgets/account_info_item.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class AccountInfoPage extends StatelessWidget {
  final EmployeeProfileModel employee;

  const AccountInfoPage({
    super.key,
    required this.employee,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Profil',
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
      body: content(context),
    );
  }

  Widget content(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Center(
      child: Padding(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 40,
          bottom: 40,
        ),
        child: ListView(
          children: [
            Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      // ignore: unnecessary_null_comparison
                      image: employee != null
                          ? (employee.profilePhoto != null
                              ? NetworkImage(
                                  '$baseUrlImage${employee.profilePhoto}')
                              : const AssetImage('assets/avatar.png')
                                  as ImageProvider)
                          : const AssetImage('assets/avatar.png')
                              as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => BlocProvider(
                              create: (context) => EmployeeBloc(),
                              child: const UpdatePhotoProfile(),
                            ),
                          ),
                        );
                      },
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDarkMode ? darkColor : whiteColor,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.camera_alt_rounded,
                            color: primaryColor,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 14,
                ),
                Text(
                  '${employee.firstname} ${employee.lastname}',
                  style: blackTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(
                  height: 7,
                ),
                Text(
                  employee.jabatan.toString(),
                  style: secondaryTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: semibold,
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: 120,
                  height: 40,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BlocProvider(
                            create: (context) => EmployeeBloc(),
                            child: EditProfilePage(
                              employee: employee,
                            ),
                          ),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                        backgroundColor: secondaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(100),
                        )),
                    child: Text(
                      "Edit Profil",
                      style: whiteTextStyle.copyWith(
                        fontSize: 12,
                        fontWeight: semibold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                AccountInfoItem(
                  title: "Nama",
                  name: '${employee.firstname} ${employee.lastname}',
                ),
                AccountInfoItem(
                  title: "Nomor Induk Pegawai",
                  name: employee.code ??
                      'N/A', // Sesuaikan dengan data NIK yang tersedia
                ),
                FutureBuilder<OfficeModel>(
                  future: employee.officeId != null
                      ? OfficeService().fetchOfficeById(employee.officeId!)
                      : Future.error('Office ID is null'),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const AccountInfoItem(
                        title: "Kantor",
                        name: 'Data kantor tidak ditemukan',
                      );
                    }
                    if (snapshot.hasData) {
                      final office = snapshot.data!;
                      return AccountInfoItem(
                        title: "Kantor",
                        name: office.name ?? 'Nama kantor tidak tersedia',
                      );
                    } else {
                      return const AccountInfoItem(
                        title: "Kantor",
                        name: 'Data kantor tidak ditemukan',
                      );
                    }
                  },
                ),
                FutureBuilder<DepartmentModel>(
                  future: employee.departmentId != null
                      ? DepartmentService()
                          .fetchDepartmentById(employee.departmentId!)
                      : Future.error('Department/Divisi ID is null'),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const AccountInfoItem(
                        title: "Divisi",
                        name: 'Data Divisi tidak ditemukan',
                      );
                    }
                    if (snapshot.hasData) {
                      final department = snapshot.data!;
                      return AccountInfoItem(
                        title: "Divisi",
                        name: department.name ?? 'Nama Divisi tidak tersedia',
                      );
                    } else {
                      return const AccountInfoItem(
                        title: "Divisi",
                        name: 'Data Divisi tidak ditemukan',
                      );
                    }
                  },
                ),
                FutureBuilder<ProvinceModel>(
                  future: employee.provinceId != null
                      ? ProvinceService()
                          .fetchProvinceById(employee.provinceId!)
                      : Future.error('Province ID is null'),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const AccountInfoItem(
                        title: "Provinsi",
                        name: 'Data Provinsi tidak ditemukan',
                      );
                    }
                    if (snapshot.hasData) {
                      final province = snapshot.data!;
                      return AccountInfoItem(
                        title: "Provinsi",
                        name: province.name ?? 'Nama Provinsi tidak tersedia',
                      );
                    } else {
                      return const AccountInfoItem(
                        title: "Provinsi",
                        name: 'Data Provinsi tidak ditemukan',
                      );
                    }
                  },
                ),
                FutureBuilder<CityModel>(
                  future: employee.cityId != null
                      ? CityService().fetchCityById(employee.cityId!)
                      : Future.error('City ID is null'),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const AccountInfoItem(
                        title: "Kota/Kabupaten",
                        name: 'Data Kota/Kabupaten tidak ditemukan',
                      );
                    }
                    if (snapshot.hasData) {
                      final city = snapshot.data!;
                      return AccountInfoItem(
                        title: "Kota/Kabupaten",
                        name:
                            city.name ?? 'Nama Kota/Kabupaten", tidak tersedia',
                      );
                    } else {
                      return const AccountInfoItem(
                        title: "Kota/Kabupaten",
                        name: 'Data Kota/Kabupaten", tidak ditemukan',
                      );
                    }
                  },
                ),
                FutureBuilder<DistrictModel>(
                  future: employee.districtId != null
                      ? DistrictService()
                          .fetchDistrictById(employee.districtId!)
                      : Future.error('District ID is null'),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return const AccountInfoItem(
                        title: "Kecamatan",
                        name: 'Data Kecamatan tidak ditemukan',
                      );
                    }
                    if (snapshot.hasData) {
                      final district = snapshot.data!;
                      return AccountInfoItem(
                        title: "Kecamatan",
                        name: district.name ?? 'Nama Kecamatan tidak tersedia',
                      );
                    } else {
                      return const AccountInfoItem(
                        title: "Kecamatan",
                        name: 'Data Kecamatan tidak ditemukan',
                      );
                    }
                  },
                ),
                AccountInfoItem(
                  title: "Telepon",
                  name:
                      employee.phone ?? 'N/A', // Sesuaikan dengan data telepon
                ),
                AccountInfoItem(
                  title: "Alamat",
                  name:
                      employee.address ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Tempat Lahir",
                  name: employee.birthplace ??
                      'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Tanggal Lahir",
                  name: employee.birthdate != null
                      ? DateFormat('d MMMM yyyy')
                          .format(DateTime.parse(employee.birthdate!))
                      : 'N/A',
                ),
                AccountInfoItem(
                  title: "Tipe Identitas",
                  name: employee.idType ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Nomor Identitas",
                  name: employee.idNo ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Kode Pos",
                  name: employee.postalCode ??
                      'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Jenis Kelamin",
                  name: employee.sex ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Status Perkawinan",
                  name: employee.martialStatus ??
                      'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Golongan Darah",
                  name: employee.bloodType ??
                      'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Agama",
                  name:
                      employee.religion ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Nomor BPJS Kesehatan",
                  name: employee.noBpjs ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Nomor BPJS Ketenagakerjaan",
                  name:
                      employee.noBpjsTk ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Nomor NPWP",
                  name: employee.noNpwp ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Bank",
                  name:
                      employee.bankName ?? 'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Nomor Rekening",
                  name: employee.bankAccountNo ??
                      'N/A', // Sesuaikan dengan data email
                ),
                AccountInfoItem(
                  title: "Nama Rekening",
                  name: employee.bankAccountName ??
                      'N/A', // Sesuaikan dengan data email
                ),
                // FutureBuilder untuk mengambil data office berdasarkan officeId
              ],
            ),
          ],
        ),
      ),
    );
  }
}
