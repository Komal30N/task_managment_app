import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class ApiService {
  Future<Map<String, String>> _getHeaders() async {
    final auth = AuthService();
    final token = await auth.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<Map<String, dynamic>?> getDashboardStats() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${AuthService.baseUrl}/dashboard/'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('getDashboardStats error: $e');
    }
    return null;
  }

  Future<List<dynamic>> getProjects() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${AuthService.baseUrl}/projects/'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('getProjects error: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> getProjectDetails(int id) async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${AuthService.baseUrl}/projects/$id/'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('getProjectDetails error: $e');
    }
    return null;
  }

  Future<bool> createProject(String name, String description, String? techStack) async {
    try {
      final headers = await _getHeaders();
      final body = {'name': name, 'description': description};
      if (techStack != null && techStack.isNotEmpty) {
        body['tech_stack'] = techStack;
      }
      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/projects/'),
        headers: headers,
        body: jsonEncode(body),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('createProject error: $e');
      return false;
    }
  }

  Future<bool> deleteProject(int projectId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(
        Uri.parse('${AuthService.baseUrl}/projects/$projectId/'),
        headers: headers,
      );
      return response.statusCode == 204;
    } catch (e) {
      print('deleteProject error: $e');
      return false;
    }
  }

  Future<bool> addMember(int projectId, int userId, String role) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/projects/$projectId/add-member/'),
        headers: headers,
        body: jsonEncode({'user_id': userId, 'role': role}),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('addMember error: $e');
      return false;
    }
  }

  Future<bool> removeMember(int projectId, int userId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/projects/$projectId/remove-member/'),
        headers: headers,
        body: jsonEncode({'user_id': userId}),
      );
      return response.statusCode == 204;
    } catch (e) {
      print('removeMember error: $e');
      return false;
    }
  }

  Future<bool> removeCompletedTasks(int projectId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/projects/$projectId/remove-completed-tasks/'),
        headers: headers,
      );
      return response.statusCode == 200;
    } catch (e) {
      print('removeCompletedTasks error: $e');
      return false;
    }
  }

  Future<List<dynamic>> getTasks() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('${AuthService.baseUrl}/tasks/'), headers: headers);
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('getTasks error: $e');
    }
    return [];
  }

  Future<bool> createTask(int projectId, int? assignedTo, String title, String description, String? dueDate) async {
    try {
      final headers = await _getHeaders();
      final body = {
        'project': projectId,
        'title': title,
        'description': description,
      };
      if (assignedTo != null) body['assigned_to'] = assignedTo;
      if (dueDate != null) body['due_date'] = dueDate;

      final response = await http.post(
        Uri.parse('${AuthService.baseUrl}/tasks/'),
        headers: headers,
        body: jsonEncode(body),
      );
      return response.statusCode == 201;
    } catch (e) {
      print('createTask error: $e');
      return false;
    }
  }

  Future<bool> updateTask(int taskId, Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders();
      final response = await http.patch(
        Uri.parse('${AuthService.baseUrl}/tasks/$taskId/'),
        headers: headers,
        body: jsonEncode(data),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('updateTask error: $e');
      return false;
    }
  }
}
