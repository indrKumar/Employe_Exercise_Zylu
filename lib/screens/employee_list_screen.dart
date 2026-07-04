import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/employee_service.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final EmployeeService _service = EmployeeService();
  late Future<List<Employee>> _futureEmployees;

  @override
  void initState() {
    super.initState();
    _futureEmployees = _service.fetchEmployees();
  }

  Future<void> _refresh() async {
    setState(() {
      _futureEmployees = _service.fetchEmployees();
    });
  }

  Future<void> _confirmDelete(Employee employee) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Delete ${employee.fullName}? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _service.deleteEmployee(employee.id);
        _refresh();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Employees')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<Employee>>(
          future: _futureEmployees,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return ListView(
                children: [
                  const SizedBox(height: 100),
                  Center(child: Text('Error: ${snapshot.error}')),
                ],
              );
            }



            final employees = snapshot.data ?? [];
            if (employees.isEmpty) {
              return const Center(child: Text('No employees found.'));
            }

            return ListView.separated(
              itemCount: employees.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final employee = employees[index];
                final flagged = employee.highlightGreen;

                return ListTile(
                  tileColor: flagged ? Colors.green.withOpacity(0.15) : null,
                  leading: CircleAvatar(
                    backgroundColor: flagged ? Colors.green : Colors.grey,
                    child: Text(employee.firstName.isNotEmpty
                        ? employee.firstName[0].toUpperCase()
                        : '?'),
                  ),
                  title: Text(
                    '${employee.fullName} (${employee.employeeCode})',
                    style: TextStyle(
                      fontWeight: flagged ? FontWeight.bold : FontWeight.normal,
                      color: flagged ? Colors.green[800] : null,
                    ),
                  ),
                  subtitle: Text(
                    '${employee.designation ?? '-'} • ${employee.department ?? '-'}\n'
                    'Joined: ${employee.joiningDate.toLocal().toString().split(' ')[0]} '
                    '(${employee.yearsOfService.toStringAsFixed(1)} yrs) • '
                    '${employee.status}',
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (flagged)
                        const Icon(Icons.check_circle, color: Colors.green),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(employee),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
