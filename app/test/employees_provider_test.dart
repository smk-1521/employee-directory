import 'package:employee_directory/state/employees_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  test('loads employees and summary', () async {
    final provider = EmployeesProvider(FakeEmployeeRepository());
    await provider.load();

    expect(provider.status, ViewStatus.success);
    expect(provider.visibleEmployees, hasLength(3));
    expect(provider.summary!.highlighted, 1);
  });

  test('filters on the device', () async {
    final provider = EmployeesProvider(FakeEmployeeRepository());
    await provider.load();

    provider.setFilter(EmployeeFilter.highlighted);
    expect(provider.visibleEmployees.map((e) => e.name), ['Aarav Sharma']);

    provider.setFilter(EmployeeFilter.inactive);
    expect(provider.visibleEmployees.map((e) => e.name), ['Vikram Singh']);

    provider.setFilter(EmployeeFilter.active);
    expect(provider.visibleEmployees, hasLength(2));
  });

  test('a failed load shows the error state', () async {
    final repository = FakeEmployeeRepository()..fail = true;
    final provider = EmployeesProvider(repository);
    await provider.load();

    expect(provider.status, ViewStatus.error);
    expect(provider.errorMessage, 'Could not reach the server.');
  });

  test('an empty table shows the empty state', () async {
    final provider = EmployeesProvider(FakeEmployeeRepository(employees: []));
    await provider.load();

    expect(provider.status, ViewStatus.empty);
  });

  test('a failed refresh keeps the list and returns the error', () async {
    final repository = FakeEmployeeRepository();
    final provider = EmployeesProvider(repository);
    await provider.load();

    repository.fail = true;
    final error = await provider.refresh();

    expect(error, 'Could not reach the server.');
    expect(provider.status, ViewStatus.success);
    expect(provider.visibleEmployees, hasLength(3));
  });
}
