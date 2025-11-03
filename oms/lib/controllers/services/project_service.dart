import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:oms/model/project_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ProjectService {
  static const String baseUrl =
      'https://omsshopcarddserver-production-3962.up.railway.app/api';

  //Common headers with Bearer token
  static Future<Map<String, String>> getHeaders({
    bool isMultipart = false,
  }) async {
    final FlutterSecureStorage storage = const FlutterSecureStorage();
    final token = await storage.read(key: 'jwt_token');

    return {
      "Authorization": "Bearer $token",
      if (!isMultipart) "Content-Type": "application/json",
    };
  }
}
