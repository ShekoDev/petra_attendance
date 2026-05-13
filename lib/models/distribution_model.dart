class SiteDistribution {
  final String siteName;
  final String engineerName;
  final String carNumber;
  final String driverName;
  final String departureTime;
  final String area;
  final List<EmployeeAssignment> assignments;

  SiteDistribution({
    required this.siteName,
    required this.engineerName,
    required this.carNumber,
    required this.driverName,
    required this.departureTime,
    required this.area,
    required this.assignments,
  });
}

class EmployeeAssignment {
  final String name;
  final String jobTitle;
  final bool isVip; // To highlight "معلم" for example

  EmployeeAssignment({
    required this.name,
    required this.jobTitle,
    this.isVip = false,
  });
}
