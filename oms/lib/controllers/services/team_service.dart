import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:oms/model/team_list_model.dart';
import 'dart:convert';
import 'package:oms/model/team_model.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TeamService {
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

  /// 📘 Create a new team
  /// Endpoint: POST /teams/create
  /// Roles allowed: admin, ceo, generalManager, productManager
  ///
  /// Request body example:
  /// {
  ///   "name": "Team Alpha",
  ///   "description": "Handles frontend and UI/UX",
  ///   "created_by": "user_id",
  ///   "team_leader_id": "user_id" // optional
  /// }
  Future<http.Response> createTeam(Map<String, dynamic> body) async {
    debugPrint("create team recieved");
    final headers = await getHeaders();

    final uri = Uri.parse('$baseUrl/admin/employees/teams/create');
    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );

      debugPrint("Team create status code ${response.statusCode}");
      debugPrint("Team create message ${response.body}");
      // ✅ Handle validation or return directly
      final jsonData = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        if (jsonData['success'] == true) {
          return response;
        } else {
          throw Exception(jsonData['message'] ?? 'Unknown error occurred');
        }
      } else {
        throw Exception(
          'Failed to create team: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error creating team: $e');
    }
  }

  Future<List<TeamModel>> fetchAllTeams() async {
    final headers = await getHeaders();

    final uri = Uri.parse('$baseUrl/admin/employees/teams');
    try {
      final response = await http.get(uri, headers: headers);
      final data = jsonDecode(response.body);
      debugPrint("Teams Status: ${response.statusCode}");
      debugPrint("Teams Message: ${response.body}");

      if (data['success'] == true && data['teams'] != null) {
        final List<dynamic> teamsJson = data['teams'];
        return teamsJson.map((json) => TeamModel.fromJson(json)).toList();
      } else {
        throw Exception(
          'Failed to fetch team: ${data['message'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching teams: $e');
    }
  }

  Future<List<TeamModel>> fetchMyTeams() async {
    try {
      final headers = await getHeaders(); // includes auth token
      final uri = Uri.parse('$baseUrl/admin/employees/my-teams');

      final response = await http.get(uri, headers: headers);
      debugPrint("Fetch My Teams Status Code: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint("Teams Status: ${response.statusCode}");
        debugPrint("Teams Message: ${response.body}");

        final List<dynamic> teamsJson = data['teams'];
        return teamsJson.map((json) => TeamModel.fromJson(json)).toList();
      } else {
        throw Exception("Failed to fetch teams: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching teams: $e");
    }
  }

  /// Adds a member to a specific team.
  ///
  /// Example usage:
  /// await teamService.addMember('123', {'member_id': '456'});

  Future<Map<String, dynamic>> addMember(String teamId, String userId) async {
    final headers = await getHeaders();

    final uri = Uri.parse('$baseUrl/admin/employees/teams/$teamId/add-member');
    final body = jsonEncode({'user_id': userId}); // ✅ Only user_id required

    try {
      final response = await http.post(uri, headers: headers, body: body);

      debugPrint("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);
      debugPrint(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody
            as Map<String, dynamic>; // ✅ Contains success, message, member
      } else {
        throw Exception(
          "Failed to add member: ${responseBody['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      debugPrint("Error adding member: $e");
      rethrow;
    }
  }

  /// Assigns or updates a role for a team member.
  /// Example usage:
  /// await teamService.assignOrUpdateRole('123', {
  ///   'member_id': '456',
  ///   'role': 'Team Leader'
  /// });
  Future<Map<String, dynamic>> assignOrUpdateRole(
    String teamId,
    Map<String, dynamic> roleData,
  ) async {
    final headers = await getHeaders();

    final uri = Uri.parse('$baseUrl/admin/employees/teams/$teamId/assign-role');
    try {
      final response = await http.patch(
        uri,
        headers: headers,
        body: jsonEncode(roleData),
      );

      debugPrint("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);
      debugPrint(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to update role: ${responseBody['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      debugPrint("Error assigning role: $e");
      rethrow;
    }
  }

  /// Removes a member from a team.
  ///
  /// Example usage:
  /// await teamService.removeMember('123', {'member_id': '456'});

  Future<Map<String, dynamic>> removeMember(
    String teamId,
    TeamMember member,
  ) async {
    try {
      final headers = await getHeaders();
      final uri = Uri.parse(
        "$baseUrl/admin/employees/teams/$teamId/remove-member",
      );
      debugPrint("Remove member id: ${member.userId}");
      final response = await http.delete(
        uri,
        headers: headers,
        body: jsonEncode({'user_id': member.userId.toString()}),
      );

      debugPrint("Remove Member Status Code: ${response.statusCode}");
      debugPrint("Remove Member Message: ${response.body}");
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody;
      } else if (response.statusCode == 403) {
        return {
          "success": false,
          "message": "You do not have permission to remove this member.",
        };
      } else {
        return {
          "success": false,
          "message": "Failed to remove member (code: ${response.statusCode})",
          "details": responseBody,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error removing member: $e"};
    }
  }

  /// Blocks a member in a team.
  ///
  /// Example usage:
  /// await teamService.blockMember('123', {'member_id': '456'});

  Future<Map<String, dynamic>> blockMember(
    String teamId,
    TeamMember member,
  ) async {
    final headers = await getHeaders();
    final uri = Uri.parse(
      '$baseUrl/admin/employees/teams/$teamId/block-member',
    );

    try {
      final response = await http.patch(
        uri,
        headers: headers,
        body: jsonEncode({'member_id': member.id}),
      );

      debugPrint("Status Code: ${response.statusCode}");
      final responseBody = jsonDecode(response.body);
      debugPrint(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseBody as Map<String, dynamic>;
      } else {
        throw Exception(
          "Failed to block member: ${responseBody['message'] ?? 'Unknown error'}",
        );
      }
    } catch (e) {
      debugPrint("Error assigning role: $e");
      rethrow;
    }
  }

  /// Fetches all active members in a team.
  ///
  /// Returns list of members with name, role, and profile pic.
  /// Example usage:
  /// final members = await teamService.fetchTeamMembers('123');

  Future<List<TeamMember>> fetchTeamMembers(String teamId) async {
    final headers = await getHeaders();
    final uri = Uri.parse("$baseUrl/admin/employees/teams/$teamId/members");

    try {
      final response = await http.get(uri, headers: headers);
      final responseBody = jsonDecode(response.body);

      debugPrint("My Team Details Status Code: ${response.statusCode}");
      debugPrint("My Team Details Response Body: $responseBody");

      if (response.statusCode == 200 &&
          responseBody is Map &&
          responseBody['success'] == true &&
          responseBody['members'] is List) {
        final membersJson = responseBody['members'] as List;
        return membersJson.map((json) => TeamMember.fromJson(json)).toList();
      } else {
        throw Exception(
          "Failed to fetch team members: ${responseBody["message"] ?? "Unknown error"}",
        );
      }
    } catch (e) {
      throw Exception("Error fetching team members: $e");
    }
  }

  ///Delete team
  Future<Map<String, dynamic>> deleteTeam({
    required String teamId,
    required String userId,
  }) async {
    try {
      final headers = await getHeaders(); // includes auth token
      final uri = Uri.parse('$baseUrl/admin/employees/teams/$teamId/delete');

      final response = await http.delete(
        uri,
        headers: headers,
        body: jsonEncode({'user_id': userId}),
      );

      debugPrint("Delete Team Status Code: ${response.statusCode}");
      debugPrint("Delete Team Response Body: ${response.body}");
      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return responseBody;
      } else if (response.statusCode == 403) {
        return {
          "success": false,
          "message": "You do not have permission to delete this team.",
        };
      } else if (response.statusCode == 404) {
        return {"success": false, "message": "Team or user not found."};
      } else {
        return {
          "success": false,
          "message": "Failed to delete team (code: ${response.statusCode})",
          "details": responseBody,
        };
      }
    } catch (e) {
      return {"success": false, "message": "Error deleting team: $e"};
    }
  }

  Future<List<TeamListModel>> fetchTeams() async {
    final headers = await getHeaders();
    final uri = Uri.parse('$baseUrl/admin/employees/teams/list');
    final response = await http.get(uri, headers: headers);
    print(
      "Fetch teams list: Response: ${response.statusCode} : ${response.body}",
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List<dynamic> teamsJson = data['teams'];
      return teamsJson.map((json) => TeamListModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load teams');
    }
  }
}
