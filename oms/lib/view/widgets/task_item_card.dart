import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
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
        return Colors.red.shade600;
      case "medium":
        return Colors.orange.shade600;
      case "low":
        return Colors.green.shade600;
      default:
        return Theme.of(context).colorScheme.primary;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('MMM d, yyyy').format(date);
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
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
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
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                        color: theme.colorScheme.onSurface,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      priority,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: color,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: onMenuTap,
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        role == 'admin' || assignedById.toString() == userId
                            ? Icons.delete_outline
                            : Icons.more_vert,
                        size: 20,
                        color:
                            role == 'admin' || assignedById.toString() == userId
                            ? Colors.red.shade400
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  fontSize: 14,
                  height: 1.4,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (assignedBy.isNotEmpty)
                        Text(
                          "Assigned By: $assignedBy",
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.8,
                            ),
                            fontSize: 12,
                          ),
                        ),
                      if (assignedTo.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "Assigned To: $assignedTo",
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.8,
                              ),
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Text(
                    completedAt != null
                        ? "Completed: ${_formatDate(completedAt)}"
                        : dueDate != null
                        ? "Due: ${_formatDate(dueDate)}"
                        : "",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
