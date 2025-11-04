// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:oms/blocs/project_creation/project_creation_bloc.dart';
// import 'package:oms/controllers/services/project_service.dart';

// class ProjectCreationScreen extends StatefulWidget {
//   final String token;
//   final String createdBy;

//   const ProjectCreationScreen({
//     Key? key,
//     required this.token,
//     required this.createdBy,
//   }) : super(key: key);

//   @override
//   State<ProjectCreationScreen> createState() => _ProjectCreationScreenState();
// }

// class _ProjectCreationScreenState extends State<ProjectCreationScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _descController = TextEditingController();
//   final TextEditingController _deadlineController = TextEditingController();
//   String? _selectedTeam;

//   final List<Map<String, String>> dummyTeams = [
//     {"id": "1", "name": "Team Alpha"},
//     {"id": "2", "name": "Team Beta"},
//     {"id": "3", "name": "Team Gamma"},
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider(
//       create: (_) => ProjectCreationBloc(projectService: ProjectService()),
//       child: Scaffold(
//         appBar: AppBar(
//           title: const Text("Create New Project"),
//           centerTitle: true,
//         ),
//         body: BlocConsumer<ProjectCreationBloc, ProjectCreationState>(
//           listener: (context, state) {
//             if (state is ProjectCreationSuccess) {
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text('Project created successfully!')),
//               );
//               Navigator.pop(context, true);
//             } else if (state is ProjectCreationFailure) {
//               ScaffoldMessenger.of(
//                 context,
//               ).showSnackBar(SnackBar(content: Text(state.message)));
//             }
//           },
//           builder: (context, state) {
//             if (state is ProjectCreationLoading) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             return Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Form(
//                 key: _formKey,
//                 child: ListView(
//                   children: [
//                     TextFormField(
//                       controller: _nameController,
//                       decoration: const InputDecoration(
//                         labelText: "Project Name",
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (value) =>
//                           value!.isEmpty ? "Please enter a project name" : null,
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _descController,
//                       decoration: const InputDecoration(
//                         labelText: "Description",
//                         border: OutlineInputBorder(),
//                       ),
//                       maxLines: 3,
//                       validator: (value) => value!.isEmpty
//                           ? "Please enter a project description"
//                           : null,
//                     ),
//                     const SizedBox(height: 16),
//                     DropdownButtonFormField<String>(
//                       decoration: const InputDecoration(
//                         labelText: "Assign to Team",
//                         border: OutlineInputBorder(),
//                       ),
//                       value: _selectedTeam,
//                       items: dummyTeams
//                           .map(
//                             (team) => DropdownMenuItem<String>(
//                               value: team['id'],
//                               child: Text(team['name']!),
//                             ),
//                           )
//                           .toList(),
//                       onChanged: (value) {
//                         setState(() => _selectedTeam = value);
//                       },
//                       validator: (value) =>
//                           value == null ? "Please select a team" : null,
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _deadlineController,
//                       decoration: const InputDecoration(
//                         labelText: "Deadline (YYYY-MM-DD)",
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (value) =>
//                           value!.isEmpty ? "Please enter a deadline" : null,
//                     ),
//                     const SizedBox(height: 24),
//                     ElevatedButton.icon(
//                       onPressed: () {
//                         if (_formKey.currentState!.validate()) {
//                           final selectedTeamMap = dummyTeams.firstWhere(
//                             (team) => team['id'] == _selectedTeam,
//                           );
//                           context.read<ProjectCreationBloc>().add(
//                             CreateProjectRequested(
//                               projectName: _nameController.text.trim(),
//                               description: _descController.text.trim(),
//                               startDate: _deadlineController.text.trim(),
//                               createdBy: widget.createdBy,
//                               priority: "High",
//                               category: "Internal",
//                               teamId: int.parse(_selectedTeam!),
//                               teamName: selectedTeamMap['name'],
//                               status: "Active",
//                             ),
//                           );
//                         }
//                       },

//                       icon: const Icon(Icons.check),
//                       label: const Text("Create Project"),
//                       style: ElevatedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         textStyle: const TextStyle(fontSize: 16),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/project_creation/project_creation_bloc.dart';
import 'package:oms/controllers/services/project_service.dart';

class ProjectCreationScreen extends StatefulWidget {
  final String createdBy;

  const ProjectCreationScreen({super.key, required this.createdBy});

  @override
  State<ProjectCreationScreen> createState() => _ProjectCreationScreenState();
}

class _ProjectCreationScreenState extends State<ProjectCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _deadlineController = TextEditingController();

  String? _selectedTeam;
  String? _selectedPriority = 'High';
  String? _selectedCategory = 'Internal';

  final List<Map<String, String>> dummyTeams = [
    {"id": "1", "name": "Team Alpha"},
    {"id": "2", "name": "Team Beta"},
    {"id": "3", "name": "Team Gamma"},
  ];

  final List<String> priorities = ['High', 'Medium', 'Low'];
  final List<String> categories = ['Internal', 'Client'];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProjectCreationBloc(projectService: ProjectService()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Create New Project"),
          centerTitle: true,
        ),
        body: BlocConsumer<ProjectCreationBloc, ProjectCreationState>(
          listener: (context, state) {
            if (state is ProjectCreationSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Project created successfully!')),
              );
              Navigator.pop(context, true);
            } else if (state is ProjectCreationFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is ProjectCreationLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Project Name",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? "Please enter a project name" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descController,
                      decoration: const InputDecoration(
                        labelText: "Description",
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                      validator: (value) =>
                          value!.isEmpty ? "Please enter a description" : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Assign to Team",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedTeam,
                      items: dummyTeams
                          .map(
                            (team) => DropdownMenuItem<String>(
                              value: team['id'],
                              child: Text(team['name']!),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedTeam = value),
                      validator: (value) =>
                          value == null ? "Please select a team" : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Priority",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedPriority,
                      items: priorities
                          .map(
                            (p) => DropdownMenuItem(value: p, child: Text(p)),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedPriority = value),
                      validator: (value) =>
                          value == null ? "Please select a priority" : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: "Category",
                        border: OutlineInputBorder(),
                      ),
                      value: _selectedCategory,
                      items: categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _selectedCategory = value),
                      validator: (value) =>
                          value == null ? "Please select a category" : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _deadlineController,
                      decoration: const InputDecoration(
                        labelText: "Start Date (YYYY-MM-DD)",
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value!.isEmpty ? "Please enter a start date" : null,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          final selectedTeamMap = dummyTeams.firstWhere(
                            (team) => team['id'] == _selectedTeam,
                          );
                          context.read<ProjectCreationBloc>().add(
                            CreateProjectRequested(
                              projectName: _nameController.text.trim(),
                              description: _descController.text.trim(),
                              startDate: _deadlineController.text.trim(),
                              createdBy: widget.createdBy,
                              priority: _selectedPriority!,
                              category: _selectedCategory!,
                              teamId: int.parse(_selectedTeam!),
                              teamName: selectedTeamMap['name'],
                              status: "Active",
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.check),
                      label: const Text("Create Project"),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
