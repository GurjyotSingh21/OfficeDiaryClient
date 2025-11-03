import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';

class ProfileService {
  final AuthBloc authBloc;
  ProfileService({required this.authBloc});
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app';

  // 🔑 Common headers with Bearer token
  static Future<Map<String, String>> _getHeaders({
    bool isMultipart = false,
  }) async {
    const FlutterSecureStorage storage = FlutterSecureStorage();
    final token = await storage.read(key: 'jwt_token');
    return {
      "Authorization": "Bearer $token",
      if (!isMultipart) "Content-Type": "application/json",
      // ✅ Do NOT set Content-Type for multipart
    };
  }

  // 🧩 1. Complete Profile API
  Future<Map<String, dynamic>> completeProfile(
    Map<String, dynamic> profileData,
  ) async {
    final headers = await _getHeaders(); // default JSON headers
    final uri = Uri.parse("$baseUrl/api/profile/complete");

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(profileData),
    );
    debugPrint("HEADER:$headers");
    debugPrint("STATUS: ${response.statusCode}");
    debugPrint("BODY: ${response.body}");

    Map<String, dynamic> responseBody;

    try {
      responseBody = jsonDecode(response.body);
      debugPrint("Response Body: $responseBody");
    } catch (_) {
      responseBody = {
        "message": response.body.isEmpty ? "No response body" : response.body,
      };
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      authBloc.add(
        UpdateUserRequested(
          userData: {...profileData, 'profileCompleted': true},
        ),
      );
      authBloc.add(SetProfileSetupDone(value: true));
      authBloc.add(FetchProfileRequested());
      return {"success": true, ...responseBody};
    } else {
      throw Exception(
        "Failed to complete profile: ${responseBody['message'] ?? response.body}",
      );
    }
  }

  // 🧩 2. Get Profile API
  static Future<Map<String, dynamic>> getProfile() async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse("$baseUrl/api/profile");

      final response = await http.get(uri, headers: headers);
      final responseBody = jsonDecode(response.body);

      debugPrint("Get Profile Response: $responseBody");

      if (response.statusCode == 200) {
        // ✅ Ensure all expected fields exist with safe defaults
        return {
          "name": responseBody["name"] ?? "",
          "email": responseBody["email"] ?? "",
          "dateOfBirth": responseBody["dateOfBirth"] ?? "",
          "dateOfJoining": responseBody["dateOfJoining"] ?? "",
          "phoneNumber": responseBody["phoneNumber"] ?? "",
          "phoneVerified": responseBody["phoneVerified"] ?? false,
          "currentAddress": responseBody["currentAddress"] ?? "",
          "permanentAddress": responseBody["permanentAddress"] ?? "",
          "photoidurl": responseBody["photoidurl"] ?? "",
          "profilepic": responseBody["profilepic"] ?? "",
          "milestonePic": responseBody["milestonePic"] ?? "",
          "profileCompleted": responseBody["profileCompleted"] ?? false,
        };
      } else {
        throw Exception(
          "Failed to fetch profile: ${responseBody['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      debugPrint("❌ Error fetching profile: $e");
      rethrow;
    }
  }

  // 🧩 3. Update profile API
  static Future<Map<String, dynamic>> updateProfile({
    String? phoneNumber,
    String? currentAddress,
    String? milestonePic,
  }) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/profile/edit");

    // Build request body only with non-null fields
    final Map<String, dynamic> body = {};
    if (phoneNumber != null) body['phoneNumber'] = phoneNumber;
    if (currentAddress != null) body['currentAddress'] = currentAddress;
    if (milestonePic != null) body['milestonePic'] = milestonePic;

    final response = await http.patch(
      uri,
      headers: {...headers, "Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    final responseBody = jsonDecode(response.body);
    debugPrint("Update Profile Response: $responseBody");

    if (response.statusCode == 200) {
      return responseBody;
    } else {
      throw Exception(
        "Failed to update profile: ${responseBody['message'] ?? response.body}",
      );
    }
  }

  // 🖼 4. Upload Profile Pic
  // static Future<Map<String, dynamic>> uploadProfilePic(File file) async {
  //   final headers = await _getHeaders(isMultipart: true);
  //   final uri = Uri.parse("$baseUrl/api/profile/upload-pic");

  //   var request = http.MultipartRequest("POST", uri);
  //   request.headers.addAll(headers);
  //   request.files.add(
  //     await http.MultipartFile.fromPath(
  //       'file',
  //       file.path,
  //     ),
  //   );
  //   final response = await request.send();
  //   final responseBody = await response.stream.bytesToString();
  //   print("Profile UPLOAD RESPONSE: ${response.statusCode}");
  //   print("Profile UPLOAD MESSAGE: $responseBody");
  //   if (response.statusCode == 200) {
  //     return jsonDecode(responseBody);
  //   } else {
  //     throw Exception("Failed to upload profile pic: $responseBody");
  //   }
  // }

  //🖼 4. Upload Profile Pic
  static Future<Map<String, dynamic>> uploadProfilePic(File file) async {
    final headers = await _getHeaders(isMultipart: true);
    final uri = Uri.parse("$baseUrl/api/profile/upload-pic");

    final mimeType = lookupMimeType(file.path);
    if (mimeType != 'image/jpeg' && mimeType != 'image/png') {
      throw Exception('Only JPG and PNG files under 2MB are allowed');
    }

    final request = http.MultipartRequest("POST", uri)
      ..headers.addAll(headers)
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: MediaType.parse(mimeType!),
        ),
      );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    debugPrint("Profile UPLOAD RESPONSE: ${response.statusCode}");
    debugPrint("Profile UPLOAD MESSAGE: $responseBody");

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      throw Exception("Failed to upload profile pic: $responseBody");
    }
  }

  //🖼 4. Upload Photo ID
  static Future<Map<String, dynamic>> uploadPhotoId(File file) async {
    final headers = await _getHeaders(isMultipart: true);
    final uri = Uri.parse("$baseUrl/api/profile/upload-photo-id");

    final mimeType = lookupMimeType(file.path);
    if (mimeType != 'image/jpeg' && mimeType != 'image/png') {
      throw Exception('Only JPG and PNG files under 2MB are allowed');
    }

    final request = http.MultipartRequest("POST", uri)
      ..headers.addAll(headers)
      ..files.add(
        await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: MediaType.parse(mimeType!),
        ),
      );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    debugPrint("Photo Id UPLOAD RESPONSE: ${response.statusCode}");
    debugPrint("Photo Id UPLOAD MESSAGE: $responseBody");

    if (response.statusCode == 200) {
      return jsonDecode(responseBody);
    } else {
      throw Exception("Failed to upload photo id: $responseBody");
    }
  }

  // 🏅 5. Upload Milestone Pic
  static Future<Map<String, dynamic>> uploadMilestonePic(File file) async {
    final headers = await _getHeaders(isMultipart: true);
    final uri = Uri.parse("$baseUrl/api/profile/upload-milestone");

    var request = http.MultipartRequest("PUT", uri);
    request.headers.addAll(headers);
    request.files.add(
      await http.MultipartFile.fromPath("photoIdUrl", file.path),
    );

    final response = await request.send();
    final responseBody = jsonDecode(await response.stream.bytesToString());

    if (response.statusCode == 200) {
      return responseBody;
    } else {
      throw Exception(
        "Failed to upload milestone pic: ${responseBody['message']}",
      );
    }
  }

  // 📲 6. Send OTP
  static Future<Map<String, dynamic>> sendOtp(String phoneNumber) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/profile/send-otp");

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({"phoneNumber": phoneNumber}),
    );

    final responseBody = jsonDecode(response.body);
    if (response.statusCode == 200) {
      debugPrint(response.body);
      return responseBody;
    } else {
      throw Exception("Failed to send OTP: ${responseBody['message']}");
    }
  }

  // 📲 7. Verify OTP
  static Future<Map<String, dynamic>> verifyOtp(
    String phoneNumber,
    String otp,
  ) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/profile/verify-otp");

    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode({"phoneNumber": phoneNumber, "otp": otp}),
    );

    final responseBody = jsonDecode(response.body);
    if (response.statusCode == 200) {
      return responseBody;
    } else {
      throw Exception("Failed to verify OTP: ${responseBody['message']}");
    }
  }
}
