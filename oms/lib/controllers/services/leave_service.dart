import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:oms/controllers/services/base_api_service.dart';
import 'package:oms/model/leave_model.dart';

class LeaveService extends BaseApiService {
  final String userId;
  final String email;

  LeaveService({required this.userId, required this.email});

  Future<List<LeaveModel>> getLeaveByEmpId() async {
    try {
      final response = await getRequest('/api/leaves/$userId?email=$email');
      final body = jsonDecode(response.body);
      if (body['leave'] != null && body['leave'] is List) {
        return (body['leave'] as List)
            .map((e) => LeaveModel.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      throw ApiException('Error fetching leave: $e');
    }
  }

  Future<List<LeaveModel>> getAllEmpLeaves() async {
    try {
      final response = await getRequest('/api/leaves/');
      final body = jsonDecode(response.body);
      debugPrint("Response of Leave: ${response.body}");
      if (body['leaves'] != null) {
        return (body['leaves'] as List)
            .map((e) => LeaveModel.fromJson(e))
            .toList();
      }
      if (body is List) {
        return (body).map((e) => LeaveModel.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      throw ApiException('Error fetching leaves: $e');
    }
  }

  Future<LeaveModel> updateLeaveStatus(String leaveId, String status) async {
    final response = await patchRequest('/api/leaves/statusapproved/$leaveId', {
      'status': status,
    });
    final body = jsonDecode(response.body);
    return LeaveModel.fromJson(body);
  }

  Future<LeaveModel> deleteLeave(String leaveId) async {
    final response = await deleteRequest('/api/leaves/delete/$leaveId');
    final body = jsonDecode(response.body);
    return LeaveModel.fromJson(body);
  }
}
