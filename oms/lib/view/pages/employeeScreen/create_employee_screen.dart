import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CreateEmployeeScreen extends StatefulWidget {
  const CreateEmployeeScreen({super.key});

  @override
  State<CreateEmployeeScreen> createState() => _CreateEmployeeScreenState();
}

class _CreateEmployeeScreenState extends State<CreateEmployeeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  String? _selectedRole;

  /// Display-friendly roles
  final List<String> roles = [
    'CEO',
    'General Manager',
    'Product Manager',
    'HR',
    'Team Leader',
    'Developer',
    'UI-UX Designer',
  ];

  /// Map frontend label → backend role string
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
      _selectedRole != null &&
      _phoneController.text.isNotEmpty &&
      _whatsappController.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final FlutterSecureStorage _storage = const FlutterSecureStorage();

    return Scaffold(
      appBar: AppBar(title: const Text("Create Employee")),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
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
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Please enter name'
                        : null,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
          
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: "Enter email",
                      prefixIcon: const Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter email';
                      }
                      final emailRegex = RegExp(
                        r'^[a-zA-Z0-9.]+@[a-zA-Z0-9]+\.[a-zA-Z]+',
                      );
                      if (!emailRegex.hasMatch(value)) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: "Enter Phone Number",
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Please enter phone number'
                        : null,
                    onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _whatsappController,
                    decoration: InputDecoration(
                      labelText: "Enter Whatsapp Number",
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Please enter Whatsapp number'
                        : null,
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
                              padding: const EdgeInsets.only(top: 5, left: 12),
                              child: Text(
                                formFieldState.errorText!,
                                style: TextStyle(color: theme.colorScheme.error),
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
                      onPressed: _isFormValid
                          ? () async {
                              if (_formKey.currentState!.validate()) {
                                final name = _nameController.text.trim();
                                final email = _emailController.text.trim();
                                final phone = _phoneController.text.trim();
                                final whatsapp = _whatsappController.text.trim();
                                final role = mapRoleForBackend(_selectedRole!);
          
                                try {
                                  final token = await _storage.read(
                                    key: 'jwt_token',
                                  );
                                  final response = await http.post(
                                    Uri.parse(
                                      'https://omsshopcarddserver-production.up.railway.app/api/auth/admin/create-user',
                                    ),
                                    headers: {
                                      'Content-Type': 'application/json',
                                      'Authorization': 'Bearer $token',
                                    },
                                    body: jsonEncode({
                                      "name": name,
                                      "email": email,
                                      "phone": phone,
                                      "whatsapp": whatsapp,
                                      "role": role,
                                    }),
                                  );
          
                                  if (response.statusCode == 201) {
                                    final body = jsonDecode(response.body);
                                    final generatedPassword =
                                        body["generated_password"];
          
                                    showAwesomeSnackBar(
                                      context,
                                      "Employee Created",
                                      "Temporary password: $generatedPassword",
                                      ContentType.success,
                                    );
          
                                    ///remove kardena baadme
                                    print("success: ${response.statusCode}");
                                    print("Response body: ${response.body}");
                                    context.pop(true); // refresh employee list
                                  } else {
                                    showAwesomeSnackBar(
                                      context,
                                      "Error",
                                      "Failed: ${response.body}",
                                      ContentType.failure,
                                    );
          
                                    ///remove kardena baadme
                                    print("fail: ${response.statusCode}");
                                    print("Response body: ${response.body}");
                                  }
                                } catch (e) {
                                  showAwesomeSnackBar(
                                    context,
                                    "Error",
                                    "Something went wrong: $e",
                                    ContentType.failure,
                                  );
                                }
                              }
                            }
                          : null,
                      style: ButtonStyle(
                        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        backgroundColor: WidgetStateProperty.resolveWith<Color>(
                          (states) => _isFormValid
                              ? primary
                              : primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        "Create Employee",
                        style: TextStyle(
                          color: _isFormValid
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.6),
                        ),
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
          ),
        ),
      ),
    );
  }
}
