// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:oms/view/widgets/snackbars.dart';
// import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
// import 'package:http/http.dart' as http;
// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:share_plus/share_plus.dart';

// class CreateEmployeeScreen extends StatefulWidget {
//   const CreateEmployeeScreen({super.key});

//   @override
//   State<CreateEmployeeScreen> createState() => _CreateEmployeeScreenState();
// }

// class _CreateEmployeeScreenState extends State<CreateEmployeeScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   String? _selectedRole;
//   bool _isLoading = false;

//   /// Display-friendly roles
//   final List<String> roles = [
//     'CEO',
//     'General Manager',
//     'Product Manager',
//     'HR',
//     'Team Leader',
//     'Developer',
//     'UI-UX Designer',
//   ];

//   /// Map frontend label → backend role string
//   String mapRoleForBackend(String role) {
//     switch (role) {
//       case 'CEO':
//         return 'ceo';
//       case 'General Manager':
//         return 'general manager';
//       case 'Product Manager':
//         return 'product manager';
//       case 'HR':
//         return 'hr';
//       case 'Team Leader':
//         return 'team leader';
//       case 'Developer':
//         return 'developer';
//       case 'UI-UX Designer':
//         return 'ui-ux designer';
//       default:
//         return role.toLowerCase();
//     }
//   }

//   Future<void> showEmployeeDetailsCard(
//     BuildContext context, {
//     required String email,
//     required String generatedPassword,
//   }) {
//     return showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Card(
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             elevation: 6,
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(Icons.check_circle, color: Colors.green, size: 40),
//                   const SizedBox(height: 12),
//                   Text(
//                     "Employee Created",
//                     style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     "Share these credentials with the employee",
//                     style: TextStyle(fontSize: 14),
//                     textAlign: TextAlign.center,
//                   ),
//                   const SizedBox(height: 20),

//                   // Employee ID (Email) Section
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Theme.of(
//                         context,
//                       ).colorScheme.onSurface.withValues(alpha: 0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Employee ID:",
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                             color: Theme.of(
//                               context,
//                             ).colorScheme.onSurface.withValues(alpha: 0.7),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           email,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w500,
//                             color: Theme.of(context).colorScheme.onSurface,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 12),

//                   // Password Section
//                   Container(
//                     width: double.infinity,
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: Theme.of(
//                         context,
//                       ).colorScheme.onSurface.withValues(alpha: 0.1),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           "Temporary Password:",
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                             color: Theme.of(
//                               context,
//                             ).colorScheme.onSurface.withValues(alpha: 0.7),
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           generatedPassword,
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w500,
//                             color: Theme.of(context).colorScheme.onSurface,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   // Share Button
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Theme.of(context).colorScheme.primary,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                       ),
//                       onPressed: () {
//                         final shareText =
//                             """Login Credentials:\n\nEmployee ID: $email\nTemporary Password: $generatedPassword\n\nPlease use these credentials to log in and change your password.""";
//                         final box = context.findRenderObject() as RenderBox?;
//                         final origin = box != null
//                             ? box.localToGlobal(Offset.zero) & box.size
//                             : const Rect.fromLTWH(0, 0, 1, 1);
//                         SharePlus.instance.share(
//                           ShareParams(
//                             text: shareText,
//                             subject: "Login Credentials",
//                             sharePositionOrigin: origin,
//                           ),
//                         );
//                       },
//                       icon: const Icon(Icons.share, color: Colors.white),
//                       label: const Text(
//                         "Share Credentials",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 12),

//                   // Close Button
//                   SizedBox(
//                     width: double.infinity,
//                     child: TextButton(
//                       onPressed: () => Navigator.pop(context),
//                       child: Text(
//                         "Close",
//                         style: TextStyle(
//                           color: Theme.of(
//                             context,
//                           ).colorScheme.onSurface.withValues(alpha: 0.6),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   bool get _isFormValid =>
//       _nameController.text.isNotEmpty &&
//       _emailController.text.isNotEmpty &&
//       _selectedRole != null &&
//       !_isLoading;

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final primary = theme.colorScheme.primary;
//     final FlutterSecureStorage storage = const FlutterSecureStorage();

//     return Scaffold(
//       appBar: AppBar(title: const Text("Create Employee")),
//       body: Padding(
//         padding: const EdgeInsets.all(30),
//         child: Form(
//           key: _formKey,
//           onChanged: () => setState(() {}),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextFormField(
//                 controller: _nameController,
//                 autovalidateMode: AutovalidateMode.onUserInteraction,
//                 decoration: InputDecoration(
//                   labelText: "Enter name",
//                   prefixIcon: const Icon(Icons.person_outline),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 validator: (value) => (value == null || value.isEmpty)
//                     ? 'Please enter name'
//                     : null,
//                 onTapOutside: (_) => FocusScope.of(context).unfocus(),
//               ),
//               const SizedBox(height: 20),

//               TextFormField(
//                 controller: _emailController,
//                 autovalidateMode: AutovalidateMode.onUserInteraction,
//                 keyboardType: TextInputType.emailAddress,
//                 decoration: InputDecoration(
//                   labelText: "Enter email",
//                   prefixIcon: const Icon(Icons.email_outlined),
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty) {
//                     return 'Please enter email';
//                   }
//                   final emailRegex = RegExp(
//                     r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
//                   );
//                   if (!emailRegex.hasMatch(value)) {
//                     return 'Please enter a valid email';
//                   }
//                   return null;
//                 },
//                 onTapOutside: (_) => FocusScope.of(context).unfocus(),
//               ),
//               const SizedBox(height: 20),

// FormField<String>(
//   validator: (value) =>
//       _selectedRole == null ? "Please select a role" : null,
//   builder: (formFieldState) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         DropdownMenu<String>(
//           width: MediaQuery.of(context).size.width - 60,
//           initialSelection: _selectedRole,
//           label: const Text("Select role"),
//           leadingIcon: const Icon(Icons.work_outline),
//           menuHeight: 300,
//           inputDecorationTheme: InputDecorationTheme(
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//           ),
//           onSelected: (value) {
//             setState(() => _selectedRole = value);
//             FocusScope.of(context).unfocus();
//             formFieldState.didChange(value);
//           },
//           dropdownMenuEntries: roles.map((role) {
//             return DropdownMenuEntry<String>(
//               value: role,
//               label: role,
//             );
//           }).toList(),
//         ),
//         if (formFieldState.hasError)
//           Padding(
//             padding: const EdgeInsets.only(top: 5, left: 12),
//             child: Text(
//               formFieldState.errorText!,
//               style: TextStyle(color: theme.colorScheme.error),
//             ),
//           ),
//       ],
//     );
//   },
// ),
//               const SizedBox(height: 20),

//               SizedBox(
//                 width: double.infinity,
//                 child: FilledButton(
//                   onPressed: _isFormValid
//                       ? () async {
//                           if (_formKey.currentState!.validate()) {
//                             setState(() {
//                               _isLoading = true;
//                             });

//                             final name = _nameController.text.trim();
//                             final email = _emailController.text.trim();
//                             final role = mapRoleForBackend(_selectedRole!);

//                             try {
//                               final token = await storage.read(
//                                 key: 'jwt_token',
//                               );
//                               final response = await http.post(
//                                 Uri.parse(
//                                   'https://oms-shopcardd-server.onrender.com/api/auth/admin/create-user',
//                                 ),
//                                 headers: {
//                                   'Content-Type': 'application/json',
//                                   'Authorization': 'Bearer $token',
//                                 },
//                                 body: jsonEncode({
//                                   "name": name,
//                                   "email": email,
//                                   "role": role,
//                                 }),
//                               );

//                               if (response.statusCode == 201) {
//                                 final body = jsonDecode(response.body);
//                                 final generatedPassword =
//                                     body["generated_password"];

//                                 if (!context.mounted) return;

//                                 await showEmployeeDetailsCard(
//                                   context,
//                                   email: email,
//                                   generatedPassword: generatedPassword,
//                                 );

//                                 if (context.mounted) {
//                                   context.pop(true); // refresh employee list
//                                 }
//                               } else {
//                                 showAwesomeSnackBar(
//                                   context,
//                                   "Error",
//                                   "Failed: ${response.body}",
//                                   ContentType.failure,
//                                 );

//                                 ///remove kardena baadme
//                                 print("fail: ${response.statusCode}");
//                                 print("Response body: ${response.body}");
//                               }
//                             } catch (e) {
//                               showAwesomeSnackBar(
//                                 context,
//                                 "Error",
//                                 "Something went wrong: $e",
//                                 ContentType.failure,
//                               );
//                             } finally {
//                               if (mounted) {
//                                 setState(() {
//                                   _isLoading = false;
//                                 });
//                               }
//                             }
//                           }
//                         }
//                       : null,
//                   style: ButtonStyle(
//                     shape: WidgetStateProperty.all<RoundedRectangleBorder>(
//                       RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                     ),
//                     backgroundColor: WidgetStateProperty.resolveWith<Color>(
//                       (states) => _isFormValid
//                           ? primary
//                           : primary.withValues(alpha: 0.5),
//                     ),
//                   ),
//                   child: _isLoading
//                       ? Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             SizedBox(
//                               width: 20,
//                               height: 20,
//                               child: CircularProgressIndicator(
//                                 strokeWidth: 2,
//                                 valueColor: AlwaysStoppedAnimation<Color>(
//                                   Colors.white,
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(width: 12),
//                             Text(
//                               "Creating...",
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         )
//                       : Text(
//                           "Create Employee",
//                           style: TextStyle(
//                             color: _isFormValid
//                                 ? Colors.white
//                                 : Colors.white.withValues(alpha: 0.6),
//                           ),
//                         ),
//                 ),
//               ),

//               const SizedBox(height: 12),
//               Center(
//                 child: Text(
//                   'All fields are required to create an employee profile',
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
import 'package:go_router/go_router.dart';
import 'package:oms/blocs/create_employee/create_employee_bloc.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:share_plus/share_plus.dart';

class CreateEmployeeScreen extends StatefulWidget {
  const CreateEmployeeScreen({super.key});

  @override
  State<CreateEmployeeScreen> createState() => _CreateEmployeeScreenState();
}

Future<void> showEmployeeDetailsCard(
  BuildContext context, {
  required String email,
  required String generatedPassword,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 40),
                const SizedBox(height: 12),
                Text(
                  "Employee Created",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  "Share these credentials with the employee",
                  style: TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),

                // Employee ID (Email) Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Employee ID:",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        email,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Password Section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Temporary Password:",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        generatedPassword,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Share Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () {
                      final shareText =
                          """Login Credentials:\n\nEmployee ID: $email\nTemporary Password: $generatedPassword\n\nPlease use these credentials to log in and change your password.""";
                      final box = context.findRenderObject() as RenderBox?;
                      final origin = box != null
                          ? box.localToGlobal(Offset.zero) & box.size
                          : const Rect.fromLTWH(0, 0, 1, 1);
                      SharePlus.instance.share(
                        ShareParams(
                          text: shareText,
                          subject: "Login Credentials",
                          sharePositionOrigin: origin,
                        ),
                      );
                    },
                    icon: const Icon(Icons.share, color: Colors.white),
                    label: const Text(
                      "Share Credentials",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Close Button
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      "Close",
                      style: TextStyle(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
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

class _CreateEmployeeScreenState extends State<CreateEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  String? _selectedRole;

  final List<String> roles = [
    'CEO',
    'General Manager',
    'Product Manager',
    'HR',
    'Team Leader',
    'Developer',
    'UI-UX Designer',
  ];

  String mapRoleForBackend(String role) {
    switch (role) {
      case 'CEO':
        return 'ceo';
      case 'General Manager':
        return 'general manager';
      case 'Product Manager':
        return 'product manager';
      case 'HR':
        return 'hr';
      case 'Team Leader':
        return 'team leader';
      case 'Developer':
        return 'developer';
      case 'UI-UX Designer':
        return 'ui-ux designer';
      default:
        return role.toLowerCase();
    }
  }

  bool get _isFormValid =>
      _nameController.text.isNotEmpty &&
      _emailController.text.isNotEmpty &&
      _selectedRole != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return BlocProvider(
      create: (_) => CreateEmployeeBloc(storage: const FlutterSecureStorage()),
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text("Create Employee")),
        body: BlocConsumer<CreateEmployeeBloc, CreateEmployeeState>(
          listener: (context, state) async {
            if (state is CreateEmployeeFailure) {
              showAwesomeSnackBar(
                context,
                "Error",
                state.message,
                ContentType.failure,
              );
            } else if (state is CreateEmployeeSuccess) {
              await showEmployeeDetailsCard(
                context,
                email: state.email,
                generatedPassword: state.generatedPassword,
              );

              if (context.mounted) context.pop(true); // refresh employee list
            }
          },
          builder: (context, state) {
            final isLoading = state is CreateEmployeeLoading;

            return Padding(
              padding: const EdgeInsets.all(30),
              child: Form(
                key: _formKey,
                onChanged: () => setState(() {}),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: InputDecoration(
                        labelText: "Enter name",
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Please enter name' : null,
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    ),
                    const SizedBox(height: 20),

                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: "Enter email",
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Please enter email';
                        final emailRegex = RegExp(
                          r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
                        );
                        if (!emailRegex.hasMatch(v)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                    ),
                    const SizedBox(height: 20),

                    FormField<String>(
                      validator: (value) =>
                          _selectedRole == null ? "Please select a role" : null,
                      builder: (formFieldState) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DropdownMenu<String>(
                              width: MediaQuery.of(context).size.width - 60,
                              initialSelection: _selectedRole,
                              label: const Text("Select role"),
                              leadingIcon: const Icon(Icons.work_outline),
                              menuHeight: 300,
                              inputDecorationTheme: InputDecorationTheme(
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onSelected: (value) {
                                setState(() => _selectedRole = value);
                                FocusScope.of(context).unfocus();
                                formFieldState.didChange(value);
                              },
                              dropdownMenuEntries: roles.map((role) {
                                return DropdownMenuEntry<String>(
                                  value: role,
                                  label: role,
                                );
                              }).toList(),
                            ),
                            if (formFieldState.hasError)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 5,
                                  left: 12,
                                ),
                                child: Text(
                                  formFieldState.errorText!,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _isFormValid && !isLoading
                            ? () {
                                if (_formKey.currentState!.validate()) {
                                  context.read<CreateEmployeeBloc>().add(
                                    CreateEmployeeRequested(
                                      name: _nameController.text.trim(),
                                      email: _emailController.text.trim(),
                                      role: mapRoleForBackend(_selectedRole!),
                                    ),
                                  );
                                }
                              }
                            : null,
                        style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color>(
                                (states) => _isFormValid
                                    ? primary
                                    : primary.withValues(alpha: 0.5),
                              ),
                        ),
                        child: isLoading
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  const Text(
                                    "Creating...",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ],
                              )
                            : const Text(
                                "Create Employee",
                                style: TextStyle(color: Colors.white),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'All fields are required to create an employee profile',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.center,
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
