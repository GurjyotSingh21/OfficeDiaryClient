import 'package:flutter/material.dart';
import 'package:oms/controllers/services/break_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BreakPage extends StatefulWidget {
  const BreakPage({super.key});
  @override
  State<BreakPage> createState() => _BreakPageState();
}

class _BreakPageState extends State<BreakPage> {
  final _breakService = BreakService();
  late Future<List<Map<String, dynamic>>> _futureBreaks;
  List<Map<String, dynamic>>? _employeesBreak;

  @override
  void initState() {
    super.initState();
    _futureBreaks = _breakService.getAllBreaks();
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // final employeesBreak = _breakService.getAllBreaks();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        leading: IconButton(
          tooltip: "Back",
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Break (${_employeesBreak?.length ?? 0})",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _futureBreaks,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No break records found"));
          }

          // final employees = snapshot.data!;
          _employeesBreak = snapshot.data!;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() {});
          });

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _employeesBreak!.length,
            itemBuilder: (context, index) {
              final employee = _employeesBreak![index];

              // Safely parse total_seconds
              final totalMinutesRaw = employee["totalbreakminutes"];
              double totalMinutes = 0;

              if (totalMinutesRaw is num) {
                totalMinutes = totalMinutesRaw.toDouble();
              } else if (totalMinutesRaw is String) {
                totalMinutes = double.tryParse(totalMinutesRaw) ?? 0;
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: Theme.of(context).cardTheme.elevation != null
                      ? [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: colorScheme.shadow.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundImage:
                        (employee["profilePic"] != null &&
                            employee["profilePic"].isNotEmpty)
                        ? CachedNetworkImageProvider(employee["profilePic"])
                        : null,
                    child:
                        (employee["profilePic"] == null ||
                            employee["profilePic"].isEmpty)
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
                    employee["role"] ?? "",
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                  trailing: Text(
                    formatMinutes(totalMinutes),
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
