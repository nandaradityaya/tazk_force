class DashboardManagementModel {
  final int totalEmployee;
  final int totalCheckIn;
  final int totalOnTimeIn;
  final int totalOnTimeOut;
  final int totalEarlyOut;
  final int totalActivity;
  final int totalEmployeeActivity;
  final int totalCuti;
  final int totalIjin;
  final int totalLembur;
  final int totalWoOpen;
  final int totalWoClose;
  final int totalWoProgress;
  final int totalWoOnTime;
  final int totalWoOverdue;

  DashboardManagementModel({
    required this.totalEmployee,
    required this.totalCheckIn,
    required this.totalOnTimeIn,
    required this.totalOnTimeOut,
    required this.totalEarlyOut,
    required this.totalActivity,
    required this.totalEmployeeActivity,
    required this.totalCuti,
    required this.totalIjin,
    required this.totalLembur,
    required this.totalWoOpen,
    required this.totalWoClose,
    required this.totalWoProgress,
    required this.totalWoOnTime,
    required this.totalWoOverdue,
  });

  factory DashboardManagementModel.fromJson(Map<String, dynamic> json) {
    return DashboardManagementModel(
      totalEmployee: json['totalEmployee'] ?? 0,
      totalCheckIn: json['totalCheckIn'] ?? 0,
      totalOnTimeIn: json['totalOnTimeIn'] ?? 0,
      totalOnTimeOut: json['totalOnTimeOut'] ?? 0,
      totalEarlyOut: json['totalEarlyOut'] ?? 0,
      totalActivity: json['totalActivity'] ?? 0,
      totalEmployeeActivity: json['totalEmployeeActivity'] ?? 0,
      totalCuti: json['totalCuti'] ?? 0,
      totalIjin: json['totalIjin'] ?? 0,
      totalLembur: json['totalLembur'] ?? 0,
      totalWoOpen: json['totalWoOpen'] ?? 0,
      totalWoClose: json['totalWoClose'] ?? 0,
      totalWoProgress: json['totalWoProgress'] ?? 0,
      totalWoOnTime: json['totalWoOnTime'] ?? 0,
      totalWoOverdue: json['totalWoOverdue'] ?? 0,
    );
  }
}
