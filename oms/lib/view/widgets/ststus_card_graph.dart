// import 'dart:math' as math;
// import 'package:flutter/material.dart';

// class StatsCardGraph extends StatelessWidget {
//   final IconData icon;
//   final String title;
//   final String subtitle;
//   final String percentage;
//   final Color color;
//   final List<double> dataPoints;

//   const StatsCardGraph({
//     super.key,
//     required this.icon,
//     required this.title,
//     required this.subtitle,
//     required this.percentage,
//     required this.color,
//     required this.dataPoints,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Container(
//       padding: const EdgeInsets.all(16.0),
//       decoration: BoxDecoration(
//         color: theme.cardColor,
//         borderRadius: BorderRadius.circular(12.0),
//         border: Border.all(color: theme.dividerColor, width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: theme.shadowColor.withOpacity(0.1),
//             spreadRadius: 2,
//             blurRadius: 5,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: theme.colorScheme.surfaceVariant, // 👈 neutral bg
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   icon,
//                   color: theme.iconTheme.color, // 👈 adapts
//                 ),
//               ),
//               Expanded(
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     Expanded(
//                       child: SizedBox(
//                         height: 30,
//                         child: Sparkline(data: dataPoints, color: color),
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     Text(
//                       percentage,
//                       style: theme.textTheme.bodyMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 16,
//                         color: color,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 title,
//                 style: theme.textTheme.titleMedium?.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 subtitle,
//                 style: theme.textTheme.bodySmall?.copyWith(
//                   color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
//                 ),
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Interactive Sparkline chart widget
// class Sparkline extends StatefulWidget {
//   final List<double> data;
//   final Color color;

//   const Sparkline({super.key, required this.data, required this.color});

//   @override
//   State<Sparkline> createState() => _SparklineState();
// }

// class _SparklineState extends State<Sparkline> {
//   int? _selectedIndex;

//   void _updateSelectedIndex(Offset localPosition, double width) {
//     if (widget.data.length < 2) return;
//     final double xStep = width / (widget.data.length - 1);
//     final int index = (localPosition.dx / xStep).round();
//     setState(() {
//       _selectedIndex = index.clamp(0, widget.data.length - 1);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTapDown: (details) =>
//           _updateSelectedIndex(details.localPosition, context.size!.width),
//       onHorizontalDragStart: (details) =>
//           _updateSelectedIndex(details.localPosition, context.size!.width),
//       onHorizontalDragUpdate: (details) =>
//           _updateSelectedIndex(details.localPosition, context.size!.width),
//       onTapUp: (_) => setState(() => _selectedIndex = null),
//       onHorizontalDragEnd: (_) => setState(() => _selectedIndex = null),
//       onPanEnd: (_) => setState(() => _selectedIndex = null),
//       // child: CustomPaint(
//       //   painter: _SparklinePainter(
//       //     widget.data,
//       //     widget.color,
//       //     Theme.of(context),
//       //     selectedIndex: _selectedIndex,
//       //   ),
//       //   child: Container(),
//       // ),
//     );
//   }
// }

// // Custom painter for the Sparkline chart and tooltip
// class _SparklinePainter extends CustomPainter {
//   final List<double> data;
//   final Color color;
//   final int? selectedIndex;
//   final ThemeData theme;

//   _SparklinePainter(this.data, this.color, this.theme, {this.selectedIndex});

//   @override
//   void paint(Canvas canvas, Size size) {
//     if (data.length < 2) return;

//     final paint = Paint()
//       ..color = color
//       ..strokeWidth = 2.0
//       ..style = PaintingStyle.stroke
//       ..strokeCap = StrokeCap.round;

//     final path = Path();
//     final maxVal = data.reduce(math.max);
//     final minVal = data.reduce(math.min);
//     final range = maxVal - minVal;
//     final xStep = size.width / (data.length - 1);

//     for (int i = 0; i < data.length; i++) {
//       final x = i * xStep;
//       final y =
//           size.height -
//           ((data[i] - minVal) /
//               (range.toDouble().isFinite && range != 0 ? range : 1) *
//               size.height);

//       if (i == 0) {
//         path.moveTo(x, y);
//       } else {
//         path.lineTo(x, y);
//       }
//     }
//     canvas.drawPath(path, paint);

//     // Draw the tooltip if an index is selected
//     if (selectedIndex != null && selectedIndex! < data.length) {
//       final selectedX = selectedIndex! * xStep;
//       final selectedY =
//           size.height -
//           ((data[selectedIndex!] - minVal) /
//               (range.toDouble().isFinite && range != 0 ? range : 1) *
//               size.height);

//       final circlePaint = Paint()..color = color;
//       canvas.drawCircle(Offset(selectedX, selectedY), 4.0, circlePaint);

//       final textSpan = TextSpan(
//         text: data[selectedIndex!].toStringAsFixed(1),
//         style: TextStyle(
//           color: theme.textTheme.bodySmall?.color,
//           fontSize: 12,
//           fontWeight: FontWeight.bold,
//         ),
//       );
//       final textPainter = TextPainter(
//         text: textSpan,
//         textAlign: TextAlign.center,
//         textDirection: TextDirection.ltr,
//       );
//       textPainter.layout();

//       final textOffset = Offset(
//         selectedX - (textPainter.width / 2),
//         selectedY - textPainter.height - 8,
//       );
//       textPainter.paint(canvas, textOffset);
//     }
//   }

//   @override
//   bool shouldRepaint(covariant _SparklinePainter oldDelegate) {
//     return oldDelegate.selectedIndex != selectedIndex ||
//         oldDelegate.data != data ||
//         oldDelegate.color != color;
//   }
// }





import 'package:flutter/material.dart';

class StatsCardGraph extends StatelessWidget {
  // final IconData icon;
  final String image;
  final String title;
  final String subtitle;
  final String percentage;
  final Color color;

  const StatsCardGraph({
    super.key,
    // required this.icon,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.percentage,
    required this.color, 
    // required String image,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 70,
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: theme.dividerColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top row: icon + percentage
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.only(top: 8,left: 8,right: 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  image,
                  color: theme.iconTheme.color,
                ),
              ),
              Text(
                percentage,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: color,
                ),
              ),
            ],
          ),

          // Bottom row: title + subtitle
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
