import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/birthdate/birthdate_bloc.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/card_birthday.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';

class BirthdayPage extends StatefulWidget {
  const BirthdayPage({super.key});

  @override
  State<BirthdayPage> createState() => _BirthdayPageState();
}

class _BirthdayPageState extends State<BirthdayPage> {
  bool isLoading = true;
  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    setState(() {
      isLoading = true;
    });
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return isLoading || employee == null
        ? const Center(child: CircularProgressIndicator())
        : BlocProvider(
            create: (context) => BirthdateBloc()
              ..add(FetchBirthdates(employee!.officeId!)), // ID kantor 1
            child: Scaffold(
              backgroundColor: lightBackgroundColor,
              appBar: PreferredSize(
                preferredSize: const Size.fromHeight(90.0),
                child: AppBar(
                  centerTitle: true,
                  title: Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Text(
                      'Ulang Tahun',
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
              body: const BodyWidget(),
            ),
          );
  }
}

class BodyWidget extends StatelessWidget {
  const BodyWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Container(
          margin: const EdgeInsets.only(
              top: 40, left: defaultMargin, right: defaultMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TitleMenu(title: 'Happy Birthday'),
              const SizedBox(height: 14),
              BlocBuilder<BirthdateBloc, BirthdateState>(
                builder: (context, state) {
                  if (state is BirthdateLoading) {
                    return const CircularProgressIndicator();
                  } else if (state is BirthdateSuccess) {
                    return Column(
                      children: state.birthdates.map((birthdate) {
                        return CardBirthday(
                          name:
                              '${birthdate.firstname} ${birthdate.lastname ?? ''}',
                          jabatan: birthdate.jabatan ?? 'Unknown Position',
                        );
                      }).toList(),
                    );
                  } else if (state is BirthdateFailed) {
                    return Center(child: Text(state.e));
                  }
                  return const Center(child: Text('No Birthday Today.'));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
