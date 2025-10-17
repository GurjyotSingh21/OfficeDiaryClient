import 'package:flutter/material.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/services/task_service.dart';

class DailyLogsScreen extends StatefulWidget {
  const DailyLogsScreen({super.key});

  @override
  State<DailyLogsScreen> createState() => _DailyLogsScreenState();
}

class _DailyLogsScreenState extends State<DailyLogsScreen> {
  Future<List<Map<String, dynamic>>>? _logsFuture;
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    _loadRoleAndLogs();
  }

  Future<void> _loadRoleAndLogs() async {
    try {
      final authState = context.read<AuthBloc>().state;

      if (authState is Authenticated) {
        // ✅ Check role
        setState(() => isAdmin = authState.role.toLowerCase() == 'admin');

        // ✅ Get logs
        final token = authState.token;
        setState(() {
          _logsFuture = TaskService.fetchTaskLogs(token);
        });
      } else {
        setState(() => isAdmin = false);
        _logsFuture = Future.value([]); // or handle unauthenticated state
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(centerTitle: true, title: const Text('Daily Logs')),
      body: _logsFuture == null
          ? const Center(
              child: CircularProgressIndicator(),
            ) // show loader until future is set
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No logs available.'));
                }

                final logs = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: logs.length,
                  itemBuilder: (context, index) {
                    final log = logs[index];
                    return Card(
                      surfaceTintColor: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.1),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Stack(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.5 -
                                      32, // Half width minus padding
                                  child: Text(
                                    log['title'] ?? 'Untitled',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    softWrap: true,
                                    overflow: TextOverflow.visible,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Assigned By: ${log['assigned_by_name'] ?? 'N/A'}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                Text(
                                  'Assigned To: ${log['assigned_to_name'] ?? 'N/A'}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Message: ${log['daily_log'] ?? 'No log message'}',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ],
                            ),
                            Positioned(
                              top: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.lightGreen,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  log['status'] ?? 'Unknown',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
