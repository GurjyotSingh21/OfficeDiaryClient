import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class EmployeeSkeletonItem extends StatelessWidget {
  const EmployeeSkeletonItem({super.key});

  static Widget shimmerBuilder({
    required BuildContext context,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Shimmer.fromColors(
      baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
      highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(8),

        // ---------- Avatar ----------
        leading: shimmerBuilder(
          context: context,
          child: const CircleAvatar(radius: 28, backgroundColor: Colors.white),
        ),

        // ---------- Title ----------
        title: shimmerBuilder(
          context: context,
          child: Container(
            height: 16,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),

        // ---------- Subtitle ----------
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: shimmerBuilder(
            context: context,
            child: Container(
              height: 12,
              width: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),

        // ---------- Trailing actions (admin only) ----------
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(
            3, // Call, WhatsApp, More
            (_) => Padding(
              padding: const EdgeInsets.only(left: 8),
              child: shimmerBuilder(
                context: context,
                child: const CircleAvatar(
                  radius: 14,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
