import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee.dart';

class EmployeeService {
  // Android emulator -> use 10.0.2.2 to reach your laptop's localhost.
  // iOS simulator / web / desktop -> use 127.0.0.1 or localhost.
  // Physical device -> use your laptop's LAN IP, e.g. http://192.168.1.5/employee_app_backend

  static const String baseUrl =
      'http://10.0.2.2//employee_app_backend/api/v1/employees.php';

  Future<List<Employee>> fetchEmployees() async {
    final uri = Uri.parse('$baseUrl?action=getAllEmployees');
    final response = await http.get(uri);

    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['status'] == true) {
      final List<dynamic> data = body['data'] ?? [];
      return data.map((json) => Employee.fromJson(json)).toList();
    } else {
      throw Exception(body['message'] ?? 'Failed to load employees');
    }
  }

  Future<Employee> fetchEmployee(int id) async {
    final uri = Uri.parse('$baseUrl?action=getEmployee&id=$id');
    final response = await http.get(uri);
    final body = jsonDecode(response.body);

    if (response.statusCode == 200 && body['status'] == true) {
      return Employee.fromJson(body['data']);
    } else {
      throw Exception(body['message'] ?? 'Failed to load employee');
    }
  }

  Future<void> createEmployee(Employee employee) async {
    final uri = Uri.parse('$baseUrl?action=createEmployee');
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(employee.toJson()),
    );
    final body = jsonDecode(response.body);

    if (!(response.statusCode == 200 && body['status'] == true)) {
      throw Exception(body['message'] ?? 'Failed to create employee');
    }
  }

  Future<void> updateEmployee(int id, Employee employee) async {
    final uri = Uri.parse('$baseUrl?action=updateEmployee&id=$id');
    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(employee.toJson()),
    );
    final body = jsonDecode(response.body);

    if (!(response.statusCode == 200 && body['status'] == true)) {
      throw Exception(body['message'] ?? 'Failed to update employee');
    }
  }

  Future<void> deleteEmployee(int id) async {
    final uri = Uri.parse('$baseUrl?action=deleteEmployee&id=$id');
    final response = await http.delete(uri);
    final body = jsonDecode(response.body);

    if (!(response.statusCode == 200 && body['status'] == true)) {
      throw Exception(body['message'] ?? 'Failed to delete employee');
    }
  }
}
