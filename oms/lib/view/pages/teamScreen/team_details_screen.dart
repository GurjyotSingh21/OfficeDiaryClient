// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:intl/intl.dart';
// import 'package:dropdown_search/dropdown_search.dart';
// import 'package:oms/blocs/team_details/team_details_bloc.dart';
// import 'package:oms/controllers/services/team_service.dart';
// import 'package:oms/model/team_model.dart';
// import 'package:oms/model/employee_model.dart';
// import 'package:toastification/toastification.dart';
// import 'package:oms/view/widgets/toast.dart';

// class TeamDetailsScreen extends StatelessWidget {
//   final String teamId;

//   const TeamDetailsScreen({super.key, required this.teamId});

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) =>
//           TeamDetailsBloc(TeamService())..add(FetchTeamDetails(teamId)),
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text(
//             'Team Details',
//             style: TextStyle(fontWeight: FontWeight.bold),
//           ),
//           backgroundColor: Theme.of(context).colorScheme.primary,
//           elevation: 0,
//         ),
//         body: BlocListener<TeamDetailsBloc, TeamDetailsState>(
//           listener: (context, state) {
//             if (state is TeamDetailsLoaded) {
//               Navigator.pop(context); // ✅ Close dialog after state update
//               showToast(
//                 context,
//                 "Member added successfully",
//                 "",
//                 ToastificationType.success,
//               );
//             }
//           },
//           child: BlocBuilder<TeamDetailsBloc, TeamDetailsState>(
//             builder: (context, state) {
//               if (state is TeamDetailsLoading) {
//                 return const Center(child: CircularProgressIndicator());
//               } else if (state is TeamDetailsError) {
//                 return Center(
//                   child: Text(
//                     state.message,
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 );
//               } else if (state is TeamDetailsLoaded) {
//                 final team = state.team;
//                 final members = state.members;
//                 final employees = state.employees;

//                 return RefreshIndicator(
//                   onRefresh: () async {
//                     context.read<TeamDetailsBloc>().add(
//                       FetchTeamDetails(teamId),
//                     );
//                   },
//                   child: SingleChildScrollView(
//                     physics: const AlwaysScrollableScrollPhysics(),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         _buildTeamHeader(team),
//                         const SizedBox(height: 20),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               const Text(
//                                 "Team Members",
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.person_add_alt_1),
//                                 tooltip: "Add Member",
//                                 onPressed: () => _showAddMemberDialog(
//                                   context,
//                                   team.id,
//                                   employees,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                         members.isEmpty
//                             ? const Padding(
//                                 padding: EdgeInsets.all(16.0),
//                                 child: Center(
//                                   child: Text(
//                                     "No members found.",
//                                     style: TextStyle(color: Colors.grey),
//                                   ),
//                                 ),
//                               )
//                             : ListView.builder(
//                                 physics: const NeverScrollableScrollPhysics(),
//                                 shrinkWrap: true,
//                                 itemCount: members.length,
//                                 itemBuilder: (context, index) {
//                                   final member = members[index];
//                                   return _buildMemberCard(
//                                     context,
//                                     member,
//                                     team.id,
//                                   );
//                                 },
//                               ),
//                       ],
//                     ),
//                   ),
//                 );
//               }

//               return const SizedBox.shrink();
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTeamHeader(TeamModel team) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: const BoxDecoration(
//         color: Color.fromARGB(242, 76, 66, 211),
//         borderRadius: BorderRadius.only(
//           bottomLeft: Radius.circular(16),
//           bottomRight: Radius.circular(16),
//         ),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             team.name,
//             style: const TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(team.description, style: const TextStyle(color: Colors.white70)),
//           const SizedBox(height: 10),
//           Text(
//             "Created by: ${team.createdBy}",
//             style: const TextStyle(color: Colors.white70, fontSize: 12),
//           ),
//           const SizedBox(height: 4),
//           const SizedBox(height: 4),
//           Text(
//             "Created on: ${team.createdAt.toLocal().toString().split(' ')[0]}",
//             style: const TextStyle(color: Colors.white70, fontSize: 12),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildMemberCard(
//     BuildContext context,
//     TeamMember member,
//     String teamId,
//   ) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       elevation: 2,
//       child: ListTile(
//         leading: CircleAvatar(
//           backgroundImage: member.profilePic.isNotEmpty
//               ? CachedNetworkImageProvider(member.profilePic)
//               : null,
//           backgroundColor: Theme.of(context).colorScheme.primary,
//           child: member.profilePic.isEmpty
//               ? Text(
//                   member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
//                   style: const TextStyle(color: Colors.white),
//                 )
//               : null,
//         ),
//         title: Text(
//           member.name,
//           style: const TextStyle(fontWeight: FontWeight.bold),
//         ),
//         subtitle: Text(
//           "${member.role.name} • Added on ${DateFormat.yMMMd().format(member.addedAt)}",
//         ),
//         trailing: PopupMenuButton<String>(
//           onSelected: (value) {
//             if (value == 'Remove') {
//               context.read<TeamDetailsBloc>().add(
//                 RemoveMemberFromTeam(teamId, member),
//               );
//             } else if (value == 'Block') {
//               context.read<TeamDetailsBloc>().add(
//                 BlockTeamMember(teamId, member),
//               );
//             }
//           },
//           itemBuilder: (context) => [
//             const PopupMenuItem(value: 'Remove', child: Text('Remove')),
//             const PopupMenuItem(value: 'Block', child: Text('Block')),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showAddMemberDialog(
//     BuildContext context,
//     String teamId,
//     List<Employee> employees,
//   ) {
//     Employee? selectedEmployee;

//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setState) => AlertDialog(
//           title: const Text('Add New Member'),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               DropdownSearch<Employee>(
//                 items: (f, p) => employees,
//                 selectedItem: selectedEmployee,
//                 itemAsString: (e) => e.name,
//                 compareFn: (a, b) => a.id == b.id,
//                 popupProps: const PopupProps.menu(
//                   showSearchBox: true,
//                   fit: FlexFit.loose,
//                   searchFieldProps: TextFieldProps(
//                     decoration: InputDecoration(
//                       labelText: "Search for a Member",
//                     ),
//                   ),
//                 ),
//                 decoratorProps: DropDownDecoratorProps(
//                   decoration: InputDecoration(
//                     labelText: "Select Member",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//                 onChanged: (val) => setState(() => selectedEmployee = val),
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: selectedEmployee == null
//                   ? null
//                   : () {
//                       context.read<TeamDetailsBloc>().add(
//                         AddMemberToTeam(
//                           teamId,
//                           selectedEmployee!.id.toString(),
//                         ),
//                       );
//                     },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Theme.of(context).colorScheme.primary,
//               ),
//               child: const Text('Add', style: TextStyle(color: Colors.white)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:oms/blocs/team_details/team_details_bloc.dart';
import 'package:oms/controllers/services/team_service.dart';
import 'package:oms/model/team_model.dart';
import 'package:oms/model/employee_model.dart';
import 'package:toastification/toastification.dart';
import 'package:oms/view/widgets/toast.dart';

class TeamDetailsScreen extends StatelessWidget {
  final String teamId;

  const TeamDetailsScreen({super.key, required this.teamId});

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthBloc>().userRole;
    return BlocProvider(
      create: (_) =>
          TeamDetailsBloc(TeamService())..add(FetchTeamDetails(teamId)),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Team Details',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(true),
          ),
          elevation: 0,
        ),
        body: BlocListener<TeamDetailsBloc, TeamDetailsState>(
          listener: (context, state) {
            if (state is TeamDetailsMemberAdded) {
              // Close dialog safely using root navigator
              // Navigator.of(context, rootNavigator: true).pop();

              // Then refresh the team details after closing dialog
              context.read<TeamDetailsBloc>().add(FetchTeamDetails(teamId));
              showToast(
                context,
                "Member added successfully",
                "Refresh to load new data",
                ToastificationType.success,
              );
            } else if (state is TeamDetailsError) {
              showToast(context, state.message, "", ToastificationType.error);
            }
          },
          child: BlocBuilder<TeamDetailsBloc, TeamDetailsState>(
            builder: (context, state) {
              if (state is TeamDetailsLoading) {
                return const Center(child: CircularProgressIndicator());
              } else if (state is TeamDetailsError) {
                return Center(
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              } else if (state is TeamDetailsLoaded) {
                final team = state.team;
                final members = state.members;
                final employees = state.employees;

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<TeamDetailsBloc>().add(
                      FetchTeamDetails(teamId),
                    );
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTeamHeader(team),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Team Members",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (role == 'admin' ||
                                  role == 'ceo' ||
                                  role == 'product manager' ||
                                  role == 'general manager')
                                IconButton(
                                  icon: const Icon(Icons.person_add_alt_1),
                                  tooltip: "Add Member",
                                  onPressed: () => _showAddMemberDialog(
                                    context,
                                    team.id,
                                    employees,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        members.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Center(
                                  child: Text(
                                    "No members found.",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                shrinkWrap: true,
                                itemCount: members.length,
                                itemBuilder: (context, index) {
                                  final member = members[index];
                                  return _buildMemberCard(
                                    context,
                                    member,
                                    team.id,
                                    role,
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }

  /// 🧱 Team Header
  Widget _buildTeamHeader(TeamModel team) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color.fromARGB(242, 76, 66, 211),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            team.name,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(team.description, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 10),
          Text(
            "Created by: ${team.createdBy}",
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            "Created on: ${DateFormat.yMMMd().format(team.createdAt)}",
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// 🧍 Member Card
  Widget _buildMemberCard(
    BuildContext context,
    TeamMember member,
    String teamId,
    String? role,
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: member.profilePic.isNotEmpty
              ? CachedNetworkImageProvider(member.profilePic)
              : null,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: member.profilePic.isEmpty
              ? Text(
                  member.name.isNotEmpty ? member.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: Colors.white),
                )
              : null,
        ),
        title: Text(
          member.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${member.role.name} • Added on ${DateFormat.yMMMd().format(member.addedAt)}",
        ),

        trailing:
            (role == 'admin' ||
                role == 'ceo' ||
                role == 'product manager' ||
                role == 'general manager' ||
                role == 'team leader')
            ? PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'Remove') {
                    context.read<TeamDetailsBloc>().add(
                      RemoveMemberFromTeam(teamId, member),
                    );
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'Remove', child: Text('Remove')),
                ],
              )
            : null,
      ),
    );
  }

  /// ➕ Add Member Dialog
  void _showAddMemberDialog(
    BuildContext context,
    String teamId,
    List<Employee> employees,
  ) {
    Employee? selectedEmployee;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return BlocListener<TeamDetailsBloc, TeamDetailsState>(
          listener: (context, state) {
            if (state is TeamDetailsMemberAdded) {
              Navigator.pop(dialogContext); // ✅ this context belongs to dialog
              showToast(
                context,
                "Member added successfully",
                "",
                ToastificationType.success,
              );
              // Refresh team after dialog closes
              context.read<TeamDetailsBloc>().add(FetchTeamDetails(teamId));
            } else if (state is TeamDetailsError) {
              showToast(context, state.message, "", ToastificationType.error);
            }
          },
          child: StatefulBuilder(
            builder: (context, setState) => AlertDialog(
              title: const Text('Add New Member'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownSearch<Employee>(
                    items: (f, p) => employees,
                    selectedItem: selectedEmployee,
                    itemAsString: (e) => e.name,
                    compareFn: (a, b) => a.id == b.id,
                    popupProps: const PopupProps.menu(
                      showSearchBox: true,
                      fit: FlexFit.loose,
                      searchFieldProps: TextFieldProps(
                        decoration: InputDecoration(
                          labelText: "Search for a Member",
                        ),
                      ),
                    ),
                    decoratorProps: DropDownDecoratorProps(
                      decoration: InputDecoration(
                        labelText: "Select Member",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    onChanged: (val) => setState(() => selectedEmployee = val),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: selectedEmployee == null
                      ? null
                      : () {
                          context.read<TeamDetailsBloc>().add(
                            AddMemberToTeam(
                              teamId,
                              selectedEmployee!.id.toString(),
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                  child: const Text(
                    'Add',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
