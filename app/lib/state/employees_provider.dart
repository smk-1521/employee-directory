import 'package:flutter/foundation.dart';

import '../data/employee.dart';
import '../data/employee_repository.dart';

enum ViewStatus { loading, success, empty, error }

enum EmployeeFilter {
  all('All'),
  highlighted('5+ years'),
  active('Active'),
  inactive('Inactive');

  const EmployeeFilter(this.label);
  final String label;
}

/// State for the Employees screen.
///
/// Loads the list once; filtering happens on the device because the list
/// is small, so switching chips is instant and needs no request.
class EmployeesProvider extends ChangeNotifier {
  EmployeesProvider(this._repository);

  final EmployeeRepository _repository;

  ViewStatus _status = ViewStatus.loading;
  String? _errorMessage;
  List<Employee> _employees = const [];
  EmployeeSummary? _summary;
  EmployeeFilter _filter = EmployeeFilter.all;
  bool _disposed = false;

  ViewStatus get status => _status;
  String? get errorMessage => _errorMessage;
  EmployeeSummary? get summary => _summary;
  EmployeeFilter get filter => _filter;

  List<Employee> get visibleEmployees => switch (_filter) {
    EmployeeFilter.all => _employees,
    EmployeeFilter.highlighted =>
      _employees.where((e) => e.isHighlighted).toList(),
    EmployeeFilter.active => _employees.where((e) => e.isActive).toList(),
    EmployeeFilter.inactive => _employees.where((e) => !e.isActive).toList(),
  };

  /// First load, and Retry after an error: shows the full-screen spinner.
  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    _notify();
    await _fetch();
  }

  /// Pull to refresh: keeps the current list on screen while loading.
  /// Returns an error message if it failed, for a SnackBar.
  Future<String?> refresh() async {
    if (_employees.isEmpty) {
      await load();
      return null;
    }
    try {
      _apply(await _repository.fetchEmployees());
      _notify();
      return null;
    } catch (error) {
      return _message(error);
    }
  }

  void setFilter(EmployeeFilter value) {
    if (value == _filter) return;
    _filter = value;
    _notify();
  }

  Future<void> _fetch() async {
    try {
      _apply(await _repository.fetchEmployees());
    } catch (error) {
      _status = ViewStatus.error;
      _errorMessage = _message(error);
    }
    _notify();
  }

  void _apply(EmployeeList result) {
    _employees = result.employees;
    _summary = result.summary;
    _status = _employees.isEmpty ? ViewStatus.empty : ViewStatus.success;
    _errorMessage = null;
  }

  String _message(Object error) {
    if (error is ApiException) return error.message;
    debugPrint('Unexpected error: $error');
    return 'Something went wrong. Please try again.';
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
