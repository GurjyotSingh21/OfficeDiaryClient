// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:oms/blocs/auth/auth_bloc.dart';
// import 'package:oms/blocs/team_creation/team_creation_bloc.dart';
// import 'package:dropdown_search/dropdown_search.dart';
// import 'package:oms/model/employee_model.dart';

// class TeamCreationScreen extends StatefulWidget {
//   const TeamCreationScreen({super.key});

//   @override
//   State<TeamCreationScreen> createState() => _TeamCreationScreenState();
// }

// class _TeamCreationScreenState extends State<TeamCreationScreen> {
//   final _titleController = TextEditingController();
//   final _descController = TextEditingController();
//   final FocusNode _titleFocusNode = FocusNode();
//   final FocusNode _descFocusNode = FocusNode();

//   Employee? _selectedEmployee;

//   @override
//   void initState() {
//     super.initState();
//     context.read<TeamCreationBloc>().add(LoadTeamEmployeesEvent());

//     _selectedEmployee = null;
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _titleFocusNode.unfocus();
//       _descFocusNode.unfocus();
//     });
//   }

//   void _submit(TeamCreationState state) {
//     if (state.isFormValid) {
//       final name = _titleController.text.trim();
//       final description = _descController.text.trim();
//       final authState = context.read<AuthBloc>().state;
//       final createdBy = authState.userId!;
//       final teamLeaderId = state.employee!.id.toString();

//       context.read<TeamCreationBloc>().add(
//         SubmitTeamCreation(
//           name: name,
//           description: description,
//           createdBy: createdBy,
//           teamLeaderId: teamLeaderId,
//         ),
//       );
//     }
//   }

//   @override
//   void dispose() {
//     _titleFocusNode.dispose();
//     _descFocusNode.dispose();
//     _titleController.dispose();
//     _descController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return BlocBuilder<TeamCreationBloc, TeamCreationState>(
//       builder: (context, state) {
//         return Scaffold(
//           appBar: AppBar(
//             centerTitle: true,
//             title: const Text("Create New Team"),
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back),
//               onPressed: () => context.pop(true),
//             ),
//             elevation: 0,
//           ),
//           body: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Team Details",
//                     style: theme.textTheme.titleMedium?.copyWith(
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     "Fill in the information below to create a new team",
//                     style: theme.textTheme.bodyMedium?.copyWith(
//                       color: theme.colorScheme.onSurfaceVariant,
//                     ),
//                   ),
//                   const SizedBox(height: 20),

//                   TextField(
//                     controller: _titleController,
//                     focusNode: _titleFocusNode,
//                     decoration: InputDecoration(
//                       labelText: "Team Name",
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onChanged: (val) => context.read<TeamCreationBloc>().add(
//                       UpdateTitleEvent(val),
//                     ),
//                     onTapOutside: (_) => _titleFocusNode.unfocus(),
//                   ),
//                   const SizedBox(height: 16),

//                   TextField(
//                     controller: _descController,
//                     focusNode: _descFocusNode,
//                     maxLines: null,
//                     minLines: 4,
//                     decoration: InputDecoration(
//                       labelText: "Team Description",
//                       alignLabelWithHint: true,
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     onChanged: (val) => context.read<TeamCreationBloc>().add(
//                       UpdateDescriptionEvent(val),
//                     ),
//                     onTapOutside: (_) => _descFocusNode.unfocus(),
//                   ),
//                   const SizedBox(height: 16),

//                   DropdownSearch<Employee>(
//                     items: (f, p) => state.employees,
//                     selectedItem: _selectedEmployee,
//                     itemAsString: (e) => e.name,
//                     compareFn: (a, b) => a.id == b.id,
//                     popupProps: const PopupProps.menu(
//                       showSearchBox: true,
//                       fit: FlexFit.loose,
//                       searchFieldProps: TextFieldProps(
//                         decoration: InputDecoration(
//                           labelText: "Search for an Employee",
//                         ),
//                       ),
//                     ),
//                     decoratorProps: DropDownDecoratorProps(
//                       decoration: InputDecoration(
//                         labelText: "Assign Team Leader (Optional)",
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                     ),
//                     onChanged: (val) {
//                       setState(() => _selectedEmployee = val);
//                       context.read<TeamCreationBloc>().add(
//                         UpdateEmployeeEvent(val!),
//                       );
//                     },
//                   ),

//                   const SizedBox(height: 16),

//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton(
//                           style: ButtonStyle(
//                             backgroundColor:
//                                 WidgetStateProperty.resolveWith<Color>(
//                                   (state) => theme.colorScheme.primary,
//                                 ),
//                           ),
//                           onPressed: () => context.pop(),
//                           child: const Text(
//                             "Cancel",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: ElevatedButton(
//                           style: ButtonStyle(
//                             backgroundColor:
//                                 WidgetStateProperty.resolveWith<Color>(
//                                   (btnState) => state.isFormValid
//                                       ? theme.colorScheme.primary
//                                       : theme.colorScheme.primary.withAlpha(
//                                           100,
//                                         ),
//                                 ),
//                           ),
//                           onPressed: () => _submit(state),
//                           child: Text(
//                             "Create Team",
//                             style: TextStyle(
//                               color: state.isFormValid
//                                   ? Colors.white
//                                   : Colors.white.withAlpha(150),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/team_creation/team_creation_bloc.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:oms/model/employee_model.dart';
import 'package:toastification/toastification.dart';
import 'package:oms/view/widgets/toast.dart';

class TeamCreationScreen extends StatefulWidget {
  const TeamCreationScreen({super.key});

  @override
  State<TeamCreationScreen> createState() => _TeamCreationScreenState();
}

class _TeamCreationScreenState extends State<TeamCreationScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _descFocusNode = FocusNode();

  Employee? _selectedEmployee;

  @override
  void initState() {
    super.initState();
    context.read<TeamCreationBloc>().add(LoadTeamEmployeesEvent());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocusNode.unfocus();
      _descFocusNode.unfocus();
    });
  }

  void _submit(TeamCreationState state) {
    if (state.isFormValid) {
      final name = _titleController.text.trim();
      final description = _descController.text.trim();

      final authState = context.read<AuthBloc>().state;
      final createdBy = authState.userId ?? '';

      final teamLeaderId = state.employee?.id.toString();

      context.read<TeamCreationBloc>().add(
        SubmitTeamCreation(
          name: name,
          description: description,
          createdBy: createdBy,
          teamLeaderId: teamLeaderId,
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleFocusNode.dispose();
    _descFocusNode.dispose();
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocListener<TeamCreationBloc, TeamCreationState>(
      listener: (context, state) {
        if (state is TeamCreationSuccess) {
          showToast(
            context,
            "Team created successfully",
            "",
            ToastificationType.success,
          );
          context.pop(true);
        } else if (state is TeamCreationError) {
          showToast(
            context,
            "Failed to create team",
            "",
            ToastificationType.error,
          );
          context.pop(true);
        }
      },
      child: BlocBuilder<TeamCreationBloc, TeamCreationState>(
        builder: (context, state) {
          if (state is TeamCreationLoading) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return Scaffold(
            appBar: AppBar(
              centerTitle: true,
              title: const Text("Create New Team"),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(true),
              ),
              elevation: 0,
            ),
            body: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Team Details",
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Fill in the information below to create a new team",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),

                    TextField(
                      controller: _titleController,
                      focusNode: _titleFocusNode,
                      decoration: InputDecoration(
                        labelText: "Team Name",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (val) => context.read<TeamCreationBloc>().add(
                        UpdateTitleEvent(val),
                      ),
                      onTapOutside: (_) => _titleFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 16),

                    TextField(
                      controller: _descController,
                      focusNode: _descFocusNode,
                      maxLines: null,
                      minLines: 4,
                      decoration: InputDecoration(
                        labelText: "Team Description",
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (val) => context.read<TeamCreationBloc>().add(
                        UpdateDescriptionEvent(val),
                      ),
                      onTapOutside: (_) => _descFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 16),

                    DropdownSearch<Employee>(
                      items: (f, p) => state.employees,
                      selectedItem: _selectedEmployee,
                      itemAsString: (e) => e.name,
                      compareFn: (a, b) => a.id == b.id,
                      popupProps: const PopupProps.menu(
                        showSearchBox: true,
                        fit: FlexFit.loose,
                        searchFieldProps: TextFieldProps(
                          decoration: InputDecoration(
                            labelText: "Search for an Employee",
                          ),
                        ),
                      ),
                      decoratorProps: DropDownDecoratorProps(
                        decoration: InputDecoration(
                          labelText: "Assign Team Leader (Optional)",
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      onChanged: (val) {
                        setState(() => _selectedEmployee = val);
                        if (val != null) {
                          context.read<TeamCreationBloc>().add(
                            UpdateEmployeeEvent(val),
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor:
                                  WidgetStateProperty.resolveWith<Color>(
                                    (state) => theme.colorScheme.primary,
                                  ),
                            ),
                            onPressed: () => context.pop(),
                            child: const Text(
                              "Cancel",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ButtonStyle(
                              backgroundColor:
                                  WidgetStateProperty.resolveWith<Color>(
                                    (btnState) => state.isFormValid
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.primary.withAlpha(
                                            100,
                                          ),
                                  ),
                            ),
                            onPressed: () => _submit(state),
                            child: Text(
                              "Create Team",
                              style: TextStyle(
                                color: state.isFormValid
                                    ? Colors.white
                                    : Colors.white.withAlpha(150),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
