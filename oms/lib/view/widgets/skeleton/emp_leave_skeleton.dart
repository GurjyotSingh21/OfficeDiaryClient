import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

Widget _shimmer({required BuildContext context, required Widget child}) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;

  return Shimmer.fromColors(
    baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
    highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
    child: child,
  );
}

class _ShimmerBox extends StatelessWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
  });

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return _shimmer(
      context: context,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }
}

class _ShimmerStatCard extends StatelessWidget {
  const _ShimmerStatCard({
    required this.title,
    required this.dotColor,
    required this.context,
  });

  final String title;
  final Color dotColor;
  final BuildContext context;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, size: 12, color: dotColor),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _ShimmerBox(width: 32, height: 20),
              const SizedBox(height: 2),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.textTheme.bodyMedium?.color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LeaveStatsSkeleton extends StatelessWidget {
  const LeaveStatsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.3),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Total Leave",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.bodyLarge!.color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Period January 1st - December 31st",
              style: TextStyle(
                fontSize: 12,
                color: theme.textTheme.bodyMedium!.color,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ShimmerStatCard(
                    title: "Available",
                    dotColor: Colors.green,
                    context: context,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _ShimmerStatCard(
                    title: "Leave Used",
                    dotColor: Colors.orange,
                    context: context,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LeaveHistorySkeletonItem extends StatelessWidget {
  const LeaveHistorySkeletonItem({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBox(width: 120, height: 18),
            SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _ShimmerBox(width: 80, height: 16)),
                Spacer(),
                _ShimmerBox(width: 60, height: 16),
              ],
            ),
            SizedBox(height: 12),
            _ShimmerBox(width: 90, height: 16),
          ],
        ),
      ),
    );
  }
}

class LeaveHistorySkeletonList extends StatelessWidget {
  const LeaveHistorySkeletonList({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: itemCount,
      itemBuilder: (_, _) => const LeaveHistorySkeletonItem(),
    );
  }
}