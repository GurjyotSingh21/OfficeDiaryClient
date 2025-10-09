import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oms/controllers/services/break_service.dart';

part 'break_event.dart';
part 'break_state.dart';

class BreakBloc extends Bloc<BreakEvent, BreakState> {
  final BreakService breakService;

  BreakBloc({required this.breakService}) : super(BreakInitial()) {
    on<FetchBreakData>(_onFetchBreakData);
  }

  Future<void> _onFetchBreakData(
    FetchBreakData event,
    Emitter<BreakState> emit,
  ) async {
    emit(BreakLoading());
    try {
      final breaks = await breakService.getAllBreaks();
      emit(BreakLoaded(breaks));
    } catch (e) {
      emit(BreakError(e.toString()));
    }
  }
}
