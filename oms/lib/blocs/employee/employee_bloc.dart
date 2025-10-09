import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
import 'package:oms/model/employee_model.dart' as model;

part 'employee_event.dart';
part 'employee_state.dart';

class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final EmployeeListService employeeService;

  EmployeeBloc({required this.employeeService}) : super(EmployeeLoading()) {
    on<FetchEmployees>(_onFetchEmployees);
    on<BlockEmployeeEvent>(_onBlockEmployee);
    on<UnblockEmployeeEvent>(_onUnblockEmployee);
    on<DeleteEmployeeEvent>(_onDeleteEmployee);
  }

  Future<void> _onFetchEmployees(
    FetchEmployees event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeeLoading());
    try {
      final serviceEmployees = await employeeService.fetchEmployees();

      // Convert service Employee to model.Employee
      final modelEmployees = serviceEmployees
          .map(
            (e) => model.Employee(
              id: e.id,
              name: e.name,
              role: e.role,
              email: e.email,
              imageUrl: e.imageUrl,
              status: e.status,
              phoneNumber: e.phoneNumber,
            ),
          )
          .toList();

      emit(EmployeeLoaded(modelEmployees));
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> _onBlockEmployee(
    BlockEmployeeEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    try {
      final success = await employeeService.blockEmployee(event.userId);
      if (success) add(FetchEmployees());
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> _onUnblockEmployee(
    UnblockEmployeeEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    try {
      final success = await employeeService.unblockEmployee(event.userId);
      if (success) add(FetchEmployees());
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }

  Future<void> _onDeleteEmployee(
    DeleteEmployeeEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    try {
      final success = await employeeService.deleteEmployee(event.userId);
      if (success) add(FetchEmployees());
    } catch (e) {
      emit(EmployeeError(e.toString()));
    }
  }
}
