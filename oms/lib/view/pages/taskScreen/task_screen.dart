import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/task/task_bloc.dart';
import 'package:oms/blocs/employee_name_cache/employee_name_cache_bloc.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/widgets/task_status_card.dart';
import 'package:oms/view/widgets/task_item_card.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final TextEditingController _searchController = TextEditingController();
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
    _searchController.dispose();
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
            // tooltip: "More",
            // icon: Icon(
            //   authState.userRole == 'developer' ||
            //           authState.userRole == 'ui-ux designer'
            //       ? Icons.note_rounded
            //       : Icons.more_vert,
            // ),
            // onPressed: () {
            //   final role = authState.userRole;
            //   role == 'developer' || role == 'ui-ux designer'
            //       ? context.goNamed(AppPath.dailyLogs)
            //       : showDialog(
            //           context: context,
            //           builder: (BuildContext context) {
            //             return AlertDialog(
            //               title: const Text('Choose an action'),
            //               content: Column(
            //                 mainAxisSize: MainAxisSize.min,
            //                 children: [
            //                   ListTile(
            //                     leading: const Icon(Icons.add),
            //                     title: const Text('Create Task'),
            //                     onTap: () {
            //                       Navigator.pop(context);
            //                       context.goNamed(AppPath.addTask);
            //                     },
            //                   ),
            //                   ListTile(
            //                     leading: const Icon(Icons.list),
            //                     title: const Text('View Daily Logs'),
            //                     onTap: () {
            //                       Navigator.pop(context);
            //                       context.goNamed(AppPath.dailyLogs);
            //                     },
            //                   ),
            //                 ],
            //               ),
            //             );
            //           },
            //         );
            // },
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
              child: const Icon(Icons.add),
            ),
      body: BlocConsumer<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskActionSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is TaskError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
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

                      if (taskList.isEmpty) {
                        return Center(child: Text("No $status tasks"));
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.only(top: 8),
                        itemCount: taskList.length,
                        itemBuilder: (context, index) {
                          final task = taskList[index];

                          return BlocBuilder<
                            EmployeeNameCacheBloc,
                            EmployeeNameCacheState
                          >(
                            builder: (context, empState) {
                              final assignedById =
                                  task['assigned_by'] ??
                                  int.tryParse('${task['assigned_by']}') ??
                                  0;
                              final assignedToId =
                                  task['assigned_to'] ??
                                  int.tryParse('${task['assigned_to']}') ??
                                  0;

                              // Try to fetch from cache
                              final assignedByName =
                                  empState.names[assignedById];
                              final assignedToName =
                                  empState.names[assignedToId];

                              // If any name missing → trigger background fetch
                              if (assignedByName == null ||
                                  assignedToName == null) {
                                context.read<EmployeeNameCacheBloc>().add(
                                  LoadEmployeeNames([
                                    assignedById,
                                    assignedToId,
                                  ]),
                                );
                              }

                              return TaskItemCard(
                                title: task["title"] ?? "Untitled",
                                description:
                                    task["description"] ?? task["desc"] ?? "",
                                assignedBy: assignedByName ?? "Loading...",
                                assignedTo: assignedToName ?? "Loading...",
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
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text("Task ID not found."),
                                      ),
                                    );
                                    return;
                                  }

                                  if (role != "admin" &&
                                      task["status"] == "In-Progress") {
                                    final action =
                                        await showModalBottomSheet<String>(
                                          context: context,
                                          builder: (context) {
                                            return SafeArea(
                                              child: Wrap(
                                                children: [
                                                  ListTile(
                                                    leading: const Icon(
                                                      Icons.note_add,
                                                    ),
                                                    title: const Text(
                                                      "Submit Daily Log",
                                                    ),
                                                    onTap: () => Navigator.pop(
                                                      context,
                                                      "log",
                                                    ),
                                                  ),
                                                  ListTile(
                                                    leading: const Icon(
                                                      Icons.edit,
                                                    ),
                                                    title: const Text(
                                                      "Update Task Status",
                                                    ),
                                                    onTap: () => Navigator.pop(
                                                      context,
                                                      "status",
                                                    ),
                                                  ),
                                                  ListTile(
                                                    leading: const Icon(
                                                      Icons.close,
                                                    ),
                                                    title: const Text("Cancel"),
                                                    onTap: () => Navigator.pop(
                                                      context,
                                                      null,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        );

                                    if (action == "log") {
                                      final logController =
                                          TextEditingController();
                                      final logText = await showDialog<String>(
                                        context: context,
                                        builder: (context) {
                                          return AlertDialog(
                                            title: const Text(
                                              "Submit Daily Log",
                                            ),
                                            content: TextField(
                                              controller: logController,
                                              maxLines: 3,
                                              decoration: const InputDecoration(
                                                hintText:
                                                    "Enter what you worked on today...",
                                                border: OutlineInputBorder(),
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  null,
                                                ),
                                                child: const Text("Cancel"),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  logController.text.trim(),
                                                ),
                                                child: const Text("Submit"),
                                              ),
                                            ],
                                          );
                                        },
                                      );

                                      if (logText != null &&
                                          logText.isNotEmpty) {
                                        context.read<TaskBloc>().add(
                                          SubmitDailyLogEvent(
                                            taskId: taskId.toString(),
                                            log: logText,
                                          ),
                                        );
                                      }
                                    } else if (action == "status") {
                                      const Map<String, String>
                                      uiToBackendStatus = {
                                        "To Do": "To-Do",
                                        "In Progress": "In-Progress",
                                        "Completed": "Completed",
                                      };
                                      final currentBackendStatus =
                                          uiToBackendStatus[status] ?? status;
                                      final statuses = [
                                        "To-Do",
                                        "In-Progress",
                                        "Completed",
                                      ];

                                      final newStatus =
                                          await showDialog<String>(
                                            context: context,
                                            builder: (context) {
                                              return SimpleDialog(
                                                title: const Text(
                                                  "Move task to",
                                                ),
                                                children: statuses.map((s) {
                                                  final isCurrent =
                                                      s == currentBackendStatus;
                                                  return SimpleDialogOption(
                                                    onPressed: isCurrent
                                                        ? null
                                                        : () => Navigator.pop(
                                                            context,
                                                            s,
                                                          ),
                                                    child: Row(
                                                      children: [
                                                        Text(
                                                          s,
                                                          style: TextStyle(
                                                            color: isCurrent
                                                                ? Colors.grey
                                                                : null,
                                                            fontStyle: isCurrent
                                                                ? FontStyle
                                                                      .italic
                                                                : FontStyle
                                                                      .normal,
                                                          ),
                                                        ),
                                                        if (isCurrent)
                                                          const Padding(
                                                            padding:
                                                                EdgeInsets.only(
                                                                  left: 8,
                                                                ),
                                                            child: Icon(
                                                              Icons.check,
                                                              size: 16,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                          ),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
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
                                                      Navigator.pop(
                                                        context,
                                                        false,
                                                      ),
                                                  child: const Text("Cancel"),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        true,
                                                      ),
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
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true) {
                                      context.read<TaskBloc>().add(
                                        DeleteTaskEvent(taskId: taskId),
                                      );
                                    }
                                  } else {
                                    // non-admin, not-in-progress branch (same status update)
                                    const Map<String, String>
                                    uiToBackendStatus = {
                                      "To Do": "To-Do",
                                      "In Progress": "In-Progress",
                                      "Completed": "Completed",
                                    };
                                    final currentBackendStatus =
                                        uiToBackendStatus[status] ?? status;
                                    final statuses = [
                                      "To-Do",
                                      "In-Progress",
                                      "Completed",
                                    ];

                                    final newStatus = await showDialog<String>(
                                      context: context,
                                      builder: (context) {
                                        return SimpleDialog(
                                          title: const Text("Move task to"),
                                          children: statuses.map((s) {
                                            final isCurrent =
                                                s == currentBackendStatus;
                                            return SimpleDialogOption(
                                              onPressed: isCurrent
                                                  ? null
                                                  : () => Navigator.pop(
                                                      context,
                                                      s,
                                                    ),
                                              child: Row(
                                                children: [
                                                  Text(
                                                    s,
                                                    style: TextStyle(
                                                      color: isCurrent
                                                          ? Colors.grey
                                                          : null,
                                                      fontStyle: isCurrent
                                                          ? FontStyle.italic
                                                          : FontStyle.normal,
                                                    ),
                                                  ),
                                                  if (isCurrent)
                                                    const Padding(
                                                      padding: EdgeInsets.only(
                                                        left: 8,
                                                      ),
                                                      child: Icon(
                                                        Icons.check,
                                                        size: 16,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            );
                                          }).toList(),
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
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  false,
                                                ),
                                                child: const Text("Cancel"),
                                              ),
                                              ElevatedButton(
                                                onPressed: () => Navigator.pop(
                                                  context,
                                                  true,
                                                ),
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
}
