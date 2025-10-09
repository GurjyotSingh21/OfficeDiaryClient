import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oms/controllers/services/leave_service.dart';
import 'package:oms/model/leave_model.dart';

part 'leave_event.dart';
part 'leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  LeaveBloc() : super(LeaveInitial()) {
    on<FetchLeaveData>(_onFetchLeaveData);
  }

  Future<void> _onFetchLeaveData(
    FetchLeaveData event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());
    try {
      final leaveService = LeaveService(
        userId: event.userId,
        email: event.email,
      );
      final leaves = await leaveService.getAllEmpLeaves();
      emit(LeaveLoaded(leaves));
    } catch (e) {
      emit(LeaveError(e.toString()));
    }
  }
}
