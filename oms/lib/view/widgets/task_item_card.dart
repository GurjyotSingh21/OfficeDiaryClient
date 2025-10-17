import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';

class TaskItemCard extends StatelessWidget {
  final String title;
  final int assignedById;
  final String assignedBy;
  final String assignedTo;
  final String description;
  final String priority;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final VoidCallback? onTap;
  final VoidCallback? onMenuTap;

  const TaskItemCard({
    super.key,
    required this.title,
    required this.assignedById,
    required this.assignedBy,
    required this.assignedTo,
    required this.description,
    required this.priority,
    this.dueDate,
    this.completedAt,
    this.onTap,
    this.onMenuTap,
  });

  Color _priorityColor(BuildContext context) {
    switch (priority.toLowerCase()) {
      case "high":
        return Colors.red;
      case "medium":
        return Colors.orange;
      case "low":
        return Colors.green;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _priorityColor(context);
    final authState = context.watch<AuthBloc>().state;
    final role = authState.userRole;
    final userId = authState.userId;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 160, //we can edit this based on our cards desired height.
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    priority,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  onTap: onMenuTap,
                  child: role == 'admin' || assignedById.toString() == userId
                      ? Icon(Icons.delete_outline, size: 20, color: Colors.red)
                      : Icon(Icons.more_vert, size: 20),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Description
            Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.textTheme.bodySmall?.color,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 8),
            Text(
              assignedBy.isNotEmpty ? "Assigned By:$assignedBy" : "",
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.normal,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    assignedTo.isNotEmpty ? "Assigned To:$assignedTo" : "",
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.normal,
                    ),
                  ),
                ),
                if (completedAt != null) ...{
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      "${completedAt!.year}-${completedAt!.month.toString().padLeft(2, '0')}-${completedAt!.day.toString().padLeft(2, '0')}",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ),
                }
                // Due Date
                else ...{
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Text(
                      "${dueDate!.year}-${dueDate!.month.toString().padLeft(2, '0')}-${dueDate!.day.toString().padLeft(2, '0')}",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ),
                },
              ],
            ),
          ],
        ),
      ),
    );
  }
}
