// import 'package:flutter/material.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:intl/intl.dart';
// import 'package:tazk_force/models/task_employee_model.dart';
// import '../../shared/theme.dart';

// class CardMyActivity extends StatelessWidget {
//   final VoidCallback? onTap;
//   final VoidCallback? checkActivity;
//   final TaskEmployeeModel taskEmployee;

//   const CardMyActivity({
//     super.key,
//     this.onTap,
//     this.checkActivity,
//     required this.taskEmployee,
//   });

//   @override
//   Widget build(BuildContext context) {
//     // Fungsi untuk memformat waktu dari String menjadi HH.mm
//     String formatTime(String time) {
//       try {
//         // Parse waktu dari format "HH:mm:ss" ke DateTime
//         final parsedTime = DateFormat('HH:mm:ss').parse(time);
//         // Format menjadi "HH.mm"
//         return DateFormat('HH.mm').format(parsedTime);
//       } catch (e) {
//         return ''; // Jika terjadi error, kembalikan string kosong
//       }
//     }

//     // Tentukan icon berdasarkan status
//     String icon = taskEmployee.status.toLowerCase() == 'completed'
//         ? 'assets/ic_check.svg'
//         : 'assets/ic_round.svg';

//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         child: Column(
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       '${formatTime(taskEmployee.timeStart)} - ${formatTime(taskEmployee.timeEnd)}', // Format di sini
//                       style: secondaryTextStyle.copyWith(
//                         fontSize: 14,
//                         fontWeight: semibold,
//                       ),
//                     ),
//                     Text(
//                       taskEmployee.description,
//                       style: blackTextStyle.copyWith(
//                         fontSize: 16,
//                         fontWeight: semibold,
//                       ),
//                     ),
//                   ],
//                 ),
//                 GestureDetector(
//                   onTap: checkActivity,
//                   child: SvgPicture.asset(
//                     icon,
//                     width: 24,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 8),
//             Divider(
//               color: secondaryColor,
//               thickness: 0.5,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../shared/theme.dart';
import 'package:tazk_force/shared/theme_provider.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

class CardMyActivity extends StatelessWidget {
  final String time;
  final String activity;
  final String icon;
  final VoidCallback? onTap;
  final VoidCallback? checkActivity;

  const CardMyActivity({
    super.key,
    required this.time,
    required this.activity,
    required this.icon,
    this.onTap,
    this.checkActivity,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;
    final blackTextStyle = getBlackTextStyle(isDarkMode);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    time,
                    style: secondaryTextStyle.copyWith(
                      fontSize: 14,
                      fontWeight: semibold,
                    ),
                  ),
                  GestureDetector(
                    onTap: onTap,
                    child: Text(
                      activity,
                      style: blackTextStyle.copyWith(
                        fontSize: 16,
                        fontWeight: semibold,
                      ),
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: checkActivity,
                child: SvgPicture.asset(
                  icon,
                  width: 24,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Divider(
            color: secondaryColor,
            thickness: 0.5,
          ),
        ],
      ),
    );
  }
}
