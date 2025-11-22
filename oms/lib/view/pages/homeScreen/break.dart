// <DOCUMENT filename="break.dart">
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '/blocs/break/break_bloc.dart';
import '/view/widgets/skeleton/employee_list_skeleton.dart';

class BreakPage extends StatefulWidget {
  const BreakPage({super.key});

  @override
  State<BreakPage> createState() => _BreakPageState();
}

class Responsive {
  static bool isMobile(BuildContext context) =>
      MediaQuery.of(context).size.width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.of(context).size.width >= 600 &&
      MediaQuery.of(context).size.width < 1200;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= 1200;
}

class _BreakPageState extends State<BreakPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _isAscending = true;

  @override
  void initState() {
    super.initState();
    context.read<BreakBloc>().add(FetchBreakData());
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String formatMinutes(double minutes) {
    final int totalMinutes = minutes.floor();
    final int hrs = totalMinutes ~/ 60;
    final int mins = totalMinutes % 60;

    if (hrs > 0) {
      return "${hrs}h ${mins}m";
    } else {
      return "${mins}m";
    }
  }

  int getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    if (width >= 1600) return 4; // Ultra-wide desktop
    if (width >= 1200) return 3; // Large desktop
    if (width >= 600) return 2; // Tablet landscape / small desktop
    return 1; // Mobile
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: BlocBuilder<BreakBloc, BreakState>(
          builder: (context, state) {
            if (state is BreakLoaded) {
              return Text(
                "Break (${state.breaks.length})",
                style: const TextStyle(fontWeight: FontWeight.w600),
              );
            }
            return const Text("Break");
          },
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: "Sort",
            icon: Icon(_isAscending ? Icons.sort_by_alpha : Icons.sort),
            onPressed: () => setState(() => _isAscending = !_isAscending),
          ),
        ],
      ),
      body: _responsiveBody(
        context,
        Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search by name or role",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<BreakBloc, BreakState>(
                builder: (context, state) {
                  if (state is BreakLoading) {
                    return const EmployeeListSkeleton();
                  }
                  if (state is BreakError) {
                    return Center(child: Text("Error: ${state.message}"));
                  }
                  if (state is BreakLoaded) {
                    List<Map<String, dynamic>> breaks = state.breaks;

                    // Search Filter
                    final query = _searchController.text.toLowerCase();
                    breaks = breaks.where((b) {
                      final name = b["name"].toString().toLowerCase();
                      final role = b["role"].toString().toLowerCase();
                      return name.contains(query) || role.contains(query);
                    }).toList();

                    // Sort by name
                    breaks.sort((a, b) {
                      final nameA = a["name"].toString().toLowerCase();
                      final nameB = b["name"].toString().toLowerCase();
                      return _isAscending
                          ? nameA.compareTo(nameB)
                          : nameB.compareTo(nameA);
                    });

                    if (breaks.isEmpty) {
                      return const Center(
                        child: Text("No break records found"),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        context.read<BreakBloc>().add(FetchBreakData());
                      },
                      child: Responsive.isDesktop(context)
                          ? GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: getCrossAxisCount(context),
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio:
                                        Responsive.isDesktop(context)
                                        ? 3.8
                                        : Responsive.isTablet(context)
                                        ? 3.2
                                        : 3,
                                  ),
                              itemCount: breaks.length,
                              itemBuilder: (_, index) =>
                                  _employeeCard(context, breaks[index]),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: breaks.length,
                              itemBuilder: (context, index) {
                                final employee = breaks[index];

                                // Parse total break minutes
                                final totalMinutesRaw =
                                    employee["totalbreakminutes"];
                                double totalMinutes = 0;
                                if (totalMinutesRaw is num) {
                                  totalMinutes = totalMinutesRaw.toDouble();
                                } else if (totalMinutesRaw is String) {
                                  totalMinutes =
                                      double.tryParse(totalMinutesRaw) ?? 0;
                                }

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: theme.cardColor,
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      BoxShadow(
                                        color: colorScheme.shadow.withAlpha(13),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      radius: 24,
                                      backgroundImage:
                                          (employee["profilepic"] != null &&
                                              employee["profilepic"]
                                                  .toString()
                                                  .isNotEmpty)
                                          ? CachedNetworkImageProvider(
                                              employee["profilepic"],
                                            )
                                          : null,
                                      child:
                                          (employee["profilepic"] == null ||
                                              employee["profilepic"].isEmpty)
                                          ? Text(
                                              employee["name"]
                                                  .toString()
                                                  .substring(0, 1)
                                                  .toUpperCase(),
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 25,
                                              ),
                                            )
                                          : null,
                                    ),
                                    title: Text(
                                      employee["name"] ?? "Unknown",
                                      style: TextStyle(
                                        color: colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      employee["role"].toString().toUpperCase(),
                                      style: TextStyle(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    trailing: Text(
                                      totalMinutes > 60.00
                                          ? formatMinutes(60.00)
                                          : formatMinutes(totalMinutes),
                                      style: TextStyle(
                                        color: colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    );
                  }
                  return const EmployeeListSkeleton();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _responsiveBody(BuildContext context, Widget child) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1500),
        child: child,
      ),
    );
  }

  ImageProvider? _profileImage(Map emp) {
    if (emp["profilepic"] != null &&
        emp["profilepic"].toString().isNotEmpty &&
        !emp["profilepic"].toString().contains("default.jpg")) {
      return CachedNetworkImageProvider(emp["profilepic"]);
    }
    return null;
  }

  Widget? _profileFallback(Map emp) {
    if (emp["profilepic"] == null || emp["profilepic"].toString().isEmpty) {
      return Text(
        emp["name"].toString()[0].toUpperCase(),
        style: const TextStyle(color: Colors.white, fontSize: 22),
      );
    }
    return null;
  }

  Widget _employeeCard(BuildContext context, Map<String, dynamic> employee) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Parse total break minutes
    final totalMinutesRaw = employee["totalbreakminutes"];
    double totalMinutes = 0;
    if (totalMinutesRaw is num) {
      totalMinutes = totalMinutesRaw.toDouble();
    } else if (totalMinutesRaw is String) {
      totalMinutes = double.tryParse(totalMinutesRaw) ?? 0;
    }

    return Container(
      padding: EdgeInsets.all(Responsive.isDesktop(context) ? 20 : 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.07),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: Responsive.isDesktop(context) ? 28 : 24,
            backgroundImage: _profileImage(employee),
            child: _profileFallback(employee),
          ),
          SizedBox(width: Responsive.isDesktop(context) ? 20 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  employee["name"],
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 18 : 16,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  employee["role"].toString().toUpperCase(),
                  style: TextStyle(
                    fontSize: Responsive.isDesktop(context) ? 15 : 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            totalMinutes > 60.00
                ? formatMinutes(60.00)
                : formatMinutes(totalMinutes),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: Responsive.isDesktop(context) ? 15 : 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
// </DOCUMENT>