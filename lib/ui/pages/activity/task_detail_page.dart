import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tazk_force/models/employee_model.dart';
import 'package:tazk_force/models/task_model.dart'; // Assuming TaskModel is defined
import 'package:tazk_force/shared/fetch_employee.dart';
import 'package:tazk_force/shared/theme.dart';
import 'package:tazk_force/ui/widgets/button.dart';
import 'package:tazk_force/ui/widgets/card_my_activity.dart';
import 'package:tazk_force/ui/widgets/title_menu.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class TaskDetailPage extends StatefulWidget {
  final String date;
  final List<TaskModel> tasks;

  const TaskDetailPage({
    super.key,
    required this.date,
    required this.tasks,
  });

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  // Function to format timeStart and timeEnd
  String formatTime(String timeStart, String timeEnd) {
    // Assuming timeStart and timeEnd are in 'HH:mm:ss' format
    final start = DateFormat.Hms().parse(timeStart);
    final end = DateFormat.Hms().parse(timeEnd);
    return '${DateFormat('HH.mm').format(start)} - ${DateFormat('HH.mm').format(end)}';
  }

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

    // Sort tasks so that tasks without evidence come first
    widget.tasks.sort((a, b) {
      // If 'a' has no evidence, and 'b' has evidence, return -1 to move 'a' up
      if ((a.evidence == null || a.evidence!.isEmpty) &&
          (b.evidence != null && b.evidence!.isNotEmpty)) {
        return -1;
      }
      // If 'b' has no evidence, and 'a' has evidence, return 1 to move 'b' up
      if ((b.evidence == null || b.evidence!.isEmpty) &&
          (a.evidence != null && a.evidence!.isNotEmpty)) {
        return 1;
      }
      // If both have or don't have evidence, keep original order
      return 0;
    });

    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(90.0),
        child: AppBar(
          centerTitle: true,
          title: Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Aktivitas ${widget.date}',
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
      body: Stack(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 30, left: 20, right: 20),
            child: body(context),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 20),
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

  Widget body(BuildContext context) {
    if (employee == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // Filter dan kelompokkan tasks berdasarkan employeeId yang sesuai
    final filteredTasks = widget.tasks
        .where((task) => task.employeeId == employee!.idEmployee)
        .toList();

    return ListView.builder(
      itemCount: filteredTasks.length +
          2, // Tambahkan 2 untuk TitleMenu dan SizedBox di akhir
      itemBuilder: (context, index) {
        if (index == 0) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitleMenu(title: "Aktivitas"),
              SizedBox(
                height: 12,
              ),
            ],
          );
        } else if (index == filteredTasks.length + 1) {
          return const SizedBox(height: 65);
        } else {
          final task = filteredTasks[index - 1];
          return CardMyActivity(
            onTap: () {
              if (task.status.toLowerCase() == 'finished') {
                Navigator.pushNamed(
                  context,
                  '/activity-finished',
                  arguments: task, // Kirim task ke halaman check activity
                );
              } else {
                // Melakukan navigasi jika status bukan "finished"
                Navigator.pushNamed(
                  context,
                  '/check-activity',
                  arguments: task, // Kirim task ke halaman check activity
                );
              }
            },
            time: formatTime(
                task.timeStart, task.timeEnd), // Format sesuai kebutuhan
            activity: task.name,
            icon: task.status.toLowerCase() == 'finished'
                ? 'assets/ic_check.svg'
                : 'assets/ic_round.svg',
            checkActivity: () {
              if (task.status.toLowerCase() == 'finished') {
                Navigator.pushNamed(
                  context,
                  '/activity-finished',
                  arguments: task, // Kirim task ke halaman check activity
                );
              } else {
                // Melakukan navigasi jika status bukan "finished"
                Navigator.pushNamed(
                  context,
                  '/check-activity',
                  arguments: task, // Kirim task ke halaman check activity
                );
              }
            },
          );
        }
      },
    );
  }
}
