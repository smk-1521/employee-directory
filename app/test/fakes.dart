import 'package:employee_directory/data/employee.dart';
import 'package:employee_directory/data/employee_repository.dart';

Employee fakeEmployee(
  int id,
  String name, {
  bool active = true,
  bool highlighted = false,
  double years = 2,
}) {
  return Employee(
    id: id,
    employeeCode: 'EMP-$id',
    name: name,
    email: '${name.toLowerCase().replaceAll(' ', '.')}@example.com',
    designation: 'Stylist',
    department: 'Styling',
    dateOfJoining: DateTime(2020, 1, 1),
    isActive: active,
    yearsOfService: years,
    isHighlighted: highlighted,
  );
}

final sampleEmployees = [
  fakeEmployee(1, 'Aarav Sharma', highlighted: true, years: 9.2),
  fakeEmployee(2, 'Karthik Reddy', years: 5.0),
  fakeEmployee(3, 'Vikram Singh', active: false, years: 8.0),
];

class FakeEmployeeRepository implements EmployeeRepository {
  FakeEmployeeRepository({List<Employee>? employees})
    : employees = employees ?? sampleEmployees;

  List<Employee> employees;
  bool fail = false;

  @override
  Future<EmployeeList> fetchEmployees() async {
    if (fail) throw const ApiException('Could not reach the server.');
    return EmployeeList(
      employees: employees,
      summary: EmployeeSummary(
        total: employees.length,
        active: employees.where((e) => e.isActive).length,
        highlighted: employees.where((e) => e.isHighlighted).length,
      ),
    );
  }
}
