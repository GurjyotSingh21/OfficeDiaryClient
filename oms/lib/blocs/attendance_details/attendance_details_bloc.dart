import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:oms/controllers/services/attendance_service.dart';

part 'attendance_details_event.dart';
part 'attendance_details_state.dart';

class AttendanceDetailBloc
    extends Bloc<AttendanceDetailEvent, AttendanceDetailState> {
  final AttendanceService service;

  AttendanceDetailBloc({required this.service})
    : super(AttendanceDetailLoading()) {
    on<LoadAttendanceStatus>(_onLoadStatus);
    on<ClockInRequested>(_onClockIn);
    on<ClockOutRequested>(_onClockOut);
  }

  Future<void> _onLoadStatus(LoadAttendanceStatus event, Emitter emit) async {
    emit(AttendanceDetailLoading());
    try {
      final status = await service.getTodayStatus();
      final records = await service.getAttendanceSummary();
      final workedHours = await service.getEmployeeWorkedHours();
      emit(
        AttendanceDetailLoaded(
          isClockedIn: status['clockedIn'],
          isClockedOut: status['clockedOut'],
          records: records,
          timeToday: status['timeToday'] ?? '',
          workedHours: workedHours,
        ),
      );
    } catch (e) {
      emit(AttendanceDetailError(e.toString()));
    }
  }

  Future<void> _onClockIn(ClockInRequested event, Emitter emit) async {
    try {
      await service.clockIn();
      emit(ClockInSuccess());
    } catch (e) {
      emit(ClockInFailure(e.toString()));
    }
  }

  Future<void> _onClockOut(
    ClockOutRequested event,
    Emitter<AttendanceDetailState> emit,
  ) async {
    emit(AttendanceDetailLoading()); // Optional: show spinner
    try {
      await service.clockOut();
      debugPrint("ClockOutRequested received");
      emit(ClockOutSuccess());
    } catch (e) {
      debugPrint("ClockOutRequested failed");
      emit(ClockOutFailure(e.toString()));
    }
  }
}
