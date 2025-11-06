// // import 'package:flutter/material.dart';
// // import 'package:flutter_bloc/flutter_bloc.dart';
// // import 'package:oms/blocs/project_creation/project_creation_bloc.dart';
// // import 'package:oms/controllers/services/project_service.dart';

// // class ProjectCreationScreen extends StatefulWidget {
// //   final String token;
// //   final String createdBy;

// //   const ProjectCreationScreen({
// //     Key? key,
// //     required this.token,
// //     required this.createdBy,
// //   }) : super(key: key);

// //   @override
// //   State<ProjectCreationScreen> createState() => _ProjectCreationScreenState();
// // }

// // class _ProjectCreationScreenState extends State<ProjectCreationScreen> {
// //   final _formKey = GlobalKey<FormState>();
// //   final TextEditingController _nameController = TextEditingController();
// //   final TextEditingController _descController = TextEditingController();
// //   final TextEditingController _deadlineController = TextEditingController();
// //   String? _selectedTeam;

// //   final List<Map<String, String>> dummyTeams = [
// //     {"id": "1", "name": "Team Alpha"},
// //     {"id": "2", "name": "Team Beta"},
// //     {"id": "3", "name": "Team Gamma"},
// //   ];

// //   @override
// //   Widget build(BuildContext context) {
// //     return BlocProvider(
// //       create: (_) => ProjectCreationBloc(projectService: ProjectService()),
// //       child: Scaffold(
// //         appBar: AppBar(
// //           title: const Text("Create New Project"),
// //           centerTitle: true,
// //         ),
// //         body: BlocConsumer<ProjectCreationBloc, ProjectCreationState>(
// //           listener: (context, state) {
// //             if (state is ProjectCreationSuccess) {
// //               ScaffoldMessenger.of(context).showSnackBar(
// //                 const SnackBar(content: Text('Project created successfully!')),
// //               );
// //               Navigator.pop(context, true);
// //             } else if (state is ProjectCreationFailure) {
// //               ScaffoldMessenger.of(
// //                 context,
// //               ).showSnackBar(SnackBar(content: Text(state.message)));
// //             }
// //           },
// //           builder: (context, state) {
// //             if (state is ProjectCreationLoading) {
// //               return const Center(child: CircularProgressIndicator());
// //             }

// //             return Padding(
// //               padding: const EdgeInsets.all(16.0),
// //               child: Form(
// //                 key: _formKey,
// //                 child: ListView(
// //                   children: [
// //                     TextFormField(
// //                       controller: _nameController,
// //                       decoration: const InputDecoration(
// //                         labelText: "Project Name",
// //                         border: OutlineInputBorder(),
// //                       ),
// //                       validator: (value) =>
// //                           value!.isEmpty ? "Please enter a project name" : null,
// //                     ),
// //                     const SizedBox(height: 16),
// //                     TextFormField(
// //                       controller: _descController,
// //                       decoration: const InputDecoration(
// //                         labelText: "Description",
// //                         border: OutlineInputBorder(),
// //                       ),
// //                       maxLines: 3,
// //                       validator: (value) => value!.isEmpty
// //                           ? "Please enter a project description"
// //                           : null,
// //                     ),
// //                     const SizedBox(height: 16),
// //                     DropdownButtonFormField<String>(
// //                       decoration: const InputDecoration(
// //                         labelText: "Assign to Team",
// //                         border: OutlineInputBorder(),
// //                       ),
// //                       value: _selectedTeam,
// //                       items: dummyTeams
// //                           .map(
// //                             (team) => DropdownMenuItem<String>(
// //                               value: team['id'],
// //                               child: Text(team['name']!),
// //                             ),
// //                           )
// //                           .toList(),
// //                       onChanged: (value) {
// //                         setState(() => _selectedTeam = value);
// //                       },
// //                       validator: (value) =>
// //                           value == null ? "Please select a team" : null,
// //                     ),
// //                     const SizedBox(height: 16),
// //                     TextFormField(
// //                       controller: _deadlineController,
// //                       decoration: const InputDecoration(
// //                         labelText: "Deadline (YYYY-MM-DD)",
// //                         border: OutlineInputBorder(),
// //                       ),
// //                       validator: (value) =>
// //                           value!.isEmpty ? "Please enter a deadline" : null,
// //                     ),
// //                     const SizedBox(height: 24),
// //                     ElevatedButton.icon(
// //                       onPressed: () {
// //                         if (_formKey.currentState!.validate()) {
// //                           final selectedTeamMap = dummyTeams.firstWhere(
// //                             (team) => team['id'] == _selectedTeam,
// //                           );
// //                           context.read<ProjectCreationBloc>().add(
// //                             CreateProjectRequested(
// //                               projectName: _nameController.text.trim(),
// //                               description: _descController.text.trim(),
// //                               startDate: _deadlineController.text.trim(),
// //                               createdBy: widget.createdBy,
// //                               priority: "High",
// //                               category: "Internal",
// //                               teamId: int.parse(_selectedTeam!),
// //                               teamName: selectedTeamMap['name'],
// //                               status: "Active",
// //                             ),
// //                           );
// //                         }
// //                       },

// //                       icon: const Icon(Icons.check),
// //                       label: const Text("Create Project"),
// //                       style: ElevatedButton.styleFrom(
// //                         padding: const EdgeInsets.symmetric(vertical: 14),
// //                         textStyle: const TextStyle(fontSize: 16),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           },
// //         ),
// //       ),
// //     );
// //   }
// // }

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:oms/blocs/project_creation/project_creation_bloc.dart';
// import 'package:oms/controllers/services/project_service.dart';

// class ProjectCreationScreen extends StatefulWidget {
//   final String createdBy;

//   const ProjectCreationScreen({super.key, required this.createdBy});

//   @override
//   State<ProjectCreationScreen> createState() => _ProjectCreationScreenState();
// }

// class _ProjectCreationScreenState extends State<ProjectCreationScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _descController = TextEditingController();
//   final TextEditingController _deadlineController = TextEditingController();
//   final FocusNode _nameFocus = FocusNode();
//   final FocusNode _descFocus = FocusNode();
//   final FocusNode _deadlineFocus = FocusNode();

//   String? _selectedTeam;
//   String? _selectedPriority = 'High';
//   String? _selectedCategory = 'Internal';

//   final List<Map<String, String>> dummyTeams = [
//     {"id": "1", "name": "Team Alpha"},
//     {"id": "2", "name": "Team Beta"},
//     {"id": "3", "name": "Team Gamma"},
//   ];

//   final List<String> priorities = ['High', 'Medium', 'Low'];
//   final List<String> categories = ['Internal', 'Client'];

//   @override
//   void dispose() {
//     _nameFocus.dispose();
//     _descFocus.dispose();
//     _deadlineFocus.dispose();
//     _nameController.dispose();
//     _descController.dispose();
//     _deadlineController.dispose();
//     super.dispose();
//   }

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
//                       focusNode: _nameFocus,
//                       decoration: const InputDecoration(
//                         labelText: "Project Name",
//                         border: OutlineInputBorder(),
//                       ),
//                       validator: (value) =>
//                           value!.isEmpty ? "Please enter a project name" : null,
//                       onTapOutside: (_) => FocusScope.of(context).unfocus(),
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _descController,
//                       focusNode: _descFocus,
//                       decoration: const InputDecoration(
//                         labelText: "Description",
//                         border: OutlineInputBorder(),
//                       ),
//                       maxLines: 3,
//                       validator: (value) =>
//                           value!.isEmpty ? "Please enter a description" : null,
//                       onTapOutside: (_) => FocusScope.of(context).unfocus(),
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
//                       onChanged: (value) =>
//                           setState(() => _selectedTeam = value),
//                       validator: (value) =>
//                           value == null ? "Please select a team" : null,
//                     ),
//                     const SizedBox(height: 16),
//                     DropdownButtonFormField<String>(
//                       decoration: const InputDecoration(
//                         labelText: "Priority",
//                         border: OutlineInputBorder(),
//                       ),
//                       value: _selectedPriority,
//                       items: priorities
//                           .map(
//                             (p) => DropdownMenuItem(value: p, child: Text(p)),
//                           )
//                           .toList(),
//                       onChanged: (value) =>
//                           setState(() => _selectedPriority = value),
//                       validator: (value) =>
//                           value == null ? "Please select a priority" : null,
//                     ),
//                     const SizedBox(height: 16),
//                     DropdownButtonFormField<String>(
//                       decoration: const InputDecoration(
//                         labelText: "Category",
//                         border: OutlineInputBorder(),
//                       ),
//                       value: _selectedCategory,
//                       items: categories
//                           .map(
//                             (c) => DropdownMenuItem(value: c, child: Text(c)),
//                           )
//                           .toList(),
//                       onChanged: (value) =>
//                           setState(() => _selectedCategory = value),
//                       validator: (value) =>
//                           value == null ? "Please select a category" : null,
//                     ),
//                     const SizedBox(height: 16),
//                     TextFormField(
//                       controller: _deadlineController,
//                       focusNode: _deadlineFocus,
//                       readOnly: true,
//                       decoration: const InputDecoration(
//                         labelText: "Start Date",
//                         border: OutlineInputBorder(),
//                         suffixIcon: Icon(Icons.calendar_today),
//                       ),
//                       onTap: () async {
//                         final DateTime? pickedDate = await showDatePicker(
//                           context: context,
//                           initialDate: DateTime.now(),
//                           firstDate: DateTime.now(),
//                           lastDate: DateTime(2100),
//                         );

//                         if (pickedDate != null) {
//                           setState(() {
//                             _deadlineController.text = pickedDate
//                                 .toIso8601String()
//                                 .split('T')
//                                 .first;
//                           });
//                         }
//                       },
//                       validator: (value) =>
//                           value!.isEmpty ? "Please select a start date" : null,
//                       onTapOutside: (_) => FocusScope.of(context).unfocus(),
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
//                               priority: _selectedPriority!,
//                               category: _selectedCategory!,
//                               teamId: int.parse(_selectedTeam!),
//                               teamName: selectedTeamMap['name'],
//                               status: "Active",
//                             ),
//                           );
//                         }
//                       },
//                       icon: const Icon(Icons.check),
//                       label: const Text(
//                         "Create Project",
//                         style: TextStyle(color: Colors.white),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Theme.of(context).colorScheme.primary,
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
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/project_creation/project_creation_bloc.dart';
import 'package:oms/controllers/services/project_service.dart';
import 'package:oms/model/team_list_model.dart';
import 'package:oms/view/widgets/team_list_dropdown.dart';
import 'package:toastification/toastification.dart';
import 'package:oms/view/widgets/toast.dart';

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
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _descFocus = FocusNode();
  final FocusNode _deadlineFocus = FocusNode();

  TeamListModel? _selectedTeam;
  String? _selectedPriority = 'High';
  String? _selectedCategory = 'Internal';

  final List<String> priorities = ['High', 'Medium', 'Low'];
  final List<String> categories = ['Internal', 'Client'];

  @override
  void dispose() {
    _nameFocus.dispose();
    _descFocus.dispose();
    _deadlineFocus.dispose();
    _nameController.dispose();
    _descController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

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
              showToast(
                context,
                "Project created successfully",
                "",
                ToastificationType.success,
              );
              context.pop(true);
            } else if (state is ProjectCreationFailure) {
              showToast(
                context,
                "Project Creation Failed",
                state.message,
                ToastificationType.success,
              );
            }
          },
          builder: (context, state) {
            if (state is ProjectCreationLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      TextFormField(
                        controller: _nameController,
                        focusNode: _nameFocus,
                        decoration: const InputDecoration(
                          labelText: "Project Name",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value!.isEmpty
                            ? "Please enter a project name"
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descController,
                        focusNode: _descFocus,
                        decoration: const InputDecoration(
                          labelText: "Description",
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                        validator: (value) => value!.isEmpty
                            ? "Please enter a description"
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // ✅ Team dropdown widget
                      TeamDropdown(
                        initialValue: _selectedTeam,
                        onChanged: (team) =>
                            setState(() => _selectedTeam = team),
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
                        focusNode: _deadlineFocus,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: "Start Date",
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        onTap: () async {
                          final DateTime? pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );

                          if (pickedDate != null) {
                            setState(() {
                              _deadlineController.text = pickedDate
                                  .toIso8601String()
                                  .split('T')
                                  .first;
                            });
                          }
                        },
                        validator: (value) => value!.isEmpty
                            ? "Please select a start date"
                            : null,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            context.read<ProjectCreationBloc>().add(
                              CreateProjectRequested(
                                projectName: _nameController.text.trim(),
                                description: _descController.text.trim(),
                                startDate: _deadlineController.text.trim(),
                                createdBy: widget.createdBy,
                                priority: _selectedPriority!,
                                category: _selectedCategory!,
                                teamId: _selectedTeam!.teamId,
                                teamName: _selectedTeam!.teamName,
                                status: "Active",
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.check, color: Colors.white),
                        label: const Text(
                          "Create Project",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
