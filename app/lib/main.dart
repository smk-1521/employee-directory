import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'data/employee_repository.dart';
import 'screens/employees_screen.dart';
import 'state/employees_provider.dart';

void main() {
  runApp(const EmployeeDirectoryApp());
}

/// screens -> EmployeesProvider -> EmployeeRepository (Dio) -> Laravel API
class EmployeeDirectoryApp extends StatelessWidget {
  const EmployeeDirectoryApp({super.key, this.repository});

  /// Tests pass a fake; the real app calls the backend.
  final EmployeeRepository? repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          EmployeesProvider(repository ?? ApiEmployeeRepository())..load(),
      child: MaterialApp(
        title: 'Employee Directory',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const EmployeesScreen(),
      ),
    );
  }
}
