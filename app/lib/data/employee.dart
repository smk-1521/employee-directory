/// One employee, as returned by GET /api/employees (SPEC.md, section 4).
class Employee {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.name,
    required this.email,
    required this.designation,
    required this.department,
    required this.dateOfJoining,
    required this.isActive,
    required this.yearsOfService,
    required this.isHighlighted,
  });

  final int id;
  final String employeeCode;
  final String name;
  final String email;
  final String designation;
  final String department;
  final DateTime dateOfJoining;
  final bool isActive;
  final double yearsOfService;

  /// Decided by the server: active AND more than 5 years with the
  /// organisation. The app never recomputes it.
  final bool isHighlighted;

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: (json['id'] as num).toInt(),
      employeeCode: json['employee_code'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      designation: json['designation'] as String,
      department: json['department'] as String,
      dateOfJoining: DateTime.parse(json['date_of_joining'] as String),
      isActive: json['is_active'] as bool,
      yearsOfService: (json['years_of_service'] as num).toDouble(),
      isHighlighted: json['is_highlighted'] as bool,
    );
  }
}

/// The `meta` block: counts for the whole table.
class EmployeeSummary {
  const EmployeeSummary({
    required this.total,
    required this.active,
    required this.highlighted,
  });

  final int total;
  final int active;
  final int highlighted;

  factory EmployeeSummary.fromJson(Map<String, dynamic> json) {
    return EmployeeSummary(
      total: (json['total'] as num).toInt(),
      active: (json['active'] as num).toInt(),
      highlighted: (json['highlighted'] as num).toInt(),
    );
  }
}

/// The whole response of GET /api/employees.
class EmployeeList {
  const EmployeeList({required this.employees, required this.summary});

  final List<Employee> employees;
  final EmployeeSummary summary;

  factory EmployeeList.fromJson(Map<String, dynamic> json) {
    return EmployeeList(
      employees: (json['data'] as List<dynamic>)
          .map((e) => Employee.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: EmployeeSummary.fromJson(json['meta'] as Map<String, dynamic>),
    );
  }
}
