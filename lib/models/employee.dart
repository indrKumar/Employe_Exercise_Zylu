class Employee {
  final int id;
  final String employeeCode;
  final String firstName;
  final String lastName;
  final String email;
  final String? department;
  final String? designation;
  final DateTime joiningDate;
  final String status; // "Active" or "Inactive"
  final bool highlightGreen;

  Employee({
    required this.id,
    required this.employeeCode,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.department,
    this.designation,
    required this.joiningDate,
    required this.status,
    required this.highlightGreen,
  });

  String get fullName => '$firstName $lastName';

  bool get isActive => status == 'Active';

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: int.parse(json['id'].toString()),
      employeeCode: json['employee_code'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      department: json['department'],
      designation: json['designation'],
      joiningDate: DateTime.parse(json['joining_date']),
      status: json['status'] ?? 'Inactive',
      highlightGreen: json['highlight_green'].toString() == '1',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'employee_code': employeeCode,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'department': department,
      'designation': designation,
      'joining_date':
          '${joiningDate.year.toString().padLeft(4, '0')}-${joiningDate.month.toString().padLeft(2, '0')}-${joiningDate.day.toString().padLeft(2, '0')}',
      'status': status,
    };
  }

  double get yearsOfService =>
      DateTime.now().difference(joiningDate).inDays / 365.0;
}
