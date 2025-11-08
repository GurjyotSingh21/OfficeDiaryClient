class HoursWorkedData {
  final String employeeName; // Placeholder for avatar/name
  final double hoursWorked;
  final double totalHours;

  HoursWorkedData({
    required this.employeeName,
    required this.hoursWorked,
    this.totalHours = 40, // Default total hours
  });
}
