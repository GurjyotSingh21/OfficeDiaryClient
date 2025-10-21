import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oms/controllers/services/overtime_service.dart';

part 'overtime_event.dart';
part 'overtime_state.dart';

class OvertimeBloc extends Bloc<OvertimeEvent, OvertimeState> {
  final OvertimeService service;

  OvertimeBloc({required this.service}) : super(OvertimeLoading()) {
    on<FetchOvertimeData>(_onFetchOvertimeData);
  }

  Future<void> _onFetchOvertimeData(
    FetchOvertimeData event,
    Emitter<OvertimeState> emit,
  ) async {
    emit(OvertimeLoading());
    try {
      final overtimeIn = await service.getOvertimeIn();
      final overtimeOut = await service.getOvertimeOut();
      emit(OvertimeLoaded(overtimeIn: overtimeIn, overtimeOut: overtimeOut));
    } catch (e) {
      emit(OvertimeError("Failed to load overtime data: $e"));
    }
  }
}
