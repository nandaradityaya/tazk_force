// import 'package:flutter/material.dart';
// import 'package:tazk_force/shared/theme.dart';
// import 'package:tazk_force/ui/widgets/card_team.dart';
// import 'package:tazk_force/ui/widgets/forms.dart';
// import 'package:tazk_force/ui/widgets/title_menu.dart';

// class MyTeamPage extends StatelessWidget {
//   const MyTeamPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     Widget body() {
//       return ListView(
//         padding: const EdgeInsets.symmetric(
//           horizontal: 24,
//         ),
//         children: [
//           const SizedBox(
//             height: 30,
//           ),
//           const TitleMenu(
//             title: 'Search',
//           ),
//           const SearchFormField(
//             title: 'by name',
//             isShowTitle: false,
//             maginTextToBox: 14,
//             hint: 'by username',
//           ),
//           myTeam(context),
//           // buildResults(context),
//         ],
//       );
//     }

//     return Scaffold(
//       backgroundColor: lightBackgroundColor,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(90.0),
//         child: AppBar(
//           centerTitle: true,
//           title: Padding(
//             padding: const EdgeInsets.only(top: 20.0),
//             child: Text(
//               'Team',
//               style: whiteTextStyle.copyWith(
//                 fontSize: 16,
//                 fontWeight: semibold,
//                 letterSpacing: 1,
//               ),
//             ),
//           ),
//           leading: Padding(
//             padding: const EdgeInsets.only(top: 20.0),
//             child: IconButton(
//               icon: const Icon(Icons.arrow_back_ios),
//               color: whiteColor,
//               iconSize: 14,
//               onPressed: () {
//                 Navigator.pop(context);
//               },
//             ),
//           ),
//           backgroundColor: primaryColor,
//           elevation: 0,
//           shape: const RoundedRectangleBorder(
//             borderRadius: BorderRadius.vertical(
//               bottom: Radius.circular(40),
//             ),
//           ),
//         ),
//       ),
//       body: body(),
//     );
//   }
// }

// Widget myTeam(BuildContext context) {
//   return Container(
//     margin: const EdgeInsets.only(
//       top: 40,
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const TitleMenu(title: 'My Team'),
//         const SizedBox(
//           height: 14,
//         ),
//         CardTeam(
//             imageUrl: 'assets/avatar.png',
//             backgroundBadge: lightSuccess,
//             textBadge: 'On Work',
//             colorTextBadge: successTextStyle,
//             name: 'Elsa Shakira',
//             jobTitle: 'UI/UX Designer',
//             onTap: () {
//               Navigator.pushNamed(context, '/team-detail');
//             }),
//         CardTeam(
//             imageUrl: 'assets/avatar.png',
//             backgroundBadge: lightWarning,
//             textBadge: 'Leave',
//             colorTextBadge: warningTextStyle,
//             name: 'Elsa Shakira',
//             jobTitle: 'UI/UX Designer',
//             onTap: () {
//               Navigator.pushNamed(context, '/team-detail');
//             }),
//         CardTeam(
//           imageUrl: 'assets/avatar.png',
//           backgroundBadge: lightDanger,
//           textBadge: 'Absent',
//           colorTextBadge: dangerTextStyle,
//           name: 'Elsa Shakira',
//           jobTitle: 'UI/UX Designer',
//           onTap: () {
//             Navigator.pushNamed(context, '/team-detail');
//           },
//         ),
//         CardTeam(
//           imageUrl: 'assets/avatar.png',
//           backgroundBadge: lightSuccess,
//           textBadge: 'On Work',
//           colorTextBadge: successTextStyle,
//           name: 'Elsa Shakira',
//           jobTitle: 'UI/UX Designer',
//           onTap: () {
//             Navigator.pushNamed(context, '/team-detail');
//           },
//         ),
//         CardTeam(
//           imageUrl: 'assets/avatar.png',
//           backgroundBadge: lightSuccess,
//           textBadge: 'On Work',
//           colorTextBadge: successTextStyle,
//           name: 'Elsa Shakira',
//           jobTitle: 'UI/UX Designer',
//           onTap: () {
//             Navigator.pushNamed(context, '/team-detail');
//           },
//         ),
//         CardTeam(
//           imageUrl: 'assets/avatar.png',
//           backgroundBadge: lightSuccess,
//           textBadge: 'On Work',
//           colorTextBadge: successTextStyle,
//           name: 'Elsa Shakira',
//           jobTitle: 'UI/UX Designer',
//           onTap: () {
//             Navigator.pushNamed(context, '/team-detail');
//           },
//         ),
//       ],
//     ),
//   );
// }
