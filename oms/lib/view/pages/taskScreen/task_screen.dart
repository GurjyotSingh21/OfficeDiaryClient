import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/task/task_bloc.dart';
import 'package:oms/blocs/employee_name_cache/employee_name_cache_bloc.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/widgets/skeleton/task_skeleton.dart';
import 'package:oms/view/widgets/task_status_card.dart';
import 'package:oms/view/widgets/task_item_card.dart';
import 'package:oms/view/widgets/submit_daily_log_dialog.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final PageController _pageController = PageController();

  bool showGrid = false;
  int _currentPage = 0;
  bool isLoadingLocal = true;
  bool? isAdmin;

  Map<String, List<Map<String, dynamic>>> tasks = {
    "To Do": [],
    "In Progress": [],
    "Completed": [],
  };

  List<Map<String, dynamic>> taskStatuses = [];

  final List<String> boardTabs = ["To Do", "In Progress", "Completed"];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthBloc>().state;
      if (authState is Authenticated) {
        isAdmin = authState.role.toLowerCase() == 'admin';
      } else {
        isAdmin = false;
      }

      // fetch tasks via bloc
      final taskBloc = context.read<TaskBloc>();
      taskBloc.add(FetchTasksEvent());
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildStatusChip(
    IconData icon,
    String label,
    Color color,
    String pathname,
  ) {
    return GestureDetector(
      onTap: () => context.goNamed(pathname),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onPrimary,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectTile(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onPrimary,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.file_copy_outlined),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          _buildStatusChip(
            Icons.access_time,
            "To-Do",
            Colors.red,
            PathName.task,
          ),
          const SizedBox(height: 8),
          _buildStatusChip(
            Icons.bar_chart,
            "In-Progress",
            Colors.orange,
            PathName.task,
          ),
          const SizedBox(height: 8),
          _buildStatusChip(
            Icons.check_circle,
            "Completed",
            Colors.green,
            PathName.task,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required bool isEnabled,
    required VoidCallback? onTap,
    bool isSelected = false,
  }) {
    return AnimatedOpacity(
      opacity: isEnabled ? 1.0 : 0.5,
      duration: const Duration(milliseconds: 200),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isEnabled
              ? () {
                  HapticFeedback.lightImpact();
                  onTap?.call();
                }
              : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isEnabled ? 0.1 : 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withValues(alpha: isEnabled ? 0.3 : 0.1),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(Icons.check, color: Colors.grey, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.read<AuthBloc>().state;
    final role = authState.userRole;

    return Scaffold(
      drawer: Drawer(
        surfaceTintColor: theme.colorScheme.primary,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Projects",
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    tooltip: "Close",
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildProjectTile("Project One"),
              _buildProjectTile("Project Two"),
              _buildProjectTile("Project Three"),
              _buildProjectTile("Project Four"),
            ],
          ),
        ),
      ),
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Tasks"),
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: "Daily Logs",
            icon: const Icon(Icons.list_alt_rounded),
            onPressed: () => context.goNamed(AppPath.dailyLogs),
          ),
        ],
      ),
      floatingActionButton: role == 'developer' || role == 'ui-ux designer'
          ? null
          : FloatingActionButton(
              onPressed: () => context.goNamed(AppPath.addTask),
              tooltip: 'Create Task',
              child: const Icon(Icons.add, color: Colors.white),
            ),
      // body: const TaskScreenSkeleton()
      body: BlocConsumer<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskActionSuccess) {
            showToast(
              context,
              "Success",
              state.message,
              ToastificationType.success,
            );
          } else if (state is TaskError) {
            showToast(
              context,
              "Error",
              state.message,
              ToastificationType.error,
            );
          }
        },
        builder: (context, state) {
          if (state is TaskLoading) {
            return const TaskScreenSkeleton();
          }

          Map<String, List<Map<String, dynamic>>> groupedTasks = tasks;
          List<Map<String, dynamic>> overview = taskStatuses;

          if (state is TaskLoaded) {
            groupedTasks = state.groupedTasks;
            // convert overview to richer objects matching your UI
            overview = [
              {
                "title": "Total Tasks",
                "count": state.statusOverview[0]["count"],
                "color": Colors.blue,
                "icon": Icons.track_changes,
              },
              {
                "title": "To-Do",
                "count": state.statusOverview[1]["count"],
                "color": Colors.red,
                "icon": Icons.access_time,
              },
              {
                "title": "In-Progress",
                "count": state.statusOverview[2]["count"],
                "color": Colors.orange,
                "icon": Icons.trending_up_sharp,
              },
              {
                "title": "Completed",
                "count": state.statusOverview[3]["count"],
                "color": Colors.green,
                "icon": Icons.verified,
              },
            ];

            final allIds = state.groupedTasks.values
                .expand((list) => list)
                .expand((task) => [task['assigned_by'], task['assigned_to']])
                .whereType<int>()
                .toSet()
                .toList();

            context.read<EmployeeNameCacheBloc>().add(
              LoadEmployeeNames(allIds),
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              final currentPage = _pageController.page?.round() ?? 0;
              if (_currentPage != currentPage) {
                setState(() => _currentPage = currentPage);
              }
            });
          }

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton.icon(
                  onPressed: () {
                    setState(() {
                      showGrid = !showGrid;
                    });
                  },
                  icon: Icon(
                    showGrid
                        ? Icons.keyboard_arrow_right
                        : Icons.keyboard_arrow_up,
                    color: theme.colorScheme.onSurface,
                  ),
                  label: Text(
                    showGrid
                        ? "Tap To Hide Task Overview"
                        : "Tap To See Task Overview",
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 20,
                    ),
                  ),
                ),

                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.5,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                    itemCount: overview.length,
                    itemBuilder: (context, index) {
                      final status = overview[index];
                      return TaskStatusCard(
                        title: status["title"],
                        count: status["count"],
                        color: status["color"],
                        icon: status["icon"],
                      );
                    },
                  ),
                  crossFadeState: showGrid
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 300),
                ),
                const Divider(height: 30),
                Text("Project Board", style: theme.textTheme.titleLarge),
                Text(
                  "Use the 3-dot menu on each task to move between columns",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Divider(height: 20),

                // Tabs
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: List.generate(boardTabs.length, (index) {
                    final tab = boardTabs[index];
                    final isSelected = _currentPage == index;
                    return GestureDetector(
                      onTap: () {
                        _pageController.animateToPage(
                          index,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? theme.colorScheme.primary
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : Colors.grey.shade400,
                          ),
                        ),
                        child: AnimatedScale(
                          scale: isSelected ? 1.1 : 1.0,
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),

                // PageView
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: boardTabs.length,
                    onPageChanged: (index) =>
                        setState(() => _currentPage = index),
                    itemBuilder: (context, index) {
                      final status = boardTabs[index];
                      final taskList = groupedTasks[status] ?? [];
                      final sortedTasks = taskList.toList()
                        ..sort((a, b) {
                          final aPriority =
                              priorityOrder[a['priority']?.toLowerCase()] ?? 3;
                          final bPriority =
                              priorityOrder[b['priority']?.toLowerCase()] ?? 3;
                          return aPriority.compareTo(bPriority);
                        });

                      if (sortedTasks.isEmpty) {
                        return Center(child: Text("No $status tasks"));
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.only(top: 8),
                        itemCount: sortedTasks.length,
                        itemBuilder: (context, index) {
                          final task = sortedTasks[index];
                          return TaskItemCard(
                            title: task["title"] ?? "Untitled",
                            description:
                                task["description"] ?? task["desc"] ?? "",
                            assignedById: task["assigned_by"],
                            assignedBy: task["assigned_by_name"],
                            assignedTo: task["assigned_to_name"],
                            priority: task["priority"] ?? "N/A",
                            dueDate: DateTime.tryParse(
                              task["due_date"] ?? task["date"] ?? "",
                            ),
                            completedAt: DateTime.tryParse(
                              task["completed_at"] ?? task["date"] ?? "",
                            ),
                            onMenuTap: () async {
                              final role = authState.userRole;
                              final taskId = task["id"] ?? task["taskId"];
                              if (taskId == null) {
                                showToast(
                                  context,
                                  "Error",
                                  "Task ID not found.",
                                  ToastificationType.error,
                                );
                                return;
                              }

                              if (role != "admin" &&
                                  task["status"] == "In-Progress") {
                                final action =
                                    await showModalBottomSheet<String>(
                                      context: context,
                                      shape: const RoundedRectangleBorder(
                                        borderRadius: BorderRadius.vertical(
                                          top: Radius.circular(16),
                                        ),
                                      ),
                                      backgroundColor:
                                          theme.colorScheme.surface,
                                      builder: (context) {
                                        return SafeArea(
                                          child: Padding(
                                            padding: const EdgeInsets.all(16),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                // Header
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      "Task Actions",
                                                      style: theme
                                                          .textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color: theme
                                                                .colorScheme
                                                                .onSurface,
                                                          ),
                                                    ),
                                                    IconButton(
                                                      icon: const Icon(
                                                        Icons.close,
                                                      ),
                                                      color: theme
                                                          .colorScheme
                                                          .onSurfaceVariant,
                                                      onPressed: () =>
                                                          Navigator.pop(
                                                            context,
                                                            null,
                                                          ),
                                                    ),
                                                  ],
                                                ),
                                                const Divider(height: 24),
                                                // Actions
                                                _buildActionButton(
                                                  context: context,
                                                  icon: Icons.note_add,
                                                  label: "Submit Daily Log",
                                                  color:
                                                      theme.colorScheme.primary,
                                                  isEnabled: true,
                                                  onTap: () => Navigator.pop(
                                                    context,
                                                    "log",
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                _buildActionButton(
                                                  context: context,
                                                  icon: Icons.edit,
                                                  label: "Update Task Status",
                                                  color: theme
                                                      .colorScheme
                                                      .secondary,
                                                  isEnabled: true,
                                                  onTap: () => Navigator.pop(
                                                    context,
                                                    "status",
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                _buildActionButton(
                                                  context: context,
                                                  icon: Icons.close,
                                                  label: "Cancel",
                                                  color:
                                                      theme.colorScheme.error,
                                                  isEnabled: true,
                                                  onTap: () => Navigator.pop(
                                                    context,
                                                    null,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    );

                                if (action == "log") {
                                  final bool submitted =
                                      await showSubmitDailyLogDialog(
                                        context: context,
                                        taskId: taskId.toString(),
                                      );
                                  if (submitted) {
                                    showToast(
                                      context,
                                      "Success",
                                      "Daily log submitted",
                                      ToastificationType.success,
                                    );
                                  }
                                  return;
                                } else if (action == "status") {
                                  const Map<String, String> uiToBackendStatus =
                                      {
                                        "To Do": "To-Do",
                                        "In Progress": "In-Progress",
                                        "Completed": "Completed",
                                      };
                                  final currentBackendStatus =
                                      uiToBackendStatus[status] ?? status;
                                  final allStatuses = [
                                    {
                                      "label": "To-Do",
                                      "icon": Icons.access_time,
                                      "color": Colors.red,
                                    },
                                    {
                                      "label": "In-Progress",
                                      "icon": Icons.trending_up_sharp,
                                      "color": Colors.orange,
                                    },
                                    {
                                      "label": "Completed",
                                      "icon": Icons.verified,
                                      "color": Colors.green,
                                    },
                                  ];
                                  final allowedTransitions = {
                                    "To-Do": ["In-Progress"],
                                    "In-Progress": ["Completed"],
                                    "Completed": [],
                                  };

                                  final nextAllowedStatuses =
                                      allowedTransitions[currentBackendStatus] ??
                                      [];

                                  final statuses = allStatuses.where((s) {
                                    final label = s["label"];
                                    return label == currentBackendStatus ||
                                        nextAllowedStatuses.contains(label);
                                  }).toList();

                                  final newStatus = await showDialog<String>(
                                    context: context,
                                    builder: (context) {
                                      return AlertDialog(
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        backgroundColor:
                                            theme.colorScheme.surface,
                                        title: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              "Move Task To",
                                              style: theme.textTheme.titleMedium
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: theme
                                                        .colorScheme
                                                        .onSurface,
                                                  ),
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.close),
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                              onPressed: () =>
                                                  Navigator.pop(context, null),
                                            ),
                                          ],
                                        ),
                                        content: SizedBox(
                                          width: double.maxFinite,
                                          child: ListView.separated(
                                            shrinkWrap: true,
                                            itemCount: statuses.length,
                                            separatorBuilder:
                                                (context, index) =>
                                                    const SizedBox(height: 8),
                                            itemBuilder: (context, index) {
                                              final s = statuses[index];
                                              final isCurrent =
                                                  s["label"] ==
                                                  currentBackendStatus;
                                              return _buildActionButton(
                                                context: context,
                                                icon: s["icon"] as IconData,
                                                label: s["label"] as String,
                                                color: s["color"] as Color,
                                                isEnabled: !isCurrent,
                                                isSelected: isCurrent,
                                                onTap: isCurrent
                                                    ? null
                                                    : () => Navigator.pop(
                                                        context,
                                                        s["label"],
                                                      ),
                                              );
                                            },
                                          ),
                                        ),
                                      );
                                    },
                                  );

                                  if (newStatus != null &&
                                      newStatus != currentBackendStatus) {
                                    if (newStatus == "Completed") {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                          title: const Text(
                                            "Confirm Completion",
                                          ),
                                          content: const Text(
                                            "Are you sure you want to mark this task as completed?",
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, false),
                                              child: const Text("Cancel"),
                                            ),
                                            ElevatedButton(
                                              onPressed: () =>
                                                  Navigator.pop(context, true),
                                              child: const Text("Confirm"),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm != true) return;
                                    }

                                    context.read<TaskBloc>().add(
                                      UpdateTaskStatusEvent(
                                        taskId: taskId,
                                        newStatus: newStatus,
                                      ),
                                    );
                                  }
                                }
                              } else if (role == "admin") {
                                // admin delete flow + update
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text("Delete Task"),
                                    content: const Text(
                                      "Are you sure you want to delete this task?",
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context, false),
                                        child: const Text("Cancel"),
                                      ),
                                      ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                        ),
                                        onPressed: () =>
                                            Navigator.pop(context, true),
                                        child: const Text(
                                          "Delete",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  context.read<TaskBloc>().add(
                                    DeleteTaskEvent(taskId: taskId.toString()),
                                  );
                                }
                              } else {
                                // non-admin, not-in-progress branch (same status update)
                                const Map<String, String> uiToBackendStatus = {
                                  "To Do": "To-Do",
                                  "In Progress": "In-Progress",
                                  "Completed": "Completed",
                                };
                                final currentBackendStatus =
                                    uiToBackendStatus[status] ?? status;
                                final allStatuses = [
                                  {
                                    "label": "To-Do",
                                    "icon": Icons.access_time,
                                    "color": Colors.red,
                                  },
                                  {
                                    "label": "In-Progress",
                                    "icon": Icons.trending_up_sharp,
                                    "color": Colors.orange,
                                  },
                                  {
                                    "label": "Completed",
                                    "icon": Icons.verified,
                                    "color": Colors.green,
                                  },
                                ];
                                final allowedTransitions = {
                                  "To-Do": ["In-Progress"],
                                  "In-Progress": ["Completed"],
                                  "Completed": [],
                                };

                                final nextAllowedStatuses =
                                    allowedTransitions[currentBackendStatus] ??
                                    [];

                                final statuses = allStatuses.where((s) {
                                  final label = s["label"];
                                  return label == currentBackendStatus ||
                                      nextAllowedStatuses.contains(label);
                                }).toList();

                                final newStatus = await showDialog<String>(
                                  context: context,
                                  builder: (context) {
                                    return AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      backgroundColor:
                                          theme.colorScheme.surface,
                                      title: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            "Move Task To",
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: theme
                                                      .colorScheme
                                                      .onSurface,
                                                ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.close),
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                            onPressed: () =>
                                                Navigator.pop(context, null),
                                          ),
                                        ],
                                      ),
                                      content: SizedBox(
                                        width: double.maxFinite,
                                        child: ListView.separated(
                                          shrinkWrap: true,
                                          itemCount: statuses.length,
                                          separatorBuilder: (context, index) =>
                                              const SizedBox(height: 8),
                                          itemBuilder: (context, index) {
                                            final s = statuses[index];
                                            final isCurrent =
                                                s["label"] ==
                                                currentBackendStatus;
                                            return _buildActionButton(
                                              context: context,
                                              icon: s["icon"] as IconData,
                                              label: s["label"] as String,
                                              color: s["color"] as Color,
                                              isEnabled: !isCurrent,
                                              isSelected: isCurrent,
                                              onTap: isCurrent
                                                  ? null
                                                  : () => Navigator.pop(
                                                      context,
                                                      s["label"],
                                                    ),
                                            );
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                );

                                if (newStatus != null &&
                                    newStatus != currentBackendStatus) {
                                  if (newStatus == "Completed") {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text("Confirm Completion"),
                                        content: const Text(
                                          "Are you sure you want to mark this task as completed?",
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context, false),
                                            child: const Text("Cancel"),
                                          ),
                                          ElevatedButton(
                                            onPressed: () =>
                                                Navigator.pop(context, true),
                                            child: const Text("Confirm"),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm != true) return;
                                  }
                                  context.read<TaskBloc>().add(
                                    UpdateTaskStatusEvent(
                                      taskId: taskId,
                                      newStatus: newStatus,
                                    ),
                                  );
                                }
                              }
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static const priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
}
