import 'package:flutter/material.dart';

class StatsCardGraphData {
  final String image;
  final String title;
  final String subtitle;
  final String percentage;
  final Color color;
  final List<double> dataPoints;

  StatsCardGraphData({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.percentage,
    required this.color,
    required this.dataPoints,
  });
}
