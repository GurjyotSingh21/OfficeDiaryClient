import 'dart:ui';

class StatusCardData {
  final String title;
  final int count;
  final Color color;
  final List<String> userImageUrls;

  StatusCardData({
    required this.title,
    required this.count,
    required this.color,
    required this.userImageUrls,
  });
}
