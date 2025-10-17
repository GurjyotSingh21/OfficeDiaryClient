import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:url_launcher/url_launcher.dart';

class DailyLogsScreen extends StatefulWidget {
  const DailyLogsScreen({super.key});

  @override
  State<DailyLogsScreen> createState() => _DailyLogsScreenState();
}

class _DailyLogsScreenState extends State<DailyLogsScreen> {
  Future<List<Map<String, dynamic>>>? _logsFuture;
  List<Map<String, dynamic>> _allLogs = [];
  List<Map<String, dynamic>> _filteredLogs = [];
  DateTime? _selectedDate;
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
        setState(() => isAdmin = authState.role.toLowerCase() == 'admin');
        final token = authState.token;
        final logs = await TaskService.fetchTaskLogs(token);
        setState(() {
          _allLogs = logs;
          _filteredLogs = logs;
          _logsFuture = Future.value(logs);
        });
      } else {
        setState(() {
          isAdmin = false;
          _logsFuture = Future.value([]);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    }
  }

  String _formatDate(dynamic rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return "${date.day}/${date.month}/${date.year}";
    } catch (_) {
      return "Unknown Date";
    }
  }

  void _filterLogsByDate(DateTime? date) {
    if (date == null) {
      setState(() {
        _selectedDate = null;
        _filteredLogs = _allLogs;
      });
    } else {
      setState(() {
        _selectedDate = date;
        _filteredLogs = _allLogs.where((log) {
          final raw = log['created_at'];
          if (raw == null) return false;
          final parsed = DateTime.tryParse(raw);
          return parsed != null &&
              parsed.year == date.year &&
              parsed.month == date.month &&
              parsed.day == date.day;
        }).toList();
      });
    }
  }

  void _showImagePreview(String imageUrl) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.black,
        child: InteractiveViewer(child: Image.network(imageUrl)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Logs'),
        centerTitle: true,
        elevation: 2,
        backgroundColor: theme.colorScheme.primaryContainer,
      ),
      body: _logsFuture == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                return Column(
                  children: [
                    // 🔍 Filter Section
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.filter_alt_outlined,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              "Filter by Date",
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.calendar_today, size: 18),
                            label: Text(
                              _selectedDate == null
                                  ? "Select Date"
                                  : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: DateTime.now(),
                                firstDate: DateTime(2024),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) _filterLogsByDate(picked);
                            },
                          ),
                          if (_selectedDate != null)
                            TextButton(
                              child: Text("reset"),
                              onPressed: () => _filterLogsByDate(null),
                            ),
                        ],
                      ),
                    ),

                    // 🧾 Logs List
                    Expanded(
                      child: _filteredLogs.isEmpty
                          ? Center(
                              child: Text(
                                "No Logs Recorded.",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _filteredLogs.length,
                              itemBuilder: (context, index) {
                                final log = _filteredLogs[index];
                                final images = log['photos'] is List
                                    ? log['photos'] as List
                                    : [];

                                return Card(
                                  color: theme.colorScheme.surface,
                                  elevation: 5,
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                "Task: ${log['title'] ?? 'Untitled'}",
                                                style: theme
                                                    .textTheme
                                                    .titleLarge
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                              ),
                                            ),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 4,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: theme
                                                    .colorScheme
                                                    .primaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                _formatDate(log['created_at']),
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),

                                        if (log['hours_worked'] != null)
                                          Text(
                                            '⏱ Hours Worked: ${log['hours_worked']} hrs',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  color: theme
                                                      .colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                        const SizedBox(height: 6),

                                        Text(
                                          '👨‍💼 Assigned By: ${log['assigned_by_name'] ?? 'N/A'}',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        Text(
                                          '👷 Assigned To: ${log['assigned_to_name'] ?? 'N/A'}',
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                        const SizedBox(height: 12),

                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          child: Text(
                                            "Work done: ${log['daily_log'] ?? 'No log message available.'}",
                                            style: theme.textTheme.bodyLarge,
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        if (images.isNotEmpty)
                                          Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '📎 Attachments:',
                                                style: theme
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: theme
                                                          .colorScheme
                                                          .primary,
                                                    ),
                                              ),
                                              const SizedBox(height: 10),
                                              Wrap(
                                                spacing: 10,
                                                runSpacing: 10,
                                                children: images.map<Widget>((
                                                  photo,
                                                ) {
                                                  final url =
                                                      photo["imageUrl"] is Map
                                                      ? photo["imageUrl"]["url"]
                                                      : null;
                                                  final lat = photo["latitude"];
                                                  final lng =
                                                      photo["longitude"];
                                                  final timestamp =
                                                      photo["capturedAt"];

                                                  return Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () =>
                                                            _showImagePreview(
                                                              url,
                                                            ),
                                                        child: ClipRRect(
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                          child: Image.network(
                                                            url ?? '',
                                                            width: 90,
                                                            height: 90,
                                                            fit: BoxFit.cover,
                                                            errorBuilder:
                                                                (
                                                                  _,
                                                                  __,
                                                                  ___,
                                                                ) => const Icon(
                                                                  Icons
                                                                      .broken_image_outlined,
                                                                  size: 40,
                                                                ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      GestureDetector(
                                                        onTap: () {
                                                          final mapsUrl =
                                                              'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
                                                          launchUrl(
                                                            Uri.parse(mapsUrl),
                                                            mode: LaunchMode
                                                                .externalApplication,
                                                          );
                                                        },
                                                        child: Text(
                                                          'View Location',
                                                          style: TextStyle(
                                                            fontSize: 11,
                                                            color: theme
                                                                .colorScheme
                                                                .primary,
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                          ),
                                                        ),
                                                      ),
                                                      if (timestamp != null)
                                                        Text(
                                                          timestamp
                                                              .toString()
                                                              .split('T')
                                                              .last
                                                              .split('.')
                                                              .first,
                                                          style: theme
                                                              .textTheme
                                                              .bodySmall,
                                                        ),
                                                    ],
                                                  );
                                                }).toList(),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
