import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/blocs/emp_leave/emp_leave_bloc.dart';
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';
import 'package:oms/controllers/router/go_router.dart';
import 'package:oms/controllers/services/leave_service.dart';

class ApplyLeaveScreen extends StatefulWidget {
  const ApplyLeaveScreen({super.key});

  @override
  State<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends State<ApplyLeaveScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final titleController = TextEditingController();
  final descController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _departmentController = TextEditingController();

  String selectedDept = '';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  final departments = ['HR', 'Finance', 'Engineering', 'Marketing'];

  final ImagePicker _picker = ImagePicker();
  List<File> selectedFiles = [];

  @override
  void initState() {
    super.initState();

    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final user = authState.user;
      print("The User is $user");
      print("The User email is ${user?['email']}");

      nameController.text = user?['name'] ?? '';
      _departmentController.text = authState.role;

      LeaveService(
        userId: user?['id'].toString() ?? '',
        email: user?['email'] ?? '',
      ).getLeaveByEmpId();
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    titleController.dispose();
    descController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  Future<void> _submitLeave() async {
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a start and end date.')),
      );
      return;
    }
    if (_endDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('End date cannot be before start date.')),
      );
      return;
    }

    context.pop();
    setState(() {
      _isLoading = true;
    });

    const String baseUrl =
        'https://omsshopcarddserver-production-934b.up.railway.app';
    final FlutterSecureStorage storage = const FlutterSecureStorage();
    var uri = Uri.parse("$baseUrl/api/leaves/apply");

    try {
      final token = await storage.read(key: 'jwt_token');
      var request = http.MultipartRequest('POST', uri);

      request.headers.addAll({'Authorization': 'Bearer $token'});

      final authState = context.read<AuthBloc>().state;
      String userId = '';
      String userEmail = '';
      String userRole = '';

      if (authState is Authenticated) {
        final user = authState.user;
        userId = user?['id'].toString() ?? '';
        userEmail = user?['email'] ?? '';
        userRole = authState.role;
      }

      print("User ID: $userId, Email: $userEmail, Role: $userRole");

      request.fields.addAll({
        'user_id': userId,
        'user_name': nameController.text,
        'email_id': userEmail,
        'role': userRole,
        'leave_type': titleController.text,
        'start_date': DateFormat('yyyy-MM-dd').format(_startDate!),
        'end_date': DateFormat('yyyy-MM-dd').format(_endDate!),
        'reason': descController.text,
      });

      // Attach file if selected (API expects single "document")
      if (selectedFiles.isNotEmpty) {
        final file = selectedFiles.first;

        // detect mime type
        String mimeType = file.path.endsWith(".pdf")
            ? "application/pdf"
            : "image/jpeg";

        request.files.add(
          await http.MultipartFile.fromPath(
            'documentInfo',
            file.path,
            contentType: MediaType.parse(mimeType),
          ),
        );
        print("Attached file: ${file.path}");
      }

      var response = await request.send();

      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('Success Leave response ${response.statusCode}: $responseBody');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Leave application submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        if (mounted) context.pop(true);
      } else {
        print("Error Response Body: $responseBody");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('API Error: ${response.statusCode} - $responseBody'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> pickImages() async {
    final List<XFile>? images = await _picker.pickMultiImage(imageQuality: 70);
    if (images != null) {
      setState(() {
        selectedFiles.addAll(images.map((img) => File(img.path)));
      });
    }
  }

  Future<void> pickImageFromCamera() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );
    if (image != null) {
      setState(() {
        selectedFiles.add(File(image.path));
      });
    }
  }

  Future<void> pickFiles() async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'jpeg', 'pdf', 'doc', 'docx'],
    );
    if (result != null) {
      setState(() {
        selectedFiles.addAll(result.paths.map((p) => File(p!)));
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime now = DateTime.now();

    final DateTime initialDate = isStartDate ? now : (_startDate ?? now);

    final DateTime firstDate = isStartDate ? now : (_startDate ?? now);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        final formattedDate = DateFormat('yyyy-MM-dd').format(picked);

        if (isStartDate) {
          _startDate = picked;
          _startDateController.text = formattedDate;

          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = null;
            _endDateController.clear();
          }
        } else {
          if (_startDate == null) {
            _startDate = now;
            _startDateController.text = DateFormat('yyyy-MM-dd').format(now);
          }

          if (picked.isAtSameMomentAs(
            DateTime(_startDate!.year, _startDate!.month, _startDate!.day),
          )) {
            _endDate = DateTime(
              picked.year,
              picked.month,
              picked.day,
              23,
              59,
              59,
              999,
            );
          } else {
            _endDate = picked;
          }

          _endDateController.text = DateFormat('yyyy-MM-dd').format(_endDate!);
        }
      });
    }
  }

  void _showConfirmationSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Submit Leave",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
              ),
              const SizedBox(height: 12),
              const Text(
                "Double check your leave details to ensure everything is correct. Do you want to proceed?",
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.grey,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5B2EEA),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _submitLeave,
                  child: const Text(
                    "Yes, Submit",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 11),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFF5B2EEA)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(
                    "No, Let me check",
                    style: TextStyle(color: Color(0xFF5B2EEA)),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 0,
        leading: IconButton(
          tooltip: "Back",
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Submit Leave",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // _buildLabel("Name"),
                // _buildInputField(
                //   controller: nameController,
                //   hint: "Enter your full name",
                // ),
                const SizedBox(height: 18),
                _buildLabel("Leave Title"),
                _buildInputField(
                  controller: titleController,
                  hint: "e.g., Sick Leave, Vacation",
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("Start Date"),
                          _buildDatePickerField(
                            controller: _startDateController,
                            hint: "Date",
                            onTap: () => _selectDate(context, true),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel("End Date"),
                          _buildDatePickerField(
                            controller: _endDateController,
                            hint: "Date",
                            onTap: () => _selectDate(context, false),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _buildLabel("Leave Description (Reason)"),
                TextFormField(
                  controller: descController,
                  minLines: 4,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  validator: (val) =>
                      (val == null || val.trim().isEmpty) ? 'Required' : null,
                  decoration: InputDecoration(
                    hintText: "Write description",
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 18),
                // _buildLabel("Which Department"),

                //  _buildInputField(
                //   controller: _departmentController,
                //   hint: "Department",
                //   readOnly: true,
                // ),
                const SizedBox(height: 18),
                _buildLabel("Attach Files/Images (Optional)"),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: pickImages,
                        icon: const Icon(
                          Icons.photo_library,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Gallery",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5B2EEA),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: pickImageFromCamera,
                        icon: const Icon(Icons.camera_alt, color: Colors.white),
                        label: const Text(
                          "Camera",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5B2EEA),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: pickFiles,
                        icon: const Icon(
                          Icons.attach_file,
                          color: Colors.white,
                        ),
                        label: const Text(
                          "Files",
                          style: TextStyle(color: Colors.white),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5B2EEA),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                selectedFiles.isEmpty
                    ? const Text(
                        "No files selected",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      )
                    : Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: selectedFiles.map((file) {
                          final isImage =
                              file.path.endsWith(".jpg") ||
                              file.path.endsWith(".png") ||
                              file.path.endsWith(".jpeg");
                          return Stack(
                            children: [
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.grey),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: isImage
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          file,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.insert_drive_file,
                                        size: 40,
                                        color: Colors.grey,
                                      ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      selectedFiles.remove(file);
                                    });
                                  },
                                  child: const CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.black54,
                                    child: Icon(
                                      Icons.close,
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF5B2EEA),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              _showConfirmationSheet();
                            }
                          },
                    child: _isLoading
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Text(
                            'Submit leave',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 18),
                const Center(
                  child: Text(
                    "All fields are required to apply for leave.",
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 14,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      validator: (val) =>
          (val == null || val.trim().isEmpty) ? 'Required' : null,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),

        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
      ),
    );
  }

  Widget _buildDatePickerField({
    required TextEditingController controller,
    required String hint,
    required VoidCallback onTap,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      onTap: onTap,
      validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
      decoration: InputDecoration(
        hintText: hint,
        suffixIcon: const Icon(Icons.calendar_today, size: 20),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
      ),
    );
  }

  Widget _buildDropdown({
    required String? value,
    required String hint,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      onChanged: onChanged,
      validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
      ),
    );
  }
}
