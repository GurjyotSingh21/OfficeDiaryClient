import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:oms/controllers/services/attendance_service.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final AttendanceService attendanceService;

  AttendanceBloc({required this.attendanceService})
    : super(AttendanceInitial()) {
    on<FetchAttendanceData>(_onFetchAttendanceData);
  }

  Future<void> _onFetchAttendanceData(
    FetchAttendanceData event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    try {
      final clockedIn = await attendanceService.getClockedInEmployees();
      final clockedOut = await attendanceService.getClockedOutEmployees();
      final notClockedIn = await attendanceService.getNotClockedInEmployees();
      final offlineTime = await attendanceService.getOfflineEmployees(
        (event.period).toString(),
      );

      emit(
        AttendanceLoaded(
          clockedIn: clockedIn,
          clockedOut: clockedOut,
          notClockedIn: notClockedIn,
          offlineTime: offlineTime,
        ),
      );
    } catch (e) {
      emit(AttendanceError(e.toString()));
    }
  }
}
