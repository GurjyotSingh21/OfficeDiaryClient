class HoursWorkedData {
  final String employeeName; // Placeholder for avatar/name
  final int hoursWorked;
  final int totalHours;

  HoursWorkedData({
    required this.employeeName,
    required this.hoursWorked,
    this.totalHours = 40, // Default total hours
  });
}
