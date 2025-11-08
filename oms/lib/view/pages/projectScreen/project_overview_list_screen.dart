import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/project_overview_list/project_overview_list_bloc.dart';
import 'package:oms/controllers/services/project_service.dart';
import 'package:toastification/toastification.dart';
import 'package:oms/view/widgets/toast.dart';

class ProjectOverviewListScreen extends StatefulWidget {
  final String token;
  final String userRole;

  const ProjectOverviewListScreen({
    super.key,
    required this.token,
    required this.userRole,
  });

  @override
  State<ProjectOverviewListScreen> createState() =>
      _ProjectOverviewListScreenState();
}

class _ProjectOverviewListScreenState extends State<ProjectOverviewListScreen> {
  late ProjectOverviewListBloc _projectBloc;

  @override
  void initState() {
    super.initState();
    _projectBloc = ProjectOverviewListBloc(projectService: ProjectService());
    _projectBloc.add(FetchProjects(userRole: widget.userRole));
  }

  Future<void> _refreshProjects() async {
    _projectBloc.add(RefreshProjects(userRole: widget.userRole));
  }

  bool get canCreateProjects {
    final allowedRoles = ['admin', 'ceo', 'general manager', 'product manager'];
    return allowedRoles.contains(widget.userRole.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.userId;
    final role = context.watch<AuthBloc>().userRole;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Projects Overview',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: BlocProvider(
        create: (_) => _projectBloc,
        child: BlocConsumer<ProjectOverviewListBloc, ProjectOverviewListState>(
          listener: (context, state) {
            if (state is ProjectDeleted) {
              showToast(
                context,
                "Project deleted successfully",
                "",
                ToastificationType.success,
              );
            } else if (state is ProjectOverviewListError) {
              showToast(
                context,
                "Error Loading Projects",
                state.message,
                ToastificationType.error,
              );
            }
          },
          builder: (context, state) {
            if (state is ProjectOverviewListLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProjectOverviewListLoaded) {
              if (state.projects.isEmpty) {
                return const Center(child: Text('No projects available.'));
              }

              return RefreshIndicator(
                onRefresh: _refreshProjects,
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  itemCount: state.projects.length,
                  itemBuilder: (context, index) {
                    final project = state.projects[index];
                    return Stack(
                      children: [
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 3,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8, right: 8),
                            child: ListTile(
                              title: Text(
                                project['project_name'] ?? 'Untitled Project',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 6),
                                  Text(
                                    project['description'] ?? 'No description',
                                    style: const TextStyle(fontSize: 14),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Team: ${project['team_name'] ?? 'Unknown'}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Priority: ${project['priority'] ?? 'N/A'} | Category: ${project['category'] ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    "Status: ${project['status'] ?? 'N/A'}",
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        "Created by: ${project['created_by_name'] ?? 'Unknown'}",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        "📅 ${project['created_at']?.toString().split('T').first ?? ''}",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              onTap: () {
                                context.pushNamed(
                                  AppPath.task,
                                  pathParameters: {
                                    'projectId': project['id'].toString(),
                                    'teamId': project['team_id'].toString(),
                                    'projectName':
                                        project['project_name'] ?? '',
                                  },
                                );
                              },
                            ),
                          ),
                        ),

                        // ✅ Top-right positioned PopupMenuButton
                        if (role == 'admin' ||
                            role == 'ceo' ||
                            role == 'product manager' ||
                            role == 'general manager')
                          Positioned(
                            top: 4,
                            right: 4,
                            child: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'Delete') {
                                  showDialog(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: const Text('Delete Project'),
                                      content: const Text(
                                        'Are you sure you want to delete this project? This action cannot be undone.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(dialogContext),
                                          child: const Text('Cancel'),
                                        ),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.red,
                                          ),
                                          onPressed: () {
                                            Navigator.pop(dialogContext);
                                            context
                                                .read<ProjectOverviewListBloc>()
                                                .add(
                                                  DeleteProjectRequested(
                                                    projectId: project['id']
                                                        .toString(),
                                                    userId: userId!,
                                                  ),
                                                );
                                          },
                                          child: const Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'Delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              );
            }

            return const Center(child: Text('Fetching projects...'));
          },
        ),
      ),
      floatingActionButton: canCreateProjects
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await context.pushNamed(
                  PathName.createProject,
                  pathParameters: {'createdBy': userId ?? ''},
                );
                if (result == true) _refreshProjects();
              },
              icon: const Icon(Icons.add),
              label: const Text("Create Project"),
            )
          : null,
    );
  }
}
