import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:oms/controllers/services/overtime_service.dart';

part 'overtime_details_event.dart';
part 'overtime_details_state.dart';

class OvertimeDetailBloc
    extends Bloc<OvertimeDetailEvent, OvertimeDetailState> {
  final OvertimeService service;

  OvertimeDetailBloc({required this.service}) : super(OvertimeDetailLoading()) {
    on<LoadOvertimeStatus>(_onLoadStatus);
    on<OvertimeInRequested>(_onOvertimeIn);
    on<OvertimeOutRequested>(_onOvertimeOut);
  }

  Future<void> _onLoadStatus(LoadOvertimeStatus event, Emitter emit) async {
    emit(OvertimeDetailLoading());
    try {
      final status = await service.getOvertimeStatus();
      final records = await service.getMyOvertimeSummary();
      final workedHours = await service.getOvertimeTimer();
      emit(
        OvertimeDetailLoaded(
          isOvertimeIn: status['started'],
          isOvertimeOut: status['ended'],
          records: records,
          timeToday: workedHours['lastSession'] ?? '',
          workedHours: workedHours,
        ),
      );
    } catch (e) {
      emit(OvertimeDetailError(e.toString()));
    }
  }

  Future<void> _onOvertimeIn(OvertimeInRequested event, Emitter emit) async {
    try {
      await service.startOvertime();
      emit(OvertimeInSuccess());
    } catch (e) {
      emit(OvertimeInFailure(e.toString()));
    }
  }

  Future<void> _onOvertimeOut(
    OvertimeOutRequested event,
    Emitter<OvertimeDetailState> emit,
  ) async {
    emit(OvertimeDetailLoading()); // Optional: show spinner
    try {
      await service.endOvertime();
      debugPrint("OvertimeOutRequested received");
      emit(OvertimeOutSuccess());
    } catch (e) {
      debugPrint("OvertimeOutRequested failed");
      emit(OvertimeOutFailure(e.toString()));
    }
  }
}
