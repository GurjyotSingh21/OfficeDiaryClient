import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/profile_setup/profile_setup_bloc.dart';
import 'package:oms/controllers/router/router.dart';
import 'package:oms/view/widgets/snackbars.dart';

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

  File? _profilePhoto1;
  File? _profilePhoto2;
  String? _profilePhoto2Name;
  bool _sameAddress = false;

  // OTP state
  bool _otpRequested = false;
  bool _phoneValidated = false;
  Timer? _otpTimer;
  int _remainingSeconds = 0;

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

    // Fill from Authenticated state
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
    _otpTimer?.cancel();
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
    if (picked != null) setState(() => _selectedDate = picked);
  }

  // Pick images
  Future<void> _pickImage1(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null) setState(() => _profilePhoto1 = File(picked.path));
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

  void _startOtpTimer() {
    setState(() => _remainingSeconds = 300); // 5 minutes = 300 seconds
    _otpTimer?.cancel();
    _otpTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        timer.cancel();
        setState(() => _otpRequested = false);
      }
    });
  }

  void _showNotValidNumber() {
    showAwesomeSnackBar(
      context,
      "Error",
      "New phone number not validated❌",
      ContentType.failure,
    );
  }

  void _onUpdateProfile() {
    if (!_formKey.currentState!.validate()) return;

    final isPhoneUnchanged = _phoneController.text == oldPhoneNumber;
    if (!isPhoneUnchanged && !_phoneValidated) {
      _showNotValidNumber();
      return;
    }

    context.read<ProfileSetupBloc>().add(
      CompleteProfileEvent(
        data: {
          "dateOfBirth": _selectedDate != null
              ? "${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}"
              : "",
          "phoneNumber": _phoneController.text,
          "currentAddress": _currAddressController.text,
          "permanentAddress": _permAddressController.text,
        },
        profilePhoto: _profilePhoto1,
        photoId: _profilePhoto2,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile Set up")),
      body: BlocListener<ProfileSetupBloc, ProfileSetupState>(
        listener: (context, state) {
          if (state is OtpSent) {
            setState(() {
              _otpRequested = true;
              _startOtpTimer();
            });
            showAwesomeSnackBar(
              context,
              "OTP Generated",
              "OTP sent successfully",
              ContentType.success,
            );
          } else if (state is OtpVerified) {
            setState(() => _phoneValidated = true);
            showAwesomeSnackBar(
              context,
              "Phone Verified",
              "Phone number validated ✅",
              ContentType.success,
            );
          } else if (state is ProfileSetupSuccess) {
            showAwesomeSnackBar(
              context,
              "Success",
              "Profile set up successfully",
              ContentType.success,
            );
            WidgetsBinding.instance.addPostFrameCallback((_) {
              context.go(AppPath.empHome);
            });
          } else if (state is ProfileSetupFailure) {
            showAwesomeSnackBar(
              context,
              "Error",
              state.message,
              ContentType.failure,
            );
          }
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is! Authenticated) {
              return const Center(child: CircularProgressIndicator());
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Text("Please enter valid details to setup your profile"),
                    const SizedBox(height: 12),

                    // Profile photo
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
                                      fontSize: 12,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        const Positioned(
                          bottom: 0,
                          right: 4,
                          child: CircleAvatar(
                            radius: 16,
                            child: Icon(Icons.edit, size: 18),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: "Name",
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _roleController,
                      decoration: const InputDecoration(
                        labelText: "Role",
                        prefixIcon: Icon(Icons.work_outline),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      readOnly: true,
                    ),
                    const SizedBox(height: 15),

                    // DOB
                    GestureDetector(
                      onTap: () => _pickDOB(context),
                      child: AbsorbPointer(
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: _selectedDate == null
                                ? "Date Of Birth"
                                : "${_selectedDate!.year}-${_selectedDate!.month}-${_selectedDate!.day}",
                            suffixIcon: const Icon(Icons.calendar_today),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    // Phone + OTP
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _phoneController,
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
                            readOnly: _phoneValidated ? true : false,
                            validator: (v) => v == null || v.isEmpty
                                ? "Enter phone number"
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (!_otpRequested)
                          ElevatedButton(
                            onPressed: () {
                              final phone = _phoneController.text.trim();

                              // Validate phone before sending OTP
                              if (!RegExp(r'^[0-9]{10}$').hasMatch(phone)) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Enter a valid phone number"),
                                  ),
                                );
                                return; // stop execution
                              }

                              // If valid, request OTP
                              context.read<ProfileSetupBloc>().add(
                                RequestOtpEvent(phoneNumber: phone),
                              );
                            },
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
                              decoration: const InputDecoration(
                                labelText: "Enter OTP",
                                prefixIcon: Icon(Icons.lock_outlined),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: () {
                              context.read<ProfileSetupBloc>().add(
                                VerifyOtpEvent(
                                  phoneNumber: _phoneController.text,
                                  otp: _otpController.text,
                                ),
                              );
                            },
                            child: const Text("Validate"),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (_remainingSeconds > 0)
                        Text(
                          "OTP will be valid for ${(_remainingSeconds ~/ 60).toString().padLeft(2, '0')}:${(_remainingSeconds % 60).toString().padLeft(2, '0')}",
                          style: const TextStyle(color: Colors.orangeAccent),
                          textAlign: TextAlign.left,
                        )
                      else
                        TextButton.icon(
                          onPressed: () {
                            context.read<ProfileSetupBloc>().add(
                              RequestOtpEvent(
                                phoneNumber: _phoneController.text,
                              ),
                            );
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text("Request OTP Again"),
                        ),
                    ],

                    const SizedBox(height: 15),

                    // Addresses
                    TextFormField(
                      controller: _permAddressController,
                      decoration: const InputDecoration(
                        labelText: "Permanent Address",
                        prefixIcon: Icon(Icons.home_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? "Enter permanent address"
                          : null,
                    ),
                    const SizedBox(height: 15),
                    TextFormField(
                      controller: _currAddressController,
                      decoration: const InputDecoration(
                        labelText: "Current Address",
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (v) => v == null || v.isEmpty
                          ? "Enter current address"
                          : null,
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
                        const Text("Same as Permanent Address?"),
                      ],
                    ),
                    const SizedBox(height: 15),

                    // ID Proof
                    GestureDetector(
                      onTap: _pickFileForProfile2,
                      child: AbsorbPointer(
                        child: TextFormField(
                          decoration: const InputDecoration(
                            labelText: "ID Proof",
                            prefixIcon: Icon(Icons.insert_drive_file_outlined),
                            suffixIcon: Icon(Icons.upload_file),
                          ),
                          controller: TextEditingController(
                            text: _profilePhoto2Name ?? "",
                          ),
                          readOnly: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _onUpdateProfile,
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
          },
        ),
      ),
    );
  }
}
