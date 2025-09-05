import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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

  final List<Map<String, dynamic>> taskStatuses = [
    {
      "icon": Icons.track_changes,
      "title": "Total Tasks",
      "count": 24,
      "color": Colors.blue,
      "userImageUrls": null,
    },
    {
      "icon": Icons.access_time,
      "title": "To-Do",
      "count": 4,
      "color": Colors.red,
      "userImageUrls": null,
    },
    {
      "icon": Icons.trending_up_sharp,
      "title": "In Progress",
      "count": 24,
      "color": Colors.orange,
      "userImageUrls": null,
    },
    {
      "icon": Icons.verified,
      "title": "Completed",
      "count": 10,
      "color": Colors.green,
      "userImageUrls": null,
    },
  ];

  final List<String> boardTabs = ["To Do", "In Progress", "Completed"];

  final Map<String, List<Map<String, dynamic>>> tasks = {
    "To Do": [
      {
        "title": "Design System Documentation",
        "desc": "Create comprehensive documentation for the design…",
        "priority": "High",
        "date": "2024-01-15",
      },
      {
        "title": "User Authentication Flow",
        "desc": "Implement secure user authentication with multi-factor…",
        "priority": "Medium",
        "date": "2024-01-20",
      },
      {
        "title": "Design System Documentation",
        "desc": "Create comprehensive documentation for the design…",
        "priority": "Low",
        "date": "2024-01-15",
      },
      {
        "title": "User Authentication Flow",
        "desc": "Implement secure user authentication with multi-factor…",
        "priority": "Low",
        "date": "2024-01-20",
      },
    ],
    "In Progress": [
      {
        "title": "Dashboard API Integration",
        "desc": "Integrate backend APIs with frontend dashboard…",
        "priority": "Low",
        "date": "2024-01-18",
      },
    ],
    "Completed": [
      {
        "title": "Wireframes",
        "desc": "Prepare wireframes for upcoming features…",
        "priority": "Low",
        "date": "2024-01-10",
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: theme.colorScheme.primary),
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  'Projects',
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            ListTile(title: const Text('All Tasks'), onTap: () {}),
            ExpansionTile(
              title: const Text("OMS"),
              children: [
                ListTile(title: const Text("To Do"), onTap: () {}),
                ListTile(title: const Text("In Progress"), onTap: () {}),
                ListTile(title: const Text("Completed"), onTap: () {}),
              ],
            ),
            ExpansionTile(
              title: const Text("Project Two"),
              children: [
                ListTile(title: const Text("To Do"), onTap: () {}),
                ListTile(title: const Text("In Progress"), onTap: () {}),
                ListTile(title: const Text("Completed"), onTap: () {}),
              ],
            ),
          ],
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
            icon: const Icon(Icons.add),
            onPressed: () {
              context.goNamed(AppPath.addTask);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔹 Search bar
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search Tasks",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: const Icon(Icons.tune),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  showGrid = !showGrid;
                });
              },
              icon: Icon(
                showGrid ? Icons.keyboard_arrow_right : Icons.keyboard_arrow_up,
                color: theme.colorScheme.onSurface,
              ),
              label: Text(
                showGrid ? "Hide Task Overview" : "See Task Overview",
                style: TextStyle(color: theme.colorScheme.onSurface),
              ),
            ),

            // Animated crossfade for hide/show
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.5,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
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
            showGrid ? const Divider(height: 30) : const SizedBox(height: 0),
            // 🔹 Project board
            Text("Project Board", style: theme.textTheme.titleLarge),
            Text(
              "Use the 3-dot menu on each task to move between columns",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 20),

            // 🔹 Indicator chips
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: List.generate(boardTabs.length, (index) {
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
                        boardTabs[index],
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
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: tasks.keys.map((status) {
                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 8),
                    itemCount: tasks[status]!.length,
                    itemBuilder: (context, index) {
                      final task = tasks[status]![index];
                      return TaskItemCard(
                        title: task["title"],
                        description: task["desc"],
                        priority: task["priority"],
                        dueDate: DateTime.tryParse(task["date"]),
                        onMenuTap: () {
                          //will add options to change card status.
                        },
                      );
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
