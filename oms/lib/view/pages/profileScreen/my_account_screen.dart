import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class MyAccountScreen extends StatefulWidget {
  final String name;
  final String role;
  final String dob;
  final File? image;

  const MyAccountScreen({
    super.key,
    required this.name,
    required this.role,
    required this.dob,
    this.image,
  });

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _dobController;
  String? _selectedRole;
  File? _image;

  final List<String> roles = [
    'Admin',
    'HR',
    'Product Manager',
    'Team Leader',
    'Developer',
    'UI-UX',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.name);
    _dobController = TextEditingController(text: widget.dob);

    // normalize role value
    if (roles.contains(widget.role)) {
      _selectedRole = widget.role;
    } else {
      _selectedRole = roles.firstWhere(
        (r) => r.toLowerCase() == widget.role.toLowerCase(),
        orElse: () => widget.role,
      );
    }

    _image = widget.image;
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobController.text = "${picked.day}/${picked.month}/${picked.year}";
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: const Text("Take Photo"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text("Choose from Gallery"),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  bool get _isFormValid =>
      _nameController.text.isNotEmpty &&
      _dobController.text.isNotEmpty &&
      _selectedRole != null;

  void _updateProfile() {
    if (_formKey.currentState!.validate()) {
      context.go(
        '/profile',
        extra: {
          "name": _nameController.text,
          "dob": _dobController.text,
          "role": _selectedRole,
          "image": _image,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              Container(height: 170, color: theme.colorScheme.primary),
              Positioned(
                bottom: -75,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: _showImagePickerOptions, // tap profile photo
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: theme.brightness == Brightness.light
                              ? Colors.white
                              : Colors.black,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _image != null
                              ? Image.file(
                                  _image!,
                                  width: 120,
                                  height: 138,
                                  fit: BoxFit.cover,
                                )
                              : Image.asset(
                                  'assets/ProfilePhoto.JPG',
                                  width: 120,
                                  height: 138,
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),
                    ),
                    Container(
                      width: 33,
                      height: 33,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: theme.colorScheme.primary,
                      ),
                      child: IconButton(
                        icon: const Icon(
                          Icons.mode_edit_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                        onPressed: _showImagePickerOptions, // edit icon also works
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 90),

          // --- Form ---
          Form(
            key: _formKey,
            onChanged: () => setState(() {}),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: "Name",
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) =>
                        value!.isEmpty ? "Enter your name" : null,
                  ),
                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: () => _pickDate(context),
                    child: AbsorbPointer(
                      child: TextField(
                        controller: _dobController,
                        decoration: const InputDecoration(
                          labelText: "Date of Birth",
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  DropdownButtonFormField<String>(
                    value: _selectedRole,
                    items: roles
                        .map(
                          (role) =>
                              DropdownMenuItem(value: role, child: Text(role)),
                        )
                        .toList(),
                    onChanged: (val) => setState(() => _selectedRole = val),
                    decoration: const InputDecoration(
                      labelText: "Role",
                      prefixIcon: Icon(Icons.work_outline),
                    ),
                    validator: (value) =>
                        value == null ? "Please select a role" : null,
                  ),

                  const SizedBox(height: 30),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isFormValid ? _updateProfile : null,
                      child: const Text("Update Profile"),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
