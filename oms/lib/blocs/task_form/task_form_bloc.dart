import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/model/employee_model.dart';
import 'package:oms/controllers/services/employee_list_service.dart';
import 'package:oms/view/pages/taskScreen/add_task_details_screen.dart';

part 'task_form_event.dart';
part 'task_form_state.dart';

class TaskFormBloc extends Bloc<TaskFormEvent, TaskFormState> {
  TaskFormBloc() : super(TaskFormState()) {
    on<LoadEmployeesEvent>(_onLoadEmployees);
    on<UpdateTitleEvent>((e, emit) => emit(state.copyWith(title: e.title)));
    on<UpdateDescriptionEvent>(
      (e, emit) => emit(state.copyWith(description: e.description)),
    );
    on<UpdateDeadlineEvent>(
      (e, emit) => emit(state.copyWith(deadline: e.deadline)),
    );
    on<UpdateEmployeeEvent>(
      (e, emit) => emit(state.copyWith(employee: e.employee)),
    );
    on<UpdatePriorityEvent>(
      (e, emit) => emit(state.copyWith(priority: e.priority)),
    );
    on<SubmitTaskEvent>(_onSubmitTask);
  }

  Future<void> _onLoadEmployees(
    LoadEmployeesEvent event,
    Emitter<TaskFormState> emit,
  ) async {
    final result = await EmployeeListService().fetchEmployees();
    print("Fetch task Employees result: $result");
    emit(state.copyWith(employees: result));
  }

  Future<void> _onSubmitTask(
    SubmitTaskEvent event,
    Emitter<TaskFormState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true));
    await Future.delayed(const Duration(milliseconds: 500)); // simulate delay
    emit(state.copyWith(isSubmitting: false, isSuccess: true));
  }
}
