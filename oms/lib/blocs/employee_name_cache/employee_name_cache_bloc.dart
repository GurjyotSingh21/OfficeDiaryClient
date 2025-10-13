import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:oms/controllers/services/employee_list_service.dart';

part 'employee_name_cache_event.dart';
part 'employee_name_cache_state.dart';

class EmployeeNameCacheBloc
    extends Bloc<EmployeeNameCacheEvent, EmployeeNameCacheState> {
  final EmployeeListService employeeService;

  EmployeeNameCacheBloc({required this.employeeService})
    : super(const EmployeeNameCacheState()) {
    on<LoadEmployeeNames>(_onLoadEmployeeNames);
  }

  Future<void> _onLoadEmployeeNames(
    LoadEmployeeNames event,
    Emitter<EmployeeNameCacheState> emit,
  ) async {
    // Filter out already-cached IDs
    final missingIds = event.employeeIds
        .where((id) => !state.names.containsKey(id))
        .toList();

    if (missingIds.isEmpty) return;

    emit(state.copyWith(isLoading: true));

    final updatedNames = Map<int, String>.from(state.names);

    for (final id in missingIds) {
      try {
        final emp = await employeeService.getEmployeeById(id);
        updatedNames[id] = emp.name;
      } catch (e) {
        updatedNames[id] = 'Unavailable';
      }
    }

    emit(state.copyWith(names: updatedNames, isLoading: false));
  }
}
