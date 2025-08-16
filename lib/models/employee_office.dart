class EmployeeOffice {
  final String name;
  final String latitude;
  final String longitude;
  final int radius;

  EmployeeOffice({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
  });

  factory EmployeeOffice.fromJson(Map<String, dynamic> json) {
    return EmployeeOffice(
      name: json['name'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      radius: json['radius'] ?? 0,
    );
  }

  static List<EmployeeOffice> fromJsonList(List<dynamic> jsonList) {
    return jsonList.map((e) => EmployeeOffice.fromJson(e)).toList();
  }
}
