import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tazk_force/blocs/task/task_bloc.dart';
import 'package:tazk_force/blocs/task/task_event.dart';
import 'package:tazk_force/blocs/task/task_state.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/services/task_service.dart';
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/pages/activity/task_detail_page.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_activity.dart';
import 'package:tazk_force/models/task_model.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  bool isLoading = false;

  EmployeeModel? employee;

  @override
  void initState() {
    super.initState();
    loadEmployeeData();
  }

  Future<void> loadEmployeeData() async {
    final data = await fetchEmployeeData();
    setState(() {
      employee = data;
      isLoading = false;
    });
  }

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
              'Aktivitas',
              style: whiteTextStyle.copyWith(
                fontSize: 16,
                fontWeight: semibold,
                letterSpacing: 1,
              ),
            ),
          ),
          automaticallyImplyLeading: false,
          backgroundColor: isDarkMode ? darkColor : primaryColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(40),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          BlocProvider(
            create: (context) => TaskBloc(TaskService())..add(FetchTasks()),
            child: BlocBuilder<TaskBloc, TaskState>(
              builder: (context, state) {
                if (state is TaskLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is TaskFailed) {
                  return Center(child: Text('Error: ${state.error}'));
                } else if (state is TaskSuccess) {
                  // Pastikan employee sudah terisi
                  if (employee == null) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Filter dan kelompokkan tasks berdasarkan tanggal activityTime dan employeeId yang sesuai
                  final filteredTasks = state.tasks
                      .where((task) => task.employeeId == employee!.idEmployee)
                      .toList();

                  final groupedTasks = <String, List<TaskModel>>{};
                  for (final task in filteredTasks) {
                    final formattedDate = DateFormat('dd MMM yyyy')
                        .format(DateTime.parse(task.activityTime));
                    if (groupedTasks[formattedDate] == null) {
                      groupedTasks[formattedDate] = [];
                    }
                    groupedTasks[formattedDate]!.add(task);
                  }

                  return ListView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 30),
                    children: [
                      ...groupedTasks.entries.map((entry) {
                        final date = entry.key;
                        final tasks = entry.value;
                        return CardActivity(
                          date: date,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    TaskDetailPage(date: date, tasks: tasks),
                              ),
                            );
                          },
                        );
                      }),
                      const SizedBox(
                          height:
                              70), // Tambahkan Container kosong dengan tinggi 70
                    ],
                  );
                }

                return const Center(child: Text('No tasks available.'));
              },
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 32),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: CustomFilledButton(
                title: 'Tambah Aktivitas',
                color: primaryColor,
                onPressed: () {
                  // Navigate to add new task page
                  Navigator.pushNamed(context, '/add-new-task');
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
