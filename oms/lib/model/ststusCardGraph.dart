import 'package:flutter/material.dart';

class StatsCardGraphData {
  final IconData icon;
  final String title;
  final String subtitle;
  final String percentage;
  final Color color;
  final List<double> dataPoints;

  StatsCardGraphData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.percentage,
    required this.color,
    required this.dataPoints,
  });
}