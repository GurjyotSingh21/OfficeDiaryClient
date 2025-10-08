import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/profile_service.dart';
import 'package:oms/view/widgets/snackbars.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

class FirstTimeProfileSetupScreen extends StatefulWidget {
  const FirstTimeProfileSetupScreen({super.key});

  @override
  State<FirstTimeProfileSetupScreen> createState() =>
      _FirstTimeProfileSetupScreenState();
}

class _FirstTimeProfileSetupScreenState
    extends State<FirstTimeProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _phoneController;
  late TextEditingController _permAddressController;
  late TextEditingController _currAddressController;
  DateTime? _selectedDate;
  late TextEditingController _otpController;
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _roleController;
  late String oldPhoneNumber;
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _roleFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _otpFocusNode = FocusNode();
  final FocusNode _permAddressFocusNode = FocusNode();
  final FocusNode _currAddressFocusNode = FocusNode();

  File? _profilePhoto1;
  File? _profilePhoto2;
  String? _profilePhoto2Name;
  bool _sameAddress = false;

  // OTP state
  bool _otpRequested = false;
  bool _phoneValidated = false;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _permAddressController = TextEditingController();
    _currAddressController = TextEditingController();
    _otpController = TextEditingController();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _roleController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _nameFocusNode.unfocus();
      _emailFocusNode.unfocus();
      _roleFocusNode.unfocus();
      _phoneFocusNode.unfocus();
      _otpFocusNode.unfocus();
      _permAddressFocusNode.unfocus();
      _currAddressFocusNode.unfocus();
    });

    // Initialize controllers with existing user data
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final user = authState.user;
      _phoneController.text = user?['phoneNumber'] ?? '';
      _permAddressController.text = user?['permanentAddress'] ?? '';
      _currAddressController.text = user?['currentAddress'] ?? '';
      _nameController.text = user?['name'] ?? '';
      _emailController.text = user?['email'] ?? '';
      _roleController.text = authState.role;
      oldPhoneNumber = user?['phoneNumber'] ?? '';
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _permAddressController.dispose();
    _currAddressController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _roleController.dispose();

    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _roleFocusNode.dispose();
    _phoneFocusNode.dispose();
    _otpFocusNode.dispose();
    _permAddressFocusNode.dispose();
    _currAddressFocusNode.dispose();
    super.dispose();
  }

  // Pick DOB
  Future<void> _pickDOB(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(1950),
      initialDate: DateTime(1995),
      lastDate: DateTime(2015),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // 📸 Pick image for profile photo 1
  Future<void> _pickImage1(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) {
      setState(() => _profilePhoto1 = File(picked.path));
    }
  }

  void _showImagePickerOptionsForProfile1() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text("Take Photo"),
              onTap: () {
                Navigator.pop(context);
                _pickImage1(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text("Choose from Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage1(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // 📂 Pick file for profile photo 2
  Future<void> _pickFileForProfile2() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.image,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _profilePhoto2 = File(result.files.single.path!);
        _profilePhoto2Name = result.files.single.name;
      });
    }
  }

  // 📲 Send OTP
  Future<void> _requestOtp() async {
    try {
      if (_phoneController.text.length == 10) {
        final otp = await ProfileService.sendOtp(_phoneController.text);
        setState(() {
          _otpRequested = true;
        });
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("OTP Generated"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Use this OTP to validate your number:"),
                const SizedBox(height: 8),
                SelectableText(
                  otp["otp"].toString(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Close"),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Enter a valid phone number.")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to send OTP: $e")));
    }
  }

  // ✅ Verify OTP
  Future<void> _validateOtp() async {
    try {
      await ProfileService.verifyOtp(
        _phoneController.text,
        _otpController.text,
      );

      setState(() => _phoneValidated = true);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Phone number validated ✅")));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Invalid OTP ❌ $e")));
    }
  }

  void _showNotValidNumber() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("New phone number not validated❌")));
  }

  // 📝 Complete Profile
  Future<void> _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      // Upload images if selected
      String? profilePicUrl;
      String? photoIdUrl;

      if (_profilePhoto1 != null) {
        final res = await ProfileService.uploadProfilePic(_profilePhoto1!);
        print("profilePic url: ${res["profilepic"]}");
        profilePicUrl = res["profilepic"];
      } else {
        print("profile photo null");
      }

      if (_profilePhoto2 != null) {
        final res = await ProfileService.uploadPhotoId(_profilePhoto2!);
        photoIdUrl = res["photoidurl"];
      }
      final authBloc = context.read<AuthBloc>();
      final response = await ProfileService(authBloc: authBloc).completeProfile({
        "dateOfBirth":
            "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}",
        "phoneNumber": _phoneController.text,
        "currentAddress": _currAddressController.text,
        "permanentAddress": _permAddressController.text,
        "photoidurl": photoIdUrl ?? "",
        "profilepic": profilePicUrl ?? "",
      });

      if (response['success'] == true) {
        if (!context.mounted) return;

        context.read<AuthBloc>().add(
          UpdateUserRequested(
            userData: {
              "name": _nameController.text,
              "role": _roleController.text,
              "email": _emailController.text,
              "dateOfBirth":
                  "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}",
              "phoneNumber": _phoneController.text,
              "permanentAddress": _permAddressController.text,
              "currentAddress": _currAddressController.text,
              "profilepic": profilePicUrl,
              "photoidurl": photoIdUrl,
              "profileCompleted": true,
              "phoneVerified": true,
            },
          ),
        );

        context.read<AuthBloc>().add(SetProfileSetupDone(value: true));

        await Future.delayed(const Duration(seconds: 2));

        context.read<AuthBloc>().add(FetchProfileRequested());

        showAwesomeSnackBar(
          context,
          "Success",
          "Profile set up successfully.",
          ContentType.success,
        );

        context.go(AppPath.auth);
      } else {
        showAwesomeSnackBar(
          context,
          "Error",
          response['message'],
          ContentType.failure,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Profile Set up")),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is Authenticated) {
            final user = state.user;

            // Pre-fill controllers if needed
            _nameController.text = user?['name'] ?? '';
            _emailController.text = user?['email'] ?? '';
            _roleController.text = state.role;
            _phoneController.text = user?['phoneNumber'] ?? '';
            _permAddressController.text = user?['permanentAddress'] ?? '';
            _currAddressController.text = user?['currentAddress'] ?? '';
            oldPhoneNumber = user?['phoneNumber'] ?? '';

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text("Please enter valid details to setup your profile"),
                    const SizedBox(height: 12),
                    // --- Profile Photo #1 ---
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        GestureDetector(
                          onTap: _showImagePickerOptionsForProfile1,
                          child: CircleAvatar(
                            radius: 60,
                            backgroundImage: _profilePhoto1 != null
                                ? FileImage(_profilePhoto1!)
                                : null,
                            backgroundColor: Colors.grey[300],
                            child: _profilePhoto1 == null
                                ? const Text(
                                    "Pick an Image",
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontWeight: FontWeight.w300,
                                      fontSize: 12,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colorScheme.primary,
                            ),
                            child: const Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Icon(
                                Icons.edit,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text("Profile Picture"),
                    const SizedBox(height: 30),

                    // Read-only fields
                    TextFormField(
                      controller: _nameController,
                      focusNode: _nameFocusNode,
                      decoration: const InputDecoration(
                        labelText: "Name",
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      readOnly: true,
                      onTapOutside: (_) => _nameFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _roleController,
                      focusNode: _roleFocusNode,
                      decoration: const InputDecoration(
                        labelText: "Role",
                        prefixIcon: Icon(Icons.work_outline),
                      ),
                      readOnly: true,
                      onTapOutside: (_) => _roleFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _emailController,
                      focusNode: _emailFocusNode,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      readOnly: true,
                      onTapOutside: (_) => _emailFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 15),
                    GestureDetector(
                      onTap: () => _pickDOB(context),
                      child: AbsorbPointer(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: _selectedDate == null
                                ? "Date Of Birth"
                                : "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}",
                            hintText: _selectedDate == null
                                ? "Select Date"
                                : "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}",
                            suffixIcon: const Icon(Icons.calendar_today),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Phone with OTP
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _phoneController,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            focusNode: _phoneFocusNode,
                            decoration: InputDecoration(
                              labelText: "Phone Number",
                              prefixIcon: const Icon(Icons.phone_outlined),
                              suffixIcon: _phoneValidated
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                    )
                                  : null,
                            ),
                            keyboardType: TextInputType.phone,
                            validator: (v) => v == null || v.isEmpty
                                ? "Enter phone number"
                                : null,
                            onTapOutside: (_) => _phoneFocusNode.unfocus(),
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (!_otpRequested)
                          ElevatedButton(
                            onPressed: _requestOtp,
                            child: const Text("Get OTP"),
                          ),
                      ],
                    ),
                    if (_otpRequested && !_phoneValidated) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _otpController,
                              focusNode: _otpFocusNode,
                              decoration: const InputDecoration(
                                labelText: "Enter OTP",
                                prefixIcon: Icon(Icons.lock_outlined),
                              ),
                              keyboardType: TextInputType.number,
                              onTapOutside: (event) => _otpFocusNode.unfocus(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _validateOtp,
                            child: const Text("Validate"),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 15),

                    // Addresses
                    TextFormField(
                      controller: _permAddressController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      focusNode: _permAddressFocusNode,
                      decoration: const InputDecoration(
                        labelText: "Permanent Address",
                        prefixIcon: Icon(Icons.home_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? "Enter permanent address"
                          : null,
                      onTapOutside: (_) => _permAddressFocusNode.unfocus(),
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _currAddressController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      focusNode: _currAddressFocusNode,
                      decoration: const InputDecoration(
                        labelText: "Current Address",
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? "Enter current address"
                          : null,
                      onTapOutside: (_) => _currAddressFocusNode.unfocus(),
                    ),
                    Row(
                      children: [
                        Checkbox(
                          value: _sameAddress,
                          onChanged: (val) {
                            setState(() {
                              _sameAddress = val ?? false;
                              if (_sameAddress) {
                                _currAddressController.text =
                                    _permAddressController.text;
                              } else {
                                _currAddressController.clear();
                              }
                            });
                          },
                        ),
                        Text("Same as Permanent Address?"),
                      ],
                    ),
                    const SizedBox(height: 15),

                    //Profile Photo #2 (File Picker)
                    GestureDetector(
                      onTap: _pickFileForProfile2,
                      child: AbsorbPointer(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: "ID Proof",
                            prefixIcon: Icon(Icons.insert_drive_file_outlined),
                            suffixIcon: const Icon(Icons.upload_file),
                          ),
                          controller: TextEditingController(
                            text: _profilePhoto2Name ?? "",
                          ),
                          readOnly: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // Update button
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed:
                            _phoneController.toString() != oldPhoneNumber &&
                                _phoneValidated
                            ? _completeProfile
                            : _phoneController.toString() == oldPhoneNumber
                            ? _completeProfile
                            : _showNotValidNumber,
                        child: const Text(
                          "Update Profile",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
