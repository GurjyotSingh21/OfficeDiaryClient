part of 'employee_name_cache_bloc.dart';

abstract class EmployeeNameCacheEvent extends Equatable {
  const EmployeeNameCacheEvent();

  @override
  List<Object?> get props => [];
}

class LoadEmployeeNames extends EmployeeNameCacheEvent {
  final List<int> employeeIds;
  const LoadEmployeeNames(this.employeeIds);

  @override
  List<Object?> get props => [employeeIds];
}
