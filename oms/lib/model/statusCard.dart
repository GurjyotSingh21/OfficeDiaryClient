import 'dart:ui';

class StatusCardData {
  final String title;
  final int count;
  final Color color;
  final List<String> userNames;
  final List<String> userProfile;

  StatusCardData({
    required this.title,
    required this.count,
    required this.color,
    required this.userNames,
    required this.userProfile,
  });
}
