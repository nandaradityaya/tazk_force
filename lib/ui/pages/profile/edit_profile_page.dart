import 'package:animated_custom_dropdown/custom_dropdown.dart';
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
import 'package:tazk_force/shared/shared_method.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/text_area_field.dart';
import 'package:tazk_force/ui/widgets/text_form_field.dart';
import 'package:tazk_force/ui/widgets/custom_dropdown.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class EditProfilePage extends StatefulWidget {
  final EmployeeProfileModel employee;
  EditProfilePage({super.key, required this.employee});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  // Controllers
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController jabatanController = TextEditingController();
  final TextEditingController birthplaceController = TextEditingController();
  final TextEditingController birthdateController = TextEditingController();
  final TextEditingController idNoController = TextEditingController();
  final TextEditingController idTypeController =
      TextEditingController(text: 'KTP');
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController sexController =
      TextEditingController(text: 'Male');
  final TextEditingController martialStatusController =
      TextEditingController(text: 'Menikah');
  final TextEditingController bloodTypeController =
      TextEditingController(text: 'A');
  final TextEditingController religionController = TextEditingController();
  final TextEditingController noBpjsController = TextEditingController();
  final TextEditingController noBpjsTkController = TextEditingController();
  final TextEditingController noNpwpController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController bankAccountNoController = TextEditingController();
  final TextEditingController bankAccountNameController =
      TextEditingController();
  final TextEditingController officeIdController = TextEditingController();
  final TextEditingController departmentIdController = TextEditingController();
  final TextEditingController provinceIdController = TextEditingController();
  final TextEditingController cityIdController = TextEditingController();
  final TextEditingController districtIdController = TextEditingController();

  DateTime selectedBirthdate = DateTime.now(); // Default date

  // State for dropdowns
  List<ProvinceModel> provinces = [];
  List<CityModel> cities = [];
  List<DistrictModel> districts = [];
  List<OfficeModel> offices = [];
  List<DepartmentModel> departments = [];

  ProvinceModel? selectedProvince;
  CityModel? selectedCity;
  DistrictModel? selectedDistrict;
  OfficeModel? selectedOffice;
  DepartmentModel? selectedDepartment;

  @override
  void initState() {
    super.initState();
    // _fetchProvinces();
    _loadProvinces(); // Memuat daftar provinces dari API
    _loadOffices();
    _loadDepartments();
    officeIdController.text = widget.employee.officeId?.toString() ?? '';
    departmentIdController.text =
        widget.employee.departmentId?.toString() ?? '';
    provinceIdController.text = widget.employee.provinceId?.toString() ?? '';
    cityIdController.text = widget.employee.cityId?.toString() ?? '';
    districtIdController.text = widget.employee.districtId?.toString() ?? '';

    // Pastikan data yang sesuai ter-load untuk province, city, district
    if (widget.employee.provinceId != null) {
      _loadProvinces(); // Muat data provinces dan set selectedProvince
    }
    if (widget.employee.cityId != null) {
      _fetchCities(
          widget.employee.provinceId!); // Muat cities berdasarkan provinceId
    }
    if (widget.employee.districtId != null) {
      _fetchDistricts(
          widget.employee.cityId!); // Muat districts berdasarkan cityId
    }

    // Set initial date of birth from API
    if (widget.employee.birthdate != null) {
      selectedBirthdate = DateTime.parse(widget.employee.birthdate!);
    }
  }

  // Fetch office data

  Future<void> _loadOffices() async {
    try {
      var officesData =
          await OfficeService().fetchOffice(); // Ambil data offices dari API
      setState(() {
        offices = officesData;
        selectedOffice = offices.firstWhere(
            (office) => office.idOffice == widget.employee.officeId,
            orElse: () => OfficeModel());
        if (selectedOffice != null && selectedOffice!.idOffice != null) {
          _fetchCities(selectedOffice!
              .idOffice!); // Memanggil fungsi untuk mengambil cities
        }
      });
    } catch (e) {
      // Tangani error jika gagal memuat data
      print('Failed to load provinces: $e');
    }
  }

  Future<void> _loadDepartments() async {
    try {
      var departmentsData = await DepartmentService().fetchDepartment();
      setState(() {
        departments = departmentsData;
        selectedDepartment = departments.firstWhere(
            (office) => office.id == widget.employee.departmentId,
            orElse: () => DepartmentModel());
        if (selectedDepartment != null && selectedDepartment!.id != null) {
          _fetchCities(selectedDepartment!
              .id!); // Memanggil fungsi untuk mengambil cities
        }
      });
    } catch (e) {
      // Tangani error jika gagal memuat data
      print('Failed to load provinces: $e');
    }
  }

  Future<void> _fetchProvinces() async {
    try {
      final provinceService = ProvinceService();
      final provincesData = await provinceService.fetchProvince();
      setState(() {
        provinces = provincesData;
      });
    } catch (e) {
      // Handle error
    }
  }

  Future<void> _loadProvinces() async {
    try {
      var provincesData = await ProvinceService().fetchProvince();
      setState(() {
        provinces = provincesData;
        selectedProvince = provinces.firstWhere(
          (province) => province.idProvince == widget.employee.provinceId,
          orElse: () => ProvinceModel(idProvince: -1, name: 'Unknown Province'),
        );

        // Jika selectedProvince sudah di-set, muat cities berdasarkan province
        if (selectedProvince != null && selectedProvince!.idProvince != -1) {
          _fetchCities(selectedProvince!
              .idProvince!); // Memuat cities berdasarkan province
        }
      });
    } catch (e) {
      print('Failed to load provinces: $e');
    }
  }

  Future<void> _fetchCities(int provinceId) async {
    try {
      var citiesData = await CityService().fetchCitiesByProvince(provinceId);
      setState(() {
        cities = citiesData;

        // Mengatur selectedCity berdasarkan data yang ada
        selectedCity = cities.firstWhere(
          (city) => city.idCity == widget.employee.cityId,
          orElse: () => CityModel(idCity: -1, name: 'Unknown City'),
        );

        // Jika selectedCity sudah di-set, muat districts berdasarkan city
        if (selectedCity != null && selectedCity!.idCity != -1) {
          _fetchDistricts(
              selectedCity!.idCity!); // Memuat districts berdasarkan city
        }
      });
    } catch (e) {
      print('Failed to load cities: $e');
    }
  }

  Future<void> _fetchDistricts(int cityId) async {
    try {
      var districtsData = await DistrictService().fetchDistrictsByCity(cityId);
      setState(() {
        districts = districtsData;

        // Mengatur selectedDistrict berdasarkan data yang ada
        selectedDistrict = districts.firstWhere(
          (district) => district.idDistrict == widget.employee.districtId,
          orElse: () => DistrictModel(idDistrict: -1, name: 'Unknown District'),
        );
      });
    } catch (e) {
      print('Failed to load districts: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);
    final lightBackgroundColor = getBackgroundColor(isDarkMode);

    firstNameController.text = widget.employee.firstname ?? '';
    lastNameController.text = widget.employee.lastname ?? '';
    phoneController.text = widget.employee.phone ?? '';
    addressController.text = widget.employee.address ?? '';
    jabatanController.text = widget.employee.jabatan ?? '';
    birthplaceController.text = widget.employee.birthplace ?? '';

    // Update the text controller with formatted date (birthdate)
    birthdateController.text =
        DateFormat('d MMMM yyyy').format(selectedBirthdate);
    idNoController.text = widget.employee.idNo ?? '';
    idTypeController.text = widget.employee.idType ?? '';
    postalCodeController.text = widget.employee.postalCode ?? '';
    sexController.text = widget.employee.sex ?? '';
    martialStatusController.text = widget.employee.martialStatus ?? '';
    bloodTypeController.text = widget.employee.bloodType ?? '';
    religionController.text = widget.employee.religion ?? '';
    noBpjsController.text = widget.employee.noBpjs ?? '';
    noBpjsTkController.text = widget.employee.noBpjsTk ?? '';
    noNpwpController.text = widget.employee.noNpwp ?? '';
    bankNameController.text = widget.employee.bankName ?? '';
    bankAccountNoController.text = widget.employee.bankAccountNo ?? '';
    bankAccountNameController.text = widget.employee.bankAccountName ?? '';

    return Scaffold(
      backgroundColor: lightBackgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Edit Profil',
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
      body: BlocListener<EmployeeBloc, EmployeeState>(
        listener: (context, state) {
          if (state is EmployeeLoading) {
            // Show loading indicator or disable button during loading
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (context) =>
                  const Center(child: CircularProgressIndicator()),
            );
          } else if (state is EmployeeUpdatedSuccess) {
            // Close the loading dialog and show success snackbar
            Navigator.pop(context);
            showCustomSnackbarSuccess(context, 'Profil berhasil diperbarui');
            Navigator.pushNamed(context, '/action-success');
          } else if (state is EmployeeFailed) {
            // Close the loading dialog and show error snackbar
            Navigator.pop(context);
            showCustomSnackbarDanger(context, state.e);
          }
        },
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(defaultMargin),
              children: [
                CustomTextFormField(
                  controller: firstNameController,
                  label: 'Nama Depan',
                  hintText: 'Masukkan nama depan...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: lastNameController,
                  label: 'Nama Belakang',
                  hintText: 'Masukkan nama belakang...',
                ),
                const SizedBox(height: 16),
                CustomTextFormFieldDisabled(
                  controller: phoneController,
                  label: 'Nomor Telepon',
                  hintText: 'Masukkan nomor telepon...',
                ),
                const SizedBox(height: 16),
                TextAreaField(
                  controller: addressController,
                  label: 'Alamat',
                  hintText: 'Masukkan alamat...',
                ),
                const SizedBox(height: 16),
                CustomDropdownNew<OfficeModel>(
                  label: 'Kantor',
                  hintText: 'Pilih Kantor',
                  value: selectedOffice,
                  items: offices,
                  onChanged: (value) {
                    setState(() {
                      selectedOffice = value;
                      if (value?.idOffice != null) {
                        _fetchCities(value!.idOffice!);
                      }
                    });
                  },
                  itemBuilder: (context, value) {
                    return DropdownMenuItem<OfficeModel>(
                      value: value,
                      child: Text(value.name ?? 'Unknown Office'),
                    );
                  },
                  isEnabled: false,
                ),
                const SizedBox(height: 16),
                CustomDropdownNew<DepartmentModel>(
                  label: 'Department',
                  hintText: 'Pilih Department',
                  value: selectedDepartment,
                  items: departments,
                  onChanged: (value) {
                    setState(() {
                      selectedDepartment = value;
                      if (value?.id != null) {
                        _fetchCities(value!.id!);
                      }
                    });
                  },
                  itemBuilder: (context, value) {
                    return DropdownMenuItem<DepartmentModel>(
                      value: value,
                      child: Text(value.name ?? 'Unknown Department'),
                    );
                  },
                  isEnabled: false,
                ),
                const SizedBox(height: 16),
                CustomTextFormFieldDisabled(
                  controller: jabatanController,
                  label: 'Jabatan',
                  hintText: 'Masukkan Jabatan...',
                ),
                const SizedBox(height: 16),
                // Dropdown for Province
                CustomDropdownNew<ProvinceModel>(
                  label: 'Provinsi',
                  hintText: 'Pilih Provinsi',
                  value: selectedProvince,
                  items: provinces,
                  onChanged: (value) {
                    setState(() {
                      selectedProvince = value;
                      selectedCity = null; // Reset city ketika province diubah
                      selectedDistrict =
                          null; // Reset district ketika province diubah
                      cities = []; // Kosongkan list cities
                      districts = []; // Kosongkan list districts

                      if (value?.idProvince != null) {
                        _fetchCities(value!
                            .idProvince!); // Memanggil fungsi untuk mengambil cities
                      }
                    });
                  },
                  itemBuilder: (context, value) {
                    return DropdownMenuItem<ProvinceModel>(
                      value: value,
                      child: Text(value.name ?? 'Unknown Province'),
                    );
                  },
                ),

                const SizedBox(height: 16),
                CustomDropdownNew<CityModel>(
                  label: 'Kota/Kabupaten',
                  hintText: 'Pilih Kota/Kabupaten',
                  value: selectedCity,
                  items: cities,
                  onChanged: (value) {
                    setState(() {
                      selectedCity = value;
                      selectedDistrict =
                          null; // Reset district ketika city diubah
                      districts = []; // Kosongkan list districts

                      if (value?.idCity != null) {
                        _fetchDistricts(value!
                            .idCity!); // Memanggil fungsi untuk mengambil districts
                      }
                    });
                  },
                  itemBuilder: (context, value) {
                    return DropdownMenuItem<CityModel>(
                      value: value,
                      child: Text(value.name ?? 'Unknown City'),
                    );
                  },
                ),
                const SizedBox(height: 16),
                CustomDropdownNew<DistrictModel>(
                  label: 'Kecamatan',
                  hintText: 'Pilih Kecamatan',
                  value: selectedDistrict,
                  items: districts,
                  onChanged: (value) {
                    setState(() {
                      selectedDistrict = value;
                    });
                  },
                  itemBuilder: (context, value) {
                    return DropdownMenuItem<DistrictModel>(
                      value: value,
                      child: Text(value.name ?? 'Unknown District'),
                    );
                  },
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: birthplaceController,
                  label: 'Tempat Lahir',
                  hintText: 'Masukkan tempat lahir...',
                ),
                const SizedBox(height: 16),
                Text(
                  "Tanggal Lahir",
                  style: blackTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: medium,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Colors.black,
                      backgroundColor: isDarkMode ? darkColor : whiteColor,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 12.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () async {
                      DateTime? newDate = await showDatePicker(
                        context: context,
                        initialDate: selectedBirthdate,
                        firstDate: DateTime(1900),
                        lastDate: DateTime(2100),
                      );

                      if (newDate != null) {
                        setState(() {
                          selectedBirthdate = newDate;
                        });

                        // Update the text controller with the formatted date
                        birthdateController.text =
                            DateFormat('d MMMM yyyy').format(newDate);
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          DateFormat('d MMMM yyyy').format(selectedBirthdate),
                          style: secondaryTextStyle.copyWith(
                            fontSize: 14,
                            fontWeight: regular,
                          ),
                        ),
                        Icon(
                          Icons.calendar_month_outlined,
                          color: secondaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Tipe Identitas",
                      style: blackTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: medium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomDropdown(
                      fillColor: isDarkMode ? darkColor : whiteColor,
                      hintText: 'Tipe Identitas',
                      items: const ['KTP', 'SIM', 'PASSPORT'],
                      controller: idTypeController,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: idNoController,
                  label: 'Nomor Identitas',
                  hintText: 'Masukkan Nomor Identitas...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: postalCodeController,
                  label: 'Kode Pos',
                  hintText: 'Masukkan Kode Pos...',
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Jenis Kelamin",
                      style: blackTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: medium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomDropdown(
                      fillColor: isDarkMode ? darkColor : whiteColor,
                      hintText: 'Jenis Kelamin',
                      items: const ['Male', 'Female'],
                      controller: sexController,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Status Perkawinan",
                      style: blackTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: medium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomDropdown(
                      fillColor: isDarkMode ? darkColor : whiteColor,
                      hintText: 'Status Perkawinan',
                      items: const ['Belum Menikah', 'Menikah', 'Duda/Janda'],
                      controller: martialStatusController,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Golongan Darah",
                      style: blackTextStyle.copyWith(
                        fontSize: 14,
                        fontWeight: medium,
                      ),
                    ),
                    const SizedBox(height: 8),
                    CustomDropdown(
                      fillColor: isDarkMode ? darkColor : whiteColor,
                      hintText: 'Golongan Darah',
                      items: const ['A', 'B', 'AB', 'O'],
                      controller: bloodTypeController,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: religionController,
                  label: 'Agama',
                  hintText: 'Masukkan Agama...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: bankNameController,
                  label: 'Nama Bank',
                  hintText: 'Masukkan Nama Bank...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: bankAccountNoController,
                  label: 'Nomor Rekening',
                  hintText: 'Masukkan Nomor Rekening...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: bankAccountNameController,
                  label: 'Nama Rekening',
                  hintText: 'Masukkan Nama Rekening...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: noNpwpController,
                  label: 'No NPWP',
                  hintText: 'Masukkan No NPWP...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: noBpjsController,
                  label: 'No BPJS Kesehatan',
                  hintText: 'Masukkan No BPJS Kesehatan...',
                ),
                const SizedBox(height: 16),
                CustomTextFormField(
                  controller: noBpjsTkController,
                  label: 'No BPJS Ketenagakerjaan',
                  hintText: 'Masukkan No BPJS Ketenagakerjaan...',
                ),
                const SizedBox(height: 90),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(
                  bottom: defaultMargin,
                  left: defaultMargin,
                  right: defaultMargin,
                ),
                child: CustomFilledButton(
                  title: 'Simpan',
                  color: primaryColor,
                  onPressed: () {
                    EmployeeProfileModel updatedEmployee = EmployeeProfileModel(
                      idEmployee: widget.employee
                          .idEmployee, // Pastikan idEmployee tidak null
                      firstname: firstNameController.text,
                      lastname: lastNameController.text,
                      phone: phoneController.text,
                      address: addressController.text,
                      jabatan: jabatanController.text,
                      birthplace: birthplaceController.text,
                      birthdate: selectedBirthdate.toString(),
                      idType: idTypeController.text,
                      idNo: idNoController.text,
                      postalCode: postalCodeController.text,
                      sex: sexController.text,
                      martialStatus: martialStatusController.text,
                      bloodType: bloodTypeController.text,
                      religion: religionController.text,
                      noBpjs: noBpjsController.text,
                      noBpjsTk: noBpjsTkController.text,
                      noNpwp: noNpwpController.text,
                      bankName: bankNameController.text,
                      bankAccountNo: bankAccountNoController.text,
                      bankAccountName: bankAccountNameController.text,
                      officeId: selectedOffice?.idOffice,
                      departmentId: selectedDepartment?.id,
                      provinceId: selectedProvince?.idProvince,
                      cityId: selectedCity?.idCity,
                      districtId: selectedDistrict?.idDistrict,
                    );
                    // Trigger update employee event
                    context
                        .read<EmployeeBloc>()
                        .add(UpdateEmployeeProfile(updatedEmployee));
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
