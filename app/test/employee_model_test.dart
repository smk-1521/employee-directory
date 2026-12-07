import 'package:employee_directory/data/employee.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the API response from SPEC.md section 4', () {
    final list = EmployeeList.fromJson({
      'data': [
        {
          'id': 1,
          'employee_code': 'EMP-0001',
          'name': 'Aarav Sharma',
          'email': 'aarav.sharma@example.com',
          'designation': 'Salon Manager',
          'department': 'Operations',
          'date_of_joining': '2017-03-14',
          'is_active': true,
          'years_of_service': 9, // an int in JSON must still parse
          'is_highlighted': true,
        },
      ],
      'meta': {'total': 12, 'active': 10, 'highlighted': 4, 'as_of': '2026-12-07'},
    });

    final employee = list.employees.single;
    expect(employee.name, 'Aarav Sharma');
    expect(employee.dateOfJoining, DateTime(2017, 3, 14));
    expect(employee.yearsOfService, 9.0);
    expect(employee.isHighlighted, isTrue);
    expect(list.summary.total, 12);
    expect(list.summary.highlighted, 4);
  });
}
