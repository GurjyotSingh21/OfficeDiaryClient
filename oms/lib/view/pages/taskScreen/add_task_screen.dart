// import 'package:flutter/material.dart';
// import 'package:dropdown_search/dropdown_search.dart';
// import 'package:go_router/go_router.dart';
// import 'package:oms/view/pages/taskScreen/add_task_details_screen.dart';
// import 'package:oms/controllers/services/employee_list_service.dart';
// import 'package:oms/model/employee_model.dart';

// class AddTaskScreen extends StatefulWidget {
//   const AddTaskScreen({super.key});

//   @override
//   State<AddTaskScreen> createState() => _AddTaskScreenState();
// }

// class _AddTaskScreenState extends State<AddTaskScreen> {
//   final _titleController = TextEditingController();
//   final _descController = TextEditingController();
//   DateTime? _selectedDate;
//   Employee? _selectedEmployee;
//   String? _taskPriority;

//   List<Employee> employees = [];
//   final FocusNode _titleFocusNode = FocusNode();
//   final FocusNode _descFocusNode = FocusNode();

//   @override
//   void initState() {
//     super.initState();
//     _loadEmployees();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _titleFocusNode.unfocus();
//       _descFocusNode.unfocus();
//     });
//   }

//   Future<void> _loadEmployees() async {
//     final result = await EmployeeListService().fetchEmployees(); // API call
//     setState(() {
//       employees = result; // update dropdown list
//     });
//   }

//   Future<void> _pickDeadline(BuildContext context) async {
//     final today = DateTime.now();
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: today,
//       firstDate: today,
//       lastDate: DateTime(2100),
//     );
//     if (picked != null) {
//       setState(() {
//         _selectedDate = picked;
//       });
//     }
//   }

//   bool get _isFormValid =>
//       _titleController.text.isNotEmpty &&
//       _descController.text.isNotEmpty &&
//       _selectedDate != null &&
//       _selectedEmployee != null &&
//       _taskPriority != null;

//   @override
//   void dispose() {
//     _titleFocusNode.dispose();
//     _descFocusNode.dispose();
//     _titleController.dispose();
//     _descController.dispose();
//     super.dispose();
//   }

//   /// 🔹 Reset form after successful submission
//   void _resetForm() {
//     setState(() {
//       _titleController.clear();
//       _descController.clear();
//       _selectedDate = null;
//       _selectedEmployee = null;
//       _taskPriority = null;
//     });
//   }

//   void _submitTask() {
//     if (_isFormValid) {
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => AddTaskDetailsScreen(
//             title: _titleController.text,
//             description: _descController.text,
//             deadline: _selectedDate!,
//             employee: _selectedEmployee!.name,
//             empId: _selectedEmployee!.id,
//             taskPriority: _taskPriority!,
//           ),
//         ),
//       ).then((_) {
//         /// 🔹 Reset when coming back
//         _resetForm();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Add New Task"),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => context.pop(),
//         ),
//         elevation: 0,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // 🔹 Section title
//               Text(
//                 "Task Details",
//                 style: theme.textTheme.titleMedium?.copyWith(
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 "Fill in the information below to create a new task",
//                 style: theme.textTheme.bodyMedium?.copyWith(
//                   color: theme.colorScheme.onSurfaceVariant,
//                 ),
//               ),
//               const SizedBox(height: 20),

//               // 🔹 Task Title
//               TextField(
//                 controller: _titleController,
//                 focusNode: _titleFocusNode,
//                 decoration: InputDecoration(
//                   labelText: "Task Title",
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 onTapOutside: (_) => _titleFocusNode.unfocus(),
//               ),
//               const SizedBox(height: 16),

//               // 🔹 Task Description
//               TextField(
//                 controller: _descController,
//                 focusNode: _descFocusNode,
//                 maxLines: null,
//                 minLines: 4,
//                 decoration: InputDecoration(
//                   labelText: "Task Description",
//                   alignLabelWithHint: true,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 onTapOutside: (_) => _descFocusNode.unfocus(),
//               ),
//               const SizedBox(height: 16),

//               // 🔹 Deadline
//               GestureDetector(
//                 onTap: () => _pickDeadline(context),
//                 child: AbsorbPointer(
//                   child: TextField(
//                     decoration: InputDecoration(
//                       labelText: _selectedDate == null
//                           ? "Deadline"
//                           : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
//                       hintText: _selectedDate == null
//                           ? "Select Date"
//                           : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
//                       suffixIcon: const Icon(Icons.calendar_today),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // 🔹 Employee dropdown
//               DropdownSearch<Employee>(
//                 items: (fliter, loadProps) => employees,
//                 selectedItem: _selectedEmployee,
//                 itemAsString: (Employee e) => e.name,
//                 compareFn: (Employee a, Employee b) => a.id == b.id,
//                 popupProps: const PopupProps.menu(
//                   showSearchBox: true,
//                   fit: FlexFit.loose,
//                   searchFieldProps: TextFieldProps(
//                     decoration: InputDecoration(
//                       labelText: "Search for an Employee",
//                     ),
//                   ),
//                 ),
//                 decoratorProps: DropDownDecoratorProps(
//                   decoration: InputDecoration(
//                     labelText: "Assign to Employee",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//                 onChanged: (value) {
//                   setState(() => _selectedEmployee = value);
//                   FocusScope.of(context).unfocus();
//                 },
//               ),
//               const SizedBox(height: 16),

//               // 🔹 Task Priority
//               DropdownSearch<String>(
//                 items: (filter, loadProps) => ["High", "Medium", "Low"],
//                 selectedItem: _taskPriority,
//                 popupProps: const PopupProps.menu(fit: FlexFit.loose),
//                 decoratorProps: DropDownDecoratorProps(
//                   decoration: InputDecoration(
//                     labelText: "Set Task Priority",
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                 ),
//                 onChanged: (value) {
//                   setState(() => _taskPriority = value);
//                 },
//               ),
//               const SizedBox(height: 24),

//               Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton(
//                       style: ButtonStyle(
//                         backgroundColor: WidgetStateProperty.resolveWith<Color>(
//                           (state) => theme.colorScheme.primary,
//                         ),
//                       ),
//                       onPressed: () => context.pop(),
//                       child: const Text(
//                         "Cancel",
//                         style: TextStyle(color: Colors.white),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       style: ButtonStyle(
//                         backgroundColor: WidgetStateProperty.resolveWith<Color>(
//                           (state) => _isFormValid
//                               ? theme.colorScheme.primary
//                               : theme.colorScheme.primary.withValues(
//                                   alpha: 0.5,
//                                 ),
//                         ),
//                       ),
//                       onPressed: _submitTask,
//                       child: Text(
//                         "Add Task",
//                         style: TextStyle(
//                           color: _isFormValid
//                               ? Colors.white
//                               : Colors.white.withValues(alpha: 0.6),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 12),
//               Center(
//                 child: Text(
//                   'All fields are required to add a task',
//                   style: theme.textTheme.bodySmall?.copyWith(
//                     color: theme.colorScheme.onSurface,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/view/pages/taskScreen/add_task_details_screen.dart';
import 'package:oms/model/employee_model.dart';
import 'package:oms/blocs/task_form/task_form_bloc.dart';

class AddTaskScreen extends StatefulWidget {
  const AddTaskScreen({super.key});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();
  final FocusNode _descFocusNode = FocusNode();

  Employee? _selectedEmployee;
  String? _selectedPriority;
  DateTime? _selectedDeadline;

  @override
  void initState() {
    super.initState();
    context.read<TaskFormBloc>().add(LoadEmployeesEvent());

    _selectedEmployee = null;
    _selectedPriority = null;
    _selectedDeadline = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _titleFocusNode.unfocus();
      _descFocusNode.unfocus();
    });
  }

  Future<void> _pickDeadline(BuildContext context) async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      context.read<TaskFormBloc>().add(UpdateDeadlineEvent(picked));
      _selectedDeadline = picked;
    }
  }

  void _submitTask(TaskFormState state) {
    if (state.isFormValid) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddTaskDetailsScreen(
            title: state.title,
            description: state.description,
            deadline: state.deadline!,
            employee: state.employee!.name,
            empId: state.employee!.id,
            taskPriority: state.priority!,
          ),
        ),
      ).then((_) {
        _titleController.clear();
        _descController.clear();
        context.read<TaskFormBloc>().add(LoadEmployeesEvent());
      });
      setState(() {
        _selectedEmployee = null;
        _selectedPriority = null;
        _selectedDeadline = null;
      });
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

    return BlocBuilder<TaskFormBloc, TaskFormState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: const Text("Add New Task"),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.pop(),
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
                    "Task Details",
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Fill in the information below to create a new task",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 20),

                  TextField(
                    controller: _titleController,
                    focusNode: _titleFocusNode,
                    decoration: InputDecoration(
                      labelText: "Task Title",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (val) =>
                        context.read<TaskFormBloc>().add(UpdateTitleEvent(val)),
                    onTapOutside: (_) => _titleFocusNode.unfocus(),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _descController,
                    focusNode: _descFocusNode,
                    maxLines: null,
                    minLines: 4,
                    decoration: InputDecoration(
                      labelText: "Task Description",
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (val) => context.read<TaskFormBloc>().add(
                      UpdateDescriptionEvent(val),
                    ),
                    onTapOutside: (_) => _descFocusNode.unfocus(),
                  ),
                  const SizedBox(height: 16),

                  GestureDetector(
                    onTap: () => _pickDeadline(context),
                    child: AbsorbPointer(
                      child: TextField(
                        decoration: InputDecoration(
                          labelText: _selectedDeadline == null
                              ? "Deadline"
                              : "${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}",
                          hintText: "Select Date",
                          suffixIcon: const Icon(Icons.calendar_today),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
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
                        labelText: "Assign to Employee",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    onChanged: (val) {
                      setState(() => _selectedEmployee = val);
                      context.read<TaskFormBloc>().add(
                        UpdateEmployeeEvent(val!),
                      );
                    },
                  ),

                  const SizedBox(height: 16),

                  DropdownSearch<String>(
                    items: (f, p) => ["High", "Medium", "Low"],
                    selectedItem: _selectedPriority,
                    popupProps: const PopupProps.menu(fit: FlexFit.loose),
                    decoratorProps: DropDownDecoratorProps(
                      decoration: InputDecoration(
                        labelText: "Set Task Priority",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    onChanged: (val) {
                      setState(() => _selectedPriority = val);
                      context.read<TaskFormBloc>().add(
                        UpdatePriorityEvent(val!),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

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
                          onPressed: () => _submitTask(state),
                          child: Text(
                            "Add Task",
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
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      'All fields are required to add a task',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
