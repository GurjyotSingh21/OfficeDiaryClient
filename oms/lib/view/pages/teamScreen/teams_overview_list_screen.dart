import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/teams_overview_list/teams_overview_list_bloc.dart';
import 'package:oms/blocs/teams_overview_list/teams_overview_list_event.dart';
import 'package:oms/blocs/teams_overview_list/teams_overview_list_state.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/model/team_model.dart';
import 'package:toastification/toastification.dart';
import 'package:oms/view/widgets/toast.dart';

class TeamsOverviewListScreen extends StatefulWidget {
  const TeamsOverviewListScreen({super.key});

  @override
  State<TeamsOverviewListScreen> createState() =>
      _TeamsOverviewListScreenState();
}

class _TeamsOverviewListScreenState extends State<TeamsOverviewListScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch all teams when the screen loads
    context.read<TeamsOverviewListBloc>().add(FetchTeamsOverviewList());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final role = context.watch<AuthBloc>().userRole;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Teams"),
        centerTitle: true,
        elevation: 2,
      ),
      body: BlocListener<TeamsOverviewListBloc, TeamsOverviewListState>(
        listener: (context, state) {
          if (state is TeamDeletedSuccessfully) {
            showToast(
              context,
              "Team deleted successfully",
              "",
              ToastificationType.success,
            );
            context.read<TeamsOverviewListBloc>().add(FetchTeamsOverviewList());
          }

          if (state is TeamDeletionFailed) {
            showToast(
              context,
              "Failed to delete team",
              "",
              ToastificationType.error,
            );
            context.read<TeamsOverviewListBloc>().add(FetchTeamsOverviewList());
          }
        },
        child: RefreshIndicator(
          onRefresh: () async {
            context.read<TeamsOverviewListBloc>().add(
              RefreshTeamsOverviewList(),
            );
          },
          child: BlocBuilder<TeamsOverviewListBloc, TeamsOverviewListState>(
            builder: (context, state) {
              if (state is TeamsOverviewListLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is TeamsOverviewListError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 40,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Failed to load teams",
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.red,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.message,
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () {
                            context.read<TeamsOverviewListBloc>().add(
                              FetchTeamsOverviewList(),
                            );
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is TeamsOverviewListLoaded) {
                final teams = state.teams;

                if (teams.isEmpty) {
                  return _buildEmptyState(context);
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: teams.length,
                  itemBuilder: (context, index) {
                    final team = teams[index];
                    return _buildTeamCard(context, team);
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),

      floatingActionButton:
          (role == 'admin' ||
              role == 'ceo' ||
              role == 'product manager' ||
              role == 'general manager')
          ? FloatingActionButton(
              onPressed: () async {
                final created = await context.pushNamed(AppPath.createTeam);
                if (created == true) {
                  context.read<TeamsOverviewListBloc>().add(
                    RefreshTeamsOverviewList(),
                  );
                }
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  Widget _buildTeamCard(BuildContext context, TeamModel team) {
    final theme = Theme.of(context);
    final currentUserId = context.read<AuthBloc>().state.userId;
    final role = context.watch<AuthBloc>().userRole;

    return GestureDetector(
      onTap: () async {
        final created = await context.pushNamed(
          AppPath.teamDetails,
          pathParameters: {'teamId': team.id},
        );
        if (created == true && context.mounted) {
          context.read<TeamsOverviewListBloc>().add(RefreshTeamsOverviewList());
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 16),
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // Team Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      team.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 16, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          "Leader: ${team.leader}",
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Member Count + Status
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Chip(
                    label: Text("${team.memberCount ?? '0'} Members"),
                    backgroundColor: Colors.blue.shade50,
                    labelStyle: const TextStyle(color: Colors.blue),
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.circle,
                        color: team.isActive ? Colors.green : Colors.red,
                        size: 10,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        team.isActive ? "Active" : "Inactive",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (role == 'admin' ||
                      role == 'ceo' ||
                      role == 'product manager' ||
                      role == 'general manager') ...[
                    const SizedBox(height: 8),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'Delete') {
                          showDialog(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Delete Team'),
                              content: const Text(
                                'Are you sure you want to delete this team? This action cannot be undone.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(dialogContext);
                                    context.read<TeamsOverviewListBloc>().add(
                                      DeleteTeamRequested(
                                        teamId: team.id.toString(),
                                        userId: currentUserId!,
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'Delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.group_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              "No Teams Found",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Tap the '+'  button to create your first team. \n Or wait till you get added to a team",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
