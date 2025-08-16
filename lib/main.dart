import 'dart:math';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:tazk_force/api/firebase_api.dart';
import 'package:tazk_force/blocs/auth/auth_bloc.dart';
import 'package:tazk_force/blocs/dashboard_management/dashboard_management_bloc.dart';
import 'package:tazk_force/blocs/leave/leave_bloc.dart';
import 'package:tazk_force/blocs/overtime/overtime_bloc.dart';
import 'package:tazk_force/blocs/payroll/payroll_bloc.dart';
import 'package:tazk_force/blocs/payroll_detail/payroll_detail_bloc.dart';
import 'package:tazk_force/blocs/reimbursement/reimbursement_bloc.dart';
import 'package:tazk_force/blocs/task/task_bloc.dart';
import 'package:tazk_force/blocs/work_order/work_order_bloc.dart';
import 'package:tazk_force/services/dashboard_service.dart';
import 'package:tazk_force/services/leave_service.dart';
import 'package:tazk_force/services/overtime_service.dart';
import 'package:tazk_force/services/payroll_detail_service.dart';
import 'package:tazk_force/services/payroll_service.dart';
// import 'package:tazk_force/services/reimbursement_service.dart';
import 'package:tazk_force/services/task_service.dart';
import 'package:tazk_force/services/work_order_service.dart';
import 'package:tazk_force/shared/android_id.dart';
import 'package:tazk_force/shared/theme_provider.dart';
import 'package:tazk_force/ui/pages/absence/absence_page.dart';
import 'package:tazk_force/ui/pages/absence/camera_page.dart';
import 'package:tazk_force/ui/pages/absence/check_point_page.dart';
import 'package:tazk_force/ui/pages/activity/activity_finished_page.dart';
import 'package:tazk_force/ui/pages/activity/add_new_activity_page.dart';
import 'package:tazk_force/ui/pages/activity/check_activity_page.dart';
import 'package:tazk_force/ui/pages/announcement/announcement_page.dart';
import 'package:tazk_force/ui/pages/birthday/birthday_page.dart';
import 'package:tazk_force/ui/pages/dashboard/dashboard_page.dart';
import 'package:tazk_force/ui/pages/leave/apply_leave.dart';
import 'package:tazk_force/ui/pages/leave/apply_leave_success.dart';
import 'package:tazk_force/ui/pages/approval/approval_page.dart';
import 'package:tazk_force/ui/pages/approval/approval_success_page.dart';
import 'package:tazk_force/ui/pages/approval/bsuiness_trip_approval_page.dart';
import 'package:tazk_force/ui/pages/approval/business_trip_detail_approval_page.dart';
import 'package:tazk_force/ui/pages/attendance_history/attendance_history_page.dart';
import 'package:tazk_force/ui/pages/business_trip/apply_business_trip.dart';
import 'package:tazk_force/ui/pages/business_trip/apply_business_trip_success.dart';
import 'package:tazk_force/ui/pages/business_trip/business_trip_detail_page.dart';
import 'package:tazk_force/ui/pages/business_trip/business_trip_page.dart';
import 'package:tazk_force/ui/pages/leave/leave_page.dart';
import 'package:tazk_force/ui/pages/main/activity_page.dart';
import 'package:tazk_force/ui/pages/main/main_page.dart';
import 'package:tazk_force/ui/pages/notification/notification_page.dart';
import 'package:tazk_force/ui/pages/profile/action_success.dart';
import 'package:tazk_force/ui/pages/profile/change_password_page.dart';
import 'package:tazk_force/ui/pages/profile/privacy_policy_page.dart';
import 'package:tazk_force/ui/pages/profile/setting_page.dart';
// import 'package:tazk_force/ui/pages/team/my_team_page.dart';
import 'package:tazk_force/ui/pages/overtime/apply_overtime.dart';
import 'package:tazk_force/ui/pages/overtime/apply_overtime_success.dart';
import 'package:tazk_force/ui/pages/overtime/overtime_page.dart';
import 'package:tazk_force/ui/pages/payroll/payroll_page.dart';
import 'package:tazk_force/ui/pages/profile/update_photo_profile.dart';
import 'package:tazk_force/ui/pages/reimbursement/add_new_reimbursement_page.dart';
import 'package:tazk_force/ui/pages/reimbursement/apply_reimbursement_success.dart';
import 'package:tazk_force/ui/pages/reimbursement/reimbursement_page.dart';
import 'package:tazk_force/ui/pages/screentest/test_page.dart';
import 'package:tazk_force/ui/pages/sign_in_page.dart';
import 'package:tazk_force/ui/pages/splash_page.dart';
import 'package:tazk_force/ui/pages/team/team_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:tazk_force/ui/pages/workorder/add_comment_workorder_page.dart';
import 'package:tazk_force/ui/pages/workorder/add_workorder_page.dart';
// import 'package:tazk_force/ui/pages/workorder/workorder_detail_page.dart';
// import 'package:tazk_force/ui/pages/workorder/workorder_page.dart';
// ignore: depend_on_referenced_packages
import 'package:provider/provider.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await FirebaseApi().initNotifications();
  String deviceId = await callNativeMethod();

  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: MyApp(deviceId: deviceId),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String deviceId;

  const MyApp({super.key, required this.deviceId});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AuthBloc()..add(AuthGetCurrentUser()),
        ),
        BlocProvider(
          create: (context) => TaskBloc(TaskService()), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) =>
              LeaveBloc(LeaveService()), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) =>
              OvertimeBloc(OvertimeService()), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) =>
              PayrollBloc(PayrollService()), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) => PayrollDetailBloc(
              PayrollDetailService()), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) =>
              WorkOrderBloc(WorkOrderService()), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) => ReimbursementBloc(), // Inisialisasi TaskBloc
        ),
        BlocProvider(
          create: (context) => DashboardManagementBloc(
              DashboardService()), // Inisialisasi TaskBloc
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        // home: SplashPage(),
        // set theme for whole app
        theme: themeProvider.currentTheme,
        navigatorKey: navigatorKey,
        routes: {
          '/': (context) => const SplashPage(),
          '/sign-in': (context) => const SignInPage(),
          '/home': (context) => const MainPage(),
          '/camera-absence': (context) => const CameraAbsencePage(),
          '/absence': (context) => const AbsencePage(),
          '/leave': (context) => const LeavePage(),
          // '/leave-detail': (context) => const LeaveDetailPage(),
          '/apply-leave': (context) => const ApplyLeave(),
          '/apply-leave-success': (context) => const ApplyLeaveSuccess(),
          // '/team': (context) => const MyTeamPage(),
          '/team-detail': (context) => const TeamDetailPage(),
          '/overtime': (context) => const OvertimePage(),
          // '/overtime-detail': (context) => const OvertimeDetailPage(),
          '/apply-overtime': (context) => const ApplyOvertime(),
          '/apply-overtime-success': (context) => const ApplyOvertimeSuccess(),
          '/payroll': (context) => const PayrollPage(),
          // '/payroll-detail': (context) => const PayrollDetailPage(),
          '/business-trip': (context) => const BusinessTripPage(),
          '/business-trip-detail': (context) => const BusinessTripDetailPage(),
          '/apply-business-trip': (context) => const ApplyBusinessTrip(),
          '/apply-business-trip-success': (context) =>
              const ApplyBusinessTripSuccess(),
          '/attendance-history': (context) => const AttendanceHistoryPage(),
          // '/attendance-history-detail': (context) =>
          //      AttendanceHistoryDetailPage(absence: absence),
          // '/account-info': (context) => const AccountInfoPage(),
          '/activity-page': (context) => const ActivityPage(),
          // '/activity-detail': (context) => const MyActivityPage(),
          '/add-new-task': (context) => const AddNewActivityPage(),
          '/check-activity': (context) => const CheckActivityPage(),
          '/activity-finished': (context) => const ActivityFinishedPage(),
          '/approval': (context) => const ApprovalPage(),
          // '/leave-detail-approval': (context) =>
          //     const LeaveDetailApprovalPage(),
          '/approval-success': (context) => const ApprovalSuccessPage(),
          // '/overtime-detail-approval': (context) =>
          //     const OvertimeDetailApprovalPage(),
          '/business-trip-approval': (context) =>
              const BusinessTripApprovalPage(),
          '/business-trip-detail-approval': (context) =>
              const BusinessTripDetailApprovalPage(),
          '/setting': (context) => const SettingPage(),
          '/privacy-policy': (context) => const PrivacyPolicyPage(),
          // '/workorder': (context) => const WorkorderPage(),
          // '/workorder-detail': (context) => const WorkorderDetailPage(),
          '/add-new-workorder': (context) => const AddWorkorderPage(),
          // '/add-comment-workorder': (context) =>
          //     const AddCommentWorkorderPage(),
          '/birthday': (context) => const BirthdayPage(),
          '/change-password': (context) => ChangePasswordPage(),
          '/update-photo-profile': (context) => const UpdatePhotoProfile(),
          '/action-success': (context) => const ActionSuccess(),
          '/test-page': (context) => const TestPage(),
          '/notification': (context) => const NotificationPage(),
          '/reimbursement': (context) => const ReimbursementPage(),
          '/add-new-reimbursement': (context) =>
              const AddNewReimbursementPage(),
          '/apply-reimbursement-success': (context) =>
              const ApplyReimbursementSuccess(),
          '/announcement-history': (context) => const AnnouncementPage(),
          '/check-point': (context) => const CheckPointPage(),
          '/dashboard': (context) => const DashboardPage(),
        },
      ),
    );
  }
}
