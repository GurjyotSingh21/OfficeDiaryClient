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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: $e"),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  String _formatDate(dynamic rawDate) {
    try {
      final date = DateTime.parse(rawDate);
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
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
        backgroundColor: Colors.transparent,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: InteractiveViewer(
            child: Image.network(
              imageUrl,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                              (loadingProgress.expectedTotalBytes ?? 1)
                        : null,
                  ),
                );
              },
              errorBuilder: (_, __, ___) => const Icon(
                Icons.broken_image_outlined,
                size: 60,
                color: Colors.grey,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Daily Logs',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRoleAndLogs,
            tooltip: 'Refresh Logs',
          ),
        ],
        elevation: 2,
        shadowColor: theme.colorScheme.shadow.withOpacity(0.2),
      ),
      body: _logsFuture == null
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error: ${snapshot.error}',
                          style: theme.textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadRoleAndLogs,
                  child: Column(
                    children: [
                      // 🔍 Filter Section
                      Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              theme.colorScheme.primaryContainer.withOpacity(
                                isDark ? 0.3 : 0.6,
                              ),
                              theme.colorScheme.primaryContainer.withOpacity(
                                isDark ? 0.5 : 0.9,
                              ),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withOpacity(0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.1,
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.filter_alt,
                                color: theme.colorScheme.primary,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Filter Logs by Date",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onPrimaryContainer,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            ElevatedButton.icon(
                              icon: Icon(
                                Icons.calendar_today,
                                size: 18,
                                color: theme.colorScheme.onPrimary,
                              ),
                              label: Text(
                                _selectedDate == null
                                    ? "Pick a Date"
                                    : "${_selectedDate!.day.toString().padLeft(2, '0')}/${_selectedDate!.month.toString().padLeft(2, '0')}/${_selectedDate!.year}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.onPrimary,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                backgroundColor: theme.colorScheme.primary,
                                foregroundColor: theme.colorScheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                                shadowColor: theme.colorScheme.shadow
                                    .withOpacity(0.3),
                              ),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365),
                                  ),
                                  builder: (context, child) {
                                    return Theme(
                                      data: Theme.of(context).copyWith(
                                        colorScheme: theme.colorScheme.copyWith(
                                          primary: theme.colorScheme.primary,
                                          onPrimary:
                                              theme.colorScheme.onPrimary,
                                          surface: isDark
                                              ? Colors.grey[900]!
                                              : Colors.white,
                                          onSurface:
                                              theme.colorScheme.onSurface,
                                        ),
                                        dialogBackgroundColor: isDark
                                            ? Colors.grey[900]
                                            : Colors.white,
                                        textButtonTheme: TextButtonThemeData(
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                theme.colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                      child: child!,
                                    );
                                  },
                                );
                                if (picked != null) _filterLogsByDate(picked);
                              },
                            ),
                            if (_selectedDate != null) ...[
                              const SizedBox(width: 8),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                  foregroundColor: theme.colorScheme.error,
                                  backgroundColor: theme
                                      .colorScheme
                                      .errorContainer
                                      .withOpacity(0.2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: () => _filterLogsByDate(null),
                                child: Text(
                                  "Clear",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // 🧾 Logs List
                      Expanded(
                        child: _filteredLogs.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.description_outlined,
                                      size: 48,
                                      color: theme.colorScheme.outline,
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      "No Logs Recorded",
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: theme.colorScheme.outline,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ],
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
                                    elevation: 4,
                                    shadowColor: theme.colorScheme.shadow
                                        .withOpacity(0.2),
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 8,
                                      horizontal: 4,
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
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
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
                                                        color: theme
                                                            .colorScheme
                                                            .onSurface,
                                                      ),
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 6,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color:
                                                      theme.colorScheme.primary,
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  _formatDate(
                                                    log['created_at'],
                                                  ),
                                                  style: theme
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: theme
                                                            .colorScheme
                                                            .onPrimary,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),

                                          if (log['hours_worked'] != null)
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.timer,
                                                  size: 18,
                                                  color: theme
                                                      .colorScheme
                                                      .secondary,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  '${log['hours_worked']} hrs worked',
                                                  style: theme
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                        color: theme
                                                            .colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          const SizedBox(height: 8),

                                          Row(
                                            children: [
                                              Icon(
                                                Icons.person,
                                                size: 18,
                                                color:
                                                    theme.colorScheme.secondary,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  'Assigned By: ${log['assigned_by_name'] ?? 'N/A'}',
                                                  style: theme
                                                      .textTheme
                                                      .bodyMedium,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Icon(
                                                Icons.engineering,
                                                size: 18,
                                                color:
                                                    theme.colorScheme.secondary,
                                              ),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  'Assigned To: ${log['assigned_to_name'] ?? 'N/A'}',
                                                  style: theme
                                                      .textTheme
                                                      .bodyMedium,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),

                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? theme
                                                        .colorScheme
                                                        .surfaceVariant
                                                  : theme
                                                        .colorScheme
                                                        .background,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: theme.colorScheme.outline
                                                    .withOpacity(0.2),
                                              ),
                                            ),
                                            child: Text(
                                              log['daily_log'] ??
                                                  'No log message available.',
                                              style: theme.textTheme.bodyLarge
                                                  ?.copyWith(
                                                    color: theme
                                                        .colorScheme
                                                        .onSurface,
                                                  ),
                                            ),
                                          ),

                                          if (images.isNotEmpty) ...[
                                            const SizedBox(height: 16),
                                            Text(
                                              'Attachments',
                                              style: theme.textTheme.titleSmall
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                    color: theme
                                                        .colorScheme
                                                        .primary,
                                                  ),
                                            ),
                                            const SizedBox(height: 12),
                                            Wrap(
                                              spacing: 12,
                                              runSpacing: 12,
                                              children: images.map<Widget>((
                                                photo,
                                              ) {
                                                final url =
                                                    photo["imageUrl"] is Map
                                                    ? photo["imageUrl"]["url"]
                                                    : null;
                                                final lat = photo["latitude"];
                                                final lng = photo["longitude"];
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
                                                              12,
                                                            ),
                                                        child: Image.network(
                                                          url ?? '',
                                                          width: 100,
                                                          height: 100,
                                                          fit: BoxFit.cover,
                                                          loadingBuilder:
                                                              (
                                                                context,
                                                                child,
                                                                loadingProgress,
                                                              ) {
                                                                if (loadingProgress ==
                                                                    null)
                                                                  return child;
                                                                return Container(
                                                                  width: 100,
                                                                  height: 100,
                                                                  color: theme
                                                                      .colorScheme
                                                                      .surfaceVariant,
                                                                  child: Center(
                                                                    child: CircularProgressIndicator(
                                                                      value:
                                                                          loadingProgress.expectedTotalBytes !=
                                                                              null
                                                                          ? loadingProgress.cumulativeBytesLoaded /
                                                                                (loadingProgress.expectedTotalBytes ??
                                                                                    1)
                                                                          : null,
                                                                    ),
                                                                  ),
                                                                );
                                                              },
                                                          errorBuilder:
                                                              (
                                                                _,
                                                                __,
                                                                ___,
                                                              ) => Container(
                                                                width: 100,
                                                                height: 100,
                                                                color: theme
                                                                    .colorScheme
                                                                    .surfaceVariant,
                                                                child: const Icon(
                                                                  Icons
                                                                      .broken_image_outlined,
                                                                  size: 40,
                                                                  color: Colors
                                                                      .grey,
                                                                ),
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 6),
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
                                                          fontSize: 12,
                                                          color: theme
                                                              .colorScheme
                                                              .primary,
                                                          decoration:
                                                              TextDecoration
                                                                  .underline,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                    ),
                                                    if (timestamp != null)
                                                      Text(
                                                        _formatDate(timestamp),
                                                        style: theme
                                                            .textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color: theme
                                                                  .colorScheme
                                                                  .onSurfaceVariant,
                                                            ),
                                                      ),
                                                  ],
                                                );
                                              }).toList(),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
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
