class DashboardModel {
  final int countLeave;
  final int countOvertimes;
  final int countApproval;

  DashboardModel({
    required this.countLeave,
    required this.countOvertimes,
    required this.countApproval,
  });

  // Factory method untuk parsing JSON ke model
  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      countLeave: json['count_leave'],
      countOvertimes: json['count_overtimes'],
      countApproval: json['count_approval'],
    );
  }
}
