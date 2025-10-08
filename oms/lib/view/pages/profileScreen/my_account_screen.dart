import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/profile_service.dart';

class MyAccountScreen extends StatefulWidget {
  const MyAccountScreen({super.key});

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _phoneController;
  late String oldPhoneNumber;
  late TextEditingController _currAddressController;
  late TextEditingController _otpController;

  // bool _sameAddress = false;

  // OTP state
  bool _otpRequested = false;
  bool _phoneValidated = false;

  @override
  void initState() {
    super.initState();

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      oldPhoneNumber = authState.user?['phoneNumber'] ?? "";

      _phoneController = TextEditingController(
        text: authState.user?['phoneNumber'] ?? "",
      );
      _currAddressController = TextEditingController(
        text: authState.user?['currentAddress'] ?? "",
      );
      _otpController = TextEditingController();
    }
  }

  // 📲 Send OTP
  Future<void> _requestOtp() async {
    try {
      if (_phoneController.text.length == 10) {
        await ProfileService.sendOtp(_phoneController.text);
        setState(() => _otpRequested = true);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP sent to your phone number.")),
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

  // 📝 Update Profile
  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final response = await ProfileService.updateProfile(
        phoneNumber: _phoneController.text,
        currentAddress: _currAddressController.text,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"] ?? "Profile updated")),
      );

      context.pop();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final String name = authState.user?['name'] ?? "Unknown";
      final String role = authState.userRole ?? "N/A";
      final String email = authState.user?['email'] ?? "no-email";
      final String permanentAdd =
          authState.user?['permanentAddress'] ?? "no-PermanentAddress";

      return Scaffold(
        appBar: AppBar(title: const Text("Edit Profile")),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Text("You can edit some of your personal details here"),
                const SizedBox(height: 30),

                // Read-only fields
                TextFormField(
                  initialValue: name,
                  decoration: const InputDecoration(
                    labelText: "Name",
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  readOnly: true,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  initialValue: role.toUpperCase(),
                  decoration: const InputDecoration(
                    labelText: "Role",
                    prefixIcon: Icon(Icons.work_outline),
                  ),
                  readOnly: true,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  initialValue: email,
                  decoration: const InputDecoration(
                    labelText: "Email",
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  readOnly: true,
                ),
                const SizedBox(height: 15),

                // Phone with OTP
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
                        validator: (v) => v == null || v.isEmpty
                            ? "Enter phone number"
                            : null,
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
                          decoration: const InputDecoration(
                            labelText: "Enter OTP",
                            prefixIcon: Icon(Icons.lock_outlined),
                          ),
                          keyboardType: TextInputType.number,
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
                  initialValue: permanentAdd,
                  decoration: const InputDecoration(
                    labelText: "Permanent Address",
                    prefixIcon: Icon(Icons.home_outlined),
                  ),
                  readOnly: true,
                ),
                const SizedBox(height: 15),
                TextFormField(
                  controller: _currAddressController,
                  decoration: const InputDecoration(
                    labelText: "Current Address",
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) =>
                      v == null || v.isEmpty ? "Enter current address" : null,
                ),
                // Row(
                //   children: [
                //     Checkbox(
                //       value: _sameAddress,
                //       onChanged: (val) {
                //         setState(() {
                //           _sameAddress = val ?? false;
                //           if (_sameAddress) {
                //             _currAddressController.text = permanentAdd;
                //           } else {
                //             _currAddressController.clear();
                //           }
                //         });
                //       },
                //     ),
                //     const Text("Same as Permanent Address?"),
                //   ],
                // ),
                const SizedBox(height: 30),

                // Update button
                SizedBox(
                  width: double.infinity,

                  child: FilledButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    onPressed:
                        _phoneController.toString() != oldPhoneNumber &&
                            _phoneValidated
                        ? _updateProfile
                        : _phoneController.toString() == oldPhoneNumber
                        ? _updateProfile
                        : _showNotValidNumber,
                    child: const Text(
                      "Update",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return const Center(child: CircularProgressIndicator());
  }
}
