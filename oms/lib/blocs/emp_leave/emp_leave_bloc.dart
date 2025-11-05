import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:oms/controllers/services/leave_service.dart';
import 'package:oms/blocs/auth/auth_bloc.dart';
import 'package:oms/model/leave_model.dart';

part 'emp_leave_event.dart';
part 'emp_leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final AuthBloc authBloc;
  final LeaveService leaveService;

  LeaveBloc({required this.authBloc, required this.leaveService})
    : super(LeaveInitial()) {
    on<FetchLeavesEvent>(_onFetchLeaves);
  }

  Future<void> _onFetchLeaves(
    FetchLeavesEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(const LeaveLoaded(leaves: [], isLoading: true));

    try {
      final authState = authBloc.state;
      if (authState is Authenticated) {
        final leaves = await leaveService.getLeaveByEmpId();
        emit(LeaveLoaded(leaves: leaves, isLoading: false));
      } else {
        emit(const LeaveFailure("User not authenticated"));
      }
    } catch (e) {
      emit(LeaveFailure(e.toString()));
    }
  }
}