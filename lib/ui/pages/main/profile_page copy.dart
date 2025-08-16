// import 'package:flutter/material.dart';
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:tazk_force/models/employee_model.dart';
// import 'package:tazk_force/services/auth_service.dart';
// import 'package:tazk_force/services/employee_service.dart';
// import 'package:tazk_force/shared/theme.dart';
// import 'package:tazk_force/ui/pages/profile/account_info_page.dart';
// import 'package:tazk_force/ui/widgets/button.dart';
// import 'package:tazk_force/ui/widgets/menu_item.dart';

// class ProfilePage extends StatefulWidget {
//   const ProfilePage({super.key});

//   @override
//   State<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends State<ProfilePage> {
//   bool isLoading = true;
//   EmployeeModel? employee; // Store the employee data

//   @override
//   void initState() {
//     super.initState();
//     fetchEmployeeData();
//   }

//   Future<void> fetchEmployeeData() async {
//     try {
//       const storage = FlutterSecureStorage();
//       final userIdStr = await storage.read(key: 'userId');

//       print('Retrieved userIdStr: $userIdStr'); // Add this log

//       if (userIdStr == null || userIdStr.isEmpty) {
//         throw 'User ID is not stored or is empty';
//       }

//       final userId = int.tryParse(userIdStr);
//       if (userId == null) {
//         throw 'Failed to parse user ID as an integer';
//       }

//       final employeeService = EmployeeService();
//       final employees =
//           await employeeService.getEmployeeForLoggedInUser(userId);

//       setState(() {
//         employee = employees.isNotEmpty ? employees.first : null;
//         isLoading = false;
//       });
//     } catch (e) {
//       print('Error fetching employee data: $e');
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: lightBackgroundColor,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(90.0),
//         child: AppBar(
//           centerTitle: true,
//           title: Padding(
//             padding: const EdgeInsets.only(top: 20.0),
//             child: Text(
//               'Profile',
//               style: whiteTextStyle.copyWith(
//                 fontSize: 16,
//                 fontWeight: semibold,
//                 letterSpacing: 1,
//               ),
//             ),
//           ),
//           automaticallyImplyLeading: false,
//           backgroundColor: primaryColor,
//           elevation: 0,
//           shape: const RoundedRectangleBorder(
//             borderRadius: BorderRadius.vertical(
//               bottom: Radius.circular(40),
//             ),
//           ),
//         ),
//       ),
//       body: detail(context),
//     );
//   }

//   Widget detail(BuildContext context) {
//     return Center(
//       child: Padding(
//         padding: const EdgeInsets.only(
//           left: 20,
//           right: 20,
//           top: 40,
//         ),
//         child: Column(
//           children: [
//             Container(
//               width: 100,
//               height: 100,
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//                 image: DecorationImage(
//                   image: AssetImage('assets/avatar.png'),
//                   fit: BoxFit.cover,
//                 ),
//               ),
//             ),
//             const SizedBox(
//               height: 14,
//             ),
//             isLoading
//                 ? const CircularProgressIndicator()
//                 : Text(
//                     employee != null
//                         ? '${employee!.firstname} ${employee!.lastname}'
//                         : 'Employee not found',
//                     style: blackTextStyle.copyWith(
//                       fontSize: 18,
//                       fontWeight: semibold,
//                     ),
//                   ),
//             const SizedBox(
//               height: 7,
//             ),
//             Text(
//               employee != null ? 'Software Engineer' : 'No Position Available',
//               style: secondaryTextStyle.copyWith(
//                 fontSize: 14,
//                 fontWeight: semibold,
//               ),
//             ),
//             const SizedBox(
//               height: 40,
//             ),
//             Container(
//               decoration: BoxDecoration(
//                 color: whiteColor,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   MenuItem(
//                     icon: "assets/ic_user.svg",
//                     title: "Account",
//                     onTap: () {
//                       if (employee != null) {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) =>
//                                 AccountInfoPage(employee: employee!),
//                           ),
//                         );
//                       }
//                     },
//                   ),
//                   MenuItem(
//                     icon: "assets/ic_gear.svg",
//                     title: "Setting",
//                     onTap: () {
//                       print("Settings tapped");
//                     },
//                   ),
//                   MenuItem(
//                     icon: "assets/ic_paper.svg",
//                     title: "Privacy and Policy",
//                     onTap: () {
//                       print("Privacy and Policy tapped");
//                     },
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(
//               height: 16,
//             ),
//             Container(
//               decoration: BoxDecoration(
//                 color: whiteColor,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: ElevatedButton(
//                 onPressed: () {
//                   showModalBottomSheet<void>(
//                     context: context,
//                     backgroundColor: Colors.transparent,
//                     builder: (BuildContext context) {
//                       return Container(
//                         height: 200,
//                         decoration: BoxDecoration(
//                           color: whiteColor,
//                           borderRadius: const BorderRadius.only(
//                             topLeft: Radius.circular(50),
//                             topRight: Radius.circular(50),
//                           ),
//                         ),
//                         child: Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: <Widget>[
//                               Text(
//                                 'Logout',
//                                 style: blackTextStyle.copyWith(
//                                   fontSize: 18,
//                                   fontWeight: semibold,
//                                 ),
//                               ),
//                               const SizedBox(height: 24),
//                               const Text('Are you sure want to logout?'),
//                               const SizedBox(height: 24),
//                               CustomFilledButton(
//                                 title: "Logout",
//                                 color: dangerColor,
//                                 onPressed: () {
//                                   Navigator.pushNamedAndRemoveUntil(
//                                       context, '/sign-in', (route) => false);
//                                 },
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//                 style: ElevatedButton.styleFrom(
//                   padding: EdgeInsets.zero,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   shadowColor: Colors.transparent,
//                   backgroundColor: Colors.transparent,
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SvgPicture.asset(
//                       'assets/ic_logout.svg',
//                       width: 24,
//                     ),
//                     const SizedBox(width: 14),
//                     Text(
//                       "Logout",
//                       style: dangerTextStyle.copyWith(
//                         fontSize: 14,
//                         fontWeight: semibold,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
