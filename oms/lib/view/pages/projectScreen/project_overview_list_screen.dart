import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/project_overview_list/project_overview_list_bloc.dart';
import 'package:oms/controllers/services/project_service.dart';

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
    _projectBloc.add(FetchProjects());
  }

  Future<void> _refreshProjects() async {
    _projectBloc.add(RefreshProjects());
  }

  bool get canCreateProjects {
    final allowedRoles = ['admin', 'ceo', 'general manager', 'product manager'];
    return allowedRoles.contains(widget.userRole.toLowerCase());
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthBloc>().state.userId;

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
        child: BlocBuilder<ProjectOverviewListBloc, ProjectOverviewListState>(
          builder: (context, state) {
            if (state is ProjectOverviewListLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ProjectOverviewListError) {
              return Center(
                child: Text(
                  state.message,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
                ),
              );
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
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            // pathParameters: {
                            //   'projectId': project['id'].toString(),
                            //   'projectName': project['project_name'] ?? '',
                            // },
                          );
                        },
                      ),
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
              onPressed: () {
                context.pushNamed(
                  PathName.createProject,
                  pathParameters: {'createdBy': userId ?? ''},
                );
              },
              icon: const Icon(Icons.add),
              label: const Text("Create Project"),
            )
          : null,
    );
  }
}
