import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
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
  bool isLoading = true;
  bool? isAdmin;

  Map<String, List<Map<String, dynamic>>> tasks = {
    "To Do": [],
    "In Progress": [],
    "Completed": [],
  };
  final FocusNode _searchFocusNode = FocusNode();

  List<Map<String, dynamic>> taskStatuses = [];

  final List<String> boardTabs = ["To Do", "In Progress", "Completed"];

  @override
  void initState() {
    super.initState();
    _loadRole();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.unfocus();
    });
  }

  Future<String> getEmployeeById(int id) async {
    try {
      final data = await EmployeeListService().getEmployeeById(id);
      return data.name; // Already a string from the service
    } catch (e) {
      //print('Error fetching employee: $e');
      return "Unknown"; // Fallback if error occurs
    }
  }

  Future<void> _loadRole() async {
    final authState = context.read<AuthBloc>().state;

    if (authState is Authenticated) {
      setState(() {
        isAdmin = authState.role.toLowerCase() == 'admin';
      });
    } else {
      setState(() {
        isAdmin = false;
      });
    }

    await _fetchTasks(); // Wait until role is loaded before fetching
  }

  Future<void> _fetchTasks() async {
    setState(() => isLoading = true);

    try {
      Map<String, dynamic> response;
      Map<String, List<Map<String, dynamic>>> groupedTasks = {
        "To Do": [],
        "In Progress": [],
        "Completed": [],
      };

      if (isAdmin == true) {
        response = await TaskService.getAllTasks();
        if (response["success"] == true && response["data"] is List) {
          final List allTasks = response["data"];
          for (var task in allTasks) {
            final status = task["status"];
            switch (status) {
              case "To-Do":
                groupedTasks["To Do"]!.add(Map<String, dynamic>.from(task));
                break;
              case "In-Progress":
                groupedTasks["In Progress"]!.add(
                  Map<String, dynamic>.from(task),
                );
                break;
              case "Completed":
                groupedTasks["Completed"]!.add(Map<String, dynamic>.from(task));
                break;
            }
          }
        }
      } else {
        response = await TaskService.getMyTasks();
        // response is already the data Map
        final data = response;
        groupedTasks = {
          "To Do": List<Map<String, dynamic>>.from(data["todo"] ?? []),
          "In Progress": List<Map<String, dynamic>>.from(
            data["inProgress"] ?? [],
          ),
          "Completed": List<Map<String, dynamic>>.from(data["completed"] ?? []),
        };
      }

      final totalCount = groupedTasks.values.fold<int>(
        0,
        (sum, list) => sum + list.length,
      );

      setState(() {
        tasks = groupedTasks;
        taskStatuses = [
          {
            "title": "Total Tasks",
            "count": totalCount,
            "color": Colors.blue,
            "icon": Icons.track_changes,
          },
          {
            "title": "To-Do",
            "count": groupedTasks["To Do"]?.length ?? 0,
            "color": Colors.red,
            "icon": Icons.access_time,
          },
          {
            "title": "In-Progress",
            "count": groupedTasks["In Progress"]?.length ?? 0,
            "color": Colors.orange,
            "icon": Icons.trending_up_sharp,
          },
          {
            "title": "Completed",
            "count": groupedTasks["Completed"]?.length ?? 0,
            "color": Colors.green,
            "icon": Icons.verified,
          },
        ];
      });
    } catch (e) {
      //debugPrint("Error fetching tasks: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    // UPDATED: Dispose the controller
    _searchController.dispose();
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
            "To-Do", // ✅ Match backend status
            Colors.red,
            PathName.task, // Replace with actual route
          ),
          const SizedBox(height: 8),
          _buildStatusChip(
            Icons.bar_chart,
            "In-Progress", // ✅ Match backend status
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

              // Repeat as needed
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
              icon: const Icon(Icons.menu), // hamburger
              onPressed: () => Scaffold.of(context).openDrawer(),
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: "More",
            icon: Icon(
              role == 'developer' || role == 'ui-ux designer'
                  ? Icons.note_rounded
                  : Icons.more_vert,
            ),
            onPressed: () {
              role == 'developer' || role == 'ui-ux designer'
                  ? context.goNamed(AppPath.dailyLogs)
                  : showDialog(
                      context: context,
                      builder: (BuildContext context) {
                        return AlertDialog(
                          title: const Text('Choose an action'),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.add),
                                title: const Text('Create Task'),
                                onTap: () {
                                  Navigator.pop(context);
                                  context.goNamed(AppPath.addTask);
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.list),
                                title: const Text('View Daily Logs'),
                                onTap: () {
                                  Navigator.pop(context);
                                  context.goNamed(AppPath.dailyLogs);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // // 🔹 Search bar
                  // TextField(
                  //   controller: _searchController,
                  //   focusNode: _searchFocusNode,
                  //   decoration: InputDecoration(
                  //     hintText: "Search Tasks",
                  //     prefixIcon: const Icon(Icons.search),
                  //     suffixIcon: const Icon(Icons.tune),
                  //     border: OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(12),
                  //     ),
                  //   ),
                  //   onTap: () => setState(() {
                  //     showGrid = false;
                  //   }),
                  //   onTapOutside: (_) => _searchFocusNode.unfocus(),
                  // ),
                  // const SizedBox(height: 16),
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

                  // Animated crossfade for hide/show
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
                      itemCount: taskStatuses.length,
                      itemBuilder: (context, index) {
                        final status = taskStatuses[index];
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

                  // 🔹 Project Board
                  Text("Project Board", style: theme.textTheme.titleLarge),
                  Text(
                    "Use the 3-dot menu on each task to move between columns",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Divider(height: 20),

                  // 🔹 Tabs for tasks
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

                  // 🔹 PageView for tasks
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: boardTabs.length,
                      onPageChanged: (index) {
                        setState(() => _currentPage = index);
                      },
                      itemBuilder: (context, index) {
                        final status = boardTabs[index];
                        final taskList = tasks[status] ?? [];

                        if (taskList.isEmpty) {
                          return Center(child: Text("No $status tasks"));
                        }

                        return ListView.builder(
                          padding: const EdgeInsets.only(top: 8),
                          itemCount: taskList.length,
                          itemBuilder: (context, index) {
                            final task = taskList[index];

                            return FutureBuilder<List<String>>(
                              future: Future.wait([
                                getEmployeeById(task['assigned_by']),
                                getEmployeeById(task['assigned_to']),
                              ]),
                              builder: (context, snapshot) {
                                String assignedBy = "Loading...";
                                String assignedTo = "Loading...";

                                if (snapshot.connectionState ==
                                    ConnectionState.done) {
                                  if (snapshot.hasData) {
                                    assignedBy = snapshot.data![0];
                                    assignedTo = snapshot.data![1];
                                  } else {
                                    assignedBy = "Unknown";
                                    assignedTo = "Unknown";
                                  }
                                }

                                return TaskItemCard(
                                  title: task["title"] ?? "Untitled",
                                  description:
                                      task["description"] ?? task["desc"] ?? "",
                                  assignedBy: assignedBy,
                                  assignedTo: assignedTo,
                                  priority: task["priority"] ?? "N/A",
                                  dueDate: DateTime.tryParse(
                                    task["due_date"] ?? task["date"] ?? "",
                                  ),
                                  completedAt: DateTime.tryParse(
                                    task["completed_at"] ?? task["date"] ?? "",
                                  ),
                                  onMenuTap: () async {
                                    final role = authState.userRole;
                                    final taskId =
                                        task["id"]?.toString() ??
                                        task["taskId"]?.toString();

                                    if (taskId == null) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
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
                                                      onTap: () =>
                                                          Navigator.pop(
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
                                                      onTap: () =>
                                                          Navigator.pop(
                                                            context,
                                                            "status",
                                                          ),
                                                    ),
                                                    ListTile(
                                                      leading: const Icon(
                                                        Icons.close,
                                                      ),
                                                      title: const Text(
                                                        "Cancel",
                                                      ),
                                                      onTap: () =>
                                                          Navigator.pop(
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
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                        context,
                                                        null,
                                                      ),
                                                  child: Text("Cancel"),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.pop(
                                                      context,
                                                      logController.text.trim(),
                                                    );
                                                  },
                                                  child: Text("Submit"),
                                                ),
                                              ],
                                            );
                                          },
                                        );

                                        if (logText != null &&
                                            logText.isNotEmpty) {
                                          try {
                                            final response =
                                                await TaskService.submitDailyLog(
                                                  taskId,
                                                  logText,
                                                );

                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  response["message"] ??
                                                      "Log submitted",
                                                ),
                                              ),
                                            );
                                          } catch (e) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(content: Text("$e")),
                                            );
                                          }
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
                                        final taskId =
                                            task["id"] ?? task["taskId"];

                                        if (taskId == null) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                "Task ID not found.",
                                              ),
                                            ),
                                          );
                                          return;
                                        }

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
                                                        s ==
                                                        currentBackendStatus;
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
                                                              fontStyle:
                                                                  isCurrent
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
                                          // Optional confirmation for "Completed"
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
                                                    child: const Text(
                                                      "Confirm",
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            );

                                            if (confirm != true) return;
                                          }

                                          try {
                                            final updatedTask =
                                                await TaskService.updateTaskStatus(
                                                  taskId,
                                                  newStatus,
                                                );

                                            if (updatedTask["status"] ==
                                                newStatus) {
                                              final completedAt =
                                                  updatedTask["completed_at"];
                                              final message =
                                                  newStatus == "Completed" &&
                                                      completedAt != null
                                                  ? "Task marked as completed on ${DateTime.parse(completedAt).toLocal()}"
                                                  : "Task moved to $newStatus";

                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(message),
                                                ),
                                              );

                                              await _fetchTasks(); // Refresh task board
                                            } else {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    "Unexpected response. Task status not updated.",
                                                  ),
                                                ),
                                              );
                                            }
                                          } catch (e) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  "Invalid attempt to update task status.",
                                                ),
                                              ),
                                            );
                                          }
                                        }
                                      }
                                    } else if (role == "admin") {
                                      // 🗑 Delete flow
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
                                              child: Text(
                                                "Delete",
                                                style: TextStyle(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        try {
                                          final result =
                                              await TaskService.deleteTask(
                                                taskId,
                                              );
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                result["message"] ??
                                                    "Task deleted",
                                              ),
                                            ),
                                          );
                                          await _fetchTasks(); // 🔄 Refresh task board
                                        } catch (e) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Error deleting task: $e",
                                              ),
                                            ),
                                          );
                                        }
                                      }
                                    } else {
                                      const Map<String, String>
                                      uiToBackendStatus = {
                                        "To Do": "To-Do",
                                        "In Progress": "In-Progress",
                                        "Completed": "Completed",
                                      };

                                      final currentBackendStatus =
                                          uiToBackendStatus[status] ?? status;
                                      final taskId =
                                          task["id"] ?? task["taskId"];

                                      if (taskId == null) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text("Task ID not found."),
                                          ),
                                        );
                                        return;
                                      }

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
                                        // Optional confirmation for "Completed"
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

                                        try {
                                          final updatedTask =
                                              await TaskService.updateTaskStatus(
                                                taskId,
                                                newStatus,
                                              );

                                          if (updatedTask["status"] ==
                                              newStatus) {
                                            final completedAt =
                                                updatedTask["completed_at"];
                                            final message =
                                                newStatus == "Completed" &&
                                                    completedAt != null
                                                ? "Task marked as completed on ${DateTime.parse(completedAt).toLocal()}"
                                                : "Task moved to $newStatus";

                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(content: Text(message)),
                                            );

                                            await _fetchTasks(); // Refresh task board
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  "Unexpected response. Task status not updated.",
                                                ),
                                              ),
                                            );
                                          }
                                        } catch (e) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                "Invalid attempt to update task status. Follow the flow: To-do -> In-Progress -> Completed",
                                              ),
                                            ),
                                          );
                                        }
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
            ),
    );
  }
}
