import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oms/controllers/services/task_service.dart';
import 'package:oms/view/widgets/skeleton/daily_log_skeleton_item.dart';
import 'package:oms/view/widgets/toast.dart';
import 'package:toastification/toastification.dart';
import 'package:url_launcher/url_launcher.dart';

class DailyLogsScreen extends StatefulWidget {
  final String projectId;
  final String projectName;
  const DailyLogsScreen({
    super.key,
    required this.projectId,
    required this.projectName,
  });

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
        final logs = await TaskService.fetchTaskLogs(token, widget.projectId);
        setState(() {
          _allLogs = logs;
          _filteredLogs = logs;
          _logsFuture = Future.value(logs);
          if (_selectedDate != null) {
            _filterLogsByDate(_selectedDate);
          }
        });
      } else {
        setState(() {
          isAdmin = false;
          _logsFuture = Future.value([]);
        });
      }
    } catch (e) {
      if (mounted) {
        showToast(context, "Error", e.toString(), ToastificationType.error);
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
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.contain,
              placeholder: (context, url) =>
                  const Center(child: CircularProgressIndicator()),
              errorWidget: (context, url, error) => Container(
                padding: const EdgeInsets.all(24),
                color: Colors.black.withValues(alpha: 0.5),
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  size: 60,
                  color: Colors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 4,
      itemBuilder: (_, _) => const DailyLogSkeletonItem(),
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
        shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.2),
      ),
      body: _logsFuture == null
          ? _buildSkeletonList()
          : FutureBuilder<List<Map<String, dynamic>>>(
              future: _logsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return _buildSkeletonList();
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
                      // Filter Section
                      Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? theme.colorScheme.surfaceContainer
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: theme.colorScheme.shadow.withValues(
                                alpha: isDark ? 0.2 : 0.1,
                              ),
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
                                color: theme.colorScheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.filter_alt,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                "Filter Logs by Date",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: theme.colorScheme.onSurface,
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
                                    .withValues(alpha: 0.3),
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
                                        textButtonTheme: TextButtonThemeData(
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                theme.colorScheme.primary,
                                          ),
                                        ),
                                        dialogTheme: DialogThemeData(
                                          backgroundColor: isDark
                                              ? Colors.grey[900]
                                              : Colors.white,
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
                                  backgroundColor:
                                      theme.colorScheme.errorContainer,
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
                                    color: theme.colorScheme.onError,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Logs List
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
                                        .withValues(alpha: 0.2),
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
                                                  _formatDate(log['createdAt']),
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

                                          if (log['hoursWorked'] != null)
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
                                                  '${log['hoursWorked']} hrs worked',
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
                                                  'Assigned By: ${log['assignedByName'] ?? 'N/A'}',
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
                                                  'Assigned To: ${log['assignedToName'] ?? 'N/A'}',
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
                                                        .surfaceContainerHighest
                                                  : theme.colorScheme.surface,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                              border: Border.all(
                                                color: theme.colorScheme.outline
                                                    .withValues(alpha: 0.2),
                                              ),
                                            ),
                                            child: Text(
                                              log['dailyLog'] ??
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
                                                    : photo["imageUrl"];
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
                                                            url ?? '',
                                                          ),
                                                      child: ClipRRect(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        child: CachedNetworkImage(
                                                          imageUrl: url ?? '',
                                                          width: 100,
                                                          height: 100,
                                                          fit: BoxFit.cover,
                                                          placeholder:
                                                              (
                                                                context,
                                                                url,
                                                              ) => Container(
                                                                width: 100,
                                                                height: 100,
                                                                color: theme
                                                                    .colorScheme
                                                                    .surfaceContainerHighest,
                                                                child: const Center(
                                                                  child:
                                                                      CircularProgressIndicator(),
                                                                ),
                                                              ),
                                                          errorWidget:
                                                              (
                                                                context,
                                                                url,
                                                                error,
                                                              ) => Container(
                                                                width: 100,
                                                                height: 100,
                                                                color: theme
                                                                    .colorScheme
                                                                    .surfaceContainerHighest,
                                                                child: const Icon(
                                                                  Icons
                                                                      .image_not_supported_outlined,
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
